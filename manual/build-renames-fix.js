#!/usr/bin/env node
'use strict';
// build-renames-fix.js
// Produces two output files:
//   renames-fix.json     — full set: base + collision-fixes + keyword-fixes + direct-patches
//   renames-fix-nokw.json — subset:  base + collision-fixes + keyword-fixes + disambiguation
//                           (no direct-patches; disambiguation resolves reverse-verify collisions)

const fs   = require('fs');
const path = require('path');

const dir = __dirname;

const base      = JSON.parse(fs.readFileSync(path.join(dir, 'renames.json'),         'utf8'));
const colFixes  = JSON.parse(fs.readFileSync(path.join(dir, 'collision-fixes.json'), 'utf8'));
const kwFixes   = JSON.parse(fs.readFileSync(path.join(dir, 'keyword-fixes.json'),   'utf8'));
const dirPatch  = JSON.parse(fs.readFileSync(path.join(dir, 'direct-patches.json'),  'utf8'));
const disambig  = JSON.parse(fs.readFileSync(path.join(dir, 'disambiguation.json'),  'utf8'));

console.log(`Base entries:       ${Object.keys(base).length}`);
console.log(`Collision excludes: ${Object.keys(colFixes).length}`);
console.log(`Keyword overrides:  ${Object.keys(kwFixes).length}`);
console.log(`Direct patches:     ${Object.keys(dirPatch).length}`);
console.log(`Disambiguation:     ${Object.keys(disambig).length}`);

// Step 1: start with base
const result = { ...base };

// Step 2: remove collision-fix exclusions
let nExcluded = 0;
for (const key of Object.keys(colFixes)) {
  if (result[key] !== undefined) {
    delete result[key];
    nExcluded++;
  } else {
    console.warn(`  WARN: collision exclude key not in base: ${key}`);
  }
}
console.log(`Excluded (collision): ${nExcluded}`);

// Step 3: override keyword conflicts (same key, new value)
let nOverridden = 0;
for (const [key, newName] of Object.entries(kwFixes)) {
  if (result[key] !== undefined && result[key] !== newName) {
    result[key] = newName;
    nOverridden++;
  } else if (result[key] === undefined) {
    console.warn(`  WARN: keyword override key not in base: ${key}`);
  }
}
console.log(`Overridden (keyword): ${nOverridden}`);

// Snapshot after steps 1-3 (nokw base, before direct-patches and disambiguation)
const nokwBase = { ...result };

// Step 4: add direct patches (new format-1 entries)
let nAdded = 0, nAlreadyPresent = 0, nConflict = 0;
for (const [key, name] of Object.entries(dirPatch)) {
  if (result[key] === undefined) {
    result[key] = name;
    nAdded++;
  } else if (result[key] === name) {
    nAlreadyPresent++;
  } else {
    console.warn(`  CONFLICT: direct patch ${key} → "${name}" conflicts with existing "${result[key]}"`);
    nConflict++;
    result[key] = name;
    nAdded++;
  }
}
console.log(`Added (new):         ${nAdded - nConflict}`);
console.log(`Added (conflicting): ${nConflict}`);
console.log(`Already present:     ${nAlreadyPresent}`);
console.log(`Total (renames-fix): ${Object.keys(result).length}`);

const fixFile = path.join(dir, 'renames-fix.json');
fs.writeFileSync(fixFile, JSON.stringify(result, null, 2));
console.log(`\nWrote ${fixFile}`);

// Step 5: apply disambiguation to nokw base
const nokw = { ...nokwBase };
let nDisambigExcluded = 0, nDisambigOverridden = 0, nDisambigAdded = 0;
for (const [key, value] of Object.entries(disambig)) {
  if (value === null) {
    if (nokw[key] !== undefined) {
      delete nokw[key];
      nDisambigExcluded++;
    } else {
      console.warn(`  WARN: disambig exclude key not in nokw: ${key}`);
    }
  } else {
    if (nokw[key] !== undefined) {
      if (nokw[key] !== value) {
        nokw[key] = value;
        nDisambigOverridden++;
      }
    } else {
      nokw[key] = value;
      nDisambigAdded++;
    }
  }
}
console.log(`\nDisambiguation excludes:   ${nDisambigExcluded}`);
console.log(`Disambiguation overrides:  ${nDisambigOverridden}`);
console.log(`Disambiguation adds:       ${nDisambigAdded}`);
console.log(`Total (renames-fix-nokw):  ${Object.keys(nokw).length}`);

const nokwFile = path.join(dir, 'renames-fix-nokw.json');
fs.writeFileSync(nokwFile, JSON.stringify(nokw, null, 2));
console.log(`Wrote ${nokwFile}`);
