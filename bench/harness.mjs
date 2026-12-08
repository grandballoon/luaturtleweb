// bench/harness.mjs
// Runs the benchmark corpus (public/bench/) through the real public/worker.js
// and gates on counts that don't depend on the machine. See
// spec-perf-tooling.md. This file is the imperative shell; every decision is
// in report.mjs.
//
//   node bench/harness.mjs                    run the corpus, print a table
//   node bench/harness.mjs --check            also compare with bench/baseline.json
//   node bench/harness.mjs --update-baseline  rewrite the baseline from this run
//   --only <id>     run one program
//   --label <name>  the machine these timings came from

import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { parseArgs } from 'node:util';
import { Worker } from 'node:worker_threads';
import { inputQueue } from '../public/input-queue.js';
import { buildReport, checkReports, countsOf, makeBaseline, medianTimings,
         messageBytes, timingsOf, withoutMeasuring } from './report.mjs';

const CORPUS_DIR    = new URL('../public/bench/', import.meta.url);
const BASELINE      = new URL('./baseline.json', import.meta.url);
const RESULTS_DIR   = new URL('./results/', import.meta.url);
const CANVAS        = { canvasWidth: 800, canvasHeight: 600 };
const MAX_RUNS      = 5;
const TIME_BUDGET_MS = 15000;   // a slow program stops repeating after this

function startWorker() {
    // The shim's vm loader for worker.js's import() is flagged experimental.
    const worker = new Worker(new URL('./worker-shim.mjs', import.meta.url),
                              { execArgv: ['--disable-warning=ExperimentalWarning'] });
    return new Promise((resolve, reject) => {
        const onMessage = (msg) => {
            if (msg.type === 'ready') {
                worker.off('message', onMessage);
                worker.off('error', reject);
                resolve(worker);
            } else if (msg.type === 'init-error') {
                reject(new Error(msg.message));
            }
        };
        worker.on('message', onMessage);
        worker.on('error', reject);
        worker.postMessage({ type: 'init' });
    });
}

// One unpaced run. With measureBytes it also sizes each frame message; the
// worker waits for that, so its cost per frame comes back to be removed.
function runProgram(worker, code, runId, measureBytes) {
    const sab = new SharedArrayBuffer(8);
    const flags = new Int32Array(sab);
    const input = inputQueue();
    const costs = [];
    let bytesPosted = 0;
    let measured = null;
    const startedAt = performance.now();

    return new Promise((resolve, reject) => {
        const finish = (settle, value) => {
            worker.off('message', onMessage);
            worker.off('error', reject);
            settle(value);
        };
        const onMessage = (msg) => {
            if (msg.type === 'frame') {
                if (measureBytes) {
                    const before = performance.now();
                    bytesPosted += messageBytes(msg);
                    costs.push(performance.now() - before);
                }
                Atomics.store(flags, 0, 1);
                Atomics.notify(flags, 0);
            } else if (msg.runId !== runId) {
                // a reply from an earlier run
            } else if (msg.type === 'perf') {
                measured = msg;
            } else if (msg.type === 'error') {
                finish(reject, new Error(`line ${msg.line}: ${msg.message}`));
            } else if (msg.type === 'done') {
                const wall = performance.now() - startedAt;
                const run = withoutMeasuring({ wall, frames: measured.frames }, costs);
                finish(resolve, { ...run, totals: measured.totals, bytesPosted });
            }
        };
        worker.on('message', onMessage);
        worker.on('error', reject);
        worker.postMessage({ type: 'run', runId, code, sab, inputSab: input.sab,
                             perf: true, pacing: false, ...CANVAS });
    });
}

// Runs a program once for counts, then repeats for steadier timings while
// it stays within the time budget.
async function benchProgram(worker, program, build, nextRunId) {
    const code = readFileSync(new URL(program.file, CORPUS_DIR), 'utf8');
    const first = await runProgram(worker, code, nextRunId(), true);
    const runs = [first];
    const startedAt = performance.now();
    while (runs.length < MAX_RUNS && first.wall * runs.length + (performance.now() - startedAt) < TIME_BUDGET_MS) {
        runs.push(await runProgram(worker, code, nextRunId(), false));
    }
    return buildReport({
        program: program.id,
        code: createHash('sha1').update(code).digest('hex'),
        build,
        paced: false,
        counts: countsOf(first.totals, first.bytesPosted),
        pacing: first.totals.pacing,
        timings: medianTimings(runs.map(timingsOf)),
    });
}

function gitBuild() {
    try {
        const sha = execFileSync('git', ['rev-parse', '--short', 'HEAD'], { encoding: 'utf8' }).trim();
        const dirty = execFileSync('git', ['status', '--porcelain', '--', 'public'], { encoding: 'utf8' }).trim();
        return dirty ? `${sha}-dirty` : sha;
    } catch {
        return 'dev';
    }
}

function printRow(report) {
    const { counts: c, wall, overheadRatio: overhead } = report;
    console.log([
        report.program.padEnd(15),
        String(c.frames).padStart(6),
        String(c.resets).padStart(6),
        String(c.segmentsLogged).padStart(7),
        String(c.segmentsSent).padStart(11),
        c.amplification.toFixed(1).padStart(8),
        (c.bytesPosted / 1e6).toFixed(1).padStart(9),
        (wall / 1000).toFixed(2).padStart(8),
        (overhead === null ? '-' : overhead.toFixed(2)).padStart(9),
    ].join(' '));
}

async function main() {
    const { values: args } = parseArgs({ options: {
        check: { type: 'boolean', default: false },
        'update-baseline': { type: 'boolean', default: false },
        only: { type: 'string' },
        label: { type: 'string', default: 'unlabelled' },
    } });

    const corpus = JSON.parse(readFileSync(new URL('index.json', CORPUS_DIR), 'utf8'));
    const selected = args.only ? corpus.filter((p) => p.id === args.only) : corpus;
    if (selected.length === 0) throw new Error(`no corpus program named ${args.only}`);
    if (args.only && args['update-baseline']) throw new Error('--update-baseline needs the whole corpus');

    const build = gitBuild();
    const worker = await startWorker();
    let runId = 0;
    const reports = [];
    console.log('program          frames resets  logged        sent    ampl.   MB sent  wall s  overhead');
    try {
        for (const program of selected) {
            const report = await benchProgram(worker, program, build, () => ++runId);
            reports.push(report);
            printRow(report);
        }
    } finally {
        // A program that fails would otherwise leave the worker keeping
        // the process alive.
        await worker.terminate();
    }

    mkdirSync(RESULTS_DIR, { recursive: true });
    const date = new Date().toISOString().slice(0, 10);
    writeFileSync(new URL(`${date}-${build}.json`, RESULTS_DIR),
                  JSON.stringify({ label: args.label, reports }, null, 2) + '\n');

    if (args['update-baseline']) {
        writeFileSync(BASELINE, JSON.stringify(makeBaseline(reports, args.label, build), null, 2) + '\n');
        console.log('baseline updated');
    }
    if (args.check) {
        if (!existsSync(BASELINE)) throw new Error('no bench/baseline.json; run --update-baseline');
        const baseline = JSON.parse(readFileSync(BASELINE, 'utf8'));
        const { failures, warnings } = checkReports({
            reports, baseline, corpus, label: args.label, complete: !args.only,
        });
        for (const w of warnings) console.warn(`warning: ${w}`);
        for (const f of failures) console.error(`FAIL: ${f}`);
        if (failures.length > 0) process.exitCode = 1;
        else console.log('counts match the baseline');
    }
}

main().catch((err) => {
    console.error(err);
    process.exitCode = 1;
});
