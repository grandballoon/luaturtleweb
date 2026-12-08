// worker.js
// Web Worker: loads Wasmoon (Lua 5.4 WASM), runs user code,
// drives the frame protocol with the main thread via SharedArrayBuffer.
//
// Frame protocol (sab = SharedArrayBuffer(8), two Int32 slots):
//   sab[0] = FRAME_ACK  — main thread sets to 1 after rendering, worker resets to 0
//   sab[1] = STOP_FLAG  — main thread sets to 1 when Stop is clicked
//
// Each animation substep in turtle_web.lua calls _bridge_post_frame() (a JS
// function exposed as a Lua global). That function:
//   1. Posts a {type:"frame", ...} message to the main thread with the
//      segments drawn since the last frame (or, on a reset, every visible
//      segment), turtle states, and bgcolor. See turtle/frames.lua.
//   2. Calls Atomics.wait(sabI32, 0, 0) to block until the main thread acks.
//   3. After waking, checks sabI32[1] (stop flag) and throws if set.
//
// Messages sent TO main thread:
//   {type: "ready", usage, demos, lessons} — Wasmoon loaded, VM ready; usage maps
//                                            every command and alias to
//                                            {command, examples}; demos maps each
//                                            command-reference entry to its demo
//                                            program; lessons are the Lessons
//                                            sidebar's chapters (turtle/lessons.lua)
//   {type: "init-error", message}          — the VM failed to load
//   {type: "frame", reset, segments, turtles, bgcolor}
//                                          — reset false: segments are new since the
//                                            last frame, to draw over it; reset true:
//                                            they are the whole canvas, to start over
//   {type: "ui", runId, ui}                — the program's controls and the input it
//                                            wants (turtle/ui.lua via host.ui()), sent
//                                            whenever they change; not acked
//   {type: "listening", runId}             — the program's code has run and it waits
//                                            for input, until Stop
//   {type: "print", runId, lines}          — buffered print() output
//   {type: "perf", runId, frames, totals}  — a perf run's measurements (perf-worker.js),
//                                            just before its "done" or "error"
//   {type: "done", runId}                  — user code finished or was stopped
//   {type: "error", runId, message, line, usage}
//                                          — user code threw; line is the 1-based
//                                            user_code line, or null if unknown;
//                                            usage is {command, examples} when a
//                                            turtle command rejected its arguments
//
//   {type: "recording", id, frames, error, truncated}
//                                          — reply to "record": every frame the
//                                            program posted, in order, each as
//                                            {reset, segments, turtles, bgcolor, ui,
//                                            prints, work, delay}, segments as in
//                                            "frame"; error is the message if
//                                            the program threw, else null;
//                                            truncated is true if it was cut off
//                                            at MAX_RECORDED_FRAMES
//
// runId echoes the id of the run message, so the main thread can ignore
// stragglers from a run it has already replaced (Run pressed while running).
//
// Input (pointer and keys) arrives through a second SharedArrayBuffer,
// inputSab (see input-queue.js), since a blocked worker sees no messages.
// It is read after every frame and while the event loop waits, and fed to
// the program one event at a time through _bridge_input.
//
// Messages received FROM main thread:
//   {type: "run", runId, code, sab, inputSab, canvasWidth, canvasHeight, perf, pacing}
//                                         — perf (default false) records per-frame
//                                           timings and replies with "perf";
//                                           pacing (default true) false skips the
//                                           speed-based sleep (benchmarks only)
//   {type: "record", id, code, canvasWidth, canvasHeight}
//                                         — run code without pacing or blocking,
//                                           collecting its frames instead of
//                                           posting them (command-preview.js
//                                           plays them back)
//   {type: "stop"}                        — redundant (sab[1] is the primary stop mechanism)

importScripts('./wasmoon.js', './perf-worker.js');

let lua        = null;
let sabI32     = null;   // Int32Array view of the SharedArrayBuffer
let runId      = 0;      // id of the run in progress, echoed in replies
let recording  = null;   // frames collected by a "record" request, or null in a live run
let recordedAt = 0;      // when the last recorded frame was taken (performance.now())
let input      = null;   // the run's input queue (input-queue.js)
let queue      = null;   // input-queue.js, once loaded
let uiVersion  = -1;     // the program's UI as last sent (host.ui_version())
let listening  = false;  // this run has said it waits for input
let perf       = null;   // this run's PerfRecorder (perf-worker.js), if it asked for one
let pacing     = true;   // whether this run sleeps between frames

// A demo that is still drawing after this many frames is cut off there.
const MAX_RECORDED_FRAMES = 5000;

// ---- Wasmoon init ----

async function initLua() {
    queue = await import('./input-queue.js');

    // glue.wasm is vendored alongside wasmoon.js (both wasmoon 1.16.0). Passing the
    // local URL explicitly is what keeps it local: with no argument, LuaFactory falls
    // back to fetching the WASM from unpkg.com at runtime.
    const factory = new wasmoon.LuaFactory(new URL('./glue.wasm', self.location.href).href);
    lua = await factory.createEngine();

    // Mount all Lua source files.
    // turtle/ subdirectory — core, screen, colors are verbatim desktop files.
    const files = [
        'turtle/core.lua',
        'turtle/screen.lua',
        'turtle/colors.lua',
        'turtle/args.lua',
        'turtle/examples.lua',
        'turtle/demos.lua',
        'turtle/lessons.lua',
        'turtle/random.lua',
        'turtle/plane.lua',
        'turtle/ui.lua',
        'turtle/degrees.lua',
        'turtle/vector.lua',
        'turtle/matrix.lua',
        'turtle/sandbox.lua',
        'turtle/frames.lua',
        'turtle/host.lua',
        'turtle/turtle_web.lua',
    ];
    for (const path of files) {
        const src = await fetch(path).then(r => {
            if (!r.ok) throw new Error(`Failed to fetch ${path}: ${r.status}`);
            return r.text();
        });
        await factory.mountFile(path, src);
    }

    // Intercept Lua's print() to buffer output.
    await lua.doString(`
        _print_buffer = {}
        print = function(...)
            local parts = {}
            for i = 1, select("#", ...) do parts[i] = tostring((select(i, ...))) end
            table.insert(_print_buffer, table.concat(parts, "\\t"))
        end
    `);

    // Load turtle_web.lua (which requires host.lua, and it the core).
    await lua.doString(`require("turtle.turtle_web")`);

    // Expose _bridge_post_frame as a Lua global.
    // This is the only JS→Lua boundary for animation.
    lua.global.set('_bridge_post_frame', (delayMs) => {
        postFrameAndWait(delayMs);
    });

    // The event loop's wait (host.lua's listen()).
    lua.global.set('_bridge_wait_input', () => waitForInput());

    // Polled by the instruction hook so Stop also interrupts code that never
    // posts a frame (e.g. a tight loop with no drawing).
    // A recording ignores the flag: it is short, and no one can press Stop on it.
    lua.global.set('_bridge_stop_requested', () =>
        !recording && sabI32 !== null && Atomics.load(sabI32, 1) === 1);

    postMessage({
        type:  'ready',
        usage: lua.global.get('_bridge_get_usage_catalog')(),
        demos: lua.global.get('_bridge_get_demos')(),
        lessons: lua.global.get('_bridge_get_lessons')(),
    });
}

// ---- Print buffer ----

// Empties the print() buffer, returning its lines.
function takePrints() {
    const buf = lua.global.get('_print_buffer');
    lua.global.set('_print_buffer', []);
    if (!buf) return [];
    return (Array.isArray(buf) ? buf : Object.values(buf))
        .filter(v => v != null)
        .map(String);
}

// Posts any buffered print() output. Called with every frame and on every
// exit path, so output printed just before an error or stop still appears.
function flushPrints() {
    const lines = takePrints();
    if (lines.length > 0) postMessage({ type: 'print', runId, lines });
}

// ---- Error messages ----

// Turns a raw Wasmoon/Lua error into what a learner should read: no stack
// traceback, no chunk names, no locations inside the turtle library.
function cleanErrorMessage(raw) {
    return raw
        .replace(/^.*Lua Error\([^)]*\):\s*/, '')
        .replace(/\s*stack traceback:[\s\S]*$/, '')
        .replace(/\[string "user_code"\]:\d+:\s*/g, '')
        .replace(/(^|\s)(\.\/)?turtle\/[\w.]+\.lua:\d+:\s*/g, '$1')
        .trim();
}

// The rejected command's usage recorded by the error handler, as
// {command, examples: [string]}, or null if the error wasn't a misused
// turtle command (or the command has no examples).
function errorUsage() {
    const usage = lua.global.get('_user_error_usage');
    if (!usage || !usage.examples) return null;
    const examples = (Array.isArray(usage.examples) ? usage.examples : Object.values(usage.examples))
        .filter(v => v != null)
        .map(String);
    return examples.length ? { command: String(usage.command), examples } : null;
}

// ---- Frame protocol ----

function sleepMs(ms) {
    if (ms <= 0) return;
    const tmp = new Int32Array(new SharedArrayBuffer(4));
    Atomics.wait(tmp, 0, 0, ms);
}

// What changed on the canvas since the last frame taken: the segments
// added since (reset false) or all of them (reset true), and the turtles
// and background as they are now. Frames must be applied in order.
function takeFrame() {
    const { reset, segments } = lua.global.get('_bridge_take_frame')();
    return {
        reset,
        segments,
        turtles:  lua.global.get('_bridge_get_turtle_states')(),
        bgcolor:  lua.global.get('_bridge_get_bgcolor')(),
    };
}

// The instruction guard counts from the last frame, or the last input in
// the event loop: a program that keeps drawing or answering input isn't
// stuck, however long it runs.
function programWaited() {
    lua.global.set('_instructions_since_frame', 0);
}

function stopIfAsked() {
    if (Atomics.load(sabI32, 1) === 1) throw new Error('__STOPPED__');
}

function postFrameAndWait(delayMs) {
    if (recording) return recordFrame(delayMs);
    if (!sabI32) return;

    perf?.enter('take');
    const frame = takeFrame();
    perf?.describe(frame.segments, frame.reset, delayMs);
    perf?.enter('post');
    flushPrints();
    flushUI();
    postMessage({ type: 'frame', ...frame });

    perf?.enter('ack');
    Atomics.wait(sabI32, 0, 0);
    Atomics.store(sabI32, 0, 0);

    // Delay AFTER the ack so the frame is already visible
    perf?.enter('sleep');
    if (pacing) sleepMs(delayMs || 0);
    perf?.endFrame();

    stopIfAsked();
    programWaited();
    feedInput();
}

// ---- Input and controls ----

// Hands every waiting input event to the program; returns how many.
function feedInput() {
    const events = queue.drainEvents(input);
    if (events.length === 0) return 0;
    const give = lua.global.get('_bridge_input');
    // Missing fields go as undefined (Lua's nil): Wasmoon rejects a null
    // argument, which it probes for a promise.
    for (const e of events) give(e.type, e.x, e.y, e.key, e.text ?? undefined);
    return events.length;
}

// Sends the program's controls if they changed since they were last sent.
function flushUI() {
    const version = lua.global.get('_bridge_ui_version')();
    if (version === uiVersion) return;
    uiVersion = version;
    postMessage({ type: 'ui', runId, ui: lua.global.get('_bridge_get_ui')() });
}

// The event loop's wait: shows what the last input did, then sleeps until
// more arrives and feeds it to the program. Returns false (stop listening)
// in a recording, which no one can click; Stop ends it by throwing.
function waitForInput() {
    if (recording || !sabI32) return false;
    flushPrints();
    flushUI();
    if (!listening) {
        listening = true;
        postMessage({ type: 'listening', runId });
    }
    for (;;) {
        stopIfAsked();
        const seen = queue.sequence(input);
        if (feedInput() > 0) break;
        queue.waitForEvents(input, seen);
    }
    programWaited();
    return true;
}

// A recorded frame keeps what a live one would post, plus the print() output
// that came before it, and the time a live run spends around it: work, the
// ms of computing since the previous frame (running Lua, taking this
// frame), and delay, the pause after it.
function recordFrame(delayMs) {
    if (recording.length >= MAX_RECORDED_FRAMES) throw new Error('__STOPPED__');
    programWaited();
    const frame = { ...takeFrame(), ui: lua.global.get('_bridge_get_ui')(), prints: takePrints(), delay: delayMs || 0 };
    const now = performance.now();
    frame.work = now - recordedAt;
    recordedAt = now;
    recording.push(frame);
}

// ---- Run user code ----

// Hard reset: rebuild screen + core, clear all state.
function resetVM() {
    lua.global.get('_bridge_hard_reset')();
    lua.global.set('_print_buffer', []);
    uiVersion = -1;
    listening = false;
}

// Runs the global user_code in a fresh sandbox, then posts the final frame.
// Throws whatever the program throws, including the __STOPPED__ sentinel.
async function execute() {
    // Build sandbox env and load user code.
    await lua.doString(`
        _user_error_line = nil
        _user_error_usage = nil
        local env = _turtle_make_env()

        local chunk, err = load(user_code, "user_code", "t", env)
        if not chunk then
            error("Syntax error: " .. tostring(err), 0)
        end

        -- Counted since the last frame (worker.js resets it), so only code
        -- that runs this long without drawing, or waiting for input, stops.
        -- Drawing with tracer(0) posts no frames, so the count starts over
        -- too if the log has grown since it last reached the limit.
        _instructions_since_frame = 0
        local hook_calls = 0
        local LIMIT = 50000000
        local logged = _bridge_get_log_length()
        debug.sethook(function()
            hook_calls = hook_calls + 1
            _instructions_since_frame = _instructions_since_frame + 1000
            if hook_calls % 10 == 0 and _bridge_stop_requested() then
                debug.sethook()
                error("__STOPPED__", 0)
            end
            if _instructions_since_frame >= LIMIT then
                local now = _bridge_get_log_length()
                if now ~= logged then
                    logged = now
                    _instructions_since_frame = 0
                else
                    debug.sethook()
                    error("Possible infinite loop (ran " .. LIMIT .. " instructions without drawing)", 2)
                end
            end
        end, "", 1000)

        -- Record the innermost user_code line on the stack when the error
        -- is raised, so errors thrown inside the turtle library (bad
        -- arguments, say) still point at the learner's own line. A
        -- rejected turtle command also records how that command is called.
        local function locate(e)
            _user_error_usage = _bridge_command_usage(e)
            for level = 2, 200 do
                local info = debug.getinfo(level, "Sl")
                if not info then break end
                if info.source == "user_code" and info.currentline > 0 then
                    _user_error_line = info.currentline
                    break
                end
            end
            return e
        end

        -- The program's own code, then the event loop while it has
        -- handlers or controls, so it keeps answering them after its last
        -- line; a handler's error is located like any other.
        local ok, run_err = xpcall(function()
            chunk()
            _bridge_listen()
        end, locate)
        debug.sethook()

        if not ok then
            -- Re-raise so the outer JS catch sees it.
            error(run_err, 0)
        end
    `);

    // Post final frame unless tracer(0) is active — in that case the user
    // must call update() explicitly, matching Python turtle behavior.
    if (lua.global.get('_bridge_get_tracer_n')() !== 0) postFrameAndWait();
}

// Sends a perf run's measurements, once, before its last message.
function flushPerf() {
    if (!perf) return;
    const { frames, totals, transfer } = perf.finish(lua.global.get('_bridge_get_log_length')());
    perf = null;
    postMessage({ type: 'perf', runId, frames, totals }, transfer);
}

async function runCode() {
    try {
        resetVM();
        await execute();
        flushPrints();
        flushPerf();
        postMessage({ type: 'done', runId });

    } catch (err) {
        const raw = err.message || String(err);
        flushPrints();
        flushPerf();

        if (raw.includes('__STOPPED__')) {
            postMessage({ type: 'done', runId });  // clean stop, not an error
            return;
        }
        // Runtime errors are located by the xpcall handler; syntax errors
        // never ran, so their line comes from the message itself.
        const syntaxLine = raw.match(/\[string "user_code"\]:(\d+):/);
        const line = lua.global.get('_user_error_line')
            ?? (syntaxLine ? parseInt(syntaxLine[1], 10) : null);
        postMessage({ type: 'error', runId, message: cleanErrorMessage(raw), line, usage: errorUsage() });
    }
}

// Runs the global user_code as fast as it will go, keeping every frame it
// posts (and, first, the blank canvas it starts from) instead of drawing it.
async function recordCode(id) {
    recording = [];
    let error = null;
    try {
        resetVM();
        recordedAt = performance.now();
        recordFrame(0);
        await execute();
    } catch (err) {
        const raw = err.message || String(err);
        if (!raw.includes('__STOPPED__')) error = cleanErrorMessage(raw);
    }
    const frames = recording;
    recording = null;
    frames[frames.length - 1].prints.push(...takePrints());   // printed after the last frame
    postMessage({ type: 'recording', id, frames, error, truncated: frames.length >= MAX_RECORDED_FRAMES });
}

function loadCode(msg) {
    lua.global.set('user_code', msg.code);
    lua.global.set('_canvas_width',  msg.canvasWidth  || 0);
    lua.global.set('_canvas_height', msg.canvasHeight || 0);
}

// ---- Message handler ----

self.onmessage = async (e) => {
    const msg = e.data;

    if (msg.type === 'init') {
        try {
            await initLua();
        } catch (err) {
            postMessage({ type: 'init-error', message: err.message || String(err) });
        }

    } else if (msg.type === 'run') {
        sabI32 = new Int32Array(msg.sab);
        input  = queue.inputQueue(msg.inputSab);
        runId  = msg.runId;
        Atomics.store(sabI32, 0, 0);
        Atomics.store(sabI32, 1, 0);
        queue.drainEvents(input);   // meant for the run this one replaces
        pacing = msg.pacing !== false;
        perf   = msg.perf ? new PerfRecorder() : null;
        loadCode(msg);
        await runCode();

    } else if (msg.type === 'record') {
        loadCode(msg);
        await recordCode(msg.id);

    } else if (msg.type === 'stop') {
        // Belt-and-suspenders: main thread also sets sab[1] = 1 directly.
        if (sabI32) Atomics.store(sabI32, 1, 1);
    }
};