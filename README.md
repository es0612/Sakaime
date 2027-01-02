<h1><a href="https://apps.apple.com/jp/app/id6852927299"><!-- 絵:hero --><picture><source media="(min-width: 481px)" srcset="docs/readme/hide.svg" width="0" height="0"><source media="(prefers-color-scheme: dark)" srcset="docs/readme/hero-narrow-dark.svg"><img src="docs/readme/hero-narrow-light.svg" width="100%" align="absbottom" alt=""></picture><picture><source media="(max-width: 480px), (min-width: 668px) and (max-width: 767px), (min-width: 932px)" srcset="docs/readme/hide.svg" width="0" height="0"><source media="(prefers-color-scheme: dark)" srcset="docs/readme/hero-compact-dark.svg"><img src="docs/readme/hero-compact-light.svg" width="100%" align="absbottom" alt=""></picture><picture><source media="(max-width: 667px), (min-width: 768px) and (max-width: 931px), (min-width: 1266px)" srcset="docs/readme/hide.svg" width="0" height="0"><source media="(prefers-color-scheme: dark)" srcset="docs/readme/hero-mid-dark.svg"><img src="docs/readme/hero-mid-light.svg" width="100%" align="absbottom" alt=""></picture><picture><source media="(max-width: 1265px)" srcset="docs/readme/hide.svg" width="0" height="0"><source media="(prefers-color-scheme: dark)" srcset="docs/readme/hero-dark.svg"><img src="docs/readme/hero-light.svg" align="absbottom" alt="さかいめ。「完了」って、どこまで？ 線の上で割れていた例が、話すと「入る」と「入らない」に分かれる"></picture><!-- /絵 --></a></h1>

**さかいめ**: 「完了」って、どこまで？ 具体例に「入る・入らない」でこっそり答えて、せーので開く。割れた例だけ話せば、言葉の境い目がそろう iPhone アプリ。

<p><a href="https://apps.apple.com/jp/app/id6852927299"><!-- 絵:store --><picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/store-dark.svg"><img src="docs/readme/store-light.svg" align="absbottom" alt="App Store でさかいめを見る"></picture><!-- /絵 --></a></p>

App Store: [さかいめ](https://apps.apple.com/jp/app/id6852927299)（無料。広告とアプリ内課金はありません。iPhone、iOS 17 以上）

[使い方](#use) ／ [画面](#screens) ／ [開発メモ](#dev)

<h2><a id="use"></a><!-- 絵:h-use --><picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/h-use-dark.svg"><img src="docs/readme/h-use-light.svg" align="absbottom" alt="使い方"></picture><!-- /絵 --></h2>

<p><!-- 絵:use --><picture><source media="(min-width: 481px)" srcset="docs/readme/hide.svg" width="0" height="0"><source media="(prefers-color-scheme: dark)" srcset="docs/readme/use-narrow-dark.svg"><img src="docs/readme/use-narrow-light.svg" width="100%" align="absbottom" alt=""></picture><picture><source media="(max-width: 480px), (min-width: 668px) and (max-width: 767px), (min-width: 932px)" srcset="docs/readme/hide.svg" width="0" height="0"><source media="(prefers-color-scheme: dark)" srcset="docs/readme/use-compact-dark.svg"><img src="docs/readme/use-compact-light.svg" width="100%" align="absbottom" alt=""></picture><picture><source media="(max-width: 667px), (min-width: 768px) and (max-width: 931px), (min-width: 1266px)" srcset="docs/readme/hide.svg" width="0" height="0"><source media="(prefers-color-scheme: dark)" srcset="docs/readme/use-mid-dark.svg"><img src="docs/readme/use-mid-light.svg" width="100%" align="absbottom" alt=""></picture><picture><source media="(max-width: 1265px)" srcset="docs/readme/hide.svg" width="0" height="0"><source media="(prefers-color-scheme: dark)" srcset="docs/readme/use-dark.svg"><img src="docs/readme/use-light.svg" align="absbottom" alt="1. こっそり答える: 1 台を回して、例に「入る・入らない」。2. せーので開く: 割れた例だけが、境い目の線に残る。3. 線を決める: 話して決めた線は、ことば帳に残る"></picture><!-- /絵 --></p>

- 誰の何を: チームや家族で、同じ言葉を違う意味で使ったまま話が進み、後から食い違いに気づく人のために
- 画面: 答える → せーの → ことば帳
- 通信なし。1台を回して使い、データは端末の中だけに置く

<h2><a id="screens"></a><!-- 絵:h-screens --><picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/h-screens-dark.svg"><img src="docs/readme/h-screens-light.svg" align="absbottom" alt="画面"></picture><!-- /絵 --></h2>

<p><!-- 絵:screens --><picture><source media="(max-width: 667px)" srcset="docs/readme/screens-tall.webp"><img src="docs/readme/screens.webp" width="100%" alt="アプリの画面 4 枚。せーので開いた画面、答える画面、ことば帳、言葉を選ぶ画面"></picture><!-- /絵 --></p>

<h2><a id="dev"></a>開発メモ</h2>

くわしくは [docs/concept.md](docs/concept.md)、触れる試作は [docs/prototype.html](docs/prototype.html)（ブラウザで開く）。

- `app/Sakaime.xcodeproj` を Xcode で開く。iOS 17 以上、SwiftUI / SwiftData / Swift Testing
- プロジェクトの元は `app/project.yml`（XcodeGen）。変えて push すると、`xcodeproj` ワークフローがプロジェクトを作り直し、テストを流してコミットする
- 作業は Issue ごとに進める

### この README の絵

絵は `docs/readme/gen/gen.mjs` が作ります。SVG は手で直さず、文や数字は `gen.mjs` の `DATA` を直して流します（`docs/readme/` の SVG と、この README の絵のタグが入れ替わります）。画面の画像（`docs/readme/screens*.webp`）は、ストアの画像を並べて小さくしたものです。

```bash
npm i --no-save opentype.js @expo-google-fonts/noto-sans-jp && node docs/readme/gen/gen.mjs
```
