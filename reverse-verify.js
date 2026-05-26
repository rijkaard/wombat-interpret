#!/usr/bin/env node
'use strict';
// reverse-verify.js
// Verifies reversibility by applying the INVERSE of renames.json to working
// copies, writing results to a temp dir, then diffing against the originals.
//
// Inverse key derivation (mirrors apply-renames.js, reversed):
//   qualified "script.Q" → newName   ⟹  qualified "script.newName" → Q
//   scoped "script.fnQ:localQ" → localNewName
//                               ⟹  scoped "script.fnNewName:localNewName" → localQ
//                                   (where fnNewName = renames["script.fnQ"])
//   bare "Q" → newName             ⟹  bare "newName" → Q
//
// Inverse application ORDER is reversed: global first (restore fn Q-code),
// then scoped (restore locals using the restored fn Q-code to find the body).
//
// Usage: node reverse-verify.js [--orig-dir PATH] [--scripts-dir PATH] [--out-dir PATH]

const fs   = require('fs');
const path = require('path');

const argv = process.argv.slice(2);
function getArg(flag, def) { const i = argv.indexOf(flag); return i >= 0 ? argv[i+1] : def; }
const origDir    = getArg('--orig-dir',    '../rundir/scripts.wombat');
const scriptsDir = getArg('--scripts-dir', './scripts');
const outDir     = getArg('--out-dir',     '/tmp/wombat-reversed');
const renamesFile = getArg('--renames',   './renames.json');
const symbolsFile = getArg('--symbols',   './symbols.json');

if (!fs.existsSync(renamesFile)) { console.error('renames.json not found'); process.exit(1); }
if (!fs.existsSync(symbolsFile)) { console.error('symbols.json not found'); process.exit(1); }
if (!fs.existsSync(origDir))     { console.error('Original scripts dir not found:', origDir); process.exit(1); }

fs.mkdirSync(outDir, { recursive: true });

const renames = JSON.parse(fs.readFileSync(renamesFile, 'utf8'));
const { inherits: inheritMap } = JSON.parse(fs.readFileSync(symbolsFile, 'utf8'));

function ancestors(script) {
  const chain = new Set();
  let cur = inheritMap[script];
  while (cur) { chain.add(cur); cur = inheritMap[cur]; }
  return chain;
}

const allScripts = fs.readdirSync(scriptsDir)
  .filter(f => f.endsWith('.m'))
  .map(f => path.basename(f, '.m'));

// Build a lookup for qualified entries: "script.fnQ" → fnNewName
// (needed to derive fnNewName for scoped inverse keys)
const qualifiedNewName = {}; // "script.Q" → newName
for (const [key, newName] of Object.entries(renames)) {
  if (!key.includes(':') && key.includes('.') && key[0] !== '@') {
    qualifiedNewName[key] = newName;
  }
}

// Build inverse scopedMap and globalMap
//   inverseScopedMap[defScript][fnNewName][localNewName] = localQ
//   inverseGlobalMap[script][newName] = Q
const inverseScopedMap = {};
const inverseGlobalMap = {};
for (const s of allScripts) inverseGlobalMap[s] = {};

for (const [key, newName] of Object.entries(renames)) {
  const colonIdx = key.indexOf(':');
  if (colonIdx > 0) {
    // Scoped: "script.fnQ:localQ" → localNewName
    const dotIdx = key.indexOf('.');
    if (dotIdx < 0 || dotIdx > colonIdx) continue;
    const defScript = key.slice(0, dotIdx);
    const fnQ       = key.slice(dotIdx + 1, colonIdx);
    const localQ    = key.slice(colonIdx + 1);
    // fnNewName: look up qualified rename for this function
    const fnNewName = qualifiedNewName[`${defScript}.${fnQ}`] || fnQ;
    // localNewName = newName (value of the scoped entry)
    const localNewName = newName;
    if (!inverseScopedMap[defScript]) inverseScopedMap[defScript] = {};
    if (!inverseScopedMap[defScript][fnNewName]) inverseScopedMap[defScript][fnNewName] = {};
    inverseScopedMap[defScript][fnNewName][localNewName] = localQ;
  } else {
    const dotIdx = key.indexOf('.');
    if (dotIdx > 0 && key[0] !== '@') {
      // Qualified: "script.Q" → newName  ⟹  inverse in same scripts
      const defScript = key.slice(0, dotIdx);
      const qName     = key.slice(dotIdx + 1);
      for (const s of allScripts) {
        if (s === defScript || ancestors(s).has(defScript)) {
          inverseGlobalMap[s][newName] = qName;
        }
      }
    } else {
      // Bare: apply inverse in all scripts
      for (const s of allScripts) {
        inverseGlobalMap[s][newName] = key;
      }
    }
  }
}

// Replace names outside of string literals only.
// Wombat strings are "..."; this splits on them and only replaces in non-string segments.
function replaceOutsideStrings(src, pat, replFn) {
  const segments = src.split(/(\"[^\"]*\")/);
  return segments.map((seg, i) => {
    if (i % 2 === 1) return seg; // inside a string literal — leave alone
    return seg.replace(pat, replFn);
  }).join('');
}

// Apply inverse within a function body: find function by fnName (the renamed name
// in the working copy), replace occurrences of keys in localMap with their values.
// Returns [newSrc, count].
function applyInverseInBody(src, fnName, localMap) {
  const esc = fnName.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
  const headerRe = new RegExp(`\\bfunction\\s+\\w+\\s+${esc}\\s*\\(`);
  const m = headerRe.exec(src);
  if (!m) return [src, 0];

  let i = m.index + m[0].length;
  let parenDepth = 1;
  while (i < src.length && parenDepth > 0) {
    if (src[i] === '(') parenDepth++;
    else if (src[i] === ')') parenDepth--;
    i++;
  }
  while (i < src.length && src[i] !== '{') i++;
  if (i >= src.length) return [src, 0];
  const bodyStart = i + 1;
  let depth = 1;
  let j = bodyStart;
  while (j < src.length && depth > 0) {
    if (src[j] === '{') depth++;
    else if (src[j] === '}') depth--;
    j++;
  }
  const bodyEnd = j - 1;

  const before = src.slice(0, bodyStart);
  const body   = src.slice(bodyStart, bodyEnd);
  const after  = src.slice(bodyEnd);

  const names = Object.keys(localMap).sort((a, b) => b.length - a.length);
  const pat = new RegExp('\\b(' + names.map(n => n.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')).join('|') + ')\\b', 'g');

  let count = 0;
  const newBody = replaceOutsideStrings(body, pat, m => {
    if (localMap[m]) { count++; return localMap[m]; }
    return m;
  });
  return [before + newBody + after, count];
}

// Apply inverse to one script's source content.
// ORDER mirrors the forward order exactly: scoped first, global second.
//   Forward: scoped locals renamed while fn still has Q-code name
//            then global renames fn Q-code → snake_case
//   Inverse: scoped locals restored first (fn still has renamed name in working copy)
//            then global restores fn snake_case → Q-code
// Global inverse is string-aware to avoid reversing English words in string literals.
function applyInverse(script, src) {
  let out = src;
  let totalCount = 0;

  // Step 1: scoped inverse (localNewName → localQ within fnNewName's body).
  // fnNewName is the renamed function name present in the working copy.
  if (inverseScopedMap[script]) {
    for (const [fnNewName, localMap] of Object.entries(inverseScopedMap[script])) {
      const [newSrc, n] = applyInverseInBody(out, fnNewName, localMap);
      out = newSrc;
      totalCount += n;
    }
  }

  // Step 2: global inverse (newName → Q), skipping string literals.
  const gMap = inverseGlobalMap[script];
  if (gMap && Object.keys(gMap).length > 0) {
    const names = Object.keys(gMap).sort((a, b) => b.length - a.length);
    const pat = new RegExp('\\b(' + names.map(n => n.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')).join('|') + ')\\b', 'g');
    let count = 0;
    out = replaceOutsideStrings(out, pat, m => {
      if (gMap[m]) { count++; return gMap[m]; }
      return m;
    });
    totalCount += count;
  }

  return [out, totalCount];
}

// Process all scripts
let nOk = 0, nMismatch = 0, nMissingOrig = 0;
const mismatches = [];
let totalReplacements = 0;

console.log(`Applying inverse renames to ${allScripts.length} scripts → ${outDir}`);
for (const script of allScripts) {
  const workPath = path.join(scriptsDir, script + '.m');
  const origPath = path.join(origDir,    script + '.m');
  const outPath  = path.join(outDir,     script + '.m');

  if (!fs.existsSync(origPath)) { nMissingOrig++; continue; }

  const workSrc = fs.readFileSync(workPath, 'utf8');
  const [reversed, n] = applyInverse(script, workSrc);
  totalReplacements += n;
  fs.writeFileSync(outPath, reversed);

  const orig = fs.readFileSync(origPath, 'utf8');
  if (reversed === orig) {
    nOk++;
  } else {
    nMismatch++;
    const expLines = orig.split('\n');
    const revLines = reversed.split('\n');
    const diffLines = [];
    const maxLen = Math.max(expLines.length, revLines.length);
    for (let i = 0; i < maxLen; i++) {
      if (expLines[i] !== revLines[i]) {
        diffLines.push({ line: i + 1, orig: expLines[i] ?? '(missing)', reversed: revLines[i] ?? '(missing)' });
      }
    }
    mismatches.push({ script, diffLines });
  }
}

if (mismatches.length > 0) {
  for (const { script, diffLines } of mismatches) {
    console.log(`\n\x1b[31m✗ ${script}.m\x1b[0m (${diffLines.length} differing line${diffLines.length !== 1 ? 's' : ''})`);
    for (const d of diffLines.slice(0, 10)) {
      console.log(`  L${d.line}`);
      console.log(`    orig    : ${d.orig}`);
      console.log(`    reversed: ${d.reversed}`);
    }
    if (diffLines.length > 10) console.log(`  ... and ${diffLines.length - 10} more`);
  }
}

console.log(`\n${'─'.repeat(50)}`);
console.log(`Inverse replacements: ${totalReplacements}`);
console.log(`OK:                   ${nOk}`);
console.log(`Mismatches:           ${nMismatch}`);
console.log(`Missing originals:    ${nMissingOrig}`);
console.log(`Reversed files in:    ${outDir}`);

process.exit(nMismatch > 0 ? 1 : 0);
