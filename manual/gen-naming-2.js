#!/usr/bin/env node
'use strict';
// gen-naming-2.js — generates naming prompt files for manual step-2 re-run.
// Reads targets from renames-2.json; uses rundir/scripts.wombat/ as source.
// Usage: node gen-naming-2.js [--out-dir ./step-2.naming/prompts] [--batch-size 8]

const fs   = require('fs');
const path = require('path');

const argv = process.argv.slice(2);
function getArg(f, d) { const i = argv.indexOf(f); return i >= 0 ? argv[i+1] : d; }
const outDir       = getArg('--out-dir', './step-2.naming/prompts');
const batchSize    = parseInt(getArg('--batch-size', '8'), 10);
const builtinsFile = getArg('--builtins', '../../ouo/wombat_builtins.inc');
const symbolsFile  = getArg('--symbols', '../symbols.json');
const renamesFile  = getArg('--renames', './renames-2.json');
const scriptsDir   = getArg('--scripts-dir', '../../rundir/scripts.wombat');
const batchesOut   = getArg('--batches', '/tmp/round2manual_batches.json');

fs.mkdirSync(outDir, { recursive: true });

// ── Load data ─────────────────────────────────────────────────────────────────

const { inherits: inheritMap } = JSON.parse(fs.readFileSync(symbolsFile, 'utf8'));
const renames = JSON.parse(fs.readFileSync(renamesFile, 'utf8'));

// Separate function-level keys from local/param keys
const allKeys = Object.keys(renames);
const fnKeys   = allKeys.filter(k => !k.includes(':'));
const localKeys = allKeys.filter(k => k.includes(':'));

// Build per-function local/param map: fnKey -> [{ q, role }]
const fnLocals = {};
for (const k of fnKeys) fnLocals[k] = [];
for (const k of localKeys) {
  const [script, rest] = k.split('.');
  const [fnQ, localQ]  = rest.split(':');
  const fnKey = `${script}.${fnQ}`;
  if (fnLocals[fnKey]) fnLocals[fnKey].push({ q: localQ, key: k });
}

// Build ordered function list (grouped by script)
const byScript = {};
for (const k of fnKeys) {
  const script = k.split('.')[0];
  if (!byScript[script]) byScript[script] = [];
  byScript[script].push(k);
}
const orderedFns = [];
for (const group of Object.values(byScript)) {
  for (const k of group) orderedFns.push(k);
}
console.log(`Loaded ${fnKeys.length} target functions across ${Object.keys(byScript).length} scripts`);

// ── Build ENGINE API (filtered to called built-ins) ───────────────────────────

const typeChar = { v: 'void', i: 'int', s: 'str', o: 'obj', l: 'list', c: 'loc', q: 'ustr', u: 'any' };
const allBuiltins = [];
if (fs.existsSync(builtinsFile)) {
  const src = fs.readFileSync(builtinsFile, 'utf8');
  const seen = new Set();
  for (const m of src.matchAll(/\{\.name\s*=\s*"(\w+)".*?\.typeSig\s*=\s*"([^"]+)"/g)) {
    const name = m[1], sig = m[2];
    if (name.startsWith('TK_') || name.startsWith('opr') || seen.has(name)) continue;
    seen.add(name);
    const [ret, ...params] = sig.replace('|', '').split('');
    const pStr = params.map(c => typeChar[c] || c).join(', ');
    const rStr = typeChar[ret] || ret;
    allBuiltins.push({ name, line: rStr === 'void' ? `${name}(${pStr})` : `${rStr} ${name}(${pStr})` });
  }
}

// ── Script source cache ────────────────────────────────────────────────────────

const scriptCache = {};
function getSource(scriptName) {
  if (!scriptCache[scriptName]) {
    const p = path.join(scriptsDir, scriptName + '.m');
    scriptCache[scriptName] = fs.existsSync(p) ? fs.readFileSync(p, 'utf8') : '(not found)';
  }
  return scriptCache[scriptName];
}

// ── Scan call sites ───────────────────────────────────────────────────────────

const fnQCodes = new Set(fnKeys.map(k => k.split('.')[1]));
const MAX_CALL_SITES = 5;
const CONTEXT_LINES = 8;
const callSiteMap = {};
for (const q of fnQCodes) callSiteMap[q] = [];

const allScriptFiles = fs.readdirSync(scriptsDir).filter(f => f.endsWith('.m')).sort();
const Q_CALL_RE = /\b(Q[0-9A-Z]{3})\s*\(/g;

process.stdout.write('Scanning call sites');
for (const file of allScriptFiles) {
  const scriptName = path.basename(file, '.m');
  const src = getSource(scriptName);
  const lines = src.split('\n');
  Q_CALL_RE.lastIndex = 0;
  let m;
  while ((m = Q_CALL_RE.exec(src)) !== null) {
    const q = m[1];
    if (!fnQCodes.has(q)) continue;
    const sites = callSiteMap[q];
    if (sites.length >= MAX_CALL_SITES) continue;
    const before = src.slice(0, m.index);
    const lineIdx = (before.match(/\n/g) || []).length;
    const from = Math.max(0, lineIdx - CONTEXT_LINES);
    const to   = Math.min(lines.length - 1, lineIdx + CONTEXT_LINES);
    sites.push({
      script: scriptName,
      line: lineIdx + 1,
      snippet: lines.slice(from, to + 1).map((l, i) => {
        const ln = from + i + 1;
        return `${ln === lineIdx + 1 ? '→' : ' '} ${String(ln).padStart(3)}: ${l}`;
      }).join('\n'),
    });
  }
}
process.stdout.write(' done.\n');

// ── Build batches ─────────────────────────────────────────────────────────────

const batches = [];
for (let i = 0; i < orderedFns.length; i += batchSize) {
  batches.push(orderedFns.slice(i, i + batchSize));
}

const batchManifest = batches.map(b => b.map(k => {
  const [script, fnQ] = k.split('.');
  return { key: k, script, fnQ };
}));
fs.writeFileSync(batchesOut, JSON.stringify(batchManifest, null, 2));
console.log(`Built ${batches.length} batches of up to ${batchSize} functions`);

// ── Generate prompt files ─────────────────────────────────────────────────────

const SYSTEM_PREAMBLE_BASE = `You are naming obfuscated Wombat script functions for a 1998 Ultima Online shard.
Q-codes (Q4P5, Q4NO, etc.) are OSI-internal identifiers. Replace them with concise snake_case names.

RULES:
- ALL names must be snake_case (never camelCase)
- Functions: use verb_noun format describing what the function DOES (e.g. get_owner, collect_metals_from_container)
- Params/locals: short but clear within the function's context (e.g. item, count, target_mobile, i)
- Don't repeat the script name in the name unless necessary for clarity
- Be concise — prefer "count" over "item_count" when context is unambiguous
- Only suggest names for the Q-codes listed in the OUTPUT section

OUTPUT: a single JSON object mapping export keys to snake_case names. Example:
{
  "alchemy.Q4P5": "brew_potion",
  "alchemy.Q4P5:Q4NO": "potion_keg",
  "alchemy.Q4P5:Q47F": "backpack"
}

Keys:
  "script.Q"          → function or member
  "script.fnQ:localQ" → param or local within that function's body

`;

for (let bi = 0; bi < batches.length; bi++) {
  const batch = batches[bi];
  const batchNum = String(bi + 1).padStart(3, '0');

  // Collect unique scripts in this batch
  const scriptsInBatch = [...new Set(batch.map(k => k.split('.')[0]))];

  // Build filtered ENGINE API for this batch (only called built-ins)
  const calledBuiltins = new Set();
  for (const scriptName of scriptsInBatch) {
    const src = getSource(scriptName);
    for (const b of allBuiltins) {
      if (src.includes(b.name + '(')) calledBuiltins.add(b.name);
    }
  }
  const engineApi = allBuiltins
    .filter(b => calledBuiltins.has(b.name))
    .map(b => b.line)
    .join('\n');

  let body = '';

  for (const scriptName of scriptsInBatch) {
    const scriptFns = batch.filter(k => k.split('.')[0] === scriptName);
    const parentChain = [];
    let cur = inheritMap[scriptName];
    while (cur) { parentChain.push(cur); cur = inheritMap[cur]; }

    body += `\n=== SCRIPT: ${scriptName}.m ===\n`;
    if (parentChain.length > 0) body += `Inherits: ${parentChain.join(' → ')}\n`;

    // Q-codes to name in this batch for this script
    body += '\nQ-CODES TO NAME:\n';
    for (const fnKey of scriptFns) {
      const fnQ = fnKey.split('.')[1];
      body += `  ${fnKey}  [function]\n`;
      for (const loc of fnLocals[fnKey] || []) {
        body += `  ${loc.key}  [local/param]\n`;
      }
    }

    body += `\n--- FULL SOURCE: ${scriptName}.m ---\n`;
    body += getSource(scriptName);
    body += '\n';

    // Call sites for each function in this batch
    for (const fnKey of scriptFns) {
      const fnQ = fnKey.split('.')[1];
      const sites = callSiteMap[fnQ];
      if (sites && sites.length > 0) {
        body += `\n--- CALL SITES: ${fnQ} (${sites.length} shown) ---\n`;
        for (const site of sites) {
          body += `[${site.script}.m line ${site.line}]\n${site.snippet}\n\n`;
        }
      }
    }
  }

  const prompt = SYSTEM_PREAMBLE_BASE + `ENGINE API (built-in functions):\n${engineApi}\n` + body;
  fs.writeFileSync(path.join(outDir, `batch-${batchNum}.txt`), prompt);
}

console.log(`Wrote ${batches.length} prompt files to ${outDir}`);
console.log(`Batch manifest saved to ${batchesOut}`);
console.log(`\nNext: run naming agents`);
console.log(`  bash run-naming.sh [concurrency]`);
