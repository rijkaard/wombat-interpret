#!/usr/bin/env node
'use strict';
// reverse-verify.js (manual/)
// Applies the inverse of manual/renames.json to scripts-verify/, diffs against
// rundir/scripts.wombat/ originals, and reports mismatches.
//
// Handles all 3 key formats:
//   Format 1: "script.QXXX" → name            (global; one dot, last part is Q-code)
//   Format 2: "script.fnQ:localQ" → name       (scoped by Q-coded fn name; has colon)
//   Format 3: "script.funcSig.QXXX" → name     (scoped by funcSig; 2+ dots, last is Q-code)
//
// Inverse order: scoped (formats 2+3) first, then global (format 1) — mirrors forward
// apply-renames.js order.  Format 3 funcSig may be:
//   • "@trigger_name" or "@trigger_name(filter)" — trigger block, never renamed
//   • "QXXX"  — function renamed by format 1; resolve to its readable name for lookup
//   • readable — already-named function; use directly
//
// Direct patches (trigger-body vars, member propagation) are NOT in renames.json;
// those scripts will show as mismatches — reported at the end.

const fs   = require('fs');
const path = require('path');

const argv = process.argv.slice(2);
function getArg(flag, def) { const i = argv.indexOf(flag); return i >= 0 ? argv[i+1] : def; }
const origDir     = getArg('--orig-dir',    '../../rundir/scripts.wombat');
const scriptsDir  = getArg('--scripts-dir', './scripts-verify');
const outDir      = getArg('--out-dir',     '/tmp/wombat-manual-reversed');
const renamesFile = getArg('--renames',     './renames.json');
const symbolsFile = getArg('--symbols',     '../symbols.json');

for (const [label, p] of [['renames', renamesFile], ['symbols', symbolsFile], ['orig', origDir], ['scripts', scriptsDir]]) {
  if (!fs.existsSync(p)) { console.error(`Not found (${label}): ${p}`); process.exit(1); }
}

fs.mkdirSync(outDir, { recursive: true });

const renames   = JSON.parse(fs.readFileSync(renamesFile, 'utf8'));
const { inherits: inheritMap } = JSON.parse(fs.readFileSync(symbolsFile, 'utf8'));

function ancestors(script) {
  const chain = new Set();
  let cur = inheritMap[script];
  while (cur) { chain.add(cur); cur = inheritMap[cur]; }
  return chain;
}

function escapeRE(s) { return s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'); }

const allScripts = fs.readdirSync(scriptsDir)
  .filter(f => f.endsWith('.m'))
  .map(f => path.basename(f, '.m'));

// ── Q-code pattern ────────────────────────────────────────────────────────────
const Q_PAT = /^Q[0-9A-Z]{3}$/;

// ── Pass 1: collect format-1 qualified renames for resolution ─────────────────
// qualifiedNewName["script.QXXX"] = readableName
const qualifiedNewName = {};
for (const [key, name] of Object.entries(renames)) {
  if (key.includes(':')) continue;
  const dot = key.indexOf('.');
  if (dot < 0) continue;
  const lastDot = key.lastIndexOf('.');
  if (dot !== lastDot) continue; // format 3
  const after = key.slice(dot + 1);
  if (Q_PAT.test(after)) qualifiedNewName[key] = name; // format 1
}

// Format-2 pattern: "defScript.fnQ:localQ" where fnQ and localQ are Q-codes.
// Using a regex instead of key.includes(':') because trigger filter strings like
// @time("min:**") also contain colons that would produce false positives.
const FORMAT2_RE = /^(.+?)\.(Q[0-9A-Z]{3}):(Q[0-9A-Z]{3})$/;

// ── Pass 2: build inverse maps ────────────────────────────────────────────────
// inverseScopedMap[defScript][resolvedFnSig][localNewName] = localQ
// inverseGlobalMap[script][newName] = Q
const inverseScopedMap = {};
const inverseGlobalMap = {};
for (const s of allScripts) inverseGlobalMap[s] = {};

for (const [key, name] of Object.entries(renames)) {
  // Format 2: "script.fnQ:localQ" → localNewName
  const f2m = FORMAT2_RE.exec(key);
  if (f2m) {
    const defScript = f2m[1];
    const fnQ       = f2m[2];
    const localQ    = f2m[3];
    const fnNewName = qualifiedNewName[`${defScript}.${fnQ}`] || fnQ;
    const localNew  = name;
    if (!inverseScopedMap[defScript]) inverseScopedMap[defScript] = {};
    if (!inverseScopedMap[defScript][fnNewName]) inverseScopedMap[defScript][fnNewName] = {};
    if (inverseScopedMap[defScript][fnNewName][localNew] &&
        inverseScopedMap[defScript][fnNewName][localNew] !== localQ) {
      console.warn(`COLLISION: ${defScript}.${fnNewName}.${localNew} maps to both ${inverseScopedMap[defScript][fnNewName][localNew]} and ${localQ}`);
    }
    inverseScopedMap[defScript][fnNewName][localNew] = localQ;
    continue;
  }

  const dot     = key.indexOf('.');
  if (dot < 0) {
    // Bare (no dot): inverse in all scripts
    for (const s of allScripts) inverseGlobalMap[s][name] = key;
    continue;
  }

  const lastDot = key.lastIndexOf('.');

  if (dot === lastDot) {
    // Format 1: "script.QXXX" — global rename
    const defScript = key.slice(0, dot);
    const qName     = key.slice(dot + 1);
    if (!Q_PAT.test(qName)) continue; // safety
    for (const s of allScripts) {
      if (s === defScript || ancestors(s).has(defScript)) {
        inverseGlobalMap[s][name] = qName;
      }
    }
  } else {
    // Format 3: "script.funcSig.QXXX" — scoped rename
    const defScript = key.slice(0, dot);
    const rest      = key.slice(dot + 1);       // "funcSig.QXXX"
    const lastDot2  = rest.lastIndexOf('.');
    const funcSig   = rest.slice(0, lastDot2);  // may be "@trigger", "QXXX", or readable
    const localQ    = rest.slice(lastDot2 + 1); // QXXX
    if (!Q_PAT.test(localQ)) continue;

    // Resolve to the fn name present in the working copy after all forward renames
    let resolvedFnSig;
    if (funcSig.startsWith('@')) {
      resolvedFnSig = funcSig; // triggers are never renamed
    } else if (Q_PAT.test(funcSig)) {
      resolvedFnSig = qualifiedNewName[`${defScript}.${funcSig}`] || funcSig;
    } else {
      resolvedFnSig = funcSig;
    }

    if (!inverseScopedMap[defScript]) inverseScopedMap[defScript] = {};
    if (!inverseScopedMap[defScript][resolvedFnSig]) inverseScopedMap[defScript][resolvedFnSig] = {};
    if (inverseScopedMap[defScript][resolvedFnSig][name] &&
        inverseScopedMap[defScript][resolvedFnSig][name] !== localQ) {
      console.warn(`COLLISION: ${defScript}.${resolvedFnSig}.${name} maps to both ${inverseScopedMap[defScript][resolvedFnSig][name]} and ${localQ}`);
    }
    inverseScopedMap[defScript][resolvedFnSig][name] = localQ;
  }
}

// ── Body finder (handles both function and trigger styles) ────────────────────
function findBodySlice(src, fnSig) {
  let headerRE;
  if (fnSig.startsWith('@')) {
    const inner    = fnSig.slice(1);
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
    const tname = escapeRE(fnSig);
    headerRE = new RegExp(`\\bfunction\\b[^{;]*\\b${tname}\\s*\\(`);
  }

  const lines = src.split('\n');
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
    if (i - startIdx > 2000) break;
  }
  return { startLine: startIdx, endLine: i - 1 }; // line indices
}

// ── String-aware replace ──────────────────────────────────────────────────────
function replaceOutsideStrings(src, pat, replFn) {
  const segments = src.split(/(\"[^\"]*\")/);
  return segments.map((seg, i) => i % 2 === 1 ? seg : seg.replace(pat, replFn)).join('');
}

// ── Apply scoped inverse to one function body ─────────────────────────────────
function applyScopedInverse(lines, fnSig, localMap) {
  // Find the header line
  let headerRE;
  if (fnSig.startsWith('@')) {
    const inner    = fnSig.slice(1);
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
    const tname = escapeRE(fnSig);
    headerRE = new RegExp(`\\bfunction\\b[^{;]*\\b${tname}\\s*\\(`);
  }

  let startIdx = -1;
  for (let i = 0; i < lines.length; i++) {
    if (headerRE.test(lines[i])) { startIdx = i; break; }
  }
  if (startIdx < 0) return 0;

  let i = startIdx, depth = 0, started = false;
  while (i < lines.length) {
    const opens  = (lines[i].match(/\{/g) || []).length;
    const closes = (lines[i].match(/\}/g) || []).length;
    depth += opens - closes;
    if (opens > 0) started = true;
    i++;
    if (started && depth === 0) break;
    if (i - startIdx > 2000) break;
  }
  const endIdx = i - 1;

  const lnames = Object.keys(localMap).sort((a, b) => b.length - a.length);
  const pat = new RegExp('\\b(' + lnames.map(n => escapeRE(n)).join('|') + ')\\b', 'g');
  let count = 0;
  for (let li = startIdx; li <= endIdx; li++) {
    lines[li] = replaceOutsideStrings(lines[li], pat, m => {
      if (localMap[m]) { count++; return localMap[m]; }
      return m;
    });
  }
  return count;
}

// ── Apply full inverse to one script ─────────────────────────────────────────
function applyInverse(script, src) {
  let lines = src.split('\n');
  let total = 0;

  // Step 1: scoped inverse (formats 2+3)
  if (inverseScopedMap[script]) {
    for (const [fnSig, localMap] of Object.entries(inverseScopedMap[script])) {
      total += applyScopedInverse(lines, fnSig, localMap);
    }
  }

  let out = lines.join('\n');

  // Step 2: global inverse (format 1), string-aware
  const gMap = inverseGlobalMap[script];
  if (gMap && Object.keys(gMap).length > 0) {
    const names = Object.keys(gMap).sort((a, b) => b.length - a.length);
    const pat = new RegExp('\\b(' + names.map(n => escapeRE(n)).join('|') + ')\\b', 'g');
    out = replaceOutsideStrings(out, pat, m => {
      if (gMap[m]) { total++; return gMap[m]; }
      return m;
    });
  }

  return [out, total];
}

// ── Process all scripts ───────────────────────────────────────────────────────
let nOk = 0, nMismatch = 0, nMissingOrig = 0;
const mismatches = [];
let totalReplacements = 0;

console.log(`Applying inverse renames to ${allScripts.length} scripts → ${outDir}`);

for (const script of allScripts) {
  const workPath = path.join(scriptsDir, script + '.m');
  const origPath = path.join(origDir,    script + '.m');
  const outPath  = path.join(outDir,     script + '.m');

  if (!fs.existsSync(origPath)) { nMissingOrig++; continue; }

  const workSrc  = fs.readFileSync(workPath, 'utf8');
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
    for (const d of diffLines.slice(0, 8)) {
      console.log(`  L${d.line}`);
      console.log(`    orig    : ${d.orig}`);
      console.log(`    reversed: ${d.reversed}`);
    }
    if (diffLines.length > 8) console.log(`  ... and ${diffLines.length - 8} more`);
  }
}

console.log(`\n${'─'.repeat(50)}`);
console.log(`Inverse replacements: ${totalReplacements}`);
console.log(`OK:                   ${nOk}`);
console.log(`Mismatches:           ${nMismatch}`);
console.log(`Missing originals:    ${nMissingOrig}`);
console.log(`Reversed files in:    ${outDir}`);

process.exit(nMismatch > 0 ? 1 : 0);
