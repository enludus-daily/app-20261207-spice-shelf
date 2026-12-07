# App Store 提出の準備

> 名前・説明・キーワードなどの正本は `docs/app-store.json`（`.github/workflows/asc.yml` の metadata が App Store Connect に API で入れる）。ここは審査の危険と、本人がすることの記録。

| 項目 | 内容 |
|---|---|
| Bundle ID | com.enludus.daily.030 |
| アプリ名 | かくし味：毎日の調味料当て / Secret Spice: Daily Dish Quiz（AI が決めた。本人の許可 2026-11-04） |
| サポート URL | https://github.com/enludus-daily/app-20261207-spice-shelf/issues |
| プライバシーポリシー URL | https://github.com/enludus-daily/app-20261207-spice-shelf/blob/main/PRIVACY.md |
| 年齢区分の答え | すべて「なし」の想定（暴力・ギャンブル・Web 閲覧・生成 AI・ユーザーどうしのやりとり なし。酒・たばこの表示なし）。本人が入力 |
| 輸出コンプライアンス | `ITSAppUsesNonExemptEncryption = NO`（標準の暗号だけ。ビルドの答えは asc が NO で入れる） |

## 審査の危険

- 4.3(b) の種類に当たらない理由：懐中電灯・効果音・壁紙・単純なタイマー・占いなどではなく、決まり（緑・黄・灰・同じ系統のふち・段の数・4 回外すとヒント）と 78＋10 皿の手で用意したデータを持つ推理パズル
- 既存のアプリとの意味のある違い：料理の単語を当てる型（Foodle Words など）や写真から料理名を当てる型（Food Quiz など）ではなく、「料理を見て、使った調味料 5 つの組み合わせと量の順」を棚から当てる。料理の一言で、どこの料理か・なぜその調味料かが分かる
- 長く使える価値（4.2）：毎日 0 時に変わる今日の一皿（全員同じ）・続けた日・見つけた瓶 49・何回目で当てたかの記録・共有。78 皿を 1 周ごとに違う順で出す
- 他社の名前・商標・見た目を使っていないか：名前・説明・キーワードに他社のアプリ名・商標（言葉当てゲームの名前など）を入れていない。「毎日 1 問・色のヒント・答えの見えない格子の共有」の仕組みだけ借り、絵・名前・題材はオリジナル。料理・調味料の名前は一般名
- 前の日までのアプリとの違い：12/6 わたりかぜ（高い空・群れ）、12/3 ひかりの調香室（白い調香室・ガラス・パステル）と違い、明るい台所のクリームのタイルと木の棚・色とりどりの瓶・湯気の立つ料理・暖色。料理名はセリフ体の斜体
- Apple Intelligence：使わない

## 収益の道筋（本人が選ぶ）

- 買い切りの Pro ¥480（StoreKit 2、com.enludus.daily.030.pro）。中身・比べたアプリ・勝算の表は README の「課金」
- 理由：皿は毎日 1 つずつ過去の皿に増えるが、新しいデータを足し続ける約束はしないので、サブスクにしない。広告は入れない（データの収集なしを保つ）

## App プライバシーの答え（下書き。申告は本人。公開 API がない）

- データの収集：**なし**（根拠：通信しない、解析・広告 SDK なし、保存は端末の UserDefaults だけ）
- トラッキング：なし
- Privacy manifest：`App/Resources/PrivacyInfo.xcprivacy`（UserDefaults: CA92.1）

## スクリーンショット

CI の artifact `screenshots`（iPhone Duo のシミュレータ）。日本語：home_ja・play_ja・hint_ja・board_ja・result_ja・archive_ja。英語：home@en・play@en・hint@en・result@en・proarchive@en・prostats@en。審査用の課金の画像 `docs/iap/paywall.png` は、TestFlight（サンドボックスで商品が読める）で撮る（CI では商品が読めず「いまは購入できません」の画面になるため）

## 本人がすること

- [ ] 枠 030 の App を App Store Connect に足す（足したら daily-ideas の slots.json を free → 次のセッションが TestFlight・products・metadata を出す）
- [ ] App プライバシーを申告する（API がない）
- [ ] 年齢区分を答える
- [ ] TestFlight で動作を確かめる（内部テストのグループ `daily-internal` に自動で配信される）
- [ ] スクリーンショットを確かめる
- [ ] 審査に提出する
