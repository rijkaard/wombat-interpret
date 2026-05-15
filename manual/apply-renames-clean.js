#!/usr/bin/env node
'use strict';
// apply-renames-clean.js
// Applies renames from a single JSON file to a scripts directory WITHOUT reading
// or writing any cumulative renames.json. Handles all 3 key formats:
//   Format 1: "script.QXXX" → name   (global: defining script + inheritors)
//   Format 2: "script.fnQ:localQ" → name  (scoped by function Q-code name)
//   Format 3: "script.funcSig.QXXX" → name  (scoped by readable/trigger funcSig)
//
// Usage: node apply-renames-clean.js --input renames.json
//                                     [--scripts-dir ./scripts]
//                                     [--symbols ./symbols.json]
//                                     [--dry-run]

const fs   = require('fs');
const path = require('path');

const argv = process.argv.slice(2);
function getArg(f, d) { const i = argv.indexOf(f); return i >= 0 ? argv[i+1] : d; }

const inputFile  = getArg('--input',       './renames.json');
const scriptsDir = getArg('--scripts-dir', './scripts');
const symbolsFile = getArg('--symbols',    './symbols.json');
const dryRun     = argv.includes('--dry-run');

for (const [label, p] of [['input', inputFile], ['scripts', scriptsDir], ['symbols', symbolsFile]]) {
  if (!fs.existsSync(p)) { console.error(`Not found (${label}): ${p}`); process.exit(1); }
}

const renames = JSON.parse(fs.readFileSync(inputFile, 'utf8'));
const { inherits: inheritMap } = JSON.parse(fs.readFileSync(symbolsFile, 'utf8'));

console.log(`Loaded ${Object.keys(renames).length} rename entries`);

function ancestors(script) {
  const chain = new Set();
  let cur = inheritMap[script];
  while (cur) { chain.add(cur); cur = inheritMap[cur]; }
  return chain;
}

function escapeRE(s) { return s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'); }

const Q_PAT = /^Q[0-9A-Z]{3}$/;
const FORMAT2_RE = /^(.+?)\.(Q[0-9A-Z]{3}):(Q[0-9A-Z]{3})$/;

const allScripts = fs.readdirSync(scriptsDir)
  .filter(f => f.endsWith('.m'))
  .map(f => path.basename(f, '.m'));

// ── Classify entries ──────────────────────────────────────────────────────────
// format1Map[script][Q] = name  (format-1 globals)
// format2Map[script][fnQ][localQ] = name  (format-2 scoped by fn Q-code)
// format3Map[script][funcSig][Q] = name  (format-3 scoped by readable/trigger name)

const format1Map = {};
const format2Map = {};
const format3Map = {};
for (const s of allScripts) format1Map[s] = {};

for (const [key, name] of Object.entries(renames)) {
  // Format 2
  const f2m = FORMAT2_RE.exec(key);
  if (f2m) {
    const [, defScript, fnQ, localQ] = f2m;
    if (!format2Map[defScript]) format2Map[defScript] = {};
    if (!format2Map[defScript][fnQ]) format2Map[defScript][fnQ] = {};
    format2Map[defScript][fnQ][localQ] = name;
    continue;
  }

  const dot = key.indexOf('.');
  if (dot < 0) {
    // Bare: apply in all scripts
    for (const s of allScripts) format1Map[s][key] = name;
    continue;
  }

  const lastDot = key.lastIndexOf('.');
  if (dot === lastDot) {
    // Format 1: "script.QXXX"
    const defScript = key.slice(0, dot);
    const qName = key.slice(dot + 1);
    if (!Q_PAT.test(qName)) continue;
    for (const s of allScripts) {
      if (s === defScript || ancestors(s).has(defScript)) {
        format1Map[s][qName] = name;
      }
    }
  } else {
    // Format 3: "script.funcSig.QXXX"
    const defScript = key.slice(0, dot);
    const rest      = key.slice(dot + 1);
    const ld2       = rest.lastIndexOf('.');
    const funcSig   = rest.slice(0, ld2);
    const localQ    = rest.slice(ld2 + 1);
    if (!Q_PAT.test(localQ)) continue;
    if (!format3Map[defScript]) format3Map[defScript] = {};
    if (!format3Map[defScript][funcSig]) format3Map[defScript][funcSig] = {};
    format3Map[defScript][funcSig][localQ] = name;
  }
}

// ── Function body finder ──────────────────────────────────────────────────────
function findBodyRange(lines, funcSig) {
  let headerRE;
  if (funcSig.startsWith('@')) {
    const inner = funcSig.slice(1);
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

// String-aware replace
function replaceOutsideStrings(src, pat, replFn) {
  const segments = src.split(/(\"[^\"]*\")/);
  return segments.map((seg, i) => i % 2 === 1 ? seg : seg.replace(pat, replFn)).join('');
}

// ── Apply all renames to one script ──────────────────────────────────────────
function applyToScript(script, src) {
  let lines = src.split('\n');
  let total = 0;

  // Step 1: Format-2 scoped (by fn Q-code name — applied while fn still has Q-code)
  const f2 = format2Map[script];
  if (f2) {
    for (const [fnQ, localMap] of Object.entries(f2)) {
      const range = findBodyRange(lines, fnQ);
      if (!range) continue;
      const lnames = Object.keys(localMap).sort((a, b) => b.length - a.length);
      const pat = new RegExp('\\b(' + lnames.map(escapeRE).join('|') + ')\\b', 'g');
      for (let li = range.start; li <= range.end; li++) {
        lines[li] = lines[li].replace(pat, m => { if (localMap[m]) { total++; return localMap[m]; } return m; });
      }
    }
  }

  // Step 2: Format-1 global (rename fn names and member vars)
  let out = lines.join('\n');
  const gMap = format1Map[script];
  if (gMap && Object.keys(gMap).length > 0) {
    const names = Object.keys(gMap).sort((a, b) => b.length - a.length);
    const pat = new RegExp('\\b(' + names.map(escapeRE).join('|') + ')\\b', 'g');
    out = replaceOutsideStrings(out, pat, m => {
      if (gMap[m]) { total++; return gMap[m]; }
      return m;
    });
  }

  // Step 3: Format-3 scoped (by readable/trigger name — applied after fn renamed)
  lines = out.split('\n');
  const f3 = format3Map[script];
  if (f3) {
    for (const [funcSig, localMap] of Object.entries(f3)) {
      const range = findBodyRange(lines, funcSig);
      if (!range) continue;
      const lnames = Object.keys(localMap).sort((a, b) => b.length - a.length);
      const pat = new RegExp('\\b(' + lnames.map(escapeRE).join('|') + ')\\b', 'g');
      for (let li = range.start; li <= range.end; li++) {
        lines[li] = replaceOutsideStrings(lines[li], pat, m => {
          if (localMap[m]) { total++; return localMap[m]; }
          return m;
        });
      }
    }
  }

  return [lines.join('\n'), total];
}

// ── Main ──────────────────────────────────────────────────────────────────────
let filesChanged = 0, totalReplacements = 0;

for (const script of allScripts) {
  const filePath = path.join(scriptsDir, script + '.m');
  const src = fs.readFileSync(filePath, 'utf8');
  const [result, n] = applyToScript(script, src);
  if (n > 0) {
    filesChanged++;
    totalReplacements += n;
    if (!dryRun) {
      fs.writeFileSync(filePath, result);
    }
  }
}

console.log(`\n${dryRun ? '[DRY RUN] ' : ''}Files changed: ${filesChanged}`);
console.log(`Total replacements: ${totalReplacements}`);
