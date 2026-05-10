#!/usr/bin/env node
'use strict';
// apply-renames.js
// Applies a rename mapping (renames-N.json) to all Wombat scripts.
// Also prefixes still-unresolved leaves with UNINT_ if --mark-unint is set.
//
// Usage: node apply-renames.js renames-N.json [--scripts-dir ./scripts] [--mark-unint]
//
// The rename JSON maps qualified names ("witness.Q49H") or bare names ("Q49H")
// to their new names. When a qualified name is present it takes precedence;
// bare names apply to all scripts where that Q-name appears.
//
// Writes a cumulative renames.json for use by extract-symbols.js on future rounds.

const fs = require('fs');
const path = require('path');

const argv = process.argv.slice(2);
function getArg(flag, def) { const i = argv.indexOf(flag); return i >= 0 ? argv[i+1] : def; }
const renameFile = argv.find(a => !a.startsWith('--'));
const scriptsDir = getArg('--scripts-dir', './scripts');
const markUnint = argv.includes('--mark-unint');
const symbolsFile = getArg('--symbols', './symbols.json');

if (!renameFile || !fs.existsSync(renameFile)) {
  console.error('Usage: node apply-renames.js renames-N.json [--scripts-dir ./scripts] [--mark-unint]');
  process.exit(1);
}

const newRenames = JSON.parse(fs.readFileSync(renameFile, 'utf8'));

// Load existing cumulative renames
let renames = {};
if (fs.existsSync('./renames.json')) {
  renames = JSON.parse(fs.readFileSync('./renames.json', 'utf8'));
}

// Merge new renames (new file takes precedence)
Object.assign(renames, newRenames);

// Load symbols to know which scripts each Q-name appears in
let symbols = {};
let inheritMap = {};
if (fs.existsSync(symbolsFile)) {
  const data = JSON.parse(fs.readFileSync(symbolsFile, 'utf8'));
  symbols = data.symbols;
  inheritMap = data.inherits;
}

// Optionally mark leaves that still have no rename as UNINT_Q*
if (markUnint) {
  for (const [qual, sym] of Object.entries(symbols)) {
    if (sym.is_leaf && sym.is_q && !renames[qual] && !renames[sym.name]) {
      renames[qual] = 'UNINT_' + sym.name;
    }
  }
}

// Build a per-script rename map: scriptName -> { oldName -> newName }
// For a qualified rename "witness.Q49H" -> "foo", apply only in witness.m (and scripts that inherit it)
// For a bare rename "Q49H" -> "foo", apply wherever Q49H appears

// Build inheritance chains: script -> all ancestors
function ancestors(script) {
  const chain = new Set();
  let cur = inheritMap[script];
  while (cur) {
    chain.add(cur);
    cur = inheritMap[cur];
  }
  return chain;
}

// All scripts that contain or inherit from each defining script
const allScripts = fs.readdirSync(scriptsDir).filter(f => f.endsWith('.m')).map(f => path.basename(f, '.m'));

// Build per-script substitution maps
// perScript[scriptName] = [ { from: regex, to: string } ]
const perScript = {};
for (const script of allScripts) perScript[script] = {};

for (const [key, newName] of Object.entries(renames)) {
  const dotIdx = key.indexOf('.');
  if (dotIdx > 0 && key[0] !== '@') {
    // Qualified: "scriptname.Q49H"
    const defScript = key.slice(0, dotIdx);
    const qName = key.slice(dotIdx + 1);
    // Apply in: defScript + all scripts that inherit from defScript (transitively)
    for (const script of allScripts) {
      if (script === defScript || ancestors(script).has(defScript)) {
        perScript[script][qName] = newName;
      }
    }
  } else {
    // Bare: apply in all scripts
    const qName = key;
    for (const script of allScripts) {
      perScript[script][qName] = newName;
    }
  }
}

// Apply substitutions to each script file
let totalReplacements = 0;
const Q_RE = /\bQ[0-9A-Z]{3}\b/g;

for (const script of allScripts) {
  const subMap = perScript[script];
  if (Object.keys(subMap).length === 0) continue;

  const filePath = path.join(scriptsDir, script + '.m');
  if (!fs.existsSync(filePath)) continue;

  let src = fs.readFileSync(filePath, 'utf8');
  let count = 0;
  const newSrc = src.replace(Q_RE, match => {
    if (subMap[match]) { count++; return subMap[match]; }
    return match;
  });

  if (count > 0) {
    fs.writeFileSync(filePath, newSrc);
    totalReplacements += count;
    console.log(`  ${script}.m: ${count} replacements`);
  }
}

// Save cumulative renames.json
fs.writeFileSync('./renames.json', JSON.stringify(renames, null, 2));
console.log(`\nApplied ${totalReplacements} replacements across ${allScripts.length} scripts.`);
console.log(`Cumulative renames saved to renames.json (${Object.keys(renames).length} entries).`);
console.log(`\nRun: node extract-symbols.js && node generate-report.js --round N`);
