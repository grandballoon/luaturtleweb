// bench/report.mjs
// The harness's functional core: measurements in, run reports and gate
// results out. No I/O; covered by test/bench_test.mjs.

export const PHASES = ['lua', 'take', 'post', 'ack', 'sleep'];
export const TIMING_WARNING_RATIO = 1.25;
const TIMING_NOISE_FLOOR_MS = 1;   // phases shorter than this are too noisy to compare

// The value at percentile p (0 to 100) of ascending `sorted`, nearest rank.
export function percentile(sorted, p) {
    if (sorted.length === 0) return 0;
    const rank = Math.ceil((p / 100) * sorted.length);
    return sorted[Math.max(0, rank - 1)];
}

export function phaseStats(values) {
    const sorted = Float64Array.from(values).sort();
    return {
        p50: percentile(sorted, 50),
        p95: percentile(sorted, 95),
        max: sorted.length ? sorted[sorted.length - 1] : 0,
        total: sorted.reduce((sum, v) => sum + v, 0),
    };
}

export function median(values) {
    const sorted = [...values].sort((a, b) => a - b);
    if (sorted.length === 0) return 0;
    const mid = sorted.length >> 1;
    return sorted.length % 2 ? sorted[mid] : (sorted[mid - 1] + sorted[mid]) / 2;
}

// A message's size as UTF-8 JSON. Unlike v8.serialize, whose size for a number
// depends on how the engine happens to hold it, this depends only on the
// values, and not on key order, which Lua's seeded string hash can change.
export function messageBytes(message) {
    return Buffer.byteLength(JSON.stringify(message));
}

// The deterministic counts the gates compare.
export function countsOf(totals, bytesPosted) {
    const { frames, resets, segmentsLogged, segmentsSent } = totals;
    return {
        frames, resets, segmentsLogged, segmentsSent, bytesPosted,
        amplification: segmentsLogged ? segmentsSent / segmentsLogged : 0,
    };
}

// A run's timings with the harness's own per-frame measuring removed from
// the time the worker spent waiting for its ack.
export function withoutMeasuring({ wall, frames }, costs) {
    const ack = Float64Array.from(frames.ack, (v, i) => Math.max(0, v - (costs[i] ?? 0)));
    const spent = costs.reduce((sum, v) => sum + v, 0);
    return { wall: Math.max(0, wall - spent), frames: { ...frames, ack } };
}

// One run's wall time and phase statistics.
export function timingsOf({ wall, frames }) {
    const phases = {};
    for (const phase of PHASES) phases[phase] = phaseStats(frames[phase]);
    return { wall, phases };
}

// The median of several runs' timings, statistic by statistic.
export function medianTimings(runs) {
    const phases = {};
    for (const phase of PHASES) {
        phases[phase] = {};
        for (const stat of ['p50', 'p95', 'max', 'total']) {
            phases[phase][stat] = median(runs.map((run) => run.phases[phase][stat]));
        }
    }
    return { wall: median(runs.map((run) => run.wall)), phases };
}

// How much slower a run is than its speed() intends: time not spent in the
// pacing sleep, over the pacing delay the program asked for.
export function overheadRatio(timings, pacing) {
    if (!pacing) return null;
    return (timings.wall - timings.phases.sleep.total) / pacing;
}

export function buildReport({ program, code, build, paced, counts, pacing, timings }) {
    return {
        schema: 1, program, paced, code, build, counts,
        wall: timings.wall,
        pacing,
        overheadRatio: overheadRatio(timings, pacing),
        phases: timings.phases,
    };
}

// The baseline's record of one report.
export function baselineEntry(report) {
    return { counts: report.counts, wall: report.wall,
             p95: Object.fromEntries(PHASES.map((p) => [p, report.phases[p].p95])) };
}

export function makeBaseline(reports, label, build) {
    return {
        schema: 1, label, build,
        programs: Object.fromEntries(reports.map((r) => [r.program, baselineEntry(r)])),
    };
}

function timingWarnings(id, entry, report) {
    const pairs = [['wall', entry.wall, report.wall],
                   ...PHASES.map((p) => [`${p} p95`, entry.p95[p], report.phases[p].p95])];
    return pairs
        .filter(([, before, now]) => before >= TIMING_NOISE_FLOOR_MS && now > before * TIMING_WARNING_RATIO)
        .map(([name, before, now]) => `${id}: ${name} ${before.toFixed(1)} ms → ${now.toFixed(1)} ms`);
}

// Compares reports with the baseline. Counts and amplification limits fail;
// timings only warn, and only against a baseline from the same machine.
// `corpus` is [{id, maxAmplification?}]; `complete` is whether every corpus
// program ran, so a program missing from the run can be told from --only.
export function checkReports({ reports, baseline, corpus, label, complete }) {
    const failures = [];
    const warnings = [];
    const limits = new Map(corpus.map((p) => [p.id, p.maxAmplification]));

    for (const report of reports) {
        const id = report.program;
        const limit = limits.get(id);
        if (limit !== undefined && report.counts.amplification > limit) {
            failures.push(`${id}: amplification ${report.counts.amplification} exceeds ${limit}`);
        }
        const entry = baseline.programs[id];
        if (!entry) {
            failures.push(`${id}: not in the baseline`);
            continue;
        }
        for (const [name, expected] of Object.entries(entry.counts)) {
            if (report.counts[name] !== expected) {
                failures.push(`${id}: ${name} is ${report.counts[name]}, baseline ${expected}`);
            }
        }
        if (label === baseline.label) warnings.push(...timingWarnings(id, entry, report));
    }

    if (complete) {
        const ran = new Set(reports.map((r) => r.program));
        for (const id of Object.keys(baseline.programs)) {
            if (!ran.has(id)) failures.push(`${id}: in the baseline but not in the corpus`);
        }
    }
    return { failures, warnings };
}
