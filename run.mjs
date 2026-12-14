// Node provides the file reader and SQLite engine. Every business calculation lives in sql/.
import { DatabaseSync } from 'node:sqlite';
import { mkdirSync, readFileSync, readdirSync, renameSync, rmSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { join } from 'node:path';
import { planChart } from './report/chart.mjs';

process.chdir(fileURLToPath(new URL('.', import.meta.url)));
const read = path => readFileSync(path, 'utf8');
const verify = process.argv.includes('--verify');
const workdir = 'build';
mkdirSync(workdir, { recursive: true });
const staging = join(workdir, 'run-' + process.pid + '.sqlite');
const db = new DatabaseSync(staging);
const query = sql => db.prepare(sql).all();
const output = new Map();

// The source files are unquoted UTF-8 TSV. Empty cells mean unknown.
// STRICT tables handle numeric conversion and reject values of the wrong type.
function loadSource(name) {
  const lines = read('data/' + name + '.tsv').replace(/\r\n/g, '\n').replace(/\n+$/, '').split('\n');
  const columns = query('PRAGMA table_info(' + name + ')').map(field => field.name);
  if (lines.shift() !== columns.join('\t')) throw new Error('Unexpected columns in ' + name);
  const statement = db.prepare('INSERT INTO ' + name + ' VALUES (' + columns.map(() => '?').join(',') + ')');
  for (const [index, line] of lines.entries()) {
    const cells = line.split('\t');
    if (cells.length !== columns.length) throw new Error(name + ' has a malformed row at line ' + (index + 2));
    statement.run(...cells.map(cell => cell === '' ? null : cell));
  }
}

function csv(rows) {
  const columns = Object.keys(rows[0]);
  const escape = value => {
    const text = String(value ?? '');
    return /[",\r\n]/.test(text) ? '"' + text.replaceAll('"', '""') + '"' : text;
  };
  return [columns.join(','), ...rows.map(row => columns.map(key => escape(row[key])).join(','))].join('\n') + '\n';
}

function build() {
  db.exec('BEGIN');
  db.exec(read('sql/00_schema.sql'));
  const tables = query("SELECT name FROM sqlite_schema WHERE type='table' ORDER BY name");
  for (const { name } of tables) loadSource(name);
  for (const file of readdirSync('sql').filter(file => /^0[1-9]_.+\.sql$/.test(file)).sort()) {
    db.exec(read('sql/' + file));
  }
  const checks = query('SELECT * FROM checks ORDER BY test');
  const failed = checks.filter(row => row.actual !== row.expected);
  if (failed.length) {
    console.table(failed);
    throw new Error('Check the input files and the affected SQL before using these results.');
  }
  db.exec('COMMIT');
  console.log(checks.length + ' data and model checks passed.');
  const reports = ['audit','funnel','acquisition','size_trends','channel_size','losses','early_signals','fairs',
    'segments','finance_channels','industries','regions','seasonality','lead_times',
    'event_mix','day30','renewal','scorecard','allocation','scenarios','scenario_detail'];
  const results = {};
  for (const report of reports) {
    results[report] = query('SELECT * FROM ' + report);
    output.set('results/' + report + '.csv', csv(results[report]));
  }
  output.set('results/checks.csv', csv(checks));
  output.set('report/plan.svg', planChart(results.scenarios));
  const sections = ['acquisition','scenarios','scenario_detail','seasonality','renewal','day30','scorecard'];
  const data = Object.fromEntries(sections.map(name => [name, results[name]]));
  const embedded = JSON.stringify(data).replaceAll('<', '\\u003c');
  output.set('dashboard.html', read('report/template.html').replace('{{REPORT_DATA}}', () => embedded));
  const central = results.scenarios.find(row => row.scenario === 'Central');
  console.log('Central plan: ' + central.expected_wins + ' customers, EUR ' + central.expected_acv_eur + ' in annual contracts.');
}

try {
  build();
  if (verify) {
    const changed = [...output.keys()].filter(file => read(file).replace(/\r\n/g,'\n') !== output.get(file));
    if (changed.length) throw new Error('Saved results differ: ' + changed.join(', '));
    console.log('The saved reports match this run.');
  } else {
    mkdirSync('results', {recursive:true});
    for (const [path, content] of output) writeFileSync(path,content);
  }
} catch (error) {
  db.close();
  rmSync(staging, {force:true});
  throw error;
}
db.close();
if (verify) {
  rmSync(staging, {force:true});
} else {
  renameSync(staging,join(workdir, 'meetflow.sqlite'));
  console.log('Open build/meetflow.sqlite to explore the tables and results.');
}
