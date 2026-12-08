// test/bench_test.mjs
// The benchmark harness's pure core (bench/report.mjs) and the corpus index.
//   node --test test/bench_test.mjs

import assert from 'node:assert/strict';
import { existsSync, readFileSync } from 'node:fs';
import { test } from 'node:test';
import { checkReports, countsOf, makeBaseline, median, messageBytes, overheadRatio,
         percentile, phaseStats, withoutMeasuring } from '../bench/report.mjs';

const stats = (p95) => ({ p50: p95, p95, max: p95, total: p95 });
const phases = (p95 = 10) => ({ lua: stats(p95), take: stats(p95), post: stats(p95),
                                ack: stats(p95), sleep: stats(0) });
const counts = (over = {}) => ({ ...countsOf(
    { frames: 4, resets: 4, segmentsLogged: 2, segmentsSent: 6 }, 100), ...over });
const report = (over = {}) => ({ program: 'p', counts: counts(), wall: 100, phases: phases(), ...over });
const check = (reports, baseline, extra = {}) => checkReports({
    reports, baseline, corpus: [{ id: 'p' }], label: 'm', complete: true, ...extra,
});

test('percentile uses the nearest rank', () => {
    assert.equal(percentile([1, 2, 3, 4], 50), 2);
    assert.equal(percentile([1, 2, 3, 4], 95), 4);
    assert.equal(percentile([], 95), 0);
});

test('phaseStats sorts numerically and totals', () => {
    assert.deepEqual(phaseStats([10, 2, 3]), { p50: 3, p95: 10, max: 10, total: 15 });
});

test('median handles odd and even counts', () => {
    assert.equal(median([3, 1, 2]), 2);
    assert.equal(median([4, 1, 2, 3]), 2.5);
});

test('amplification is segments sent over segments logged', () => {
    assert.equal(counts().amplification, 3);
    assert.equal(countsOf({ frames: 1, resets: 1, segmentsLogged: 0, segmentsSent: 0 }, 0).amplification, 0);
});

test('message size depends on the values, not key order', () => {
    assert.equal(messageBytes({ a: 1, b: [2.5] }), messageBytes({ b: [2.5], a: 1.0 }));
    assert.equal(messageBytes({ text: 'é' }), '{"text":"é"}'.length + 1);
});

test('measuring cost comes out of the ack wait and the wall time', () => {
    const run = withoutMeasuring({ wall: 10, frames: { ack: Float64Array.of(3, 1) } }, [2, 2]);
    assert.equal(run.wall, 6);
    assert.deepEqual([...run.frames.ack], [1, 0]);
});

test('overhead is non-sleep time over intended pacing', () => {
    assert.equal(overheadRatio({ wall: 30, phases: { sleep: { total: 10 } } }, 10), 2);
    assert.equal(overheadRatio({ wall: 30, phases: { sleep: { total: 0 } } }, 0), null);
});

test('matching counts pass', () => {
    assert.deepEqual(check([report()], makeBaseline([report()], 'm', 'b')), { failures: [], warnings: [] });
});

test('any changed count fails', () => {
    const baseline = makeBaseline([report()], 'm', 'b');
    baseline.programs.p.counts.segmentsSent = 5;
    assert.match(check([report()], baseline).failures[0], /segmentsSent is 6, baseline 5/);
});

test('an amplification limit fails when exceeded', () => {
    const baseline = makeBaseline([report()], 'm', 'b');
    const { failures } = check([report()], baseline, { corpus: [{ id: 'p', maxAmplification: 1 }] });
    assert.match(failures[0], /amplification 3 exceeds 1/);
});

test('slower timings warn on the same machine and never fail', () => {
    const baseline = makeBaseline([report()], 'm', 'b');
    const slow = report({ wall: 200 });
    const same = check([slow], baseline);
    assert.deepEqual(same.failures, []);
    assert.equal(same.warnings.length, 1);
    assert.deepEqual(check([slow], baseline, { label: 'other' }).warnings, []);
});

test('a program dropped from the corpus fails only on a complete run', () => {
    const baseline = makeBaseline([report()], 'm', 'b');
    assert.equal(check([], baseline).failures.length, 1);
    assert.equal(check([], baseline, { complete: false }).failures.length, 0);
});

test('every corpus entry names a program that exists', () => {
    const root = new URL('../public/bench/', import.meta.url);
    const corpus = JSON.parse(readFileSync(new URL('index.json', root), 'utf8'));
    assert.equal(new Set(corpus.map((p) => p.id)).size, corpus.length);
    for (const p of corpus) assert.ok(existsSync(new URL(p.file, root)), p.file);
});
