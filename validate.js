#!/usr/bin/env node
// Prueft alle SKILL.md-Dateien und die marketplace.json vor dem Push.
//   node validate.mjs
'use strict';

const fs = require('fs');
const path = require('path');

let problems = 0;

function fail(msg) {
  console.log(`  FEHLER  ${msg}`);
  problems++;
}

// Minimaler Frontmatter-Check ohne YAML-Abhaengigkeit.
// Erkennt die haeufigsten Fallen: fehlende Felder und unquotierte Doppelpunkte.
function checkFrontmatter(file) {
  const raw = fs.readFileSync(file, 'utf8');
  const m = raw.match(/^---\r?\n([\s\S]*?)\r?\n---/);
  if (!m) return fail(`${file}: kein Frontmatter gefunden`);

  const lines = m[1].split(/\r?\n/);
  const keys = [];

  for (const line of lines) {
    if (!line.trim() || line.startsWith('#')) continue;
    if (/^[ \t]/.test(line)) continue; // Fortsetzungszeile eines Blockskalars

    const km = line.match(/^([A-Za-z_][\w.-]*):(.*)$/);
    if (!km) return fail(`${file}: Zeile nicht interpretierbar => ${line.slice(0, 60)}`);

    const [, key, rest] = km;
    keys.push(key);
    const value = rest.trim();

    // Plain-Scalar mit ": " darin ist ungueltiges YAML.
    const isBlock = /^[>|][-+]?$/.test(value);
    const isQuoted = /^(".*"|'.*')$/.test(value);
    if (value && !isBlock && !isQuoted && /:\s/.test(value)) {
      fail(
        `${file}: Feld "${key}" enthaelt einen Doppelpunkt mit Leerzeichen. ` +
          `Als Blockskalar schreiben:\n            ${key}: >\n              ...`
      );
    }
  }

  for (const req of ['name', 'description']) {
    if (!keys.includes(req)) fail(`${file}: Feld "${req}" fehlt`);
  }
  if (problems === 0 || true) console.log(`  ok      ${file}`);
}

const skillsDir = path.join(__dirname, 'skills');
const skills = fs
  .readdirSync(skillsDir, { withFileTypes: true })
  .filter((d) => d.isDirectory());

console.log('\nSkills');
for (const s of skills) {
  const f = path.join(skillsDir, s.name, 'SKILL.md');
  if (!fs.existsSync(f)) fail(`${s.name}: SKILL.md fehlt`);
  else checkFrontmatter(path.relative(__dirname, f));
}

console.log('\nMarketplace');
const mp = path.join(__dirname, '.claude-plugin', 'marketplace.json');
if (!fs.existsSync(mp)) {
  fail('.claude-plugin/marketplace.json fehlt');
} else {
  let json;
  try {
    json = JSON.parse(fs.readFileSync(mp, 'utf8'));
    console.log('  ok      .claude-plugin/marketplace.json');
  } catch (e) {
    fail(`marketplace.json ist kein gueltiges JSON: ${e.message}`);
  }

  if (json) {
    const declared = [];
    for (const p of json.plugins || []) {
      for (const s of p.skills || []) declared.push(s.replace(/^\.\//, ''));
    }
    const sources = (json.plugins || []).map((p) => p.source);
    if (new Set(sources).size !== sources.length) {
      console.log(
        '  hinweis Mehrere Plugins teilen dieselbe source. Manche Installer ' +
          'sehen dann nur das erste. Lokal mit /plugin marketplace add . testen.'
      );
    }
    for (const s of skills) {
      if (!declared.includes(`skills/${s.name}`)) {
        fail(`${s.name} ist in marketplace.json nicht deklariert`);
      }
    }
  }
}

console.log(problems === 0 ? '\nAlles gruen.\n' : `\n${problems} Problem(e).\n`);
process.exit(problems === 0 ? 0 : 1);
