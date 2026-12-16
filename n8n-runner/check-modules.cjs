// Build-time check: the runner itself starts, and Code nodes can load the
// modules this image adds.
const fs = require('node:fs');
const path = require('node:path');
const { spawnSync } = require('node:child_process');
const dir = '/opt/runners/task-runner-javascript';
const load = (name, from = dir) => require(require.resolve(name, { paths: [from] }));

// Every package in the runner's node_modules must exist (no dangling links).
const nm = path.join(dir, 'node_modules');
let count = 0;
for (const entry of fs.readdirSync(nm)) {
  if (entry.startsWith('.')) continue;
  const names = entry.startsWith('@')
    ? fs.readdirSync(path.join(nm, entry)).map((n) => `${entry}/${n}`)
    : [entry];
  for (const name of names) {
    fs.statSync(path.join(nm, name)); // throws on a missing target
    count++;
  }
}
console.log(`ok ${count} packages in node_modules`);

for (const name of ['imapflow', 'mailparser', '@actual-app/api', 'n8n-workflow', 'n8n-core', '@n8n/di']) {
  load(name);
  console.log(`ok ${name}`);
}

// better-sqlite3 is a native module; open a database to prove the binary works.
const actualDir = path.dirname(require.resolve('@actual-app/api', { paths: [dir] }));
const Database = load('better-sqlite3', actualDir);
const db = new Database(':memory:');
console.log(`ok better-sqlite3 (sqlite ${db.prepare('select sqlite_version() as v').get().v}, ${process.arch})`);
db.close();

// Start the runner against a broker that isn't there. Getting as far as the
// connection attempt proves its own modules load.
const run = spawnSync(process.execPath, [path.join(dir, 'dist/start.js')], {
  cwd: dir,
  env: { ...process.env, N8N_RUNNERS_GRANT_TOKEN: 'build-check', N8N_RUNNERS_TASK_BROKER_URI: 'http://127.0.0.1:1' },
  encoding: 'utf8',
  timeout: 20000,
});
const out = `${run.stdout}${run.stderr}`;
if (!/task broker/i.test(out)) {
  console.error(out);
  throw new Error('runner did not start (see output above)');
}
console.log('ok runner starts');
