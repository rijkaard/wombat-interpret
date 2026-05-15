#!/usr/bin/env node
'use strict';
// gen-naming-11.js — generates naming prompts for all remaining Q-coded symbols in manual/scripts/.
// Covers: Q-named functions, Q-named params in signatures, Q-named body variable declarations.
// Source: manual/scripts/ (already has rounds 1-10b applied — readable context).
//
// Output key formats (mixed in one JSON per batch):
//   "script.QXXX"              → function name  (apply with apply-renames.js)
//   "script.funcSig.QXXX"      → local / param  (apply with apply-renames-locals.js)
//
// Apply order: locals first, then function names (so funcSig Q-codes are still findable).

const fs   = require('fs');
const path = require('path');

const argv = process.argv.slice(2);
function getArg(f, d) { const i = argv.indexOf(f); return i >= 0 ? argv[i+1] : d; }
const outDir     = getArg('--out-dir',    './step-11/prompts');
const scriptsDir = getArg('--scripts-dir', './scripts');
const builtinsFile = getArg('--builtins', '../../ouo/wombat_builtins.inc');
const batchSize  = parseInt(getArg('--batch-size', '8'), 10);

fs.mkdirSync(outDir, { recursive: true });
fs.mkdirSync(path.join(outDir, '..', 'results'), { recursive: true });

// ── Load scripts ──────────────────────────────────────────────────────────────

const scriptCache = {};
function getSource(scriptName) {
  if (!scriptCache[scriptName]) {
    const p = path.join(scriptsDir, scriptName + '.m');
    scriptCache[scriptName] = fs.existsSync(p) ? fs.readFileSync(p, 'utf8') : null;
  }
  return scriptCache[scriptName];
}

const allScriptNames = fs.readdirSync(scriptsDir)
  .filter(f => f.endsWith('.m'))
  .map(f => f.slice(0, -2))
  .sort();

// ── ENGINE API ────────────────────────────────────────────────────────────────

const typeChar = { v:'void',i:'int',s:'str',o:'obj',l:'list',c:'loc',q:'ustr',u:'any' };
const allBuiltins = [];
if (fs.existsSync(builtinsFile)) {
  const src = fs.readFileSync(builtinsFile, 'utf8');
  const seen = new Set();
  for (const m of src.matchAll(/\{\.name\s*=\s*"(\w+)".*?\.typeSig\s*=\s*"([^"]+)"/g)) {
    const name = m[1], sig = m[2];
    if (name.startsWith('TK_') || name.startsWith('opr') || seen.has(name)) continue;
    seen.add(name);
    const [ret, ...params] = sig.replace('|','').split('');
    const pStr = params.map(c => typeChar[c]||c).join(', ');
    const rStr = typeChar[ret]||ret;
    allBuiltins.push({ name, line: rStr==='void' ? `${name}(${pStr})` : `${rStr} ${name}(${pStr})` });
  }
}

// ── Scan all scripts for remaining Q-coded symbols ───────────────────────────

const Q_RE       = /\bQ[0-9A-Z]{3}\b/g;
const FN_NAME_Q  = /^\s*function\s+\w+\s+(Q[0-9A-Z]{3})\s*\(/;
const PARAM_Q    = /\(([^)]*\bQ[0-9A-Z]{3}\b[^)]*)\)/;
const BODY_DECL_Q = /^\s*(?:int|obj|string|list|loc|float)\s+(Q[0-9A-Z]{3})\b/;

// items: { key, type:'fn'|'local', script, funcSig, qcode }
const items = [];
const seen = new Set();

function addItem(key, type, script, funcSig, qcode) {
  if (seen.has(key)) return;
  seen.add(key);
  items.push({ key, type, script, funcSig, qcode });
}

for (const scriptName of allScriptNames) {
  const src = getSource(scriptName);
  if (!src) continue;
  const lines = src.split('\n');

  let currentFuncSig = null;

  for (let li = 0; li < lines.length; li++) {
    const line = lines[li];
    let m;

    // Function header — may be Q-named or already named
    if ((m = FN_NAME_Q.exec(line))) {
      currentFuncSig = m[1]; // Q-code is the function name
      addItem(`${scriptName}.${m[1]}`, 'fn', scriptName, null, m[1]);
      // Also scan params in this line
      const paramMatch = PARAM_Q.exec(line);
      if (paramMatch) {
        for (const qm of paramMatch[1].matchAll(/\b(Q[0-9A-Z]{3})\b/g)) {
          addItem(`${scriptName}.${currentFuncSig}.${qm[1]}`, 'local', scriptName, currentFuncSig, qm[1]);
        }
      }
    } else if (/^\s*function\s+\w+\s+(\w+)\s*\(/.test(line)) {
      // Named function header — track funcSig for body vars
      const fm = /^\s*function\s+\w+\s+(\w+)\s*\(/.exec(line);
      currentFuncSig = fm[1];
      // Scan params for Q-codes
      const paramMatch = PARAM_Q.exec(line);
      if (paramMatch) {
        for (const qm of paramMatch[1].matchAll(/\b(Q[0-9A-Z]{3})\b/g)) {
          addItem(`${scriptName}.${currentFuncSig}.${qm[1]}`, 'local', scriptName, currentFuncSig, qm[1]);
        }
      }
    } else if (/^\s*@/.test(line)) {
      // Trigger header
      const tm = /^\s*(@\S+)/.exec(line);
      if (tm) currentFuncSig = tm[1];
    }

    // Body variable declarations
    if (currentFuncSig && (m = BODY_DECL_Q.exec(line))) {
      addItem(`${scriptName}.${currentFuncSig}.${m[1]}`, 'local', scriptName, currentFuncSig, m[1]);
    }
  }
}

console.log(`Found ${items.length} unique Q-coded symbols`);
console.log(`  Functions: ${items.filter(i=>i.type==='fn').length}`);
console.log(`  Locals/params: ${items.filter(i=>i.type==='local').length}`);

// ── Find function body for context ────────────────────────────────────────────

function getFunctionBody(scriptName, funcSig) {
  const src = getSource(scriptName);
  if (!src) return null;
  const lines = src.split('\n');

  let headerRE;
  if (funcSig.startsWith('@')) {
    const inner = funcSig.slice(1).replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
    headerRE = new RegExp(`^\\s*@${inner}\\b`);
  } else {
    const escaped = funcSig.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
    headerRE = new RegExp(`\\bfunction\\b[^{;]*\\b${escaped}\\s*\\(`);
  }

  let start = -1;
  for (let i = 0; i < lines.length; i++) {
    if (headerRE.test(lines[i])) { start = i; break; }
  }
  if (start < 0) return null;

  // Find matching closing brace
  let depth = 0, end = start;
  for (let i = start; i < lines.length; i++) {
    for (const ch of lines[i]) {
      if (ch === '{') depth++;
      else if (ch === '}') { depth--; if (depth === 0) { end = i; break; } }
    }
    if (depth === 0 && end > start) break;
  }
  return lines.slice(start, end + 1).join('\n');
}

// ── Group items into batches (by script for locality) ─────────────────────────

// Sort by script then type (fns first within a script)
items.sort((a, b) => {
  if (a.script !== b.script) return a.script.localeCompare(b.script);
  if (a.type !== b.type) return a.type === 'fn' ? -1 : 1;
  return a.qcode.localeCompare(b.qcode);
});

const batches = [];
for (let i = 0; i < items.length; i += batchSize) {
  batches.push(items.slice(i, i + batchSize));
}
console.log(`Generated ${batches.length} batches of up to ${batchSize}`);

// ── Build filtered ENGINE API ─────────────────────────────────────────────────

function buildEngineApi(scriptNames) {
  const called = new Set();
  for (const s of scriptNames) {
    const src = getSource(s) || '';
    for (const b of allBuiltins) {
      if (src.includes(b.name + '(')) called.add(b.name);
    }
  }
  return allBuiltins.filter(b => called.has(b.name)).map(b => b.line).join('\n');
}

// ── Prompt preamble ───────────────────────────────────────────────────────────

const PREAMBLE = `You are naming obfuscated Wombat script symbols for a 1998 Ultima Online shard.
Q-codes (Q4P5, Q4NO, etc.) are OSI-internal identifiers. Replace them with concise snake_case names.

RULES:
- ALL names must be snake_case (never camelCase)
- Function names: verb_noun format describing what it DOES (e.g. get_owner, collect_metals)
- Locals/params: name what the variable HOLDS or REPRESENTS (e.g. target, count, metal_type)
- Loop counters: prefer i, j, idx when context makes it obvious
- Prefer short names — "count" over "item_count" when unambiguous
- Don't repeat the script name unless necessary
- Only name the Q-codes listed in TASK — do not rename already-resolved identifiers

OUTPUT: a single JSON object. Key formats:
  "script.QXXX"              → function name
  "script.funcSig.QXXX"      → local variable or parameter

Example:
{
  "alchemy.Q4DY": "brew_potion",
  "alchemy.Q4DY.Q4Q1": "potion_strength",
  "alchemy.mix_reagents.Q4XN": "keg"
}

`;

// ── Write prompt files ────────────────────────────────────────────────────────

for (let bi = 0; bi < batches.length; bi++) {
  const batch = batches[bi];
  const batchNum = String(bi + 1).padStart(3, '0');

  const scriptsInBatch = [...new Set(batch.map(i => i.script))];
  const engineApi = buildEngineApi(scriptsInBatch);

  let prompt = PREAMBLE;
  if (engineApi) prompt += `ENGINE API (built-ins, for context):\n${engineApi}\n\n`;

  // Group by script for readability
  const byScript = {};
  for (const item of batch) {
    if (!byScript[item.script]) byScript[item.script] = [];
    byScript[item.script].push(item);
  }

  prompt += `TASK — name the following Q-coded symbols:\n\n`;

  for (const [scriptName, sitems] of Object.entries(byScript)) {
    // Collect unique functions needed
    const funcsNeeded = new Set();
    for (const item of sitems) {
      if (item.type === 'fn') funcsNeeded.add(item.qcode);
      else if (item.funcSig) funcsNeeded.add(item.funcSig);
    }

    for (const funcSig of funcsNeeded) {
      const body = getFunctionBody(scriptName, funcSig);
      const label = funcSig.startsWith('Q') ? `${scriptName}.${funcSig} (Q-named function)` : `${scriptName} — ${funcSig}`;
      prompt += `--- ${label} ---\n`;
      if (body) prompt += body + '\n';
      else prompt += '(body not found)\n';
      prompt += '\n';
    }

    prompt += `Symbols to name in ${scriptName}:\n`;
    for (const item of sitems) {
      prompt += `  "${item.key}"\n`;
    }
    prompt += '\n';
  }

  prompt += `Output only the JSON object with the keys listed above.\n`;

  fs.writeFileSync(path.join(outDir, `batch-${batchNum}.txt`), prompt);
}

console.log(`Wrote ${batches.length} prompts to ${outDir}`);
