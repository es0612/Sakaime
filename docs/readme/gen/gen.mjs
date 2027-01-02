// さかいめ の README の絵: node docs/readme/gen/gen.mjs（リポジトリの一番上で流す）
// npm i --no-save opentype.js @expo-google-fonts/noto-sans-jp
// 文や例は DATA だけを直す。1 回流すと、4 つの幅 × 明暗の全部が出る
import { Motion, at, build, check, circ, line, pick, r1, rr, shape, steps, storeButton, svg, typeset } from './kit.mjs'
const { W, text, mid } = typeset({ 9: ['noto-sans-jp', 'NotoSansJP', '900Black'], 7: ['noto-sans-jp', 'NotoSansJP', '700Bold'] })

// ---- 中身（出どころ: docs/concept.md、docs/store/app-store-metadata.md、はじめから入っている「完了」の例）
const DATA = {
  name: 'さかいめ', sub: ['「完了」って、', 'どこまで？'],
  inn: '使った人の反応まで見た', out: '手元で動いた', split: ['本番に出た。まだ誰も使っていない', 'テストは通った。本番はまだ'],
  steps: [['こっそり答える', ['1 台を回して、例に', '「入る・入らない」']], ['せーので開く', ['割れた例だけが、', '境い目の線に残る']], ['線を決める', ['話して決めた線は、', 'ことば帳に残る']]],
}
// ---- 色（アイコンと同じ、紺・珊瑚・水色）
const INK = '#10242c', CORAL = '#ff7355', PALE = '#dff1f6'
const T = {
  light: { hero: INK, ink: INK, sub: '#47606a', card: '#eff8fb', line: '#b9d9e3', paper: '#ffffff', mark: CORAL, low: '#a9d3e0' },
  dark: { hero: '#16323d', ink: '#e8f5f9', sub: '#a5c0ca', card: '#14272f', line: '#33545f', paper: '#ffffff', mark: CORAL, low: PALE },
}
// 境い目の波。y を真ん中に、長さ L の波をくり返す
const wave = (x0, x1, y, L, A) => { let d = `M${r1(x0)} ${r1(y)}`; for (let x = x0, k = 1; x < x1; x += L / 2, k = -k) d += `q${r1(L / 4)} ${r1(-A * k * 1.9)} ${r1(L / 2)} 0`; return d }
// アイコンの吹き出し。中に、上の珊瑚と下の水色が波で分かれて入る
const bubble = (x, y, w, h, m, id, { gap = 20, L = w * .78, A = h * .075, tail = h * .2, run = true }) => {
  const r = Math.min(h / 2, 92), cy = y + h * .5, far = x + w + L * 2
  const top = `${wave(x - L, far, cy - gap / 2, L, A)}V${r1(y - 9)}H${r1(x - L)}z`, low = `${wave(x - L, far, cy + gap / 2, L, A)}V${r1(y + h + 9)}H${r1(x - L)}z`
  const seas = shape(top, CORAL) + shape(low, PALE)
  return shape(`M${r1(x + w * .2)} ${r1(y + h - r * .22)}l${r1(-tail * .3)} ${r1(tail * .98)}q${r1(tail * .02)} ${r1(tail * .2)} ${r1(tail * .26)} ${r1(tail * .12)}l${r1(tail * 1.25)} ${r1(-tail * .8)}z`, PALE)
    + `<clipPath id="${id}"><rect x="${r1(x)}" y="${r1(y)}" width="${r1(w)}" height="${r1(h)}" rx="${r1(r)}"/></clipPath><g clip-path="url(#${id})">\n` + (run ? m.g([[0, {}], [m.loop, { x: -L }]], seas).replace('class="m', 'style="animation-timing-function:linear" class="m') : seas) + '</g>\n'
}
const card = (s, x, y, z, extra = '') => { const w = W(s, z, 7) + z * 1.5, h = z * 2.1; return rr(x - w / 2, y - h / 2, w, h, z * .55, '#ffffff', ` stroke="${INK}" stroke-width="${r1(z * .16)}"${extra}`) + text(s, x, y + z * .36, z, INK, 7, 'm') }
const plain = (s, x, y, z, on) => { const w = W(s, z, 7) + z * 1.3, h = z * 1.9; return rr(x - w / 2, y - h / 2, w, h, z * .5, '#ffffff', ` opacity="${on ? .68 : .75}"`) + text(s, x, y + z * .36, z, INK, 7, 'm') }

// ---- 冒頭の絵: 割れた 2 つの例が線の上でゆれ、話すと上と下に分かれる
function hero(w, th, stop) {
  const t = T[th], m = new Motion(14, stop), side = w >= 600, H = pick(w, 352, 286, 486, 424), P = pick(w, 40, 26, 30, 20)
  const bw = side ? pick(w, 452, 342) : w - P * 2, bh = pick(w, 274, 222, 284, 246), bx = w - bw - P + (side ? 6 : 0), by = side ? pick(w, 30, 24) : pick(w, 0, 0, 148, 128)
  const nz = pick(w, 72, 52, 66, 52), sz = pick(w, 24, 18, 20, 16.5), z = pick(w, 16, 12.2, 15.6, 12.6)
  let b = rr(0, 0, w, H, 18, t.hero) + text(DATA.name, P - 3, side ? pick(w, 150, 120) : pick(w, 0, 0, 84, 68), nz, '#ffffff', 9)
  const sy = side ? pick(w, 198, 157) : pick(w, 0, 0, 120, 99)
  b += side ? text(DATA.sub[0], P - sz * .4, sy, sz, CORAL, 9) + text(DATA.sub[1], P, sy + sz * 1.4, sz, CORAL, 9) : text(DATA.sub.join(''), P - sz * .4, sy, sz, CORAL, 9)
  b += bubble(bx, by, bw, bh, m, 'b', { gap: pick(w, 19, 15, 18, 15) })
  const cx = bx + bw / 2, lz = z * .94
  b += text('入る', cx, by + bh * .105, lz, INK, 9, 'm') + plain(DATA.inn, cx, by + bh * .105 + lz * 1.65, z, true)
  b += text('入らない', cx, by + bh * .955, lz, INK, 9, 'm') + plain(DATA.out, cx, by + bh * .955 - lz * 2.3, z, false)
  // 0〜3 秒は決まったあと。3.4 秒で線の上に戻り、ゆれて、7.5 秒と 9 秒に分かれる
  const mv = bh * .05, yy = [by + bh * .5 - z * 1.3, by + bh * .5 + z * 1.3]
  DATA.split.forEach((s, i) => { const d = i ? mv : -mv, g = i ? 9 : 7.5
    b += m.g([[0, {}], [3, {}], [3.5, { y: -d }], [4.2, { y: -d, r: i ? 2.2 : -2.2 }], [5, { y: -d, r: i ? -2 : 2 }], [5.8, { y: -d, r: i ? 2 : -2 }], [6.6, { y: -d, r: i ? -1.4 : 1.4 }], [7.2, { y: -d }], [g, { y: -d }], [g + .35, { y: d * .35 }], [g + .6, {}]], card(s, cx, yy[i] + d, z), cx, yy[i] + d) })
  return svg(w, H, m, b)
}

// ---- 使い方の 3 枚
function use(w, th, stop) {
  const t = T[th], m = new Motion(8, stop)
  const face = (x, y, k, up, c) => rr(x - 19 * k, y - 26 * k, 38 * k, 52 * k, 8 * k, c, ` stroke="${INK}" stroke-width="${r1(2.6 * k)}"`) + (up == null ? text('？', x, y + 8 * k, 22 * k, '#ffffff', 9, 'm') : up ? circ(x, y, 9.5 * k, 'none', ` stroke="${INK}" stroke-width="${r1(4 * k)}"`) : line(`M${r1(x - 8 * k)} ${r1(y - 8 * k)}l${r1(16 * k)} ${r1(16 * k)}m0 ${r1(-16 * k)}l${r1(-16 * k)} ${r1(16 * k)}`, INK, r1(4 * k)))
  const three = (x, k, f) => [-1, 0, 1].map(i => f(x + i * 46 * k, i + 1)).join('')
  const art = [
    (x, y, k) => three(x, k, (q, i) => m.g([[0, {}], [.6 + i * .6, {}], [.85 + i * .6, { y: -9 * k }], [1.15 + i * .6, {}]], face(q, y, k, null, '#35606f'))),
    (x, y, k) => three(x, k, (q, i) => m.g([[0, {}], [1, {}], [1.2, { o: 0 }], [3.2, { o: 0, s: .7 }], [3.4, { s: 1.16 }], [3.65, {}]], face(q, y, k, i !== 1, i !== 1 ? CORAL : PALE), q, y)
      + m.g([[0, { o: 0 }], [1, { o: 0 }], [1.2, {}], [3.15, {}], [3.3, { o: 0 }]], face(q, y, k, null, '#35606f'), 0, 0, true)),
    (x, y, k) => { const ww = 124 * k, h = 78 * k, id = `u${Math.round(x)}${Math.round(y)}`
      return bubble(x - ww / 2, y - h / 2 - 5 * k, ww, h, m, id, { gap: 7 * k, L: ww * .8, A: h * .08, run: false })
        + m.g([[0, {}], [4, {}], [4.3, { y: -19 * k }], [5.1, { y: -19 * k, r: -4 }], [5.9, { y: -19 * k, r: 4 }], [6.4, { y: -19 * k }], [6.7, { y: 3 * k }], [6.9, {}]], rr(x - 30 * k, y + 5 * k, 60 * k, 19 * k, 6 * k, '#ffffff', ` stroke="${INK}" stroke-width="${r1(2.4 * k)}"`) + rr(x - 20 * k, y + 12.6 * k, 40 * k, 4 * k, 2, INK), x, y + 14 * k) },
  ]
  const [b, H] = steps(w, m, { text, mid }, DATA.steps.map(([n, d], i) => ({ t: n, d, art: art[i] })), { card: t.card, line: t.line, ink: t.ink, sub: t.sub, w1: 9, w2: 7 })
  return svg(w, H, m, b)
}

// ---- 見出し: 吹き出しの中の境い目が動く
export const heads = [['use', '使い方'], ['screens', '画面']]
export function head(i, th, stop) {
  const t = T[th], m = new Motion(5, stop), z = 21.5, s = heads[i][1]
  return svg(Math.ceil(68 + W(s, z, 9) + 2), 46, m, (th === 'light' ? rr(1, 2, 54, 40, 12, INK) : '') + bubble(7, 7, 42, 26, m, 'h', { gap: 3.4, L: 34, A: 2.6, tail: 6 }) + text(s, 66, 32, z, t.ink, 9))
}
export const store = th => storeButton({ text, W }, 'App Store でさかいめを見る', CORAL, INK, 9)
export const FIGS = { hero: [hero, 14], use: [use, 8] }

if (process.argv[1]?.endsWith('gen.mjs')) build({ figs: FIGS, heads, head, store, storeText: 'App Store でさかいめを見る',
  alt: { hero: `さかいめ。${DATA.sub.join('')} 線の上で割れていた例が、話すと「入る」と「入らない」に分かれる`, use: DATA.steps.map(([n, d], i) => `${i + 1}. ${n}: ${d.join('')}`).join('。') },
  photos: { screens: 'アプリの画面 4 枚。せーので開いた画面、答える画面、ことば帳、言葉を選ぶ画面' } })
