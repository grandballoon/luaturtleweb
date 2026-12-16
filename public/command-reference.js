// command-reference.js
// The searchable command reference: a list of command signatures, and a
// detail pane for the selected one.
//
// It lives in a panel docked under the editor (dock.js), shown when the
// page loads. Opening and closing it open and collapse that panel. The
// learner can also collapse or open the panel from its header, which counts
// as closing or opening the reference, except that collapsing it only takes
// focus back to the editor if focus was inside it.
//
// Opening it focuses the search bar with an empty query, so a learner can
// press the shortcut and start typing; show() opens it without taking focus,
// for the page load. Typing while focus is anywhere inside it but an
// editable field goes to the search bar too, so clicking or arrowing through
// the rows never strands the learner's typing. The query filters rows by
// their signature and description; sections with no matching rows hide
// entirely. Closing it always hands focus to onClose (the editor, at its
// last caret).
//
// One row is always selected while any match: the first match, until the
// learner picks another. ↑ and ↓ select a row instead of moving the search
// bar's caret, Shift+↑/↓ jumps to the first row of the previous or next
// section, and a click selects the row clicked. The detail pane shows the
// selected command's description, its demo program, and preview (a
// command-preview.js player) running the demo. Demos come from the worker
// (turtle/demos.lua) via setDemoPrograms, keyed by the row's signature.
//
// Demos are off until the learner turns them on, with the toggle in the
// panel's header or toggleDemos (the owner's shortcut), and the choice is
// remembered. Off, the detail pane shows only the command's description,
// and nothing plays.
//
// Each row has buttons at its right edge that insert its signature with
// onInsert (the editor, on a new line) and copy it. They show only on a row
// the learner picked (clicked or arrowed to), with a hint naming their
// shortcuts, so a pointer passing over the list can't hit them. The insert
// and copy shortcuts press the selected row's buttons, picked or not, so
// both paths show the same checkmark. The demo has the same pair of buttons, acting on the whole demo.
//
// The owner decides where pastes go: once the learner has picked or copied a
// command, a paste inside the overlay goes to onPaste (the editor) rather than
// the search bar, so copy-then-paste works without closing the overlay.

import { highlightLua } from './lua-highlight.js';
import { clampRect, defaultRect, dragRect, resizeRect, edgesOf, readRect } from './floating.js';
import { LUA_IDIOMS } from './lua-idioms.js';
import * as storage from './storage.js';

const DONE_RESET_MS = 1500;
const DEMOS_KEY = 'luaturtle-reference-demos';   // 'on', or anything else for off
const REF_MODE_KEY = 'luaturtle-reference-mode';    // 'floating', or anything else for docked
const REF_RECT_KEY = 'luaturtle-reference-rect';    // the floating window's box
const ICON_OPEN = '<svg class="icon" viewBox="0 0 24 24" aria-hidden="true" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">';
const ICON_DONE = '<path class="icon-done" d="M20 6 9 17l-5-5"/></svg>';
const COPY_ICON = ICON_OPEN
    + '<g class="icon-idle"><rect x="8" y="8" width="14" height="14" rx="2"/><path d="M4 16a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2"/></g>'
    + ICON_DONE;
// An arrow into a line: into the editor, which is to the canvas's left.
const INSERT_ICON = ICON_OPEN
    + '<g class="icon-idle"><path d="M3 19V5"/><path d="m13 6-6 6 6 6"/><path d="M7 12h14"/></g>'
    + ICON_DONE;

// An icon button that runs action() and, if it reports success, shows a
// checkmark for a moment. reset() drops the checkmark early, for when what
// the button acts on changes. With a tooltip (a word or two), the button
// shows it on hover in the page's tooltip style, and the done label while
// the checkmark is up; without one, it has a native title.
function createActionButton({ kind, label, doneLabel, icon, action, tooltip }) {
    const btn = document.createElement('button');
    btn.className = `api-action api-${kind}`;
    if (!tooltip) btn.title = label;
    btn.setAttribute('aria-label', label);
    btn.innerHTML = icon;

    let resetTimer = null;
    function reset() {
        clearTimeout(resetTimer);
        btn.classList.remove('done');
        btn.setAttribute('aria-label', label);
        if (tooltip) btn.dataset.tooltip = tooltip;
    }
    reset();
    btn.addEventListener('click', async () => {
        if (!await action()) return;
        btn.classList.add('done');
        btn.setAttribute('aria-label', doneLabel);
        if (tooltip) btn.dataset.tooltip = doneLabel.toLowerCase();
        clearTimeout(resetTimer);
        resetTimer = setTimeout(reset, DONE_RESET_MS);
    });
    return { button: btn, reset };
}

// A button that copies text(), then calls onCopied. Where the clipboard is
// blocked, it offers the text in a prompt to copy by hand instead.
function createCopyButton(label, text, onCopied) {
    return createActionButton({
        kind: 'copy', label, doneLabel: 'Copied', icon: COPY_ICON, tooltip: 'copy',
        action: async () => {
            const value = text();
            try {
                await navigator.clipboard.writeText(value);
            } catch {
                window.prompt('Copy this code:', value);
                return false;
            }
            onCopied();
            return true;
        },
    });
}

// A button that hands text() to onInsert.
function createInsertButton(label, text, onInsert) {
    return createActionButton({
        kind: 'insert', label, doneLabel: 'Inserted', icon: INSERT_ICON, tooltip: 'insert',
        action: () => {
            onInsert(text());
            return true;
        },
    });
}

// Insert, then copy: the order everywhere they appear together.
function actionGroup(insert, copy) {
    const group = document.createElement('div');
    group.className = 'api-actions';
    group.append(insert.button, copy.button);
    return group;
}

// A key that types into a text field: a character, or deleting one. Not
// with Ctrl or Cmd, which are shortcuts; Alt (Option) types characters on
// macOS. Space on a button presses it instead.
function isTypingKey(e) {
    if (e.ctrlKey || e.metaKey || e.isComposing) return false;
    if (e.key === ' ' && e.target.closest?.('button, a')) return false;
    return e.key.length === 1 || e.key === 'Backspace' || e.key === 'Delete';
}

function isEditable(el) {
    return !!el?.closest?.('input, textarea, select') || !!el?.isContentEditable;
}

// Copy-shortcut presses that belong to the text, not the selected row: a
// highlighted range in the search bar or anywhere on the page.
function hasTextSelection() {
    const el = document.activeElement;
    if (el?.selectionStart != null && el.selectionStart !== el.selectionEnd) return true;
    return !(window.getSelection()?.isCollapsed ?? true);
}

// dock: the panel it lives in, from dock.js; its onToggle must call the
//   returned dockChanged.
// demoToggle: the button that turns demos on and off.
// shortcut, demoShortcut: labels for the owner's shortcuts that open it and
//   toggle demos, as shown; keyShortcuts: the same, for aria-keyshortcuts.
export function initCommandReference({ panel, overlay, button, preview, dock, demoToggle, detach, close: closeBtn, resize, header, headerBottom, tabCommands, tabLua, luaList, shortcut, demoShortcut, keyShortcuts, copyShortcut, insertShortcut, onToggle, onClose, onPaste, onInsert }) {
    const search      = overlay.querySelector('#api-search');
    const cmdSections = [...overlay.querySelectorAll('#api-list .api-section')];
    const empty       = overlay.querySelector('#api-empty');
    const emptyQuery  = overlay.querySelector('#api-empty-query');
    const list        = overlay.querySelector('#api-list');
    const detail      = overlay.querySelector('#api-detail');
    const detailCall  = overlay.querySelector('#api-detail-call');
    const detailAbout = overlay.querySelector('#api-detail-about');
    const detailDemo  = overlay.querySelector('#api-detail-demo');
    const detailCode  = overlay.querySelector('#api-detail-code');

    let selected = null;   // the row <li> shown in the detail pane
    let picked = false;    // the learner picked or copied a command since the query last changed
    let demos = {};        // signature → demo program; empty until the worker is ready
    let shown = false;     // open: its panel isn't collapsed
    let demosOn = storage.load(DEMOS_KEY) === 'on';
    let floating = storage.load(REF_MODE_KEY) === 'floating';
    let rect = readRect(storage.loadJSON(REF_RECT_KEY));
    let activeTab = 'commands';   // 'commands' | 'lua'

    // Each row keeps its signature and description, since its text later
    // includes the buttons and, while selected, the hint.
    for (const row of overlay.querySelectorAll('#api-list .api-section li')) {
        const call = row.querySelector('code');
        const text = call.textContent.trim();
        row.dataset.command = text;
        row.dataset.about = row.querySelector('.api-about').textContent.trim();
        call.after(actionGroup(
            createInsertButton(`Insert ${text} into the editor`, () => text, onInsert),
            createCopyButton(`Copy ${text}`, () => text, () => { picked = true; }),
        ));
    }

    // ---- Lua tab: build the Lua list from the data file ----

    const luaSections = [];
    if (luaList) {
        for (const group of LUA_IDIOMS) {
            const section = document.createElement('section');
            section.className = 'api-section';
            const h2 = document.createElement('h2');
            h2.textContent = group.title;
            const ul = document.createElement('ul');
            ul.className = 'api-rows';
            for (const item of group.items) {
                const li = document.createElement('li');
                li.dataset.command = item.name;
                li.dataset.about = item.about;
                li.dataset.code = item.code;
                const code = document.createElement('code');
                code.textContent = item.name;
                const about = document.createElement('span');
                about.className = 'api-about';
                about.textContent = item.about;
                li.append(code, about, actionGroup(
                    createInsertButton(`Insert ${item.name} into the editor`, () => item.code, onInsert),
                    createCopyButton(`Copy ${item.name}`, () => item.code, () => { picked = true; }),
                ));
                ul.append(li);
            }
            section.append(h2, ul);
            luaSections.push(section);
            luaList.append(section);
        }
    }

    // The active tab's sections.
    function activeSections() {
        return activeTab === 'commands' ? cmdSections : luaSections;
    }

    let demo = null;   // the demo program in the detail pane
    const demoInsert = createInsertButton('Insert example into the editor', () => demo, onInsert);
    const demoCopy = createCopyButton('Copy example', () => demo, () => { picked = true; });
    const demoActions = actionGroup(demoInsert, demoCopy);
    demoActions.classList.add('api-demo-actions');
    detailDemo.append(demoActions);

    const hint = document.createElement('span');
    hint.id = 'api-copy-hint';
    hint.className = 'api-copy-hint';
    hint.setAttribute('role', 'tooltip');
    hint.innerHTML = `<kbd class="kbd"></kbd> insert · <kbd class="kbd"></kbd> copy`;
    const [insertKey, copyKey] = hint.querySelectorAll('kbd');
    copyKey.textContent = copyShortcut;
    insertKey.textContent = insertShortcut;

    const visibleRows = () => activeSections()
        .filter((section) => !section.hidden)
        .flatMap((section) => [...section.querySelectorAll('li')].filter((row) => !row.hidden));

    const isOpen = () => shown;
    const hasFocus = () => (floating ? panel : overlay).contains(document.activeElement);

    // Selects row (or nothing, with null) and shows it in the detail pane.
    // The buttons and hint show on a row only once the learner is choosing rows.
    function select(row) {
        if (selected) {
            selected.classList.remove('selected', 'picked');
            selected.querySelector('.api-copy').removeAttribute('aria-describedby');
        }
        hint.remove();
        selected = row;
        showDetail();
        if (!row) return;
        row.classList.add('selected');
        if (picked) {
            row.classList.add('picked');
            const copy = row.querySelector('.api-copy');
            copy.setAttribute('aria-describedby', hint.id);
            row.append(hint);
        }
        row.scrollIntoView({ block: 'nearest' });
    }

    function showDetail() {
        detail.classList.toggle('empty', !selected);
        if (!selected || !isOpen()) return preview.stop();
        const { command, about, code: snippet } = selected.dataset;
        const isLua = activeTab === 'lua';
        // Lua snippets have no animated demo; the "turn on demos" note hides.
        detail.classList.toggle('lua-tab', isLua);
        if (isLua) {
            const next = snippet || null;
            if (next !== demo) { demoCopy.reset(); demoInsert.reset(); }
            demo = next;
            detailCall.textContent = command;
            detailAbout.textContent = about;
            highlightLua(demo ?? '', detailCode);
            detailDemo.hidden = demo === null;
            preview.stop();
        } else {
            const next = Object.hasOwn(demos, command) ? demos[command] : null;
            if (next !== demo) { demoCopy.reset(); demoInsert.reset(); }
            demo = next;
            detailCall.textContent = command;
            detailAbout.textContent = about;
            highlightLua(demo ?? '', detailCode);
            detailDemo.hidden = demo === null;
            if (demo === null || !demosOn) preview.stop();
            else preview.show(demo);
        }
    }

    function setDemosOn(on) {
        demosOn = on;
        storage.save(DEMOS_KEY, on ? 'on' : 'off');
        renderDemoToggle();
        showDetail();
    }

    function renderDemoToggle() {
        demoToggle.setAttribute('aria-pressed', String(demosOn));
        detail.classList.toggle('demos-off', !demosOn);
    }

    const toggleDemos = () => setDemosOn(!demosOn);

    function moveSelection(direction) {
        const rows = visibleRows();
        if (!rows.length) return;
        picked = true;
        const index = rows.indexOf(selected);
        const next = index === -1
            ? (direction > 0 ? 0 : rows.length - 1)
            : Math.min(rows.length - 1, Math.max(0, index + direction));
        select(rows[next]);
    }

    // Selects the first row of the neighbouring section. From no selection, ↓
    // lands on the first section and ↑ on the last.
    function jumpSection(direction) {
        const visible = activeSections().filter((section) => !section.hidden);
        if (!visible.length) return;
        picked = true;
        const index = visible.indexOf(selected?.closest('.api-section'));
        const next = index === -1
            ? (direction > 0 ? 0 : visible.length - 1)
            : Math.min(visible.length - 1, Math.max(0, index + direction));
        select([...visible[next].querySelectorAll('li')].find((row) => !row.hidden));
    }

    // Shows the rows matching query, and selects the first of them.
    function filter(query) {
        const q = query.trim().toLowerCase();
        picked = false;
        hint.remove();   // first, or its text would match the query
        let anyMatch = false;
        for (const section of activeSections()) {
            let sectionMatch = false;
            for (const row of section.querySelectorAll('li')) {
                const match = !q || row.textContent.toLowerCase().includes(q);
                row.hidden = !match;
                sectionMatch ||= match;
            }
            section.hidden = !sectionMatch;
            anyMatch ||= sectionMatch;
        }
        empty.hidden = anyMatch;
        emptyQuery.textContent = query.trim();
        const activeList = activeTab === 'commands' ? list : luaList;
        activeList.scrollTop = 0;
        select(visibleRows()[0] ?? null);
    }

    // ---- Docked or floating ----

    function view() {
        return { width: document.documentElement.clientWidth, height: document.documentElement.clientHeight };
    }

    function place(box) {
        rect = box;
        const style = panel.style;
        style.left = `${box.x}px`;
        style.top = `${box.y}px`;
        style.width = `${box.width}px`;
        style.height = `${box.height}px`;
    }

    function applyPlacement() {
        panel.classList.toggle('floating', floating);
        // Floating removes the dock's collapsed class (which hides children)
        // since the floating panel manages its own visibility with hidden.
        if (floating) panel.classList.remove('collapsed');
        const label = floating ? 'Dock under the editor' : 'Detach into a window you can move';
        detach.setAttribute('aria-pressed', String(floating));
        detach.setAttribute('aria-label', label);
        detach.title = label;
        if (floating) place(clampRect(rect ?? defaultRect(view(), headerBottom()), view()));
        else panel.removeAttribute('style');
    }

    detach.addEventListener('click', () => {
        floating = !floating;
        storage.save(REF_MODE_KEY, floating ? 'floating' : 'docked');
        applyPlacement();
        if (floating) {
            // When first detaching, make sure it's open.
            if (!shown) {
                search.value = '';
                shown = true;
                filter('');
            }
            button.classList.toggle('active', shown);
            button.setAttribute('aria-expanded', String(shown));
            onToggle(shown);
        } else {
            // Docking back: open the dock to match the shown state.
            if (shown) dock.open();
        }
        search.focus();
    });

    closeBtn.addEventListener('click', () => {
        if (floating) {
            panel.hidden = true;
            shown = false;
            button.classList.remove('active');
            button.setAttribute('aria-expanded', 'false');
            onToggle(false);
            select(null);
            onClose();
        }
    });

    // Dragging `handle` changes the box by the pointer's travel through
    // `move` (dragging it, or resizing it by some edges), and stores where
    // it ends.
    function dragWith(handle, move, ignore) {
        handle.addEventListener('pointerdown', (e) => {
            if (!floating || e.button !== 0 || (ignore && e.target.closest(ignore))) return;
            e.preventDefault();
            const start = { x: e.clientX, y: e.clientY, rect };
            handle.setPointerCapture(e.pointerId);
            panel.classList.add('moving');
            const onMove = (m) => place(move(start.rect, m.clientX - start.x, m.clientY - start.y, view()));
            const onUp = () => {
                handle.removeEventListener('pointermove', onMove);
                handle.removeEventListener('pointerup', onUp);
                handle.removeEventListener('pointercancel', onUp);
                panel.classList.remove('moving');
                storage.saveJSON(REF_RECT_KEY, rect);
            };
            handle.addEventListener('pointermove', onMove);
            handle.addEventListener('pointerup', onUp);
            handle.addEventListener('pointercancel', onUp);
        });
    }

    dragWith(header, dragRect, 'button');
    for (const handle of resize.querySelectorAll('[data-edges]')) {
        const edges = edgesOf(handle.dataset.edges);
        dragWith(handle, (box, dx, dy, v) => resizeRect(box, edges, dx, dy, v));
    }

    // A smaller window pulls the floating panel back into view.
    addEventListener('resize', () => {
        if (floating && rect) place(clampRect(rect, view()));
    });

    // ---- Opening and closing ----

    // Set before opening or collapsing the panel, so the panel's report of
    // the change finds nothing left to do.
    function setShown(open) {
        shown = open;
        button.classList.toggle('active', open);
        button.setAttribute('aria-expanded', String(open));
        onToggle(open);
    }

    function show() {
        if (shown) return;
        search.value = '';
        setShown(true);
        if (floating) {
            panel.hidden = false;
            applyPlacement();
        } else {
            dock.open();
        }
        filter('');
    }

    function open() {
        show();
        search.focus();
    }

    function close() {
        setShown(false);
        if (floating) {
            panel.hidden = true;
        } else {
            dock.close();
        }
        select(null);
        onClose();
    }

    // The learner opened or collapsed the panel from its header (only
    // relevant when docked; floating has no dock caret).
    function dockChanged(visible) {
        if (floating || visible === shown) return;
        if (visible) return open();
        const hadFocus = hasFocus();
        setShown(false);
        select(null);
        if (hadFocus) onClose();
    }

    const toggle = () => (isOpen() ? close() : open());

    // ---- Tab switching ----

    function switchTab(tab) {
        if (tab === activeTab) return;
        activeTab = tab;
        tabCommands.setAttribute('aria-selected', String(tab === 'commands'));
        tabLua.setAttribute('aria-selected', String(tab === 'lua'));
        list.hidden = tab !== 'commands';
        luaList.hidden = tab !== 'lua';
        // The Demos toggle only applies to the Commands tab.
        demoToggle.hidden = tab !== 'commands';
        search.placeholder = tab === 'commands' ? 'Search commands' : 'Search Lua snippets';
        search.value = '';
        filter('');
    }

    tabCommands?.addEventListener('click', () => switchTab('commands'));
    tabLua?.addEventListener('click', () => switchTab('lua'));

    search.addEventListener('input', () => filter(search.value));
    function onListClick(e) {
        const row = e.target.closest('.api-section li');
        if (!row || (row === selected && picked)) return;
        picked = true;
        select(row);
    }
    list.addEventListener('click', onListClick);
    luaList?.addEventListener('click', onListClick);
    // A paste into the search bar while the learner is still typing a query
    // stays there; any other paste in the overlay is meant for the editor.
    overlay.addEventListener('paste', (e) => {
        if (e.target === search && !picked) return;
        const text = e.clipboardData?.getData('text/plain');
        if (!text) return;
        e.preventDefault();
        onPaste(text);
    });
    // Focusing the search bar during keydown sends the key's character (or
    // deletion) to it, in every browser. The caret goes to the end, so the
    // key extends the query.
    overlay.addEventListener('keydown', (e) => {
        if (e.defaultPrevented || !isTypingKey(e) || isEditable(e.target)) return;
        search.focus();
        search.setSelectionRange(search.value.length, search.value.length);
    });
    overlay.addEventListener('keydown', (e) => {
        if (e.altKey) return;
        const mod = e.ctrlKey || e.metaKey;
        if (mod && !e.shiftKey && e.key.toLowerCase() === 'c') {
            if (!selected || hasTextSelection()) return;
            e.preventDefault();
            selected.querySelector('.api-copy').click();
            return;
        }
        // Always claimed inside the overlay, so a press with no selection
        // doesn't fall through to the browser (Firefox opens Page Info).
        if (mod && !e.shiftKey && e.key.toLowerCase() === 'i') {
            e.preventDefault();
            selected?.querySelector('.api-insert').click();
            return;
        }
        const direction = { ArrowUp: -1, ArrowDown: 1 }[e.key];
        if (mod || !direction) return;
        e.preventDefault();
        if (e.shiftKey) jumpSection(direction);
        else moveSelection(direction);
    });
    button.addEventListener('click', toggle);
    button.title = `Command reference (${shortcut})`;
    search.setAttribute('aria-keyshortcuts', keyShortcuts.focus);
    demoToggle.addEventListener('click', toggleDemos);
    demoToggle.title = `Show a demo of the selected command (${demoShortcut})`;
    demoToggle.setAttribute('aria-keyshortcuts', keyShortcuts.demos);
    renderDemoToggle();

    // demos: signature → demo program, from the worker's ready message.
    function setDemoPrograms(next) {
        demos = next || {};
        showDetail();
    }

    return { isOpen, hasFocus, show, open, close, toggle, dockChanged, toggleDemos, setDemoPrograms };
}
