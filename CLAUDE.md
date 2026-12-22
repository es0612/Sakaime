# さかいめ の開発ルール

- 日本語で回答する。コミットメッセージ・Issue・PR も日本語で書く
- イシュー駆動で小さく進める。1 つの Issue を 1 つの PR にし、Issue の「やらないこと」には手を出さない
- 技術は SwiftUI / SwiftData / Swift Testing。外部ライブラリと通信は、Issue で決めない限り足さない
- TDD で進める。判定や集計は View から切り離した型に置き、先にテストを書く
- 迷ったら `docs/concept.md` の「守ること」に合わせる。`docs/prototype.html` は画面の見本で、名前・値段・中身はサンプル
- Xcode プロジェクトの設定は `app/project.yml` を直す。`app/Sakaime.xcodeproj` を手で直さない
- `go` ラベルを付けるのは Shinya だけ
