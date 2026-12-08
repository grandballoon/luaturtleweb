// bench/worker-shim.mjs
// Runs public/worker.js, unmodified, in a Node worker thread by supplying
// what a browser worker would have. These shims are the harness's only fakes.

import { readFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';
import vm from 'node:vm';
import { parentPort } from 'node:worker_threads';

const WORKER_URL = new URL('../public/worker.js', import.meta.url);

globalThis.self = globalThis;
globalThis.location = { href: WORKER_URL.href };
globalThis.require = createRequire(WORKER_URL);

globalThis.importScripts = (...paths) => {
    for (const path of paths) {
        const url = new URL(path, WORKER_URL);
        vm.runInThisContext(readFileSync(url, 'utf8'), {
            filename: fileURLToPath(url),
            importModuleDynamically: vm.constants.USE_MAIN_CONTEXT_DEFAULT_LOADER,
        });
    }
};

globalThis.fetch = async (input) => {
    const url = new URL(String(input), WORKER_URL);
    const type = url.pathname.endsWith('.wasm') ? 'application/wasm' : 'text/plain';
    return new Response(readFileSync(url), { headers: { 'Content-Type': type } });
};

globalThis.postMessage = (message, transfer) => parentPort.postMessage(message, transfer);
parentPort.on('message', (data) => globalThis.onmessage({ data }));

globalThis.importScripts('./worker.js');
