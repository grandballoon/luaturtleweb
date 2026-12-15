// canvas-tools.js
// Canvas coordinate tools: hover turtle info, click-to-pin, right-drag
// measure, turtle ghost drag.  State machine, event listeners, and the
// draw overlay.
//
// createCanvasTools({ canvas, renderer, panel, insertLine, copyText })
// returns { claims, draw, clearPins, setUI }.

import {
    num, measure, pinCommands, moveCommands, turtleLines,
    turtleAt, snap, snapCandidates,
} from './pointing.js';

const PIN_RADIUS     = 5;
const PIN_HIT        = 10;      // screen px to grab a pin
const TURTLE_HIT     = 14;      // screen px to pick up a turtle
const SNAP_THRESHOLD = 10;      // screen px
const GRID_PITCH     = 60;      // must match renderer._drawGrid
const DEG            = Math.PI / 180;

export function createCanvasTools({ canvas, renderer, panel, insertLine, copyText }) {
    // ---- State ----
    let pins     = [];
    let selected = -1;      // index into pins, or -1
    let drag     = null;    // { kind, ... } while dragging
    let hover    = null;    // { turtleIdx, sx, sy } or null
    let programUI = false;  // true when a running program claims the pointer

    // Live turtle and segment data, read from the renderer.
    function turtlesNow()  { return renderer.lastTurtles || []; }
    function segmentsNow() { return renderer.lastSegments || []; }

    // Track whether the pointer moved since the last pointerdown, to
    // distinguish a click (drop pin) from a drag (pan).
    let downAt = null;   // { sx, sy } of the most recent pointerdown
    const CLICK_SLOP = 4;  // px: movement under this counts as a click

    // ---- HTML elements ----
    const card    = panel.querySelector('#canvas-card');
    const cardTitle  = card.querySelector('.canvas-card-title');
    const cardInfo   = card.querySelector('.canvas-card-info');
    const cardChoices = card.querySelector('.canvas-card-choices');
    const cardClose  = card.querySelector('.canvas-card-close');
    const tooltip = panel.querySelector('#coord-tooltip');

    // ---- Helpers ----

    function localPoint(e) {
        const r = canvas.getBoundingClientRect();
        return { sx: e.clientX - r.left, sy: e.clientY - r.top };
    }

    function toWorld(sx, sy) {
        return renderer.turtlePoint(sx, sy);
    }

    function toScreen(tx, ty) {
        return { x: renderer.screenX(tx), y: renderer.screenY(ty) };
    }

    // Grid-crossing candidates visible on screen, in world coords.
    function gridCandidates() {
        if (!renderer.gridVisible) return [];
        const dpr = window.devicePixelRatio || 1;
        const cssW = canvas.width / dpr;
        const cssH = canvas.height / dpr;
        const spacing = GRID_PITCH / renderer.viewScale;
        const tl = toWorld(0, 0);
        const br = toWorld(cssW, cssH);
        const minX = Math.ceil(Math.min(tl.x, br.x) / spacing) * spacing;
        const maxX = Math.floor(Math.max(tl.x, br.x) / spacing) * spacing;
        const minY = Math.ceil(Math.min(tl.y, br.y) / spacing) * spacing;
        const maxY = Math.floor(Math.max(tl.y, br.y) / spacing) * spacing;
        const out = [];
        for (let gx = minX; gx <= maxX; gx += spacing) {
            for (let gy = minY; gy <= maxY; gy += spacing) {
                out.push({ x: gx, y: gy, kind: 'grid' });
            }
        }
        return out;
    }

    function snapWorld(wx, wy, noSnap) {
        if (noSnap) return { x: wx, y: wy };
        const candidates = [
            ...snapCandidates(turtlesNow(), segmentsNow(), pins),
            ...gridCandidates(),
        ];
        return snap(wx, wy, candidates, renderer.viewScale,
                    { threshold: SNAP_THRESHOLD }) || { x: wx, y: wy };
    }

    function firstTurtle() {
        const ts = turtlesNow();
        for (let i = 0; i < ts.length; i++) {
            if (ts[i] && ts[i].visible) return ts[i];
        }
        return { x: 0, y: 0, angle: 0, pen_down: true, visible: false };
    }

    // ---- Card ----

    let cardPinIdx = -1;   // which pin index the card is for, or -1

    function showCard(anchor, title, info, choices, { pinIdx = -1 } = {}) {
        cardPinIdx = pinIdx;
        cardTitle.textContent = title;
        cardInfo.textContent = info;
        cardChoices.innerHTML = '';
        for (const ch of choices) {
            const btn = document.createElement('button');
            btn.className = 'canvas-card-choice';
            const lbl = document.createElement('span');
            lbl.className = 'canvas-card-label';
            lbl.textContent = ch.label;
            const code = document.createElement('code');
            code.className = 'canvas-card-code';
            code.textContent = ch.copy || ch.code;
            btn.append(lbl, code);
            btn.addEventListener('click', () => {
                if (ch.copy) copyText(ch.copy);
                else insertLine(ch.code);
                hideCard();
            });
            cardChoices.appendChild(btn);
        }
        // Pin cards get a delete button at the bottom.
        if (pinIdx >= 0) {
            const del = document.createElement('button');
            del.className = 'canvas-card-choice canvas-card-delete';
            del.textContent = 'Delete pin';
            del.addEventListener('click', () => removePin(pinIdx));
            cardChoices.appendChild(del);
        }
        // Position near the anchor, clamped to the panel.
        const pr = panel.getBoundingClientRect();
        const { x: asx, y: asy } = toScreen(anchor.x, anchor.y);
        card.hidden = false;
        const cw = card.offsetWidth;
        const ch2 = card.offsetHeight;
        let left = asx + 16;
        let top  = asy - ch2 / 2;
        if (left + cw > pr.width - 8) left = asx - cw - 16;
        if (top < 8) top = 8;
        if (top + ch2 > pr.height - 8) top = pr.height - ch2 - 8;
        card.style.left = left + 'px';
        card.style.top  = top + 'px';
    }

    function showPinCard(idx) {
        const pin = pins[idx];
        showCard(pin, 'Pin', 'x ' + num(pin.x) + '  y ' + num(pin.y),
                 pinCommands(pin), { pinIdx: idx });
    }

    function hideCard() {
        card.hidden = true;
        cardPinIdx = -1;
    }

    cardClose.addEventListener('click', hideCard);

    // ---- Tooltip ----

    function showTooltip(sx, sy, wx, wy) {
        // Decimal places based on zoom: more when zoomed in.
        const scale = renderer.viewScale;
        let fmt;
        if (scale >= 4)       fmt = (v) => v.toFixed(1);
        else if (scale >= 0.5) fmt = (v) => String(Math.round(v));
        else                   fmt = (v) => String(Math.round(v));
        let xStr = fmt(wx);
        let yStr = fmt(wy);
        if (xStr === '-0') xStr = '0';
        if (yStr === '-0') yStr = '0';
        tooltip.textContent = 'x ' + xStr + '  y ' + yStr;
        tooltip.hidden = false;
        // Position near cursor, offset right and down.
        const pr = panel.getBoundingClientRect();
        let left = sx + 14;
        let top  = sy + 18;
        if (left + tooltip.offsetWidth > pr.width - 4) left = sx - tooltip.offsetWidth - 6;
        if (top + tooltip.offsetHeight > pr.height - 4) top = sy - tooltip.offsetHeight - 6;
        tooltip.style.left = left + 'px';
        tooltip.style.top  = top + 'px';
    }

    function hideTooltip() {
        tooltip.hidden = true;
    }

    // ---- Pin hit test ----

    function pinAt(sx, sy) {
        for (let i = pins.length - 1; i >= 0; i--) {
            const { x, y } = toScreen(pins[i].x, pins[i].y);
            if (Math.hypot(x - sx, y - sy) <= PIN_HIT) return i;
        }
        return -1;
    }

    function removePin(idx) {
        pins.splice(idx, 1);
        if (selected === idx) selected = -1;
        else if (selected > idx) selected--;
        hideCard();
        renderer.requestComposite();
    }

    // ---- Event: pointerdown ----

    function onPointerDown(e) {
        if (programUI) return;

        const { sx, sy } = localPoint(e);
        if (e.button === 0) downAt = { sx, sy };

        // Right button starts a measure drag.
        if (e.button === 2) {
            e.preventDefault();
            canvas.setPointerCapture(e.pointerId);
            const w = toWorld(sx, sy);
            const snapped = snapWorld(w.x, w.y, e.shiftKey);
            drag = { kind: 'measure', pointerId: e.pointerId,
                     start: snapped, end: snapped };
            hideCard();
            hideTooltip();
            renderer.requestComposite();
            return;
        }

        if (e.button !== 0) return;

        // Did we click inside the card?
        if (!card.hidden) {
            const cr = card.getBoundingClientRect();
            if (e.clientX >= cr.left && e.clientX <= cr.right &&
                e.clientY >= cr.top  && e.clientY <= cr.bottom) return;
        }

        // Click on existing pin?
        const pi = pinAt(sx, sy);
        if (pi >= 0) {
            e.preventDefault();
            canvas.setPointerCapture(e.pointerId);
            selected = pi;
            drag = { kind: 'pin', pointerId: e.pointerId, idx: pi, moved: false };
            hideCard();
            renderer.requestComposite();
            return;
        }

        // Click on turtle?
        const ti = turtleAt(turtlesNow(), (tx, ty) => toScreen(tx, ty), sx, sy, TURTLE_HIT);
        if (ti >= 0) {
            e.preventDefault();
            canvas.setPointerCapture(e.pointerId);
            const t = turtlesNow()[ti];
            const w = { x: t.x, y: t.y };
            drag = { kind: 'ghost', pointerId: e.pointerId,
                     turtleIdx: ti, start: w, end: w };
            hideCard();
            hideTooltip();
            renderer.requestComposite();
            return;
        }

        // Free click: handled by the click listener (dropPin) so that
        // panning still works — claims() returns false for free space.
    }

    // ---- Event: pointermove ----

    function onPointerMove(e) {
        const { sx, sy } = localPoint(e);

        if (drag) {
            if (drag.kind === 'measure' && e.pointerId === drag.pointerId) {
                const w = toWorld(sx, sy);
                drag.end = snapWorld(w.x, w.y, e.shiftKey);
                renderer.requestComposite();
            } else if (drag.kind === 'ghost' && e.pointerId === drag.pointerId) {
                const w = toWorld(sx, sy);
                drag.end = snapWorld(w.x, w.y, e.shiftKey);
                renderer.requestComposite();
            } else if (drag.kind === 'pin' && e.pointerId === drag.pointerId) {
                drag.moved = true;
                const w = toWorld(sx, sy);
                const snapped = snapWorld(w.x, w.y, e.shiftKey);
                pins[drag.idx] = { x: snapped.x, y: snapped.y };
                renderer.requestComposite();
            }
            return;
        }

        if (programUI) return;

        // Hover detection.
        const ti = turtleAt(turtlesNow(), (tx, ty) => toScreen(tx, ty), sx, sy, TURTLE_HIT);
        if (ti >= 0) {
            hover = { turtleIdx: ti, sx, sy };
            hideTooltip();
            canvas.style.cursor = 'pointer';
        } else {
            hover = null;
            canvas.style.cursor = '';
            if (!card.hidden) {
                hideTooltip();
            } else {
                const w = toWorld(sx, sy);
                showTooltip(sx, sy, w.x, w.y);
            }
        }
        renderer.requestComposite();
    }

    // ---- Event: pointerup ----

    function onPointerUp(e) {
        if (!drag || e.pointerId !== drag.pointerId) return;

        if (drag.kind === 'measure') {
            const t = firstTurtle();
            const m = measure(drag.start, drag.end, t.angle);
            if (num(m.distance) !== '0') {
                const info = 'distance ' + num(m.distance) + '  heading ' + num(m.heading) + '\u00B0  turn ' + num(m.turn) + '\u00B0';
                showCard(drag.end, 'Measure', info,
                         moveCommands(drag.start, drag.end, t.angle));
            }
        } else if (drag.kind === 'ghost') {
            const t = turtlesNow()[drag.turtleIdx];
            const facing = t ? t.angle : 0;
            const m = measure(drag.start, drag.end, facing);
            if (num(m.distance) !== '0') {
                const info = 'distance ' + num(m.distance) + '  heading ' + num(m.heading) + '\u00B0';
                showCard(drag.end, 'Move turtle', info,
                         moveCommands(drag.start, drag.end, facing));
            }
        } else if (drag.kind === 'pin') {
            showPinCard(drag.idx);
        }

        drag = null;
        renderer.requestComposite();
    }

    // ---- Event: keydown ----

    function onKeyDown(e) {
        if (programUI) return;
        if (selected < 0) return;

        if (e.key === 'Delete' || e.key === 'Backspace') {
            e.preventDefault();
            removePin(selected);
            return;
        }
        if (e.key === 'Escape') {
            hideCard();
            selected = -1;
            renderer.requestComposite();
            return;
        }

        // Arrow keys nudge the selected pin by 1 world unit.
        const nudge = e.shiftKey ? 10 : 1;
        let dx = 0, dy = 0;
        if (e.key === 'ArrowLeft')  dx = -nudge;
        if (e.key === 'ArrowRight') dx = nudge;
        if (e.key === 'ArrowUp')    dy = nudge;
        if (e.key === 'ArrowDown')  dy = -nudge;
        if (dx || dy) {
            e.preventDefault();
            pins[selected] = { x: pins[selected].x + dx, y: pins[selected].y + dy };
            hideCard();
            renderer.requestComposite();
        }
    }

    // ---- Event: click (drop pin on free canvas) ----

    function onClick(e) {
        if (programUI) return;
        if (e.button !== 0) return;
        // Ignore if a drag was active (measure, ghost, or pin move).
        if (drag) return;
        const { sx, sy } = localPoint(e);
        // Ignore if the pointer moved (the user was panning, not clicking).
        if (downAt && Math.hypot(sx - downAt.sx, sy - downAt.sy) > CLICK_SLOP) return;
        // Don't drop on an existing pin or turtle — those are handled by pointerdown.
        if (pinAt(sx, sy) >= 0) return;
        if (turtleAt(turtlesNow(), (tx, ty) => toScreen(tx, ty), sx, sy, TURTLE_HIT) >= 0) return;
        // If the card is showing, a click outside it dismisses it.
        if (!card.hidden) {
            hideCard();
            return;
        }
        const w = toWorld(sx, sy);
        const snapped = snapWorld(w.x, w.y, e.shiftKey);
        pins.push({ x: snapped.x, y: snapped.y });
        selected = pins.length - 1;
        showPinCard(selected);
        renderer.requestComposite();
    }

    // Prevent the context menu on right-click so right-drag works.
    canvas.addEventListener('contextmenu', (e) => e.preventDefault());
    canvas.addEventListener('pointerdown', onPointerDown);
    canvas.addEventListener('pointermove', onPointerMove);
    canvas.addEventListener('pointerup', onPointerUp);
    canvas.addEventListener('pointercancel', onPointerUp);
    canvas.addEventListener('click', onClick);
    canvas.addEventListener('keydown', onKeyDown);

    // ---- Draw overlay ----

    function draw(ctx, cssW, cssH) {
        const light = renderer._bgIsLight();
        const accent = getComputedStyle(document.documentElement).getPropertyValue('--accent').trim() || '#237a69';

        // Pins.
        for (let i = 0; i < pins.length; i++) {
            const { x, y } = toScreen(pins[i].x, pins[i].y);
            const isSel = i === selected;
            ctx.beginPath();
            ctx.arc(x, y, PIN_RADIUS, 0, 2 * Math.PI);
            ctx.fillStyle = '#fff';
            ctx.fill();
            ctx.lineWidth = 2;
            ctx.strokeStyle = isSel ? accent : (light ? 'rgba(0,0,0,0.5)' : 'rgba(255,255,255,0.5)');
            ctx.stroke();
            ctx.beginPath();
            ctx.arc(x, y, 1.5, 0, 2 * Math.PI);
            ctx.fillStyle = isSel ? accent : (light ? 'rgba(0,0,0,0.6)' : 'rgba(255,255,255,0.6)');
            ctx.fill();
        }

        // Hover on turtle: compass ring + info box.
        if (hover && !drag) {
            const t = turtlesNow()[hover.turtleIdx];
            if (t && t.visible) {
                const { x: cx, y: cy } = toScreen(t.x, t.y);
                const r = 28;
                const ink = light ? 'rgba(0,0,0,0.35)' : 'rgba(255,255,255,0.35)';
                const inkStrong = light ? 'rgba(0,0,0,0.6)' : 'rgba(255,255,255,0.6)';

                // Circle.
                ctx.beginPath();
                ctx.arc(cx, cy, r, 0, 2 * Math.PI);
                ctx.lineWidth = 1;
                ctx.strokeStyle = ink;
                ctx.stroke();

                // Tick marks every 15 degrees.
                for (let deg = 0; deg < 360; deg += 15) {
                    const major = deg % 90 === 0;
                    const a = -deg * DEG;
                    const inner = major ? r - 6 : r - 3;
                    ctx.beginPath();
                    ctx.moveTo(cx + Math.cos(a) * inner, cy + Math.sin(a) * inner);
                    ctx.lineTo(cx + Math.cos(a) * r, cy + Math.sin(a) * r);
                    ctx.lineWidth = major ? 1.5 : 0.75;
                    ctx.strokeStyle = major ? inkStrong : ink;
                    ctx.stroke();
                }

                // Labels at cardinal directions.
                ctx.font = '9px IBM Plex Mono, monospace';
                ctx.textAlign = 'center';
                ctx.textBaseline = 'middle';
                ctx.fillStyle = inkStrong;
                const labelText = ['0', '90', '180', '270'];
                const labelPos = [
                    [cx + r + 12, cy],     // 0 = east, right
                    [cx, cy - r - 10],     // 90 = north, top
                    [cx - r - 14, cy],     // 180 = west, left
                    [cx, cy + r + 10],     // 270 = south, bottom
                ];
                for (let i = 0; i < 4; i++) {
                    ctx.fillText(labelText[i], labelPos[i][0], labelPos[i][1]);
                }

                // Info box.
                const lines = turtleLines(t);
                drawInfoBox(ctx, cx + r + 8, cy - 32, lines, light);
            }
        }

        // Measure drag: dashed line + info.
        if (drag && drag.kind === 'measure') {
            const a = toScreen(drag.start.x, drag.start.y);
            const b = toScreen(drag.end.x, drag.end.y);
            ctx.save();
            ctx.setLineDash([6, 4]);
            ctx.beginPath();
            ctx.moveTo(a.x, a.y);
            ctx.lineTo(b.x, b.y);
            ctx.lineWidth = 1.5;
            ctx.strokeStyle = light ? 'rgba(0,0,0,0.5)' : 'rgba(255,255,255,0.5)';
            ctx.stroke();
            ctx.restore();

            // Start dot.
            ctx.beginPath();
            ctx.arc(a.x, a.y, 3, 0, 2 * Math.PI);
            ctx.fillStyle = light ? 'rgba(0,0,0,0.5)' : 'rgba(255,255,255,0.5)';
            ctx.fill();

            const t = firstTurtle();
            const m = measure(drag.start, drag.end, t.angle);
            if (num(m.distance) !== '0') {
                const lines = [
                    'distance ' + num(m.distance),
                    'heading ' + num(m.heading) + '\u00B0',
                    'turn ' + num(m.turn) + '\u00B0',
                ];
                drawInfoBox(ctx, (a.x + b.x) / 2 + 12, (a.y + b.y) / 2 - 24, lines, light);
            }
        }

        // Ghost drag: dashed line + arrowhead at destination.
        if (drag && drag.kind === 'ghost') {
            const t = turtlesNow()[drag.turtleIdx];
            if (t) {
                const a = toScreen(drag.start.x, drag.start.y);
                const b = toScreen(drag.end.x, drag.end.y);
                ctx.save();
                ctx.setLineDash([6, 4]);
                ctx.beginPath();
                ctx.moveTo(a.x, a.y);
                ctx.lineTo(b.x, b.y);
                ctx.lineWidth = 1.5;
                ctx.strokeStyle = light ? 'rgba(0,0,0,0.4)' : 'rgba(255,255,255,0.4)';
                ctx.stroke();
                ctx.restore();

                // Ghost arrowhead.
                const facing = t.angle;
                const m = measure(drag.start, drag.end, facing);
                drawGhostArrow(ctx, b.x, b.y, m.heading, light);

                if (num(m.distance) !== '0') {
                    const lines = [
                        'distance ' + num(m.distance),
                        'heading ' + num(m.heading) + '\u00B0',
                    ];
                    drawInfoBox(ctx, b.x + 16, b.y - 20, lines, light);
                }
            }
        }
    }

    function drawInfoBox(ctx, x, y, lines, light) {
        ctx.save();
        ctx.font = '11px IBM Plex Mono, monospace';
        const lineHeight = 15;
        const padding = 6;
        let maxW = 0;
        for (const l of lines) maxW = Math.max(maxW, ctx.measureText(l).width);
        const boxW = maxW + padding * 2;
        const boxH = lines.length * lineHeight + padding * 2 - 2;

        ctx.fillStyle = light ? 'rgba(255,255,255,0.88)' : 'rgba(30,30,30,0.88)';
        ctx.beginPath();
        roundRect(ctx, x, y, boxW, boxH, 4);
        ctx.fill();

        ctx.fillStyle = light ? '#333' : '#ddd';
        ctx.textAlign = 'left';
        ctx.textBaseline = 'top';
        for (let i = 0; i < lines.length; i++) {
            ctx.fillText(lines[i], x + padding, y + padding + i * lineHeight);
        }
        ctx.restore();
    }

    function roundRect(ctx, x, y, w, h, r) {
        ctx.moveTo(x + r, y);
        ctx.lineTo(x + w - r, y);
        ctx.quadraticCurveTo(x + w, y, x + w, y + r);
        ctx.lineTo(x + w, y + h - r);
        ctx.quadraticCurveTo(x + w, y + h, x + w - r, y + h);
        ctx.lineTo(x + r, y + h);
        ctx.quadraticCurveTo(x, y + h, x, y + h - r);
        ctx.lineTo(x, y + r);
        ctx.quadraticCurveTo(x, y, x + r, y);
    }

    function drawGhostArrow(ctx, sx, sy, heading, light) {
        const s = 10 * renderer.viewScale;
        ctx.save();
        ctx.translate(sx, sy);
        ctx.rotate(-heading * DEG);
        ctx.beginPath();
        ctx.moveTo(s, 0);
        ctx.lineTo(-s * 0.6,  s * 0.6);
        ctx.lineTo(-s * 0.6, -s * 0.6);
        ctx.closePath();
        ctx.globalAlpha = 0.4;
        ctx.fillStyle = light ? 'rgb(20,150,75)' : 'rgb(51,230,102)';
        ctx.fill();
        ctx.restore();
    }

    // ---- Public API ----

    // Returns true if canvas-tools handles this pointerdown (a pin, turtle,
    // or free click to drop a pin).  Called by canvas-view before panning.
    function claims(e) {
        if (programUI) return false;
        if (e.button !== 0) return false;
        const { sx, sy } = localPoint(e);
        // Click on pin or turtle → claim so canvas-view doesn't pan.
        if (pinAt(sx, sy) >= 0) return true;
        if (turtleAt(turtlesNow(), (tx, ty) => toScreen(tx, ty), sx, sy, TURTLE_HIT) >= 0) return true;
        // Free canvas: let canvas-view pan; the click listener drops a pin
        // if the pointer didn't move.
        return false;
    }

    function clearPins() {
        pins = [];
        selected = -1;
        drag = null;
        hover = null;
        hideCard();
        hideTooltip();
    }

    function setUI(active) {
        programUI = active;
        if (active) {
            hideCard();
            hideTooltip();
            hover = null;
        }
    }

    // Hide the tooltip when the pointer leaves the canvas.
    canvas.addEventListener('pointerleave', () => {
        hover = null;
        hideTooltip();
        renderer.requestComposite();
    });

    return { claims, draw, clearPins, setUI };
}
