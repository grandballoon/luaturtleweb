// editor-marks.js
// The editor side of a transcription check: green gutter marks on lines
// typed right, red on the mistake, and an inline error highlight. Shared
// by the Transcribe panel and the Lessons panel's inline transcription.
//
// Pure decisions live in transcribe.js; this module owns only the
// CodeMirror side effects: registering a change listener, clearing and
// applying marks, and disposing the session when done.

import { checkTranscription, sampleLines, typedOkLines, progressText, posAt } from './transcribe.js';

// Creates a mark session for `sampleCode` in `editor`.
//
// `onCheck(result, lines, progressMessage)` is called after every check
// with the transcription result, the sample's line states, and a
// one-line status message.
//
// Returns { check(), dispose() }:
//   check()   — re-run the check now (e.g. after starting)
//   dispose() — remove the listener and clear all marks
export function createEditorMarks(editor, sampleCode, onCheck) {
    let marks = { error: null, lines: [] };

    function clearMarks() {
        marks.error?.clear();
        for (const handle of marks.lines) {
            editor.removeLineClass(handle, 'gutter', 'transcribe-ok');
            editor.removeLineClass(handle, 'gutter', 'transcribe-wrong');
        }
        marks = { error: null, lines: [] };
    }

    function check() {
        clearMarks();
        const typed = editor.getValue();
        const result = checkTranscription(sampleCode, typed);
        const lines = sampleLines(sampleCode, result);
        const message = progressText(result, lines);

        marks.lines = typedOkLines(typed, result).map(
            (line) => editor.addLineClass(line, 'gutter', 'transcribe-ok'),
        );
        if (result.error) {
            const from = posAt(typed, result.error.from);
            const to = posAt(typed, result.error.to);
            marks.error = editor.markText(from, to, {
                className: 'cm-transcribe-error',
                attributes: { title: result.error.message },
            });
            marks.lines.push(editor.addLineClass(from.line, 'gutter', 'transcribe-wrong'));
        }

        onCheck(result, lines, message);
    }

    editor.on('changes', check);

    return {
        check,
        dispose() {
            editor.off('changes', check);
            clearMarks();
        },
    };
}
