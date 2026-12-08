# Spec: printed cards on a table

Status: draft, not started, 2026-12-05.
Redirects: [spec-blocks.md](spec-blocks.md) and [spec-blocks-ui.md](spec-blocks-ui.md), whose deck of cards exists only on screen, in `../love2d_turtle` (branch `blocks-deck`).
This spec takes the cards off the screen: they are printed on paper, laid out on a table, written on by hand, and photographed with a phone that is connected to a running Lua Turtle page.
Inspiration: RealTalk at Dynamicland (the page is the program, the table is the editor) and Scratch (statements as blocks with slots for their values).

## Purpose

A learner builds a program with their hands: picks up a `forward` card, writes `100` in its slot, puts a `right` card under it, and photographs the table.
The page across the room runs it.
No typing, no screen in front of the learner while building, and the program can be read by everyone standing around the table.

The deck view on screen showed that a program fits a list of cards.
Paper adds what a screen cannot: many hands at once, a program that stays where it was left, and cards that can be handed to someone.

## Principles

- **Printed structure, handwritten values.**
  What a card is (`forward`, `for`, `if`) is printed and read from a printed code, so it is never misread.
  What goes in its slots (numbers, names, text, expressions) is written by hand, so the deck needs no pieces for values and nothing is out of reach of a pen.
- **Cards look like the code.**
  Every card prints the exact Lua text it stands for, in the editor's syntax colors, large enough to read from across a table.
  As in [spec-blocks-ui.md](spec-blocks-ui.md), a card shows no label the code does not contain, except a slot's parameter name from the catalog.
- **Every reading is shown.**
  Handwriting can be misread, so the page and phone show what each box was read as, in type, over the handwriting.
  A box with no reading that fits its slot stops the program and asks to be rewritten; nothing is guessed silently.
- **Printed codes mean the same thing forever.**
  Paper outlives software versions, so a code's meaning is never changed or reused once released: the vocabulary is append-only.
- **The text stays the source of truth.**
  A photograph compiles to Lua text and replaces the editor's buffer as one undoable edit.
  Undo, share links, error lines, the reference and running all keep working unchanged, and a learner can switch to typing at any moment.
- **The phone is a sensor, the page decides.**
  The phone finds codes in a photo and cuts out the write-in boxes.
  The page holds the vocabulary, reads the handwriting, turns everything into a program, and sends back what each card and box meant.
- **The core decides, the shell senses and draws.**
  Reading a layout, choosing among a recognizer's readings, compiling, and laying out printed sheets are pure functions over values, tested by equality.
  Cameras, the handwriting model, sockets, the editor and printing are a thin shell around them.

## The vocabulary, counted

The counts come from scanning 95 programs: the 49 Lessons examples, the 37 library programs, `turtle-geometry/` and the two boids sketches.
The turtle API has 72 public commands (`turtle/examples.lua` keys them all); 42 are used anywhere in those programs and 32 in the Lessons.

Because values are handwritten, only statements need printed pieces.
Anything that returns a value (`xcor`, `distance(0, 0)`, `math.sqrt(x)`), every operator, every name and every literal is written in a slot as it is in the text.

### Cards: 45

Turtle commands, 31:

| Group | Cards | n |
|---|---|---|
| Movement | `forward(n)`, `back(n)`, `left(degrees)`, `right(degrees)`, `setpos(x, y)`, `teleport(x, y)`, `setheading(angle)`, `home()` | 8 |
| Pen | `penup()`, `pendown()`, `pensize(n)`, `pencolor(color)` | 4 |
| Shapes and fill | `circle(radius, extent)`, `dot(size, color)`, `line(x1, y1, x2, y2)`, `begin_fill()`, `end_fill()`, `fillcolor(color)` | 6 |
| Text and canvas | `write(text)`, `bgcolor(color)`, `clear()`, `speed(n)` | 4 |
| Graphing | `graph(left, bottom, right, top)`, `axes()`, `plot(f, color)`, `mark(x, y, color, label)` | 4 |
| Turtle | `hideturtle()`, `showturtle()`, `stamp()` | 3 |
| Interaction | `onclick(f)`, `onkeypress(f, key)` | 2 |

A command with forms of different lengths (`circle(radius)` and `circle(radius, extent)`) is one card whose trailing slots are optional, printed with a dashed outline.
An empty optional slot leaves its argument out.

Lua statements, 14:

| Card | Code it writes |
|---|---|
| for | `for [name] = [from], [to] do`, with an optional step slot |
| for each | `for [names] in ipairs([list]) do` |
| while | `while [condition] do` |
| repeat, until | `repeat` and `until [condition]`, two cards |
| if, elseif, else | `if [condition] then`, `elseif [condition] then`, `else`, three cards |
| function | `local function [name]([parameters])` |
| return, break | `return [values]`, `break` |
| local | `local [names] = [values]` |
| set | `[target] = [values]` |
| call | `[name]([arguments])`, for the learner's own functions and library calls such as `print` |

No card writes `end`, `then` on its own, or `do` on its own: nesting is indentation on the table (see [Reading a table](#reading-a-table)), and the compiler closes each block.
Anonymous functions have no card: a learner names a function with the function card and writes its name in `plot`'s or `onclick`'s slot.

### Write-in tiles: 3

A blank tile with a printed code and a write-in box, in three widths (one, two and four 15 mm cells).
Laid to the right of a slot, it extends the slot for a long expression; laid over a printed value on a printed program, it replaces that value.

So the stock deck is **45 card kinds and 3 tile kinds, 48 codes in all**.
A starter deck holds several copies of the common ones (`forward`, `right`, `for`, write-in tiles), which is a question of sheets, not of codes.

### What it cannot write

Only what has no card: anonymous functions, varargs, `goto`, method definitions and metatables.
A program that needs them is typed.
String literals, names and numbers are all writable by hand, so the stock deck covers every statement shape the Lessons use; plan step 1's coverage tool confirms this over the 95 programs.

## A card on paper

### Sizes

- **Cards** are strips 30 mm tall, as wide as their text and slots need, in steps of 15 mm.
  `forward` with one slot is 90 mm; `graph` with four is 150 mm.
  A program reads as a column of strips, like Scratch blocks, rather than a pile of playing cards: ten statements are 30 cm tall.
- **Write-in boxes** are 20 mm tall, room for one line of handwriting at the size children write; a one-value slot is 45 mm wide.
- **Write-in tiles** are 30 mm tall, the height of a card, so they line up with the card they extend.

Sheets are A4 or US Letter, printed from the browser, cut on the printed lines, on heavy matte card stock.
Learners write with a dark felt-tip or soft pencil.
A card is reused by slipping it into a matte dry-erase sleeve, or simply reprinted: paper is cheap.

### Layout

```
┌──────────────────────────────────────────────────────────────┐
│ ▣  forward  ( ┌ n ──────────────┐ )                          │
│               │      100         │                           │
│               └──────────────────┘                           │
└──────────────────────────────────────────────────────────────┘
  ▣ code    name in syntax color    write-in box, labelled with the parameter
```

- The code sits at the card's left end, a square 12 mm on a side.
- The command's name follows in the editor's command color, then the call's own punctuation, `(`, `,` and `)`, printed between the boxes.
- Each write-in box has a thin pale outline and its parameter name in small type in the top-left corner, the same names the catalog's `params` gives.
  The outline and label are printed in a color the reader removes before recognition, so they never read as handwriting.
- A block card (for, while, if, function, repeat) carries a printed notch on its lower-left edge, the cue to indent the cards that follow.

### The RealTalk look, without its code

RealTalk prints its pages with rings of colored dots that its ceiling cameras read under controlled light.
A phone photo in a classroom has no controlled light and an unknown printer, so colored dots are the wrong code here.
The cards keep RealTalk's idea, that the printed text is the program and the page knows what it is, and use black-and-white square fiducials instead.

The fiducial family is AprilTag `tag36h11`: 587 codes, robust detection at steep angles, each tag giving its own four corners and so its card's position, rotation and perspective.
48 codes fit with ample room to grow.

At 12 megapixels across a 60 cm table, a 12 mm tag is about 80 pixels wide, ten pixels per cell, comfortably above what AprilTag needs, and a 20 mm write-in box is about 130 pixels tall.

## Handwriting

### What a box holds

Each box has a kind, and the kind is the grammar its reading must fit.
Command boxes take their kind from the catalog's `params`; statement cards declare theirs.

| Kind | Where | Must read as |
|---|---|---|
| number | `forward`'s `n`, `pensize`, `speed` | any Lua expression, preferring a numeral |
| color | `pencolor`, `fillcolor`, `dot`'s color | one of the named colors, written without quotes, or else any expression |
| text | `write`, `mark`'s label | free text, written without quotes; the compiler adds the quotes and escapes |
| name | for's variable, function's name, local's names | an identifier, or a comma-separated list where the card takes several, never a keyword |
| parameters | the function card | a comma-separated list of identifiers |
| expression | conditions, set's target and values, return, call's arguments | any Lua expression, or a comma-separated list where the card takes several |

Numbers are still expressions, since `forward(size * 2)` is as common as `forward(100)`.
A string inside an expression box is written with its quotes, as in the text.

### Reading a box

1. **The phone cuts out the box.**
   From its card's tag the phone knows where each box is, rectifies it to a straight-on grayscale image, removes the printed outline and label, and sends the crop.
   Crops are a few kilobytes each; the rest of the photo stays on the phone.
2. **The recognizer proposes.**
   On the page, a handwriting model returns several readings of each crop, each with a score.
   This is the shell: the model is a vendored engine, and the core never sees pixels.
3. **The core chooses** (pure).
   It drops readings that do not fit the box's grammar, then ranks the rest by the model's score plus what the program makes likely:
   - a name already in scope at that card (the cards above it define them), or a library or turtle name, ranks above an unknown one;
   - in a color box, a reading within one edit of a single named color snaps to it;
   - a reading that makes the whole line parse ranks above one that does not.
4. **The core judges.**
   The top reading is **read** when it clearly beats the next, **unsure** when the two are close, and **unreadable** when nothing fits.
   Read and unsure values compile; an unsure box is marked so the learner checks it.
   An unreadable box stops the program, like any other diagnosis.

Names in scope do double duty: they help the reader, and a name that is still unknown after reading becomes the learner-facing diagnosis "no variable `sise` here; did you mean `size`?".

### Correcting a reading

On the phone, tapping a box opens a field with its reading, to retype it.
The correction holds for that box as long as its handwriting does: the page keeps a small perceptual hash of each rectified crop, so moving a card keeps the correction and rewriting the box drops it.

### The recognizer

The engine runs in the page, on the learner's machine, so children's handwriting is never sent to anyone: a small handwriting-recognition model (TrOCR's small handwritten model is the first candidate) under ONNX Runtime Web, on WebGPU where the browser has it and WebAssembly where not.
It is loaded only when a camera connects.

The core sees only `{ crop id → [{ text, score }] }`, so the engine can be swapped without touching it.
Plan step 1 measures candidates on handwriting from learners before one is chosen.

## Reading a table

### From a photo to findings (phone, shell)

The phone finds every AprilTag in the photo, looks each one up in the vocabulary (a static file it loads from the site), and sends:

- each code's id and its four corners in image pixels;
- each write-in box's crop, keyed by its card and box.

### From findings to a program (page, core)

All pure, in `cards-layout.js`, `cards-handwriting.js` and `cards-compile.js`:

1. **Look up each finding** in the vocabulary.
   An unknown id is reported, not guessed.
2. **Find each card's frame** from its tag's corners: where its boxes are, from the card's printed geometry.
3. **Attach write-in tiles.**
   A tile beside a box, on its card's line, extends that box: its reading follows the box's, joined with a space.
   A tile over a box replaces it.
   A tile near no box is reported as loose.
4. **Rectify the table.**
   The cards' frames give a homography from the image to the table plane, so perspective does not skew indentation.
5. **Form columns and lines.**
   Cards are grouped into columns by horizontal gaps wider than half a card.
   Columns are read left to right, and each column top to bottom, so a learner can lay a function out in its own column to the left of the program that uses it.
6. **Find nesting from indentation.**
   Within a column, a card's indent level is its left edge's offset from the column's leftmost card, rounded to steps of 15 mm.
   A card may indent one step past a block card and no more.
   `else`, `elseif` and `until` sit at their opening card's level.
7. **Choose each box's reading**, in program order, so the names in scope at each card are known (see [Reading a box](#reading-a-box)).
8. **Write the text.**
   Each card writes one line in canonical formatting, four spaces per level, and the compiler closes each block with `end` where the indentation falls back.

The output is the program text, a map from each line to the card it came from, each box's reading and its judgment, and a diagnosis per card: read, or what is wrong with it (an unreadable box, an empty required box, a loose tile, an indent with nothing to indent under).

When the table has diagnoses, the program is not applied, and the page and phone show what to fix.

### From text to a table (printing a program)

Any program within the cards can be printed: the page parses it, picks the card for each statement, and lays them out on sheets with each value typeset in its box.
A typeset value goes through the same reader as handwriting; printed type in a known font reads far more reliably, and the fixtures check that it always does.
Laying a write-in tile over a printed value replaces it: changing a printed program needs no scissors.

The parse uses the desktop's pure Lua parser, `shared/lua_syntax/` in `../love2d_turtle`, copied verbatim into the worker like `core.lua`.
It parses Lua 5.1 with `goto`; the web runs Lua 5.4, whose additions (`//`, bitwise operators, `<const>`) the parser does not know, so a program using them is not printable.

### The round trip

For every program the cards can write: text → printed layout → findings → text gives back the program in canonical formatting.
The test synthesizes the findings from the print geometry, with rotation, perspective and corner noise applied, and stands in for the recognizer with fixed readings, so it runs without a camera or a model.
The choosing core gets its own tests: given a box's kind, the names in scope and a list of scored readings, the chosen reading and its judgment.

Two fixture sets, checked into `test/fixtures/cards/`, cover what synthesis cannot:

- photographs of printed and handwritten sheets, with the text each must compile to: lighting, blur, curled paper, real printers;
- crops of learners' handwriting per box kind, with what each says, to measure a recognizer.

## Connecting a phone

### Pairing

1. On the page, **Connect a camera** (a button in the canvas toolbar, behind the flag) opens a room: a random 128-bit id, shown as a QR code.
2. The phone's own camera app reads it and opens `luaturtle.com/camera#<room>`.
3. The camera page asks for the camera, connects to the room, and the page shows "Camera connected".

No account, nothing to install.
The room lasts while either end is connected and ten minutes after; a page reload opens a new room.

### The relay

The phone and the page cannot reach each other directly, so the site's Worker gains a relay: a Durable Object per room, holding two WebSockets and passing messages between them.
It stores nothing and logs no message bodies.
This is the site's first server code; today the Worker serves `public/` and nothing else.

Messages:

- Phone to page: `{ type: "findings", width, height, codes: [{ id, corners }], boxes: [{ card, box, crop }] }`, crops as PNG; a table of thirty cards is well under a megabyte.
- Page to phone: `{ type: "result", cards: [{ corners, status, message, boxes: [{ box, reading, judgment }] }] }`, so the phone can draw each reading in type over its box and outline each card: green when read, amber when a box is unsure, red with the reason when not.
- Phone to page: `{ type: "correct", card, box, text }`, when a learner retypes a reading.

### Capturing

- **Snapshot** (stage 1): the learner taps the shutter; the phone reads the full-resolution photo and sends it once.
- **Live** (stage 3): the camera stays open, codes are found on each video frame, and the findings are sent when they have held still for half a second; boxes are cropped only from a still frame, and re-read only when their crop's hash changes.
  This is the RealTalk feel, a table that is always running.

### When a capture arrives

- The page reads and compiles it.
- If it compiles and the text differs from the editor's, the text replaces the buffer as one undoable edit, and the program runs.
- A runtime error's line maps back to its card, which the phone outlines in red with the message.
- The page shows which card each line came from by hovering a line.

### Without a phone

The same pipeline reads a photo dropped on the page, or a laptop's or document camera's video, with no relay; the page then does the phone's cropping itself.
That is also how the page is tested end to end.

## Architecture

| Piece | Kind | Role |
|---|---|---|
| `public/cards/vocabulary.json` | data | Every printed code: its id, card or tile, the text it writes, its boxes with their kinds and geometry. Append-only; a test checks no released id changed meaning, and that every command card's boxes match `turtle/catalog.lua`'s `params` |
| `cards-layout.js` | pure | Findings → cards with frames, tiles attached to boxes, columns, indent levels |
| `cards-handwriting.js` | pure | A box's kind, the names in scope and scored readings → the chosen reading and its judgment; correction holding by crop hash |
| `cards-compile.js` | pure | Layout and readings → text, the line-to-card map, and a diagnosis per card |
| `cards-print.js` | pure | Vocabulary and a program's cards → SVG sheets, cut lines, tags and typeset values included |
| `cards-crop.js` | pure | A card's corners and a box's geometry → the rectifying transform; shared by phone and page |
| `cards.html`, `cards-page.js` | shell | `/cards`: print the starter deck or a program |
| `camera.html`, `camera-page.js` | shell | The phone's page: camera, tag detector, cropping, socket, readings over the photo, corrections |
| `camera-link.js` | shell | The editor page's side: room, QR, socket, recognizer, applying text to the editor |
| `worker/camera-room.js` | shell | The Worker's relay Durable Object |
| tag detector | vendored | AprilTag 3's C library compiled to WASM, as Lua is |
| handwriting recognizer | vendored | A handwriting model under ONNX Runtime Web; chosen in the spike |

The flag is `cards`, `"staging"` until the success criteria are met.

## Relation to the on-screen deck

The desktop deck stays as it is; nothing here depends on it.
They share the catalog's `params`, the parser, and the rule that the text is the source of truth.
The on-screen deck drew the program as a list of cards; here the page can draw the compiled table the same way, with the line-to-card map and each box's reading behind it, if seeing the read layout on the big screen helps.
Whether the on-screen deck comes to the web as well stays an open question of [spec-blocks.md](spec-blocks.md).

## Plan

1. **Spike: read a photo and its handwriting.**
   Print one sheet of ten cards, have a few learners fill in the boxes, photograph it with two phones in ordinary light, and run the tag detector and two or three candidate recognizers in the browser.
   It answers the two riskiest questions: are 12 mm tags read reliably at arm's length, and how often does each recognizer, with the choosing core, get a box right?
   It also ends with the coverage tool: which of the 95 programs the cards can write.
2. **The core and printing**: vocabulary, layout, choosing, compile, print, the round-trip test, `/cards` printing the starter deck.
   A photo dropped on the page compiles and runs.
3. **The phone**: the camera page, the relay, pairing, snapshot capture, readings and outlines, corrections.
4. **Live capture.**

## Success criteria

- Every one of the 95 programs the cards can write survives the round trip.
- On the fixture photos, every card is read or diagnosed, never misread.
- On the handwriting fixtures, at least 98% of number and color boxes and 95% of name and expression boxes are read correctly, and every misread one is marked unsure or unreadable rather than read.
- A learner who has not typed Lua builds the Lessons' square and a spiral, and sees them run from one photo.

## Open questions

- **Tiles for learners who cannot write yet.**
  Printed value tiles (digits, common numbers, operators, color swatches) would let younger learners build without a pen, at the cost of a second way to fill a box; worth adding only if learners need it.
- **Whether a hosted model is ever worth it.**
  A large vision model reads messy handwriting better than a small local one, but would send children's handwriting off the machine and give the site its first paid dependency.
  The spike's numbers decide whether the local model is good enough.
- **Projection.**
  RealTalk projects feedback onto the table.
  A projector is out of reach for most learners, but readings on the phone could later become an overlay on its live view.
- **Many tables, one page.**
  Whether two phones can join one room, so a class builds one program from two tables.
