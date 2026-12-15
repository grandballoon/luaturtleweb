// pointing.js
// Pure coordinate functions for canvas tools: measuring distances and
// headings, formatting numbers for commands, finding turtles and snap
// targets.  Port of love2d_turtle/turtle/pointing.lua.
//
// Headings are the turtle's: degrees, 0 = east, 90 = north, counter-clockwise.

// A number as a command argument: whole when close to whole, one decimal
// otherwise; never "-0".
export function num(v) {
    const sign = v < 0 ? -1 : 1;
    const r = sign * Math.round(Math.abs(v) * 10) / 10;
    const text = Math.abs(r - Math.round(r)) < 1e-9
        ? String(Math.round(r))
        : r.toFixed(1);
    return text === '-0' || text === '-0.0' ? '0' : text;
}

function wrap360(a) {
    a = ((a % 360) + 360) % 360;
    if (a >= 360 - 1e-9) a = 0;
    return a;
}

function wrap180(a) {
    a = wrap360(a);
    if (a > 180) a -= 360;
    return a;
}

// From a to b: { distance, heading, turn }, where turn is how far a turtle
// facing `facing` turns (counter-clockwise positive) to face b.
export function measure(a, b, facing = 0) {
    const dx = b.x - a.x;
    const dy = b.y - a.y;
    const distance = Math.hypot(dx, dy);
    const heading = distance > 0 ? wrap360(Math.atan2(dy, dx) * 180 / Math.PI) : facing;
    return { distance, heading, turn: wrap180(heading - facing) };
}

function turnCommand(turn) {
    const t = num(Math.abs(turn));
    if (t === '0') return null;
    return (turn > 0 ? 'left(' : 'right(') + t + ')';
}

// Commands that take a turtle at a (facing) to b.
export function moveCommands(a, b, facing) {
    const m = measure(a, b, facing);
    const fwd = 'forward(' + num(m.distance) + ')';
    const turn = turnCommand(m.turn);
    const choices = [];
    if (num(m.distance) === '0') {
        if (turn) choices.push({ label: 'Turn', code: turn });
        return choices;
    }
    choices.push({ label: 'Turn, then go', code: turn ? turn + '\n' + fwd : fwd });
    choices.push({ label: 'Face, then go', code: 'setheading(' + num(m.heading) + ')\n' + fwd });
    choices.push({ label: 'Go there', code: 'setpos(' + num(b.x) + ', ' + num(b.y) + ')' });
    return choices;
}

// What a pin at p offers.
export function pinCommands(p) {
    const xy = num(p.x) + ', ' + num(p.y);
    return [
        { label: 'Go there',  code: 'setpos(' + xy + ')' },
        { label: 'Face it',   code: 'setheading(towards(' + xy + '))' },
        { label: 'Copy x, y', copy: xy },
    ];
}

// What hovering a turtle shows.
export function turtleLines(t) {
    return [
        'x ' + num(t.x) + '  y ' + num(t.y),
        'heading ' + num(wrap360(t.angle)) + '\u00B0',
        'pen ' + (t.pen_down === false ? 'up' : 'down'),
    ];
}

// The turtle drawn nearest a screen point within radius, as an index, or -1.
export function turtleAt(turtles, toScreen, sx, sy, radius = 14) {
    let best = -1;
    let bestD = radius * radius;
    for (let i = 0; i < turtles.length; i++) {
        const t = turtles[i];
        if (!t || !t.visible) continue;
        const { x, y } = toScreen(t.x, t.y);
        const d = (x - sx) * (x - sx) + (y - sy) * (y - sy);
        if (d <= bestD) { best = i; bestD = d; }
    }
    return best;
}

// Snap a screen point to candidates.  Returns { x, y } in world coords
// or null if nothing close enough.
export function snap(sx, sy, candidates, viewScale, opts = {}) {
    const threshold = (opts.threshold || 10) / viewScale;
    let best = null;
    let bestD = Infinity;
    for (const c of candidates) {
        const d = Math.hypot(c.x - sx, c.y - sy);
        if (d < threshold && d < bestD) { best = c; bestD = d; }
    }
    return best ? { x: best.x, y: best.y } : null;
}

// Snap candidates from the current view: turtles, line endpoints, pins.
export function snapCandidates(turtles, segments, pins) {
    const out = [];
    for (const t of turtles) {
        if (t && t.visible) out.push({ x: t.x, y: t.y, kind: 'turtle' });
    }
    for (const seg of segments) {
        if (seg && seg.type === 'line') {
            out.push({ x: seg.from[0], y: seg.from[1], kind: 'end' });
            out.push({ x: seg.to[0], y: seg.to[1], kind: 'end' });
        }
    }
    for (const p of pins) {
        out.push({ x: p.x, y: p.y, kind: 'pin' });
    }
    return out;
}
