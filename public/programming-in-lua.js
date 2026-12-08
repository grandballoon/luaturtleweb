// programming-in-lua.js
// The Programming in Lua programs (public/programming-in-lua/) as a section
// of the Lessons sidebar, as pure functions. The catalog
// (programming-in-lua/catalog.json) orders the book's chapters and their
// programs and titles each one; each program's opening comment says what it
// shows. No DOM, no fetch: app.js fetches the files and hands them here,
// and test/programming_in_lua_test.mjs covers this.
//
// The section has the shape lessons.lua's chapters have, so the Lessons
// sidebar and the Transcribe panel take it as they take those: the book is
// one chapter, each of its chapters a lesson, each program an example.

export const DIR = 'programming-in-lua';
export const CATALOG_PATH = `${DIR}/catalog.json`;

// Where a program's file is served, relative to the page.
export function programPath(chapter, program) {
    return `${DIR}/${chapter.dir}/${program.file}.lua`;
}

// Every program's path, in reading order.
export function programPaths(catalog) {
    return (catalog?.chapters ?? []).flatMap((chapter) =>
        chapter.programs.map((program) => programPath(chapter, program)));
}

// A program's file as what the page shows: its opening comment as
// paragraphs, without the first line, which names the book and chapter (the
// page says that already), and the code after it. A comment line with
// nothing after "--" starts a new paragraph.
export function splitProgram(source) {
    const lines = String(source).replace(/\r\n?/g, '\n').split('\n');
    let i = 0;
    const paragraphs = [];
    let current = [];
    const flush = () => {
        if (current.length) paragraphs.push(current.join(' '));
        current = [];
    };
    for (; i < lines.length && /^--(?!\[)/.test(lines[i]); i++) {
        if (i === 0 && /^-- Programming in Lua, chapter \d+:/.test(lines[i])) continue;
        const words = lines[i].replace(/^--\s?/, '').trim();
        if (words) current.push(words);
        else flush();
    }
    flush();
    while (i < lines.length && lines[i].trim() === '') i++;
    return { text: paragraphs, code: lines.slice(i).join('\n') };
}

// The section, as one lessons.lua chapter, from the catalog and the
// programs' sources by path (a Map or a plain object). A program whose
// source is missing is left out, and so is a chapter left with none.
export function bookChapter(catalog, sources) {
    const sourceOf = (path) => (sources instanceof Map ? sources.get(path) : sources?.[path]);
    const lessons = (catalog?.chapters ?? []).map((chapter) => ({
        slug: `pil-${chapter.dir}`,
        title: `${chapter.number} ${chapter.title}`,
        summary: chapter.summary,
        metaphors: [],
        applications: [],
        examples: chapter.programs
            .map((program) => {
                const source = sourceOf(programPath(chapter, program));
                if (typeof source !== 'string') return null;
                const { text, code } = splitProgram(source);
                return {
                    slug: program.file,
                    title: program.title,
                    kind: 'turtle',
                    source: `Programming in Lua, chapter ${chapter.number}`,
                    text,
                    steps: [],
                    code,
                };
            })
            .filter(Boolean),
    })).filter((lesson) => lesson.examples.length > 0);
    return { title: catalog?.title ?? '', summary: catalog?.summary ?? '', lessons };
}
