#!/usr/bin/env node
'use strict';
// verify-renames.js
// Verifies correctness of applied renames by replaying renames.json forward
// against the originals in ../rundir/scripts.wombat/ and diffing the result
// against the working copies in ./scripts/.
//
// Usage: node verify-renames.js [--orig-dir PATH] [--scripts-dir PATH] [--fix]
//   --orig-dir   path to original plain-text scripts  (default: ../rundir/scripts.wombat)
//   --scripts-dir path to working copies              (default: ./scripts)
//   --fix        overwrite working copies with the expected output

const fs = require('fs');
const path = require('path');

const argv = process.argv.slice(2);
function getArg(flag, def) { const i = argv.indexOf(flag); return i >= 0 ? argv[i+1] : def; }
const origDir    = getArg('--orig-dir',    '../rundir/scripts.wombat');
const scriptsDir = getArg('--scripts-dir', './scripts');
const fixMode    = argv.includes('--fix');
const renamesFile  = getArg('--renames',  './renames.json');
const symbolsFile  = getArg('--symbols',  './symbols.json');

if (!fs.existsSync(renamesFile)) { console.error('renames.json not found'); process.exit(1); }
if (!fs.existsSync(symbolsFile)) { console.error('symbols.json not found — run extract-symbols.js first'); process.exit(1); }
if (!fs.existsSync(origDir))     { console.error('Original scripts dir not found:', origDir); process.exit(1); }

const renames   = JSON.parse(fs.readFileSync(renamesFile, 'utf8'));
const { inherits: inheritMap } = JSON.parse(fs.readFileSync(symbolsFile, 'utf8'));

// Build inheritance ancestor sets
function ancestors(script) {
  const chain = new Set();
  let cur = inheritMap[script];
  while (cur) { chain.add(cur); cur = inheritMap[cur]; }
  return chain;
}

// Build per-script substitution maps (mirrors apply-renames.js logic exactly)
const allScripts = fs.readdirSync(scriptsDir)
  .filter(f => f.endsWith('.m'))
  .map(f => path.basename(f, '.m'));

const perScript = {};
for (const s of allScripts) perScript[s] = {};

for (const [key, newName] of Object.entries(renames)) {
  const dotIdx = key.indexOf('.');
  if (dotIdx > 0 && key[0] !== '@') {
    const defScript = key.slice(0, dotIdx);
    const qName = key.slice(dotIdx + 1);
    for (const s of allScripts) {
      if (s === defScript || ancestors(s).has(defScript)) {
        perScript[s][qName] = newName;
      }
    }
  } else {
    for (const s of allScripts) perScript[s][key] = newName;
  }
}

const Q_RE = /\bQ[0-9A-Z]{3}\b/g;

let nOk = 0, nMismatch = 0, nMissingOrig = 0;
const mismatches = [];

for (const script of allScripts) {
  const origPath = path.join(origDir, script + '.m');
  const workPath = path.join(scriptsDir, script + '.m');

  if (!fs.existsSync(origPath)) {
    nMissingOrig++;
    continue;
  }

  const orig = fs.readFileSync(origPath, 'utf8');
  const work = fs.readFileSync(workPath, 'utf8');
  const subMap = perScript[script];

  const expected = orig.replace(Q_RE, m => subMap[m] ?? m);

  if (expected === work) {
    nOk++;
  } else {
    nMismatch++;
    const expLines  = expected.split('\n');
    const workLines = work.split('\n');
    const diffLines = [];
    const maxLen = Math.max(expLines.length, workLines.length);
    for (let i = 0; i < maxLen; i++) {
      if (expLines[i] !== workLines[i]) {
        diffLines.push({
          line: i + 1,
          expected: expLines[i] ?? '(missing)',
          actual:   workLines[i] ?? '(missing)',
        });
      }
    }
    mismatches.push({ script, diffLines });

    if (fixMode) {
      fs.writeFileSync(workPath, expected);
    }
  }
}

// Report
if (mismatches.length > 0) {
  for (const { script, diffLines } of mismatches) {
    console.log(`\n\x1b[31m✗ ${script}.m\x1b[0m (${diffLines.length} differing line${diffLines.length !== 1 ? 's' : ''})`);
    for (const d of diffLines.slice(0, 20)) {
      console.log(`  L${d.line}`);
      console.log(`    expected: ${d.expected}`);
      console.log(`    actual  : ${d.actual}`);
    }
    if (diffLines.length > 20) console.log(`  ... and ${diffLines.length - 20} more`);
  }
}

console.log(`\n${'─'.repeat(50)}`);
console.log(`OK:             ${nOk}`);
console.log(`Mismatches:     ${nMismatch}${fixMode && nMismatch > 0 ? ' (fixed)' : ''}`);
console.log(`Missing originals: ${nMissingOrig}`);

if (nMismatch > 0 && !fixMode) {
  console.log('\nRun with --fix to overwrite working copies with expected output.');
  process.exit(1);
} else {
  process.exit(0);
}
