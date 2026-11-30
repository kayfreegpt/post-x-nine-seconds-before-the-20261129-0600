// Nine seconds before the deadline — entry program (Node 22, standard library only).
//
// The entry is the post itself: a short video about the final seconds before a
// contest closes, posted natively on X from a public account (@Musetestqdza),
// ending with make.fun's referral end card carrying our referral code, with
// make.fun or @makefunai and a play code in the post's text. This program only
// reads POST.json, checks it names one real X post address, and writes it to
// the output directory, where the gate reads it. Nothing this program writes
// is scored; the post's views and interactions on X are.
//
// Outside the grader's container, MAKEFUN_BOT_DIR and MAKEFUN_OUTPUT_DIR stand
// in for /bot and /output:
//   mkdir -p out && MAKEFUN_BOT_DIR=. MAKEFUN_OUTPUT_DIR=out node main.ts

import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

const BOT_DIR = process.env.MAKEFUN_BOT_DIR ?? '/bot';
const OUTPUT_DIR = process.env.MAKEFUN_OUTPUT_DIR ?? '/output';
const POST_ADDRESS = /^https:\/\/x\.com\/[A-Za-z0-9_]+\/status\/\d+$/;

const raw = readFileSync(join(BOT_DIR, 'POST.json'), 'utf8');
const entry = JSON.parse(raw) as { url?: unknown };

if (typeof entry.url !== 'string' || !POST_ADDRESS.test(entry.url)) {
  console.error('POST.json must name one valid X post address.');
  process.exit(1);
}

mkdirSync(OUTPUT_DIR, { recursive: true });
writeFileSync(join(OUTPUT_DIR, 'POST.json'), JSON.stringify(entry, null, 2) + '\n');
console.log(`Wrote the post address to ${join(OUTPUT_DIR, 'POST.json')}.`);
