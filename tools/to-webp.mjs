// img/ の図柄PNGを、同じ名前の WebP（透過あり・画質85）に変換する。index.html を軽くするため
// 使い方（リポジトリのフォルダで）: node tools/to-webp.mjs [sharp のあるフォルダ]
//   sharp が入っていなければ、先に別のフォルダで `npm i sharp` して、そのフォルダを引数に渡す
// 変換したら tools/embed-images.ps1 で index.html に埋め込む（WebP があればそちらを使う）
import {createRequire} from 'node:module';
import {readdirSync} from 'node:fs';
import {join, dirname} from 'node:path';
import {fileURLToPath} from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const from = process.argv[2] ? join(process.argv[2], 'package.json') : join(root, 'package.json');
const sharp = createRequire(from)('sharp');
const dir = join(root, 'img');
for (const f of readdirSync(dir).filter(f => f.endsWith('.png'))) {
  const out = join(dir, f.replace(/\.png$/, '.webp'));
  const info = await sharp(join(dir, f)).webp({quality: 85, alphaQuality: 90, effort: 6}).toFile(out);
  console.log(`${f} -> ${info.size} bytes`);
}
