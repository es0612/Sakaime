# さかいめ: App Store に出す文と申告の案

- 作った日: 2026-12-28。状態: 2026-12-28 に shinya が文・画像・ページの案を OK。同じ日に App Store Connect（ASC）へ全部入れ、18:31 JST に 1.0 (2) を審査に提出した。12-31 00:32 JST に通り、shinya の OK で 08:18 JST に公開した（元のコミットは 7b22303。タグ v1.0 はここに付ける）
- 元にしたもの: main の 232270f のコードと `docs/concept.md`。アプリ ID 6852927299、Bundle ID com.asapapalab.Sakaime
- これからの版も手動で公開する。公開の前に shinya の OK をもらう

## 1. 名前・サブタイトル・カテゴリ

| 項目 | 案 | 字数（上限） |
| --- | --- | --- |
| 名前 | さかいめ - 言葉のズレをそろえる | 17（30） |
| サブタイトル | 「完了」って、どこまで？を例で決める | 18（30） |
| 1 番目のカテゴリ | 仕事効率化 | — |
| 2 番目のカテゴリ | ライフスタイル | — |
| 価格 | 無料（広告・アプリ内課金なし） | — |
| 端末 | iPhone だけ（iOS 17 以上） | — |

名前に説明を足すのは、「さかいめ」だけでは何のアプリか分からず、検索でも見つけにくいため。ホーム画面の名前は「さかいめ」のまま。

## 2. プロモーション用テキスト（170 字まで）

「終わった？」「終わったよ」なのに、話がかみ合わない。同じ言葉でも、人によって「どこまで」が違います。5 つの例に「入る・入らない」でこっそり答えて、せーので開く。割れた所だけ話せば、言葉の境い目がそろいます。

## 3. 説明文（4000 字まで）

「完了しました」と聞いたのに、まだ本番に出ていなかった。
「片付けたよ」と言うのに、床に 1 つ落ちている。

どちらもうそはついていません。同じ言葉でも、人によって「どこまで」が違うだけです。
さかいめは、その境い目を、チームや家族でそろえるアプリです。

【使い方】
1. 言葉を 1 つ選ぶ
2. iPhone を回して、1 人ずつ 5 つの例に「入る・入らない」で答える
3. 全員がそろったら、せーので開く
4. 答えが割れた例だけを話して、どちらかに決める

【定義の文章は書きません】
「完了とは何か」を文章にしようとすると、なかなか決まりません。「テストは通った。本番はまだ」は完了に入る？ 具体的な例に線を引くだけなので、どこがズレているかがすぐ見えます。

【声の大きい人に引っぱられません】
全員が答え終わるまで、ほかの人の答えは見えません。

【決めた線は、ことば帳に】
決めた境い目は、ことば帳に残ります。次に迷ったら、見返すだけです。

【最初から 21 語】
・仕事: 完了、急ぎ、確認した、共有した、決まった など 10 語
・家族: 片付いた、すぐやる、宿題が終わった、お手伝い など 11 語
・よく食い違う言葉は、自分でも足せます

【知っておいてほしいこと】
・2〜6 人で、1 台の iPhone を回して使います。離れた場所の人とは使えません
・通信はしません。決めた線は iPhone の中だけに残ります
・誰がどう答えたかは残しません
・広告、アプリ内課金、アカウント登録はありません

## 4. キーワード（100 字まで、カンマ区切り）

定義,すり合わせ,認識合わせ,意味,用語,会議,チーム,仕事,家族,夫婦,子育て,話し合い,コミュニケーション,ルール,誤解,合意,価値観,ふりかえり,アイスブレイク,お手伝い

## 5. スクリーンショット（6.9 インチ、1320×2868）

`docs/store/screenshots/` の 4 枚。一言の下は、シミュレータで人と同じ順に操作して撮った本物の画面。

| 順 | 一言 | 画面 |
| --- | --- | --- |
| 1 | 「完了」って、どこまで？ | せーの（2 つ割れている） |
| 2 | 1台を回して、伏せて答える | 答える |
| 3 | 決めた線は、ことば帳に残る | ことば帳 |
| 4 | 仕事も家族も、21語から | 言葉を選ぶ（家族） |

撮り直しは `screenshots` ワークフロー（撮り方 `app/SakaimeScreens/`、一言 `docs/store/screenshots/compose.swift`）。

## 6. 年齢区分の質問の答え

暴力・性的な内容・ギャンブル・Web の自由な閲覧・ユーザー同士のやりとり・位置情報の共有・広告・課金は、どれも「なし／いいえ」。見込みは 4+。自分で足した言葉は端末の中だけで、ほかの人には公開されない。

## 7. App のプライバシー

「データを収集していない」。通信も計測も外部の SDK も無い。`app/Resources/PrivacyInfo.xcprivacy` とも合う。

## 8. URL（2026-12-28 に公開）

| 項目 | URL |
| --- | --- |
| サポート | https://es0612.github.io/Sakaime/ |
| プライバシーポリシー | https://es0612.github.io/Sakaime/privacy-policy.html |

元のファイルは `docs/store/site/`。直すときはここを直し、同じ中身を `gh-pages` ブランチに置く。

## 9. 配信の設定（リピ筋にそろえた）

| 項目 | 設定 |
| --- | --- |
| 配信する国 | 中国本土を外した全部（画面は日本語だけ） |
| 公開のしかた | 審査に通った後、手動で公開 |
| 第三者のコンテンツ | 含まない（お題とアイコンは自作） |
| 著作権 | 2026 AsaPapaLab |
| サインイン | 不要 |
| Mac・Vision Pro での配信 | しない（iPhone だけ） |
| 版 | 1.0 (2)（main の 7b22303） |

## 10. 審査のためのメモ

リピ筋とふわふわシマエナガは、最初の審査で実機の画面収録と説明を求められた（Guideline 2.1）。同じ往復を減らすため、下の文を最初から入れ、実機の画面収録（71 秒）も付けた。

> Sakaime (さかいめ, "boundary") helps a team or family agree on what an everyday word covers, such as "done" or "tidied up". No sign-in or setup is needed, and one person can test it by answering for everyone.
>
> How to use:
> 1. On the first tab, tap a word, for example "完了" (done).
> 2. Tap "2人で始める" (start with 2 people). Names are optional.
> 3. Tap "準備できた" (ready). For each of the five examples, tap "入る" (included) or "入らない" (not included), then tap the button at the bottom to confirm and pass the phone.
> 4. Answer again as the second person, choosing differently for at least one example.
> 5. Tap "せーので開く" (reveal). Only the examples with different answers appear on the boundary line. Choose a side for each one.
> 6. Tap "ことば帳に残す" (save). The result appears in the second tab, where it can be deleted.
>
> In the first tab, "自分で足した" lets the user add their own word with five examples.
>
> Privacy: The app makes no network connections. Saved words stay on the device. Participant names and individual answers are not saved.
>
> External services: None. The app uses only Apple frameworks (SwiftUI and SwiftData). There are no third-party SDKs, servers, analytics, ads, in-app purchases, or AI services. The app works the same in every region, and its interface is in Japanese.
>
> Screen recording: attached. It was captured on a physical iPhone 16 Pro running iOS 27.3.1 with version 1.0 (2), and shows the full flow from launching the app to saving a word. The Home Screen at the start is blurred for privacy. The recording has no audio because the app plays no sound.
