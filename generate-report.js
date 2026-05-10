#!/usr/bin/env node
'use strict';
// generate-report.js
// Reads symbols.json and produces a self-contained HTML report of leaf functions.
// Proposed names can be entered in the browser and exported as renames.json.
//
// Usage: node generate-report.js [--round N] [--out report-N.html]

const fs = require('fs');
const path = require('path');

const argv = process.argv.slice(2);
function getArg(flag, def) { const i = argv.indexOf(flag); return i >= 0 ? argv[i+1] : def; }
const round = parseInt(getArg('--round', '1'), 10);
const symbolsFile = getArg('--symbols', './symbols.json');
const outFile = getArg('--out', `./report-${round}.html`);

if (!fs.existsSync(symbolsFile)) {
  console.error('symbols.json not found. Run extract-symbols.js first.');
  process.exit(1);
}

const { meta, symbols, inherits: inheritMap } = JSON.parse(fs.readFileSync(symbolsFile, 'utf8'));

// Load scripts source for display
const scriptsDir = './scripts';
const scriptSource = {};
if (fs.existsSync(scriptsDir)) {
  for (const f of fs.readdirSync(scriptsDir).filter(f => f.endsWith('.m'))) {
    scriptSource[path.basename(f, '.m')] = fs.readFileSync(path.join(scriptsDir, f), 'utf8');
  }
}

// Get leaf symbols (Q-named functions/members with no unresolved Q deps)
const leaves = Object.values(symbols)
  .filter(s => s.is_leaf)
  .sort((a, b) => a.script.localeCompare(b.script) || a.name.localeCompare(b.name));

// Get Q-members (always leaf-like — no call deps)
const q_members = Object.values(symbols)
  .filter(s => s.is_q && s.kind === 'member' && !s.resolved_name)
  .sort((a, b) => a.script.localeCompare(b.script) || a.name.localeCompare(b.name));

// Get all unresolved Q-symbols for the stats panel
const all_q_unresolved = Object.values(symbols).filter(s => s.is_q && !s.resolved_name);
const all_q_total = Object.values(symbols).filter(s => s.is_q);

// Group leaves by script
const byScript = {};
for (const sym of [...leaves, ...q_members]) {
  if (!byScript[sym.script]) byScript[sym.script] = [];
  // Avoid duplicates (member might also appear in leaves)
  if (!byScript[sym.script].find(s => s.qualified === sym.qualified))
    byScript[sym.script].push(sym);
}

function escHtml(s) {
  return (s || '').replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;');
}

function renderSymbol(sym) {
  const context = sym.kind === 'function'
    ? `<span class="tag kind-fn">fn</span> <span class="rettype">${escHtml(sym.returnType)}</span>`
    : sym.kind === 'member'
    ? `<span class="tag kind-mb">member</span> <span class="rettype">${escHtml(sym.type)}</span>`
    : `<span class="tag kind-tr">trigger</span>`;

  const deps = (sym.q_calls || []).length > 0
    ? `<div class="deps">calls: ${sym.q_calls.map(q => `<code>${escHtml(q)}</code>`).join(', ')}</div>`
    : '';

  const params = sym.params && sym.params.length > 0
    ? `<div class="params">params: ${sym.params.map(p=>`<code>${escHtml(p.type)} ${escHtml(p.name)}</code>`).join(', ')}</div>`
    : '';

  const source = sym.source
    ? `<details class="src-block"><summary>Source</summary><pre>${escHtml(sym.source)}</pre></details>`
    : '';

  return `
<div class="symbol" id="${escHtml(sym.qualified)}">
  <div class="sym-header">
    ${context}
    <span class="sym-name">${escHtml(sym.name)}</span>
    <span class="sym-script">in <em>${escHtml(sym.script)}.m</em></span>
  </div>
  ${params}${deps}
  <div class="rename-row">
    <label>Proposed name: <input type="text" class="rename-input" data-qualified="${escHtml(sym.qualified)}" data-original="${escHtml(sym.name)}" placeholder="new_name" /></label>
  </div>
  ${source}
</div>`;
}

const scriptSections = Object.entries(byScript)
  .sort(([a],[b]) => a.localeCompare(b))
  .map(([script, syms]) => {
    const src = scriptSource[script] || '';
    const inheritsNote = inheritMap[script] ? `<span class="inherits-note">inherits ${inheritMap[script]}</span>` : '';
    return `
<section class="script-section">
  <h2>${escHtml(script)}.m ${inheritsNote}
    <button class="toggle-src" onclick="toggleSrc('${escHtml(script)}')">show full source</button>
  </h2>
  <div class="full-src" id="src-${escHtml(script)}" style="display:none">
    <pre>${escHtml(src)}</pre>
  </div>
  <div class="symbols-list">
    ${syms.map(renderSymbol).join('\n')}
  </div>
</section>`;
  }).join('\n');

const html = `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Wombat Interpretation — Round ${round}</title>
<style>
* { box-sizing: border-box; margin: 0; padding: 0; }
body { font-family: system-ui, sans-serif; font-size: 14px; background: #f5f5f5; color: #222; }
header { background: #1a1a2e; color: #eee; padding: 1.2rem 2rem; position: sticky; top: 0; z-index: 10; display: flex; align-items: center; gap: 2rem; }
header h1 { font-size: 1.2rem; }
.stats { font-size: 0.85rem; color: #aaa; }
.actions { margin-left: auto; display: flex; gap: 0.5rem; }
button { cursor: pointer; padding: 0.4rem 0.9rem; border: none; border-radius: 4px; font-size: 0.85rem; }
.btn-primary { background: #4a9eff; color: #fff; }
.btn-secondary { background: #555; color: #eee; }
.btn-danger { background: #e05; color: #fff; }
main { max-width: 1200px; margin: 0 auto; padding: 1.5rem 1rem; }
.script-section { background: #fff; border-radius: 8px; margin-bottom: 1.5rem; box-shadow: 0 1px 4px rgba(0,0,0,.1); }
.script-section h2 { padding: 0.9rem 1.2rem; font-size: 1rem; border-bottom: 1px solid #eee; display: flex; align-items: center; gap: 0.7rem; }
.inherits-note { font-weight: normal; font-size: 0.8rem; color: #888; }
.toggle-src { margin-left: auto; background: #f0f0f0; color: #333; font-size: 0.75rem; padding: 0.2rem 0.6rem; }
.full-src pre { padding: 1rem 1.2rem; font-size: 12px; overflow-x: auto; background: #fafafa; border-bottom: 1px solid #eee; max-height: 400px; overflow-y: auto; }
.symbols-list { padding: 0.5rem 1.2rem 1rem; }
.symbol { border: 1px solid #e8e8e8; border-radius: 6px; padding: 0.8rem; margin-bottom: 0.7rem; background: #fafcff; }
.sym-header { display: flex; align-items: center; gap: 0.5rem; flex-wrap: wrap; margin-bottom: 0.4rem; }
.tag { font-size: 0.7rem; padding: 0.15rem 0.4rem; border-radius: 3px; font-weight: bold; text-transform: uppercase; }
.kind-fn { background: #dbeafe; color: #1e40af; }
.kind-mb { background: #dcfce7; color: #166534; }
.kind-tr { background: #fef9c3; color: #854d0e; }
.rettype { color: #6b7280; font-size: 0.85rem; }
.sym-name { font-family: monospace; font-size: 1rem; font-weight: bold; color: #c00; }
.sym-script { font-size: 0.8rem; color: #888; }
.deps, .params { font-size: 0.8rem; color: #666; margin: 0.2rem 0; }
.deps code, .params code { background: #f0f0f0; padding: 0.1rem 0.3rem; border-radius: 3px; font-size: 0.8rem; }
.rename-row { margin-top: 0.6rem; }
.rename-row label { font-size: 0.85rem; color: #444; }
.rename-input { margin-left: 0.4rem; padding: 0.3rem 0.5rem; border: 1px solid #ccc; border-radius: 4px; font-family: monospace; font-size: 0.9rem; width: 220px; }
.rename-input.has-value { border-color: #4a9eff; background: #f0f8ff; }
.src-block { margin-top: 0.5rem; }
.src-block summary { cursor: pointer; font-size: 0.8rem; color: #4a9eff; }
.src-block pre { margin-top: 0.4rem; font-size: 11px; background: #f8f8f8; padding: 0.6rem; border-radius: 4px; overflow-x: auto; border: 1px solid #e0e0e0; white-space: pre-wrap; }
#toast { position: fixed; bottom: 1.5rem; right: 1.5rem; background: #222; color: #fff; padding: 0.7rem 1.2rem; border-radius: 6px; display: none; font-size: 0.85rem; z-index: 100; }
.filter-bar { margin-bottom: 1rem; display: flex; gap: 0.5rem; align-items: center; }
.filter-bar input { padding: 0.4rem 0.7rem; border: 1px solid #ccc; border-radius: 4px; font-size: 0.9rem; width: 240px; }
</style>
</head>
<body>
<header>
  <h1>Wombat Interpret — Round ${round}</h1>
  <div class="stats">
    ${meta.q_total} Q-symbols total &middot;
    ${meta.q_resolved} resolved &middot;
    ${meta.leaves} leaves this round
  </div>
  <div class="actions">
    <button class="btn-secondary" onclick="clearAll()">Clear inputs</button>
    <button class="btn-primary" onclick="exportRenames()">Export renames.json</button>
  </div>
</header>
<main>
  <div class="filter-bar">
    <input type="text" id="filter" placeholder="Filter by script or name…" oninput="applyFilter(this.value)" />
    <span id="filter-count"></span>
  </div>
  ${scriptSections || '<p style="padding:2rem;color:#888">No leaf symbols found in this round.</p>'}
</main>
<div id="toast"></div>

<script>
// Restore any previously saved inputs from sessionStorage
document.querySelectorAll('.rename-input').forEach(inp => {
  const key = 'rename:' + inp.dataset.qualified;
  const saved = sessionStorage.getItem(key);
  if (saved) { inp.value = saved; inp.classList.add('has-value'); }
  inp.addEventListener('input', () => {
    sessionStorage.setItem(key, inp.value);
    inp.classList.toggle('has-value', inp.value.length > 0);
  });
});

function toggleSrc(script) {
  const el = document.getElementById('src-' + script);
  if (el) el.style.display = el.style.display === 'none' ? 'block' : 'none';
}

function exportRenames() {
  const out = {};
  document.querySelectorAll('.rename-input').forEach(inp => {
    const val = inp.value.trim();
    if (val) out[inp.dataset.qualified] = val;
  });
  if (Object.keys(out).length === 0) { showToast('No names entered yet.'); return; }
  const blob = new Blob([JSON.stringify(out, null, 2)], {type: 'application/json'});
  const a = document.createElement('a');
  a.href = URL.createObjectURL(blob);
  a.download = 'renames-${round}.json';
  a.click();
  showToast('Downloaded renames-${round}.json (' + Object.keys(out).length + ' renames)');
}

function clearAll() {
  document.querySelectorAll('.rename-input').forEach(inp => {
    inp.value = '';
    inp.classList.remove('has-value');
    sessionStorage.removeItem('rename:' + inp.dataset.qualified);
  });
}

function applyFilter(query) {
  query = query.toLowerCase();
  let shown = 0, total = 0;
  document.querySelectorAll('.script-section').forEach(sec => {
    const scriptName = sec.querySelector('h2').textContent.toLowerCase();
    let anySymbol = false;
    sec.querySelectorAll('.symbol').forEach(sym => {
      total++;
      const text = sym.textContent.toLowerCase();
      const match = !query || text.includes(query) || scriptName.includes(query);
      sym.style.display = match ? '' : 'none';
      if (match) { anySymbol = true; shown++; }
    });
    sec.style.display = anySymbol || !query ? '' : 'none';
  });
  document.getElementById('filter-count').textContent = query ? \`\${shown} / \${total} symbols\` : '';
}

function showToast(msg) {
  const t = document.getElementById('toast');
  t.textContent = msg;
  t.style.display = 'block';
  setTimeout(() => t.style.display = 'none', 3000);
}
</script>
</body>
</html>`;

fs.writeFileSync(outFile, html);
console.log(`Wrote ${outFile} (${(fs.statSync(outFile).size/1024).toFixed(0)} KB, ${leaves.length + q_members.length} symbols)`);
