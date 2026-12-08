// perf-worker.js
// The worker's half of the performance tooling (spec-perf-tooling.md).
// A classic script, loaded by worker.js with importScripts. worker.js makes
// one PerfRecorder for a run that asks for it and never reads its internals;
// a run that doesn't ask pays only a null check per call site.
//
// A frame's time is split into phases, in the order the worker goes through
// them: lua (the program runs), take (read the frame out of Lua), post (send
// it), ack (wait for the main thread), sleep (pacing). enter(phase) closes
// the current phase and opens the next, so the phases cover the whole frame.

const PERF_PHASES = ['lua', 'take', 'post', 'ack', 'sleep'];

class PerfRecorder {
    constructor(now = () => performance.now()) {
        this.now      = now;
        this.count    = 0;
        this.capacity = 1024;
        this.phases   = {};
        for (const phase of PERF_PHASES) this.phases[phase] = new Float64Array(this.capacity);
        this.segments = new Uint32Array(this.capacity);
        this.resets   = new Uint8Array(this.capacity);
        this.sent     = 0;
        this.pacing   = 0;
        this.current  = 'lua';
        this.since    = now();
    }

    // Closes the current phase and starts `phase`.
    enter(phase) {
        const t = this.now();
        this.phases[this.current][this.count] += t - this.since;
        if (typeof performance !== 'undefined' && performance.measure) {
            performance.measure(`lt:${this.current}`, { start: this.since, end: t });
        }
        this.current = phase;
        this.since   = t;
    }

    // What the frame in progress carries, and the pause it asks for.
    describe(segments, reset, delayMs) {
        const n = Array.isArray(segments) ? segments.length : Object.keys(segments || {}).length;
        this.segments[this.count] = n;
        this.resets[this.count]   = reset ? 1 : 0;
        this.sent   += n;
        this.pacing += delayMs || 0;
    }

    // The frame is complete; the program runs again.
    endFrame() {
        this.enter('lua');
        this.count++;
        if (this.count === this.capacity) this.grow();
    }

    grow() {
        this.capacity *= 2;
        const larger = (old) => {
            const next = new old.constructor(this.capacity);
            next.set(old);
            return next;
        };
        for (const phase of PERF_PHASES) this.phases[phase] = larger(this.phases[phase]);
        this.segments = larger(this.segments);
        this.resets   = larger(this.resets);
    }

    // The run's "perf" message body and the buffers to transfer with it.
    finish(segmentsLogged) {
        const frames = { segments: this.segments.slice(0, this.count),
                         resets:   this.resets.slice(0, this.count) };
        for (const phase of PERF_PHASES) frames[phase] = this.phases[phase].slice(0, this.count);
        const resets = frames.resets.reduce((sum, r) => sum + r, 0);
        return {
            frames,
            totals: { frames: this.count, resets, segmentsSent: this.sent, segmentsLogged,
                      pacing: this.pacing },
            transfer: Object.values(frames).map((array) => array.buffer),
        };
    }
}
