#!/usr/bin/env node
'use strict';
// patch-signatures.js
// apply-renames.js correctly renames Q-codes inside function bodies but skips
// parameter declarations in function signatures.  This script patches only those
// signature lines for all "script.fnQ:localQ" entries.

const fs   = require('fs');
const path = require('path');

const argv = process.argv.slice(2);
function getArg(f, d) { const i = argv.indexOf(f); return i >= 0 ? argv[i+1] : d; }
const renamesFile = getArg('--renames', './renames-2-critiqued.json');
const scriptsDir  = getArg('--scripts-dir', './scripts');
const symbolsFile = getArg('--symbols', '../symbols.json');

const renames = JSON.parse(fs.readFileSync(renamesFile, 'utf8'));
const { inherits: inheritMap } = JSON.parse(fs.readFileSync(symbolsFile, 'utf8'));

// Build inheritance chains: script → [self, ...ancestors]
function getInheritorScripts(baseScript) {
  const result = new Set([baseScript]);
  for (const [child, parent] of Object.entries(inheritMap)) {
    let cur = parent;
    while (cur) {
      if (cur === baseScript) { result.add(child); break; }
      cur = inheritMap[cur];
    }
  }
  return result;
}

// Parse only scoped local/param keys: "script.fnQ:localQ"
// Group by script → fnQ → { localQ → name, ... }
const byScript = {};
for (const [key, name] of Object.entries(renames)) {
  if (!key.includes(':')) continue;  // skip function-level keys
  const dotIdx = key.indexOf('.');
  const script = key.slice(0, dotIdx);
  const rest   = key.slice(dotIdx + 1);
  const [fnQ, localQ] = rest.split(':');
  if (!byScript[script]) byScript[script] = {};
  if (!byScript[script][fnQ]) byScript[script][fnQ] = {};
  byScript[script][fnQ][localQ] = name;
}

// Also need to know what the function's CURRENT name is in the script
// (after apply-renames.js ran the function-level rename).
// Build map: script.fnQ → current name in script (from renames file if present).
const fnNames = {};  // "script.fnQ" → renamed name (or fnQ if not renamed)
for (const [key, name] of Object.entries(renames)) {
  if (key.includes(':')) continue;
  fnNames[key] = name;
}

const Q_RE = /\bQ[0-9A-Z]{3}\b/g;

let totalPatched = 0;
let totalFiles = 0;

for (const [script, fnMap] of Object.entries(byScript)) {
  const allScripts = getInheritorScripts(script);

  for (const targetScript of allScripts) {
    const filePath = path.join(scriptsDir, targetScript + '.m');
    if (!fs.existsSync(filePath)) continue;

    const lines = fs.readFileSync(filePath, 'utf8').split('\n');
    let fileChanged = false;

    for (const [fnQ, localMap] of Object.entries(fnMap)) {
      // The function may have been renamed; try both the Q-code and the new name.
      const fnCurrentName = fnNames[`${script}.${fnQ}`] || fnQ;
      const searchNames = [fnQ, fnCurrentName].filter((v, i, a) => a.indexOf(v) === i);

      // Find the function header line
      let headerIdx = -1;
      for (const sname of searchNames) {
        const re = new RegExp(`\\bfunction\\b[^{;]*\\b${sname.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}\\s*\\(`);
        for (let i = 0; i < lines.length; i++) {
          if (re.test(lines[i])) { headerIdx = i; break; }
        }
        if (headerIdx >= 0) break;
      }
      if (headerIdx < 0) continue;

      // Replace Q-codes in the header line (may span multiple lines for long param lists)
      // Collect all header lines until the opening '{'
      let hi = headerIdx;
      while (hi < lines.length && !lines[hi].includes('{')) hi++;
      // hi now points to the line with '{'

      for (let li = headerIdx; li <= hi; li++) {
        const orig = lines[li];
        const patched = orig.replace(Q_RE, m => localMap[m] || m);
        if (patched !== orig) {
          lines[li] = patched;
          totalPatched++;
          fileChanged = true;
        }
      }
    }

    if (fileChanged) {
      fs.writeFileSync(filePath, lines.join('\n'));
      totalFiles++;
    }
  }
}

console.log(`Patched ${totalPatched} parameter Q-codes in ${totalFiles} files.`);
