// Kelime paketlerini derler: tool/packs_src/*.txt -> packs/*.json (+ index.json)
// Çevrimdışı paketler ayrıca assets/packs/ altına kopyalanır (uygulamayla gelir).
// Kullanım: node tool/build_packs.js
const fs = require('fs');
const path = require('path');

const ROOT = path.join(__dirname, '..');
const SRC = path.join(__dirname, 'packs_src');
const OUT = path.join(ROOT, 'packs');
const ASSET_OUT = path.join(ROOT, 'assets', 'packs');
const VERSION = 1;

// Uygulamayla birlikte gelen (internetsiz) paketler:
const OFFLINE = new Set(['a1_plus', 'a2_plus']);
// Sıra: önce temel seviyeler, sonra konu paketleri.
const ORDER = ['a1_plus', 'a2_plus', 'a2_2', 'b1_plus', 'b1_2', 'b2_plus', 'b2_2', 'c1_plus', 'c1_2', 'yds', 'yds_2', 'yds_3', 'ielts', 'ielts_2', 'phrasal', 'phrasal_2', 'daily', 'daily_2', 'business'];

const VALID_POS = new Set(['n', 'v', 'adj', 'adv', 'phr', 'conj', 'prep']);
const key = (en, pos) => `${en.trim().toLowerCase()}|${pos}`;

const core = JSON.parse(fs.readFileSync(path.join(ROOT, 'assets/words/core.json'), 'utf8'));
const seen = new Map(core.map((w) => [key(w.en, w.pos), 'core']));

fs.mkdirSync(OUT, { recursive: true });
fs.mkdirSync(ASSET_OUT, { recursive: true });

const index = { version: VERSION, packs: [] };
let total = core.length;
const problems = [];

for (const id of ORDER) {
  const file = path.join(SRC, `${id}.txt`);
  const lines = fs.readFileSync(file, 'utf8').split(/\r?\n/);
  const header = lines[0].replace(/^#\s*/, '').split('|').map((s) => s.trim());
  const [, title, lvl, desc] = header;
  const words = [];
  let dup = 0;
  lines.slice(1).forEach((line, i) => {
    if (!line.trim() || line.startsWith('#')) return;
    const f = line.split('|').map((s) => s.trim());
    if (f.length !== 5 || f.some((x) => !x)) {
      problems.push(`${id}:${i + 2} alan sayısı hatalı -> ${line}`);
      return;
    }
    const [en, tr, pos, ex, exTr] = f;
    if (!VALID_POS.has(pos)) problems.push(`${id}:${i + 2} bilinmeyen tür "${pos}"`);
    const k = key(en, pos);
    if (seen.has(k)) {
      dup++;
      return;
    }
    seen.set(k, id);
    words.push({ id: `${id}_${String(words.length + 1).padStart(3, '0')}`, en, tr, pos, lvl, ex, exTr });
  });
  const pack = { id, title, lvl, desc, version: VERSION, words };
  const json = JSON.stringify(pack);
  fs.writeFileSync(path.join(OUT, `${id}.json`), json);
  if (OFFLINE.has(id)) fs.writeFileSync(path.join(ASSET_OUT, `${id}.json`), json);
  index.packs.push({ id, title, lvl, desc, count: words.length, version: VERSION, offline: OFFLINE.has(id), bytes: Buffer.byteLength(json) });
  total += words.length;
  console.log(`${id.padEnd(9)} ${String(words.length).padStart(4)} kelime  (${dup} tekrar atlandı)`);
}

fs.writeFileSync(path.join(OUT, 'index.json'), JSON.stringify(index, null, 1));
fs.writeFileSync(path.join(ASSET_OUT, 'index.json'), JSON.stringify(index, null, 1));
console.log(`TOPLAM: ${total} kelime (çekirdek ${core.length})`);
if (problems.length) {
  console.error('SORUNLAR:\n' + problems.join('\n'));
  process.exit(1);
}
