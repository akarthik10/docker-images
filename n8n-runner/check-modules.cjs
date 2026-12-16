// Build-time check: load what n8n Code nodes use from this image.
const path = require('node:path');
const dir = '/opt/runners/task-runner-javascript';
const load = (name, from = dir) => require(require.resolve(name, { paths: [from] }));

for (const name of ['imapflow', 'mailparser', '@actual-app/api', 'n8n-workflow', 'n8n-core']) {
  load(name);
  console.log(`ok ${name}`);
}

// better-sqlite3 is a native module; open a database to prove the binary works.
const actualDir = path.dirname(require.resolve('@actual-app/api', { paths: [dir] }));
const Database = load('better-sqlite3', actualDir);
const db = new Database(':memory:');
console.log(`ok better-sqlite3 (sqlite ${db.prepare('select sqlite_version() as v').get().v}, ${process.arch})`);
db.close();
