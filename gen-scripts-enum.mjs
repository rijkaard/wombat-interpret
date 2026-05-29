#!/usr/bin/env node
/*
 * gen-scripts-enum.mjs
 *
 * Reads scripts/ and produces scripts-enum/ by substituting integer literals
 * at annotated function-argument positions with enum constant names.
 *
 * Usage:
 *   node gen-scripts-enum.mjs \
 *     --enums   ../ouo/enumerations.h \
 *     --annots  ../wombat-compiler/enum-annotations.txt \
 *     --in      ./scripts \
 *     --out     ./scripts-enum
 */

import fs   from 'fs';
import path from 'path';

/* ── CLI ──────────────────────────────────────────────────────────────────── */

const args       = process.argv.slice(2);
const get        = (flag) => { const i = args.indexOf(flag); return i >= 0 ? args[i+1] : null; };
const ENUMS_PATH = get('--enums')  ?? '../ouo/enumerations.h';
const ANNOTS     = get('--annots') ?? '../wombat-compiler/enum-annotations.txt';
const IN_DIR     = get('--in')     ?? './scripts';
const OUT_DIR    = get('--out')    ?? './scripts-enum';

/* ── Parse enumerations.h ────────────────────────────────────────────────── */

function parseEnumH(src) {
    /* Returns: { 'SkillId': { 0:'SKILL_ALCHEMY', 25:'SKILL_MAGERY', ...}, ... } */
    const types = {};       /* type_name → { value_num → first_name } */
    const byName = {};      /* name → { value, type } */

    let inBlock = false;
    let curType = '';
    let lastVal = -1n;

    for (const rawLine of src.split('\n')) {
        /* strip comments */
        let line = rawLine;
        if (inBlock) {
            const end = line.indexOf('*/');
            if (end >= 0) { inBlock = false; line = line.slice(end + 2); }
            else continue;
        }
        const bc = line.indexOf('/*');
        if (bc >= 0) {
            const end = line.indexOf('*/', bc + 2);
            if (end >= 0) line = line.slice(0, bc) + line.slice(end + 2);
            else { inBlock = true; line = line.slice(0, bc); }
        }
        const lc = line.indexOf('//');
        if (lc >= 0) line = line.slice(0, lc);

        line = line.trim();
        if (!line) continue;

        if (!curType) {
            const m = line.match(/^enum\s+(\w+)\s*\{/);
            if (m) { curType = m[1]; lastVal = -1n; types[curType] = {}; }
        } else {
            if (line.startsWith('}')) { curType = ''; continue; }

            /* IDENTIFIER = VALUE, or IDENTIFIER, */
            const m = line.match(/^([A-Z_][A-Z0-9_]*)\s*(?:=\s*([^,]+?))?(?:\s*,|$)/);
            if (!m) continue;

            const name = m[1];
            let val;
            if (m[2] !== undefined) {
                const raw = m[2].trim();
                if (raw.startsWith("'") && raw.length >= 3) {
                    val = BigInt(raw.charCodeAt(1)); /* char literal */
                } else {
                    try { val = BigInt(raw); } catch { continue; }
                }
            } else {
                val = lastVal + 1n;
            }
            lastVal = val;

            if (!(val in types[curType])) types[curType][String(val)] = name;
            byName[name] = { value: val, type: curType };
        }
    }
    return { types, byName };
}

/* ── Parse annotations ───────────────────────────────────────────────────── */

function parseAnnotations(src) {
    /* Returns: { 'getSkillLevel:1': 'SkillId', ... } */
    const map = {};
    for (const rawLine of src.split('\n')) {
        const line = rawLine.replace(/#.*/, '').trim();
        const parts = line.split(/\s+/);
        if (parts.length === 3) {
            const [func, argStr, type] = parts;
            const argIdx = parseInt(argStr, 10);
            if (!isNaN(argIdx)) map[`${func}:${argIdx}`] = type;
        }
    }
    return map;
}

/* ── Wombat tokenizer ────────────────────────────────────────────────────── */

const TK = {
    IDENT: 'IDENT', INT: 'INT', STR: 'STR', USTR: 'USTR',
    LPAREN: 'LPAREN', RPAREN: 'RPAREN', COMMA: 'COMMA',
    OTHER: 'OTHER', EOF: 'EOF',
};

function tokenize(src) {
    const tokens = [];
    let i = 0;

    while (i < src.length) {
        /* Block comment */
        if (src[i] === '/' && src[i+1] === '*') {
            const start = i;
            i += 2;
            while (i < src.length && !(src[i-1] === '*' && src[i] === '/')) i++;
            i++; /* consume final '/' */
            tokens.push({ kind: TK.OTHER, text: src.slice(start, i) });
            continue;
        }
        /* Line comment */
        if (src[i] === '/' && src[i+1] === '/') {
            const start = i;
            while (i < src.length && src[i] !== '\n') i++;
            tokens.push({ kind: TK.OTHER, text: src.slice(start, i) });
            continue;
        }
        /* Wide string */
        if (src[i] === 'L' && src[i+1] === '"') {
            const start = i; i += 2;
            while (i < src.length && src[i] !== '"') {
                if (src[i] === '\\') i++;
                i++;
            }
            i++; /* closing " */
            tokens.push({ kind: TK.USTR, text: src.slice(start, i) });
            continue;
        }
        /* Regular string */
        if (src[i] === '"') {
            const start = i; i++;
            while (i < src.length && src[i] !== '"') {
                if (src[i] === '\\') i++;
                i++;
            }
            i++;
            tokens.push({ kind: TK.STR, text: src.slice(start, i) });
            continue;
        }
        /* Hex integer */
        if (src[i] === '0' && (src[i+1] === 'x' || src[i+1] === 'X')) {
            const start = i; i += 2;
            while (i < src.length && /[0-9a-fA-F]/.test(src[i])) i++;
            tokens.push({ kind: TK.INT, text: src.slice(start, i), numDigits: i - start - 2 });
            continue;
        }
        /* Decimal integer */
        if (/[0-9]/.test(src[i])) {
            const start = i;
            while (i < src.length && /[0-9]/.test(src[i])) i++;
            /* not followed by letter (would be part of identifier-ish token) */
            tokens.push({ kind: TK.INT, text: src.slice(start, i), numDigits: 0 });
            continue;
        }
        /* Identifier */
        if (/[A-Za-z_]/.test(src[i])) {
            const start = i;
            while (i < src.length && /[A-Za-z0-9_]/.test(src[i])) i++;
            tokens.push({ kind: TK.IDENT, text: src.slice(start, i) });
            continue;
        }
        /* Single-char tokens */
        if (src[i] === '(') { tokens.push({ kind: TK.LPAREN, text: '(' }); i++; continue; }
        if (src[i] === ')') { tokens.push({ kind: TK.RPAREN, text: ')' }); i++; continue; }
        if (src[i] === ',') { tokens.push({ kind: TK.COMMA,  text: ',' }); i++; continue; }
        /* Everything else (operators, whitespace, etc.) */
        tokens.push({ kind: TK.OTHER, text: src[i] });
        i++;
    }
    tokens.push({ kind: TK.EOF, text: '' });
    return tokens;
}

/* ── Substitution pass ───────────────────────────────────────────────────── */

function substitute(src, enumTypes, annotations) {
    const tokens = tokenize(src);
    const out    = [];

    /*
     * Call-context stack: each entry is { func, argIdx }.
     * We push when entering a known function call; pop on matching ')'.
     * Non-call '(' pushes a sentinel { func: null } to track nesting.
     */
    const stack = [];

    for (let i = 0; i < tokens.length; i++) {
        const tok = tokens[i];

        if (tok.kind === TK.IDENT) {
            /* Peek: is next non-whitespace LPAREN? */
            let j = i + 1;
            /* Tokens are already split so the next token is the next real token
             * (whitespace is embedded in OTHER tokens, not separate). Actually
             * whitespace is in OTHER — look at the token directly after. */
            const next = tokens[j];
            if (next && next.kind === TK.LPAREN) {
                /* Function call — push context */
                const key0 = `${tok.text}:0`;
                stack.push({ func: tok.text, argIdx: 0 });
                out.push(tok.text);
            } else {
                out.push(tok.text);
            }
            continue;
        }

        if (tok.kind === TK.LPAREN) {
            /* If the top of stack was just pushed (func set), this '(' belongs
             * to that call — mark it as "open". If not, it's a grouping paren
             * — push a no-func sentinel. */
            if (stack.length > 0 && stack[stack.length-1].open === undefined
                && stack[stack.length-1].func !== null) {
                /* Mark the top entry as opened */
                stack[stack.length-1].open = true;
            } else {
                stack.push({ func: null, open: true });
            }
            out.push('(');
            continue;
        }

        if (tok.kind === TK.RPAREN) {
            if (stack.length > 0) stack.pop();
            out.push(')');
            continue;
        }

        if (tok.kind === TK.COMMA) {
            if (stack.length > 0) {
                const top = stack[stack.length-1];
                if (top.func !== null) top.argIdx++;
            }
            out.push(',');
            continue;
        }

        if (tok.kind === TK.INT) {
            /* Check if we're in a position that has an enum annotation */
            let replaced = false;
            if (stack.length > 0) {
                const top = stack[stack.length-1];
                if (top.func !== null) {
                    const key = `${top.func}:${top.argIdx}`;
                    const expectedType = annotations[key];
                    if (expectedType && enumTypes[expectedType]) {
                        /* Parse the integer value */
                        let val;
                        try {
                            val = BigInt(tok.text.startsWith('0x') || tok.text.startsWith('0X')
                                ? tok.text : tok.text);
                        } catch { /* leave as-is */ }
                        if (val !== undefined) {
                            const name = enumTypes[expectedType][String(val)];
                            if (name) {
                                out.push(name);
                                replaced = true;
                            }
                        }
                    }
                }
            }
            if (!replaced) out.push(tok.text);
            continue;
        }

        /* Everything else: emit verbatim */
        out.push(tok.text);
    }

    return out.join('');
}

/* ── Main ────────────────────────────────────────────────────────────────── */

const enumSrc   = fs.readFileSync(ENUMS_PATH, 'utf8');
const annotSrc  = fs.readFileSync(ANNOTS, 'utf8');

const { types: enumTypes } = parseEnumH(enumSrc);
const annotations          = parseAnnotations(annotSrc);

console.log(`Loaded ${Object.keys(enumTypes).length} enum types`);
console.log(`Loaded ${Object.keys(annotations).length} annotations`);

fs.mkdirSync(OUT_DIR, { recursive: true });

const files    = fs.readdirSync(IN_DIR).filter(f => f.endsWith('.m'));
let   changed  = 0;
let   total    = 0;

for (const file of files) {
    const src    = fs.readFileSync(path.join(IN_DIR, file), 'utf8');
    const result = substitute(src, enumTypes, annotations);
    fs.writeFileSync(path.join(OUT_DIR, file), result);
    total++;
    if (result !== src) changed++;
}

console.log(`Processed ${total} scripts, ${changed} modified`);
