// test/programming_in_lua_test.mjs
//
// The Programming in Lua section of the Lessons (public/programming-in-lua.js):
// a program's file split into what the page says and the code, the section
// built from the catalog, and the catalog and the files agreeing with each
// other. test/programming_in_lua_test.lua runs the programs themselves.
//
// Run from the repo root, with the Node version in .nvmrc:
//   node --test test/programming_in_lua_test.mjs

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, readdirSync, statSync } from 'node:fs';

const { DIR, CATALOG_PATH, programPath, programPaths, splitProgram, bookChapter } =
    await import('../public/programming-in-lua.js');
const { lessonPages } = await import('../public/lessons.js');
const { sampleGroups } = await import('../public/samples.js');

const PUBLIC = new URL('../public/', import.meta.url);
const read = (path) => readFileSync(new URL(path, PUBLIC), 'utf8');
const catalog = JSON.parse(read(CATALOG_PATH));

test('a program splits into its opening comment, as paragraphs, and its code', () => {
    const source = [
        '-- Programming in Lua, chapter 9: closures',
        '-- A closure keeps its',
        '-- variables.',
        '--',
        '-- A second paragraph.',
        '',
        '',
        'local n = 1  -- a comment in the code stays',
        'print(n)',
    ].join('\n');
    assert.deepEqual(splitProgram(source), {
        text: ['A closure keeps its variables.', 'A second paragraph.'],
        code: 'local n = 1  -- a comment in the code stays\nprint(n)',
    });
});

test('a program with no opening comment is all code', () => {
    assert.deepEqual(splitProgram('forward(10)\r\nleft(90)'), { text: [], code: 'forward(10)\nleft(90)' });
    assert.deepEqual(splitProgram('--[[ long ]]\nforward(10)'), { text: [], code: '--[[ long ]]\nforward(10)' });
});

test('the book is one chapter: its chapters are lessons, its programs examples', () => {
    const tiny = {
        title: 'Book', summary: 'About the book.',
        chapters: [
            { number: 9, dir: 'ch09-closures', title: 'Closures', summary: 'Functions keep things.',
              programs: [{ file: 'counters', title: 'Closures' }, { file: 'gone', title: 'Missing' }] },
            { number: 10, dir: 'ch10-x', title: 'Empty', summary: 'None arrive.',
              programs: [{ file: 'none', title: 'None' }] },
        ],
    };
    const sources = { 'programming-in-lua/ch09-closures/counters.lua': '-- Programming in Lua, chapter 9: x\n-- Counts.\n\nprint(1)' };
    assert.deepEqual(bookChapter(tiny, sources), {
        title: 'Book',
        summary: 'About the book.',
        lessons: [{
            slug: 'pil-ch09-closures', title: '9 Closures', summary: 'Functions keep things.',
            metaphors: [], applications: [],
            examples: [{
                slug: 'counters', title: 'Closures', kind: 'turtle',
                source: 'Programming in Lua, chapter 9', text: ['Counts.'], steps: [], code: 'print(1)',
            }],
        }],
    });
    assert.deepEqual(bookChapter(null, {}), { title: '', summary: '', lessons: [] });
});

test('the catalog names every program file, once, and every file is in it', () => {
    const listed = programPaths(catalog);
    assert.equal(new Set(listed).size, listed.length, 'a program is listed twice');
    const onDisk = [];
    for (const dir of readdirSync(new URL(`${DIR}/`, PUBLIC))) {
        if (!statSync(new URL(`${DIR}/${dir}`, PUBLIC)).isDirectory()) continue;
        for (const file of readdirSync(new URL(`${DIR}/${dir}/`, PUBLIC))) {
            if (file.endsWith('.lua')) onDisk.push(`${DIR}/${dir}/${file}`);
        }
    }
    assert.deepEqual([...listed].sort(), onDisk.sort());
});

test('chapters are in order, each with a title, a summary and titled programs', () => {
    let last = 0;
    for (const chapter of catalog.chapters) {
        assert.ok(chapter.number > last, `chapter ${chapter.number} is out of order`);
        last = chapter.number;
        assert.match(chapter.dir, new RegExp(`^ch${String(chapter.number).padStart(2, '0')}-[a-z0-9-]+$`));
        assert.ok(chapter.title && chapter.summary, `chapter ${chapter.number} needs a title and summary`);
        for (const program of chapter.programs) {
            assert.ok(program.title, `${programPath(chapter, program)} needs a title`);
        }
    }
});

test('every program has something to say and some code, and its chapter in its first line', () => {
    for (const chapter of catalog.chapters) {
        for (const program of chapter.programs) {
            const path = programPath(chapter, program);
            const source = read(path);
            assert.ok(source.startsWith(`-- Programming in Lua, chapter ${chapter.number}: `), path);
            const { text, code } = splitProgram(source);
            assert.ok(text.length > 0, `${path} says nothing about itself`);
            assert.ok(code.trim().length > 0, `${path} has no code`);
        }
    }
});

test('the book becomes Lessons pages and Transcribe samples with ids of their own', () => {
    const sources = Object.fromEntries(programPaths(catalog).map((path) => [path, read(path)]));
    const book = bookChapter(catalog, sources);
    const pages = lessonPages([book]);
    assert.equal(pages.length, programPaths(catalog).length);
    assert.equal(new Set(pages.map((p) => p.id)).size, pages.length);
    assert.equal(pages[0].chapter.title, 'Programming in Lua');
    assert.equal(pages[0].lesson.title, '1 Getting Started');
    const groups = sampleGroups(pages, null);
    assert.equal(groups.length, 1);
    assert.equal(groups[0].samples[0].id, `lesson:${pages[0].id}`);
    assert.equal(groups[0].samples[0].code, pages[0].code);
});
