# Programming in Lua, chapters 1–24, on the turtle

Short programs that each show one idea from a chapter of *Programming in Lua*, 4th edition, and draw or print something you can see.
They are the Programming in Lua section of the Lessons pane (staging only for now), where each can be run, opened in the editor, or typed in by hand with Transcribe.
`catalog.json` orders them and titles each one; a new program goes in its chapter's folder and in the catalog.

They teach the language, not the book's example programs, so the larger interludes are skipped: chapter 2 (the eight-queen puzzle) and chapter 19 (the Markov chain).
Chapter 25, reflection, needs the `debug` library, which the playground keeps to itself.
Chapter 26's idea, coroutines taking turns, is `ch24-coroutines/turtle-scheduler.lua`.
Chapters 27 on are about the C API.

| Chapter | Programs |
| --- | --- |
| 1 Getting Started | `factorial`, `types`, `and-or` |
| 3 Numbers | `integers-and-floats`, `modulo-clock`, `random-walk`, `rounding` |
| 4 Strings | `string-functions`, `string-format`, `long-string-map`, `caesar-cipher` |
| 5 Tables | `polygon-from-points`, `insert-and-remove`, `letter-count`, `nested-tables` |
| 6 Functions | `multiple-results`, `variadic-polygon`, `named-arguments`, `tail-calls` |
| 7 The External World | `print-a-table`, `read-input` |
| 8 Filling Some Gaps | `local-and-blocks`, `loops`, `goto-continue` |
| 9 Closures | `counters`, `derivative`, `regions`, `redefine-forward` |
| 10 Pattern Matching | `command-language`, `l-system`, `character-classes`, `captures`, `utf8` |
| 11 Most Frequent Words | `word-bars` |
| 12 Date and Time | `clock`, `calendar` |
| 13 Bits and Bytes | `bitwise-triangle`, `binary-digits`, `pack-and-unpack` |
| 14 Data Structures | `game-of-life`, `queue-trail`, `sets`, `graph-search` |
| 15 Data Files and Serialization | `data-file`, `serialize` |
| 16 Compilation, Execution, and Errors | `type-a-function`, `errors` |
| 17 Modules and Packages | `a-module` |
| 18 Iterators and the Generic for | `closure-iterator`, `stateless-iterators`, `sorted-pairs` |
| 20 Metatables and Metamethods | `point-arithmetic`, `set-operators`, `default-values`, `proxy-turtle` |
| 21 Object-Oriented Programming | `polygon-class`, `inheritance`, `privacy` |
| 22 The Environment | `global-table`, `strict-globals`, `env` |
| 23 Garbage | `memoize`, `weak-tables` |
| 24 Coroutines | `basics`, `ulam-generator`, `permutations`, `pipeline`, `turtle-scheduler` |

## What the playground changes

The web sandbox has no files, so it has no `io`, `require`, `dofile` or `loadfile`.
Chapter 7 writes with `print` (shown in the terminal under the canvas) and reads a line from a `textfield` instead of `io.read`.
Chapter 15 keeps its data files in long strings, and chapter 17 writes a small `require` of its own over module sources in a table.

`os` has only `time`, `date` and `difftime`, and a program's clock stands still at the moment Run was pressed, so a run can be repeated exactly.
`load` takes text only, and `collectgarbage` only collects and counts.
`getmetatable` shows a program the metatables it set itself; the playground's own (vectors, matrices, strings, controls) read as `"locked by Lua Turtle"`.

These are Lua 5.4 programs, the web's Lua.
Several use what LuaJIT, the desktop app's Lua, lacks: `//`, the bitwise operators, `utf8`, `string.pack` and `math.type`.

`test/programming_in_lua_test.lua` runs every program and checks that it draws inside the canvas, and `test/programming_in_lua_test.mjs` checks that the catalog and the files agree.
