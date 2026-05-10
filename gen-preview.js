#!/usr/bin/env node
'use strict';
// gen-preview.js — generates preview-round1.html from agent proposals + call site context
// Usage: node gen-preview.js

const fs = require('fs');
const path = require('path');

function escHtml(s) {
  return (s || '').replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;');
}

// ── Data ──────────────────────────────────────────────────────────────────────

const entries = [
  {
    qualified: 'add_door_to_key.Q45B',
    script: 'add_door_to_key',
    source: `function int Q45B(obj Q4MZ, obj key) {
\tlist Q5Z5;
\tint Q51N = getObjType(key);
\tswitch(Q51N) {
\tcase 0x100E
\tcase 0x100F
\tcase 0x1010
\tcase 0x1012
\tcase 0x1013
\t\tbreak;
\tdefault
\t\tbark(key, "Honestly, I'm not a key.");
\t\treturn(0x00);
\t\tbreak;
\t}
\tif (hasObjVar(key, "whatIUnlock")) {
\t\tgetObjListVar(Q5Z5, key, "whatIUnlock");
\t}
\tappendToList(Q5Z5, Q4MZ);
\tsetObjVar(key, "whatIUnlock", Q5Z5);
\treturn(0x01);
}`,
    renames: {"Q45B":"add_door_to_key","Q4MZ":"door","Q5Z5":"unlock_list","Q51N":"key_item_type"},
  },
  {
    qualified: 'add_door_to_key.Q51O',
    script: 'add_door_to_key',
    source: `function int Q51O(obj key, obj Q4MZ) {
\tif (!hasObjVar(key, "whatIUnlock")) {
\t\treturn(0x00);
\t}
\tlist Q665;
\tgetObjListVar(Q665, key, "whatIUnlock");
\tif (isInList(Q665, Q4MZ)) {
\t\treturn(0x01);
\t}
\treturn(0x00);
}`,
    renames: {"Q51O":"isInKeyList","Q4MZ":"door","Q665":"unlockedDoors"},
  },
  {
    qualified: 'add_door_to_key.Q51Q',
    script: 'add_door_to_key',
    source: `function int Q51Q(obj key, obj Q4MZ) {
\tif (!hasObjVar(Q4MZ, "isLocked")) {
\t\tint one = getObjVar(Q4MZ, "lockLevel");
\t\tsetObjVar(Q4MZ, "isLocked", one);
\t\treturn(0x01);
\t}
\tremoveObjVar(Q4MZ, "isLocked");
\treturn(0x00);
}`,
    renames: {"Q51Q":"toggleLock","Q4MZ":"door"},
  },
  {
    qualified: 'alchemy.Q50N',
    script: 'alchemy',
    source: `function int Q50N(string Q4B8) {
\tif ((Q4B8 == "a") || (Q4B8 == "A") || (Q4B8 == "e") || (Q4B8 == "E") || (Q4B8 == "i") || (Q4B8 == "I") || (Q4B8 == "o") || (Q4B8 == "O") || (Q4B8 == "u") || (Q4B8 == "U")) {
\t\treturn(0x01);
\t}
\treturn(0x00);
}`,
    renames: {"Q50N":"isVowel","Q4B8":"character"},
  },
  {
    qualified: 'alchemy.Q5VP',
    script: 'alchemy',
    source: `function void Q5VP() {
\tint Q5L0 = Q5JY[0x00];
\tif (Q5L0 > getGeneric(Q4FQ, Q5LP)) {
\t\tsystemMessage(Q4FQ, "You ran out of " + getNameByType(Q5LP) + ".");
\t\tQ4FQ = NULL();
\t\treturn();
\t}
\tdestroyGeneric(Q4FQ, Q5LP, Q5L0);
\tactionBark(Q4FQ, 0x22, "*You start grinding some " + getNameByType(Q5LP) + " in the mortar.*", "*" + getName(Q4FQ) + " starts grinding some " + getNameByType(Q5LP) + " in a mortar.*");
\tsfx(getLocation(Q4FQ), 0x0242, 0x00);
\tshortCallback(this, 0x0B, 0x5A);
\treturn();
}`,
    renames: {"Q5VP":"consumeReagentAndStartGrinding","Q5L0":"requiredAmount"},
  },
  {
    qualified: 'animlore.Q557',
    script: 'animlore',
    source: `function void Q557(string Q4Y5, list Q4YF) {
\tint count;
\tint Q5EJ = numInList(Q4YF);
\tfor (count = 0x00; count < Q5EJ; count++) {
\t\tstring Q5ZE = Q4YF[count];
\t\tif (count == (Q5EJ - 0x01)) {
\t\t\tQ4Y5 = Q4Y5 + Q5ZE;
\t\t}
\t\tif (count == (Q5EJ - 0x02)) {
\t\t\tQ4Y5 = Q4Y5 + Q5ZE + " and ";
\t\t}
\t\tif (count < (Q5EJ - 0x02)) {
\t\t\tQ4Y5 = Q4Y5 + Q5ZE + ", ";
\t\t}
\t}
\treturn();
}`,
    renames: {"Q557":"appendListAsNaturalSentence","Q4Y5":"output","Q4YF":"items","Q5EJ":"itemCount","Q5ZE":"currentItem"},
  },
  {
    qualified: 'badmessage.Q42L',
    script: 'badmessage',
    source: `function void Q42L(obj it) {
\tif (hasObjVar(it, "badPerson")) {
\t\tremoveObjVar(it, "badPerson");
\t}
\tdetachScript(it, "badmessage");
\treturn();
}`,
    renames: {"Q42L":"clearBadPersonFlag"},
  },
  {
    qualified: 'beggingpathfind.Q4IX',
    script: 'beggingpathfind',
    source: `function void Q4IX(obj beggar, obj victim) {
\tremoveObjVar(this, "beggingVictim");
\tremoveObjVar(this, "beggingBeggar");
\tint Q45Y = getMoney(victim) / 0x0A;
\tif (Q45Y > 0x0A) {
\t\tQ45Y = 0x0A;
\t}
\tif (!getCompileFlag(0x01)) {
\t\tQ45Y = Q45Y + (getNotoriety(beggar) / 0x0A);
\t} else {
\t\tint mod = Q45Y + getAdjKarma(beggar) / 0x07D0;
\t\tQ45Y = Q45Y + mod;
\t}
\tif (Q45Y < 0x01) {
\t\tbark(victim, "Thou dost not look trustworthy... no gold for thee today!");
\t\treturn();
\t}
\tif (Q45Y > getMoney(victim)) {
\t\tbark(victim, "I have not enough money to give thee any!");
\t\treturn();
\t}
\tobj Q606 = transferGenericToContainer(this, victim, 0x0EED, Q45Y);
\tif (Q606 == NULL()) {
\t\tbark(victim, "I have not enough money to give thee any!");
\t\treturn();
\t}
\tobj Q4Q1 = giveItem(beggar, Q606);
\tif (Q4Q1 == NULL()) {
\t\tbark(victim, "I have not enough money to give thee any!");
\t\treturn();
\t}
\tstring Q496 = "Here, have ");
\tstring Q463 = Q45Y;
\tconcat(Q496, Q463);
\tconcat(Q496, " gold coin");
\tif (Q45Y > 0x01) {
\t\tconcat(Q496, "s.");
\t} else {
\t\tconcat(Q496, ".");
\t}
\ttoUpper(Q496, 0x00, 0x01);
\tbark(beggar, Q496);
\tif (Q4Q1 == NULL()) {
\t\tint bar = teleport(Q606, getLocation(beggar));
\t}
\tdetachScript(this, "beggingpathfind");
\treturn();
}`,
    renames: {"Q4IX":"giveBeggingGold","Q45Y":"goldAmount","Q606":"transferredGoldItem","Q4Q1":"givenItem","Q496":"barkMessage","Q463":"goldAmountStr"},
  },
  {
    qualified: 'birdi.Q4IY',
    script: 'birdi',
    source: `function void Q4IY(obj user, obj usedon) {
\tint Q4NC;
\tloc Q4VS = getLocation(user);
\tloc there = getLocation(usedon);
\tfaceHere(user, getDirectionInternal(Q4VS, there));
\tif (hasObjVar(this, "magicItemModifier")) {
\t\tint Q52W = getObjVar(this, "magicItemModifier");
\t\tQ4NC = 0x06 * Q52W;
\t} else {
\t\tQ4NC = 0x01 + (0x05 * (getSkillLevel(user, 0x19)));
\t}
\tsfx(there, 0x01E9, 0x00);
\topenGump(usedon, 0x1392);
\tattachScript(usedon, "rembirdi");
\tcallback(usedon, Q4NC, 0x2B);
\tint Q47S = getObjType(this);
\tcallback(this, 0x00, 0x48);
\treturn();
}`,
    renames: {"Q4IY":"useOnTarget","Q4NC":"delayTicks","Q4VS":"userLoc","Q52W":"magicModifier","Q47S":"itemType"},
  },
  {
    qualified: 'blackgate.Q4DI',
    script: 'blackgate',
    source: `function void Q4DI(obj gate) {
\tdoLocAnimation(getLocation(gate), 0x1FCB, 0x09, 0x20, 0x01, 0x00);
\tsetType(gate, 0x01);
\tQ66A = 0x00;
\treturn();
}`,
    renames: {"Q4DI":"closeGate"},
  },
];

// ── Call-site extraction ──────────────────────────────────────────────────────

const CONTEXT = 10;
const scriptsDir = './scripts';
const scriptFiles = fs.readdirSync(scriptsDir).filter(f => f.endsWith('.m'));
const qNames = entries.map(e => e.qualified.split('.')[1]);

const callSites = {};
for (const q of qNames) callSites[q] = [];

for (const file of scriptFiles) {
  const scriptName = path.basename(file, '.m');
  const src = fs.readFileSync(path.join(scriptsDir, file), 'utf8');
  const lines = src.split('\n');
  for (const q of qNames) {
    const re = new RegExp('\\b' + q + '\\s*\\(');
    for (let i = 0; i < lines.length; i++) {
      if (re.test(lines[i])) {
        const from = Math.max(0, i - CONTEXT);
        const to = Math.min(lines.length - 1, i + CONTEXT);
        callSites[q].push({
          script: scriptName,
          line: i + 1,
          lines: lines.slice(from, to + 1),
          startLine: from + 1,
          hitOffset: i - from,
        });
      }
    }
  }
}

// ── HTML rendering ────────────────────────────────────────────────────────────

function renderCallSites(q) {
  const sites = callSites[q];
  if (!sites || sites.length === 0) return '';

  const blocks = sites.map((site, si) => {
    const numbered = site.lines.map((line, li) => {
      const lineNo = site.startLine + li;
      const isHit = li === site.hitOffset;
      const cls = isHit ? ' class="hit-line"' : '';
      return `<span${cls}><span class="ln">${String(lineNo).padStart(4)}</span>  ${escHtml(line)}</span>`;
    }).join('\n');

    return `
<details class="callsite-block">
  <summary><span class="cs-script">${escHtml(site.script)}.m</span> <span class="cs-line">line ${site.line}</span></summary>
  <div class="cs-scroll"><pre class="cs-pre">${numbered}</pre></div>
</details>`;
  }).join('\n');

  return `
<div class="callsites-section">
  <div class="callsites-header">Called from <span class="cs-count">${sites.length}</span> location${sites.length !== 1 ? 's' : ''}</div>
  ${blocks}
</div>`;
}

function renderEntry(entry, idx) {
  const q = entry.qualified.split('.')[1];
  const renameRows = Object.entries(entry.renames).map(([qn, proposed]) => {
    const isFn = qn === q;
    const uid = `rename_${idx}_${qn}`;
    return `<tr class="${isFn ? 'row-fn' : 'row-var'}" id="row-${uid}">
      <td class="col-exclude">
        <input type="checkbox" class="exclude-cb" id="excl-${uid}"
          data-q="${escHtml(qn)}"
          title="Exclude from export"
          onchange="onExcludeChange(this)"
        />
      </td>
      <td class="col-q"><code>${escHtml(qn)}</code></td>
      <td class="col-arrow">→</td>
      <td class="col-proposed"><code class="proposed">${escHtml(proposed)}</code></td>
      <td class="col-custom">
        <input type="text" class="custom-input" id="${uid}"
          data-q="${escHtml(qn)}"
          data-proposed="${escHtml(proposed)}"
          placeholder="override…"
          oninput="onCustomInput(this)"
        />
      </td>
      <td class="col-kind">${isFn ? '<span class="tag tag-fn">function</span>' : '<span class="tag tag-var">variable</span>'}</td>
    </tr>`;
  }).join('\n');

  return `
<section class="entry" id="entry-${idx}">
  <div class="entry-header">
    <span class="entry-num">#${idx + 1}</span>
    <span class="entry-script">${escHtml(entry.script)}.m</span>
    <span class="entry-qname"><code>${escHtml(q)}</code></span>
    <span class="entry-arrow">→</span>
    <span class="entry-proposed"><strong>${escHtml(Object.values(entry.renames)[0])}</strong></span>
  </div>

  <details class="src-block">
    <summary>Source</summary>
    <div class="code-scroll"><pre class="src-pre">${escHtml(entry.source)}</pre></div>
  </details>

  ${renderCallSites(q)}

  <div class="table-scroll">
  <table class="renames-table">
    <thead>
      <tr>
        <th class="col-exclude" title="Exclude from export">✕</th>
        <th>Q-name</th><th></th>
        <th>Proposed</th>
        <th>Override</th>
        <th>Kind</th>
      </tr>
    </thead>
    <tbody>
      ${renameRows}
    </tbody>
  </table>
  </div>
</section>`;
}

const sections = entries.map((e, i) => renderEntry(e, i)).join('\n');

const allRenames = {};
for (const e of entries) Object.assign(allRenames, e.renames);
const defaultRenamesJson = JSON.stringify(allRenames, null, 2);

const html = `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Wombat — Round 1 Preview (10 functions)</title>
<style>
* { box-sizing: border-box; margin: 0; padding: 0; }
body { font-family: system-ui, sans-serif; font-size: 14px; background: #f0f2f5; color: #222; }

/* ── Header ── */
header { background: #1a1a2e; color: #eee; padding: 0.9rem 2rem; position: sticky; top: 0; z-index: 10; display: flex; align-items: center; gap: 1.5rem; }
header h1 { font-size: 1.05rem; white-space: nowrap; }
.hdr-sub { font-size: 0.8rem; color: #999; white-space: nowrap; }
.hdr-actions { margin-left: auto; display: flex; gap: 0.5rem; }
button { cursor: pointer; padding: 0.4rem 0.9rem; border: none; border-radius: 4px; font-size: 0.82rem; }
.btn-primary { background: #4a9eff; color: #fff; }
.btn-secondary { background: #555; color: #eee; }

/* ── Entry card ── */
main { max-width: 960px; margin: 0 auto; padding: 1.5rem 1rem; }
/* overflow:clip clips visually (keeps border-radius) without blocking scroll in children */
.entry { background: #fff; border-radius: 8px; margin-bottom: 1.8rem; box-shadow: 0 1px 4px rgba(0,0,0,.1); overflow: clip; }
.entry-header { padding: 0.8rem 1.2rem; background: #f8f9ff; border-bottom: 1px solid #e8e8ef; display: flex; align-items: center; gap: 0.6rem; flex-wrap: wrap; }
.entry-num { font-size: 0.72rem; background: #e0e7ff; color: #3730a3; padding: 0.15rem 0.45rem; border-radius: 3px; font-weight: bold; }
.entry-script { font-family: monospace; font-size: 0.82rem; color: #666; }
.entry-qname code { font-family: monospace; font-size: 0.92rem; color: #c00; font-weight: bold; }
.entry-arrow { color: #bbb; }
.entry-proposed strong { font-family: monospace; font-size: 0.92rem; color: #16a34a; }

/* ── Source block ── */
.src-block { }
.src-block > summary,
.callsite-block > summary { padding: 0.45rem 1.2rem; cursor: pointer; font-size: 0.78rem; color: #4a9eff; background: #fafbff; border-bottom: 1px solid #eee; user-select: none; display: flex; align-items: center; gap: 0.5rem; }
.src-block > summary:hover,
.callsite-block > summary:hover { background: #f0f5ff; }
/* Scroll wrapper: lets pre expand naturally while the div scrolls */
.code-scroll { overflow-x: auto; -webkit-overflow-scrolling: touch; border-bottom: 1px solid #2a2a3e; }
.src-pre { padding: 0.9rem 1.2rem; font-family: 'Courier New', monospace; font-size: 12px; line-height: 1.55; background: #1e1e2e; color: #cdd6f4; white-space: pre; tab-size: 4; min-width: max-content; }
.cs-scroll { overflow-x: auto; -webkit-overflow-scrolling: touch; border-bottom: 1px solid #2a2a3a; }
.cs-pre { padding: 0.7rem 1.2rem 0.7rem 2rem; font-family: 'Courier New', monospace; font-size: 11.5px; line-height: 1.5; background: #1a1a26; color: #cdd6f4; white-space: pre; tab-size: 4; display: flex; flex-direction: column; min-width: max-content; }

/* ── Call sites ── */
.callsites-section { border-bottom: 1px solid #eee; }
.callsites-header { padding: 0.5rem 1.2rem; font-size: 0.8rem; color: #555; background: #fffdf0; border-bottom: 1px solid #f0ebe0; }
.callsites-header .cs-count { font-weight: bold; color: #b45309; }
.callsite-block > summary { background: #fffdf5; border-bottom: 1px solid #f0ece0; padding-left: 2rem; }
.callsite-block > summary:hover { background: #fff8e8; }
.callsite-block:last-child > summary { border-bottom: none; }
.callsite-block[open] > summary { border-bottom: 1px solid #f0ece0; }
.cs-script { font-family: monospace; font-size: 0.82rem; color: #92400e; }
.cs-line { font-size: 0.75rem; color: #aaa; }
.cs-pre span { display: block; }
.cs-pre .hit-line { background: #3a3000; color: #fde68a; border-left: 3px solid #f59e0b; padding-left: 4px; margin-left: -7px; }
.ln { color: #555; display: inline-block; width: 3ch; margin-right: 0.5rem; text-align: right; user-select: none; font-size: 10px; }
.hit-line .ln { color: #d97706; }

/* ── Renames table ── */
.table-scroll { overflow-x: auto; -webkit-overflow-scrolling: touch; }
.renames-table { width: 100%; border-collapse: collapse; min-width: 460px; }
.renames-table th { font-size: 0.72rem; color: #888; font-weight: 600; padding: 0.4rem 1rem; text-align: left; border-bottom: 1px solid #f0f0f0; background: #fafafa; }
.renames-table td { padding: 0.42rem 1rem; border-bottom: 1px solid #f5f5f5; vertical-align: middle; }
.renames-table tr:last-child td { border-bottom: none; }
.row-fn { background: #fefff5; }
.col-q code { font-family: monospace; font-size: 0.83rem; color: #c00; }
.col-arrow { color: #bbb; width: 16px; }
.col-proposed code.proposed { font-family: monospace; font-size: 0.85rem; color: #166534; }
.col-custom { min-width: 160px; }
.custom-input { padding: 0.25rem 0.45rem; border: 1px solid #ddd; border-radius: 4px; font-family: monospace; font-size: 0.82rem; width: 100%; color: #1d4ed8; }
.custom-input.has-value { border-color: #3b82f6; background: #eff6ff; }
.tag { font-size: 0.68rem; padding: 0.1rem 0.38rem; border-radius: 3px; font-weight: bold; text-transform: uppercase; }
.tag-fn { background: #dbeafe; color: #1e40af; }
.tag-var { background: #f3f4f6; color: #6b7280; }
.col-exclude { width: 28px; text-align: center; color: #bbb; font-size: 0.7rem; }
.exclude-cb { cursor: pointer; width: 14px; height: 14px; accent-color: #e05; }
tr.excluded { opacity: 0.35; }
tr.excluded td { text-decoration: line-through; }
tr.excluded .exclude-cb { opacity: 1; }
tr.excluded .custom-input { text-decoration: none; }

/* ── Responsive header ── */
@media (max-width: 640px) {
  header { padding: 0.5rem 0.9rem; gap: 0.5rem; flex-wrap: wrap; }
  header h1 { font-size: 0.88rem; }
  .hdr-sub { font-size: 0.72rem; }
  .hdr-actions { margin-left: 0; width: 100%; justify-content: flex-end; gap: 0.4rem; }
  button { padding: 0.35rem 0.6rem; font-size: 0.75rem; }
  main { padding: 0.8rem 0.5rem; }
  .entry-header { padding: 0.6rem 0.9rem; }
  .src-block > summary, .callsite-block > summary { padding: 0.4rem 0.9rem; }
  .src-pre { padding: 0.7rem 0.9rem; }
  .renames-table th, .renames-table td { padding: 0.38rem 0.6rem; }
}

/* ── JSON modal ── */
#json-out { display: none; position: fixed; inset: 0; background: rgba(0,0,0,.6); z-index: 50; align-items: center; justify-content: center; }
#json-out.visible { display: flex; }
.json-modal { background: #1e1e2e; color: #cdd6f4; border-radius: 8px; padding: 1.5rem; max-width: 620px; width: 92%; max-height: 82vh; display: flex; flex-direction: column; gap: 1rem; }
.json-modal h2 { font-size: 0.95rem; color: #eee; }
.json-modal pre { font-size: 12px; overflow-y: auto; flex: 1; white-space: pre; }
.json-modal-actions { display: flex; gap: 0.5rem; justify-content: flex-end; }
#toast { position: fixed; bottom: 1.5rem; right: 1.5rem; background: #222; color: #fff; padding: 0.65rem 1.1rem; border-radius: 6px; display: none; font-size: 0.82rem; z-index: 100; }
</style>
</head>
<body>
<header>
  <h1>Wombat Interpret — Round 1 Preview</h1>
  <div class="hdr-sub">10 leaf functions · agent-proposed names</div>
  <div class="hdr-actions">
    <button class="btn-secondary" onclick="showJson()">View JSON</button>
    <button class="btn-primary" onclick="downloadJson()">Download renames-1.json</button>
  </div>
</header>
<main>
${sections}
</main>

<div id="json-out">
  <div class="json-modal">
    <h2>renames-1.json <span style="font-weight:normal;font-size:0.8rem;color:#777">(overrides applied)</span></h2>
    <pre id="json-pre"></pre>
    <div class="json-modal-actions">
      <button class="btn-secondary" onclick="document.getElementById('json-out').classList.remove('visible')">Close</button>
      <button class="btn-primary" onclick="downloadJson()">Download</button>
    </div>
  </div>
</div>

<div id="toast"></div>

<script>
const defaultRenames = ${defaultRenamesJson};

// Restore saved state from sessionStorage
document.querySelectorAll('.custom-input').forEach(inp => {
  const saved = sessionStorage.getItem('override:' + inp.dataset.q);
  if (saved) { inp.value = saved; inp.classList.add('has-value'); }
});
document.querySelectorAll('.exclude-cb').forEach(cb => {
  const excluded = sessionStorage.getItem('exclude:' + cb.dataset.q) === '1';
  if (excluded) { cb.checked = true; cb.closest('tr').classList.add('excluded'); }
});

function onCustomInput(inp) {
  const key = 'override:' + inp.dataset.q;
  if (inp.value.trim()) {
    sessionStorage.setItem(key, inp.value.trim());
    inp.classList.add('has-value');
  } else {
    sessionStorage.removeItem(key);
    inp.classList.remove('has-value');
  }
}

function onExcludeChange(cb) {
  const row = cb.closest('tr');
  if (cb.checked) {
    row.classList.add('excluded');
    sessionStorage.setItem('exclude:' + cb.dataset.q, '1');
  } else {
    row.classList.remove('excluded');
    sessionStorage.removeItem('exclude:' + cb.dataset.q);
  }
}

function buildRenames() {
  const excluded = new Set(
    [...document.querySelectorAll('.exclude-cb:checked')].map(cb => cb.dataset.q)
  );
  const out = {};
  for (const [q, name] of Object.entries(defaultRenames)) {
    if (!excluded.has(q)) out[q] = name;
  }
  // Apply overrides (only for non-excluded)
  document.querySelectorAll('.custom-input').forEach(inp => {
    const val = inp.value.trim();
    if (val && !excluded.has(inp.dataset.q)) out[inp.dataset.q] = val;
  });
  return out;
}

function showJson() {
  document.getElementById('json-pre').textContent = JSON.stringify(buildRenames(), null, 2);
  document.getElementById('json-out').classList.add('visible');
}

function downloadJson() {
  const renames = buildRenames();
  const overrideCount = document.querySelectorAll('.custom-input.has-value').length;
  const excludeCount  = document.querySelectorAll('.exclude-cb:checked').length;
  const blob = new Blob([JSON.stringify(renames, null, 2)], {type: 'application/json'});
  const a = document.createElement('a');
  a.href = URL.createObjectURL(blob);
  a.download = 'renames-1.json';
  a.click();
  const parts = [];
  if (overrideCount) parts.push(overrideCount + ' overridden');
  if (excludeCount)  parts.push(excludeCount + ' excluded');
  showToast('Downloaded renames-1.json — ' + Object.keys(renames).length + ' renames' + (parts.length ? ' (' + parts.join(', ') + ')' : ''));
  document.getElementById('json-out').classList.remove('visible');
}

document.getElementById('json-out').addEventListener('click', e => {
  if (e.target === document.getElementById('json-out'))
    document.getElementById('json-out').classList.remove('visible');
});

function showToast(msg) {
  const t = document.getElementById('toast');
  t.textContent = msg;
  t.style.display = 'block';
  setTimeout(() => t.style.display = 'none', 3200);
}
</script>
</body>
</html>`;

const outFile = './preview-round1.html';
fs.writeFileSync(outFile, html);
const size = (fs.statSync(outFile).size / 1024).toFixed(0);
console.log('Wrote', outFile, '(' + size + ' KB)');
