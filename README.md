# さかいめ

「完了」って、どこまで？ 具体例に「入る・入らない」でこっそり答えて、せーので開く。割れた例だけ話せば、言葉の境い目がそろう iPhone アプリ。

- 誰の何を: チームや家族で、同じ言葉を違う意味で使ったまま話が進み、後から食い違いに気づく人のために
- 画面: 答える → せーの → ことば帳
- 通信なし。1台を回して使い、データは端末の中だけに置く

くわしくは [docs/concept.md](docs/concept.md)、触れる試作は [docs/prototype.html](docs/prototype.html)（ブラウザで開く）。

## 開発

- `app/Sakaime.xcodeproj` を Xcode で開く。iOS 17 以上、SwiftUI / SwiftData / Swift Testing
- プロジェクトの元は `app/project.yml`（XcodeGen）。変えて push すると、`xcodeproj` ワークフローがプロジェクトを作り直し、テストを流してコミットする
- 作業は Issue ごとに進める
