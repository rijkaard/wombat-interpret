#!/usr/bin/env node
'use strict';
// resolve-collisions.js
// For each collision in renames.json (two Q-codes with same name in same funcSig scope),
// determines which Q-code actually appears in the funcSig body in the ORIGINAL rundir scripts.
// The one that does NOT appear is the "wrong" entry (scanner misattribution).
// Outputs collision-fixes.json: list of renames.json keys to EXCLUDE.

const fs   = require('fs');
const path = require('path');

const BASE = path.resolve(__dirname, '..');
const origDir     = path.join(BASE, '../rundir/scripts.wombat');
const renamesFile = path.join(__dirname, 'renames.json');

const renames = JSON.parse(fs.readFileSync(renamesFile, 'utf8'));

const Q_PAT = /^Q[0-9A-Z]{3}$/;
const FORMAT2_RE = /^(.+?)\.(Q[0-9A-Z]{3}):(Q[0-9A-Z]{3})$/;

function escapeRE(s) { return s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'); }

// Build a map: defScript → funcSig → { [readableName]: [{ qcode, key }] }
// for format-3 entries only
const fmt3Map = {}; // [defScript][funcSig][name] = [{ qcode, key }]

for (const [key, name] of Object.entries(renames)) {
  if (FORMAT2_RE.test(key)) continue; // format 2
  const dot = key.indexOf('.');
  if (dot < 0) continue;
  const lastDot = key.lastIndexOf('.');
  if (dot === lastDot) continue; // format 1
  // format 3
  const defScript = key.slice(0, dot);
  const rest      = key.slice(dot + 1);
  const ld2       = rest.lastIndexOf('.');
  const funcSig   = rest.slice(0, ld2);
  const localQ    = rest.slice(ld2 + 1);
  if (!Q_PAT.test(localQ)) continue;

  if (!fmt3Map[defScript]) fmt3Map[defScript] = {};
  if (!fmt3Map[defScript][funcSig]) fmt3Map[defScript][funcSig] = {};
  if (!fmt3Map[defScript][funcSig][name]) fmt3Map[defScript][funcSig][name] = [];
  fmt3Map[defScript][funcSig][name].push({ qcode: localQ, key });
}

// Find body range for a funcSig in source lines
function findBodyRange(lines, funcSig) {
  let headerRE;
  if (funcSig.startsWith('@')) {
    const inner    = funcSig.slice(1);
    const parenIdx = inner.indexOf('(');
    if (parenIdx >= 0) {
      const tname  = escapeRE(inner.slice(0, parenIdx));
      const filter = escapeRE(inner.slice(parenIdx + 1, inner.lastIndexOf(')')));
      headerRE = new RegExp(`^\\s*trigger\\s+${tname}\\s*\\(${filter}\\)`);
    } else {
      const tname = escapeRE(inner);
      headerRE = new RegExp(`^\\s*trigger\\s+${tname}\\s*(\\{|$)`);
    }
  } else {
    const tname = escapeRE(funcSig);
    headerRE = new RegExp(`\\bfunction\\b[^{;]*\\b${tname}\\s*\\(`);
  }

  let startIdx = -1;
  for (let i = 0; i < lines.length; i++) {
    if (headerRE.test(lines[i])) { startIdx = i; break; }
  }
  if (startIdx < 0) return null;

  let i = startIdx, depth = 0, started = false;
  while (i < lines.length) {
    const opens  = (lines[i].match(/\{/g) || []).length;
    const closes = (lines[i].match(/\}/g) || []).length;
    depth += opens - closes;
    if (opens > 0) started = true;
    i++;
    if (started && depth === 0) break;
    if (i - startIdx > 1000) break;
  }
  return { start: startIdx, end: i - 1 };
}

// Check if qcode appears in lines[start..end]
function appearsInRange(lines, start, end, qcode) {
  const re = new RegExp(`\\b${qcode}\\b`);
  for (let i = start; i <= end; i++) {
    if (re.test(lines[i])) return true;
  }
  return false;
}

// Collect all collisions (name with 2+ qcodes in same scope)
const keysToExclude = {}; // key → reason
let nCollisions = 0, nResolved = 0, nAmbiguous = 0;

for (const [defScript, funcSigs] of Object.entries(fmt3Map)) {
  const origPath = path.join(origDir, defScript + '.m');
  let lines = null;
  if (fs.existsSync(origPath)) {
    lines = fs.readFileSync(origPath, 'utf8').split('\n');
  }

  for (const [funcSig, names] of Object.entries(funcSigs)) {
    for (const [name, entries] of Object.entries(names)) {
      if (entries.length < 2) continue;
      nCollisions++;

      if (!lines) {
        // Can't check — exclude all but first
        for (const e of entries.slice(1)) {
          keysToExclude[e.key] = `no-orig-script`;
        }
        nAmbiguous++;
        continue;
      }

      // Find body range for funcSig in original
      const range = findBodyRange(lines, funcSig);
      if (!range) {
        // funcSig not found in original — all entries are wrong
        for (const e of entries) {
          keysToExclude[e.key] = `funcSig-not-found-in-orig`;
        }
        nResolved++;
        continue;
      }

      // Check which Q-codes appear in the body
      const present = entries.map(e => ({
        ...e,
        inBody: appearsInRange(lines, range.start, range.end, e.qcode)
      }));

      const inBody    = present.filter(e => e.inBody);
      const notInBody = present.filter(e => !e.inBody);

      if (notInBody.length > 0 && inBody.length > 0) {
        // Clear resolution: exclude the ones not in the body
        for (const e of notInBody) {
          keysToExclude[e.key] = `qcode-not-in-orig-body`;
        }
        nResolved++;
      } else if (notInBody.length === present.length) {
        // None found — all entries are misattributed
        for (const e of entries.slice(1)) {
          keysToExclude[e.key] = `none-in-orig-body-exclude-dups`;
        }
        console.warn(`ALL absent: ${defScript}.${funcSig}.${name} [${entries.map(e=>e.qcode).join(',')}]`);
        nAmbiguous++;
      } else {
        // All present in body — genuine ambiguity, can't resolve
        console.warn(`AMBIGUOUS: ${defScript}.${funcSig}.${name} [${entries.map(e=>e.qcode).join(',')}] all appear in body`);
        // Keep all — will still collide in inverse, but at least forward rename is ok
        nAmbiguous++;
      }
    }
  }
}

console.log(`Collisions: ${nCollisions}`);
console.log(`Resolved (keys to exclude): ${Object.keys(keysToExclude).length}`);
console.log(`Ambiguous: ${nAmbiguous}`);

const outFile = path.join(__dirname, 'collision-fixes.json');
fs.writeFileSync(outFile, JSON.stringify(keysToExclude, null, 2));
console.log(`Wrote ${outFile}`);

// Also dump human-readable summary
console.log('\nKeys to exclude:');
for (const [key, reason] of Object.entries(keysToExclude)) {
  console.log(`  ${key}  (${reason})`);
}
