#!/usr/bin/env node
'use strict';
// gen-preview.js — builds HTML preview of renames-2-critiqued.json for Riccardo's review.

const fs   = require('fs');
const path = require('path');

const critiqueDir  = './step-2.critique';
const proposalsFile = process.argv[2] || './renames-2-critiqued.json';
const rawFile       = './renames-2-raw.json';
const outFile       = process.argv[3] || './preview-round-2.html';
const scriptsDir    = '../../rundir/scripts.wombat';

const proposals = JSON.parse(fs.readFileSync(proposalsFile, 'utf8'));
const raw       = fs.existsSync(rawFile) ? JSON.parse(fs.readFileSync(rawFile, 'utf8')) : {};

// Build set of changed keys (proposed != raw)
const changed = new Set();
for (const [k, v] of Object.entries(proposals)) {
  if (raw[k] && raw[k] !== v) changed.add(k);
}

// Group by script
const byScript = {};
for (const [key, name] of Object.entries(proposals)) {
  const dot = key.indexOf('.');
  const script = key.slice(0, dot);
  if (!byScript[script]) byScript[script] = { fns: {}, locals: {} };
  const rest = key.slice(dot + 1);
  if (rest.includes(':')) {
    const [fnQ, localQ] = rest.split(':');
    if (!byScript[script].locals[fnQ]) byScript[script].locals[fnQ] = [];
    byScript[script].locals[fnQ].push({ q: localQ, name, key, changed: changed.has(key) });
  } else {
    byScript[script].fns[rest] = { name, key, changed: changed.has(key) };
  }
}

const scripts = Object.keys(byScript).sort();

// Read a snippet of function source from the script
const srcCache = {};
function getSnippet(scriptName, fnQ) {
  if (!srcCache[scriptName]) {
    const p = path.join(scriptsDir, scriptName + '.m');
    srcCache[scriptName] = fs.existsSync(p) ? fs.readFileSync(p, 'utf8').split('\n') : [];
  }
  const lines = srcCache[scriptName];
  // Find function declaration line
  const fnIdx = lines.findIndex(l => l.includes(`function`) && l.includes(fnQ));
  if (fnIdx < 0) return '';
  // Grab up to 12 lines
  return lines.slice(fnIdx, Math.min(fnIdx + 12, lines.length)).join('\n');
}

function esc(s) {
  return String(s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;');
}

const totalFns = Object.values(byScript).reduce((n, s) => n + Object.keys(s.fns).length, 0);
const totalLocals = Object.values(byScript).reduce((n, s) => n + Object.values(s.locals).flat().length, 0);

let html = `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Round 2 Manual Re-run — Rename Preview</title>
<style>
  body { font: 14px/1.5 'Menlo','Monaco','Consolas',monospace; background:#0d1117; color:#c9d1d9; margin:0; padding:16px; }
  h1 { color:#58a6ff; font-size:18px; margin-bottom:4px; }
  .stats { color:#8b949e; font-size:12px; margin-bottom:24px; }
  h2 { color:#e3b341; font-size:14px; margin:24px 0 4px; border-bottom:1px solid #21262d; padding-bottom:4px; }
  table { border-collapse:collapse; width:100%; margin-bottom:8px; }
  th { text-align:left; color:#8b949e; font-size:11px; padding:2px 8px; }
  td { padding:2px 8px; vertical-align:top; }
  tr:hover td { background:#161b22; }
  .qcode { color:#79c0ff; }
  .name  { color:#7ee787; font-weight:bold; }
  .role  { color:#8b949e; font-size:11px; }
  .changed { background:#2d1f00; }
  .changed .name { color:#e3b341; }
  .arrow { color:#8b949e; }
  .oldname { color:#f85149; text-decoration:line-through; }
  .snippet { color:#8b949e; font-size:11px; white-space:pre; padding:4px 8px 8px 24px; }
  .reason { color:#a5d6ff; font-size:11px; font-style:italic; }
  .badge-changed { background:#e3b34122; color:#e3b341; border-radius:3px; padding:1px 5px; font-size:10px; margin-left:6px; }
</style>
</head>
<body>
<h1>Round 2 Manual Re-run — Rename Preview</h1>
<div class="stats">${scripts.length} scripts · ${totalFns} functions · ${totalLocals} locals/params · ${changed.size} critique changes</div>
`;

for (const scriptName of scripts) {
  const { fns, locals } = byScript[scriptName];
  const fnList = Object.entries(fns).sort(([a],[b]) => a.localeCompare(b));
  html += `<h2>${esc(scriptName)}.m</h2>\n<table>\n`;
  html += `<tr><th>Q-code</th><th>Proposed name</th><th>Role / context</th></tr>\n`;

  for (const [fnQ, fn] of fnList) {
    const changedMark = fn.changed
      ? `<span class="badge-changed">changed</span> <span class="oldname">${esc(raw[fn.key] || '')}</span>`
      : '';
    html += `<tr class="${fn.changed ? 'changed' : ''}">
  <td class="qcode">${esc(fnQ)}</td>
  <td class="name">${esc(fn.name)}${changedMark}</td>
  <td class="role">function</td>
</tr>\n`;

    // snippet
    const snip = getSnippet(scriptName, fnQ);
    if (snip) html += `<tr><td></td><td colspan="2" class="snippet">${esc(snip)}</td></tr>\n`;

    // locals/params for this function
    const fnLocals = (locals[fnQ] || []).sort((a,b) => a.q.localeCompare(b.q));
    for (const loc of fnLocals) {
      const locChanged = loc.changed
        ? `<span class="badge-changed">changed</span> <span class="oldname">${esc(raw[loc.key] || '')}</span>`
        : '';
      html += `<tr class="${loc.changed ? 'changed' : ''}">
  <td class="qcode" style="padding-left:24px">${esc(fnQ)}:<b>${esc(loc.q)}</b></td>
  <td class="name">${esc(loc.name)}${locChanged}</td>
  <td class="role">local/param</td>
</tr>\n`;
    }
  }
  html += `</table>\n`;
}

html += `</body></html>\n`;
fs.writeFileSync(outFile, html);
console.log(`Wrote ${outFile} (${(fs.statSync(outFile).size/1024).toFixed(0)} KB)`);
console.log(`  ${scripts.length} scripts, ${totalFns} functions, ${totalLocals} locals/params`);
console.log(`  ${changed.size} entries changed by critique`);
