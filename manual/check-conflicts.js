#!/usr/bin/env node
'use strict';
// check-conflicts.js
// Finds function renames that collide on the same name within an inheritance chain.

const fs   = require('fs');
const path = require('path');

const renamesFile = process.argv[2] || './renames-2-critiqued.json';
const symbolsFile = process.argv[3] || '../symbols.json';

const renames = JSON.parse(fs.readFileSync(renamesFile, 'utf8'));
const { inherits: inheritMap } = JSON.parse(fs.readFileSync(symbolsFile, 'utf8'));

// ── Build ancestor sets ───────────────────────────────────────────────────────

// For each script, compute the full set of ancestor scripts (transitive).
const ancestorCache = {};
function ancestors(script) {
  if (ancestorCache[script]) return ancestorCache[script];
  const result = new Set();
  let cur = inheritMap[script];
  while (cur) {
    result.add(cur);
    cur = inheritMap[cur];
  }
  ancestorCache[script] = result;
  return result;
}

function related(a, b) {
  // a inherits from b, or b inherits from a (directly or transitively)
  return ancestors(a).has(b) || ancestors(b).has(a);
}

// ── Group function-level entries by proposed name ─────────────────────────────

const byName = {};  // name → [{ script, q, key }]
for (const [key, name] of Object.entries(renames)) {
  if (key.includes(':')) continue;  // skip locals
  const dot = key.indexOf('.');
  const script = key.slice(0, dot);
  const q      = key.slice(dot + 1);
  if (!byName[name]) byName[name] = [];
  byName[name].push({ script, q, key });
}

// ── Find conflicts ────────────────────────────────────────────────────────────

const conflicts = [];

for (const [name, entries] of Object.entries(byName)) {
  if (entries.length < 2) continue;

  // Check all pairs for inheritance overlap
  for (let i = 0; i < entries.length; i++) {
    for (let j = i + 1; j < entries.length; j++) {
      const a = entries[i];
      const b = entries[j];
      if (related(a.script, b.script)) {
        conflicts.push({ name, a, b });
      }
    }
  }
}

// ── Report ────────────────────────────────────────────────────────────────────

// Also report same-name collisions regardless of inheritance (for awareness)
const nameCollisions = Object.entries(byName).filter(([, e]) => e.length > 1);
console.log(`Total function renames: ${Object.values(byName).reduce((n, e) => n + e.length, 0)}`);
console.log(`Unique names used:      ${Object.keys(byName).length}`);
console.log(`Names used >1 time:     ${nameCollisions.length}`);
console.log(`Inheritance conflicts:  ${conflicts.length}`);

if (nameCollisions.length > 0) {
  console.log('\n── Shared names (may or may not conflict) ──────────────────────────────────');
  for (const [name, entries] of nameCollisions.sort((a, b) => a[0].localeCompare(b[0]))) {
    const conflicting = [];
    for (let i = 0; i < entries.length; i++)
      for (let j = i + 1; j < entries.length; j++)
        if (related(entries[i].script, entries[j].script))
          conflicting.push([entries[i], entries[j]]);
    const marker = conflicting.length > 0 ? ' *** CONFLICT ***' : '';
    console.log(`  "${name}"${marker}`);
    for (const e of entries) {
      const anc = [...ancestors(e.script)];
      const chain = anc.length > 0 ? ` (inherits: ${anc.join(' → ')})` : '';
      console.log(`    ${e.key}${chain}`);
    }
  }
}

if (conflicts.length > 0) {
  console.log('\n── Inheritance conflicts (ACTION REQUIRED) ─────────────────────────────────');
  for (const { name, a, b } of conflicts) {
    const aAnc = [...ancestors(a.script)];
    const bAnc = [...ancestors(b.script)];
    const aChain = aAnc.length ? ` → inherits: ${aAnc.join(' → ')}` : '';
    const bChain = bAnc.length ? ` → inherits: ${bAnc.join(' → ')}` : '';
    const rel = ancestors(a.script).has(b.script)
      ? `${a.script} inherits from ${b.script}`
      : `${b.script} inherits from ${a.script}`;
    console.log(`\n  name: "${name}"  [${rel}]`);
    console.log(`    ${a.key}${aChain}`);
    console.log(`    ${b.key}${bChain}`);
  }
} else {
  console.log('\nNo inheritance conflicts found. ✓');
}
