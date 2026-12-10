# MachiNow

> **新しいアプリ（Flutter版 0.8）は [`machinow_flutter/`](machinow_flutter/) にあります。** iPhone・Android・Web を1つのコードで動かします。実行方法と構成は [machinow_flutter/README.md](machinow_flutter/README.md) を見てください。以下は以前の Java（Android）版 0.6 の説明です。
>
> **The new app (Flutter, version 0.8) is in [`machinow_flutter/`](machinow_flutter/).** One codebase for iPhone, Android and the web. See [machinow_flutter/README.md](machinow_flutter/README.md) to run it. Everything below describes the older Java (Android) prototype, version 0.6.


[日本語](#日本語) | [English](#english)

---

## 日本語

お気に入りのインド・ネパール料理店が今どれくらい混んでいるかを、行く前に確認できるAndroidアプリです。1つのアプリにお客様向けと店舗向けの2つの画面があります。

- **お客様向け**：名前でサインインし、近くのお店を近い順に表示。「curry」「momo」「biryani」「Nepali」などで検索できます。お店を開くと、空席の有無、お店が出している待ち時間、普段の混む時間帯がわかります。
- **店舗向け（手間がかからないことを重視）**：最初に一度だけ設定（店名、料理の種類、エリア、席数、混む時間帯）。あとはワンタップで **空席あり／混雑中／満席** を切り替え、必要なら待ち時間（10・20・30・45分、1時間）も選べます。より細かく管理したいお店は **席数を正確に数える** をオンにすると、−／＋ボタンで席数を管理できます。取り消し、営業中／休業の切り替え、設定の編集にも対応しています。

お店の状況を変更できるのはそのお店のスタッフだけで、お客様は見ることしかできません。
席の予約機能は今はいったん外しています。今後、店舗が選べる設定として戻す可能性があります。

### 使用技術

- Java（Android）
- Android SDK（minSdk 24 / targetSdk 35）、AndroidX AppCompat、RecyclerView、Material Components
- 位置情報：Android標準の位置情報機能（無料）
- データ保存：端末内（サーバーは未実装）

### 開き方・実行方法

1. Android Studio を開き、**Open** → `settings.gradle` があるフォルダを選びます。
2. 画面下の「Gradle sync」が終わるまで待ちます。初回は5〜10分かかることがあります。足りないSDKのインストールやAndroid Gradle Pluginの更新を求められたら、承認してください。
3. 上のツールバーで端末を選び（Device Managerのエミュレーター、またはUSBデバッグをオンにしたAndroid端末）、緑の ▶ **Run** ボタンを押します。

**1台で両方の画面を試す方法**：「For restaurants」を選んでお店を設定し、状況をタップします。戻って「For customers」を選ぶと、そのお店が表示されます（サーバーができるまでは、同じ端末内でのみ両方の画面がつながります）。

**エミュレーターの位置情報**：⋯（Extended controls）→ Location で東京の場所を設定し、アプリを開き直してください。位置情報がない場合は、渋谷駅からの距離で表示されます。

### 構成

- `StartActivity`：最初の2つの選択画面。`SignInActivity`：名前だけのサインイン（端末内）
- `MainActivity` ＋ `PlaceAdapter`：お客様向けの一覧と検索
- `PlaceDetailActivity`：お客様向けのお店の詳細
- `SetupActivity`：お店の初期設定。`StaffActivity`：状況を変える画面（大きな3つのボタン、任意で席数カウント）
- `Place`：判定ルールをすべてまとめたクラス（Androidのコードを含まないのでテストしやすい）。`StatusUi`：状況の表示文と色を共通化
- `PlaceStore`：端末内へのデータ保存。サンプルのお店もここにあります
- `LocationHelper`：端末の位置情報の取得

### 前提・仮の設定

- サンプルのお店の名前・数値はすべて架空です
- 画面の文字はすべて `res/values/strings.xml` にまとめてあるので、`values-ja` を追加すれば日本語版にできます
- 徒歩時間 ＝ 直線距離 × 1.3 ÷ 分速80m
- クイックモード：スタッフがタップした状況をそのまま表示。カウントモード：全席埋まり＝満席、待ちの人がいる・または80%以上埋まり＝混雑中、40%以上＝通常、それ未満＝空席あり
- 待ち時間はお店が入力した値をそのまま表示します。座れない状態で待ち時間が入力されていない場合は「店舗でお問い合わせください」と表示します
- 銀行・病院・役所は今はいったん外しています。今後戻す可能性があります

---

## English

See how busy your favorite Indian or Nepali restaurant is before you go. Two sides in one app:

- **For customers:** sign in with your name, see nearby restaurants (nearest first) and search
  ("curry", "momo", "biryani", "Nepali"). Open one to see if there are seats, the wait the
  restaurant posted and its usual busy hours.
- **For restaurants (made to be effortless):** set up once (name, kind of food, area, seats, busy
  hours). Then one tap: **Seats free / Getting busy / Full**, plus an optional wait time chip
  (10, 20, 30, 45 min, 1 h). Restaurants that want more can turn on **Count seats exactly** for
  − / + buttons. Undo, Open/Closed switch, Edit setup.

Only a restaurant's own staff can change its status. Customers can only look.
Holding a spot (reservations) was removed for now; it can come back later as an opt-in setting.

### Built with

- Java (Android)
- Android SDK (minSdk 24 / targetSdk 35), AndroidX AppCompat, RecyclerView, Material Components
- Location: Android's built-in location services (free)
- Storage: on the phone (no server yet)

### How to open and run it

1. Open Android Studio → **Open** → pick the folder that has `settings.gradle`.
2. Wait for "Gradle sync" to finish (bottom bar). The first time can take 5–10 minutes.
   If it offers to install a missing SDK or upgrade the Android Gradle Plugin, accept.
3. Pick a phone in the top toolbar (an emulator from Device Manager, or your own Android phone
   with USB debugging on) and press the green ▶ **Run** button.

**Try both sides on one phone:** choose "For restaurants", set one up and tap a status, then go back and
choose "For customers" and find your restaurant. (Until there is a server, the two sides only
meet on the same phone.)

**Emulator location:** ⋯ (Extended controls) → Location → set a place in Tokyo, then reopen the app.
Without a location, distances are measured from Shibuya Station.

### What is in it

- `StartActivity` — the two big choices. `SignInActivity` — name-only sign-in (local).
- `MainActivity` + `PlaceAdapter` — customer list and search.
- `PlaceDetailActivity` — restaurant details for customers.
- `SetupActivity` — restaurant setup. `StaffActivity` — the live screen: 3 big buttons, optional counts.
- `Place` — all the rules (no Android code, easy to test). `StatusUi` — shared status text and colors.
- `PlaceStore` — saves everything on this phone; sample restaurants live here.
- `LocationHelper` — phone location (free, built into Android).

### Guesses to know about

- Sample restaurants, names and numbers are all made up.
- All screen text is in `res/values/strings.xml`, so a Japanese version can be added as `values-ja`.
- Walking time = straight-line distance × 1.3 ÷ 80 m per minute.
- Quick mode: status is whatever staff tapped. Count mode: Full = every seat taken, Busy = anyone
  waiting or 80%+ taken, Normal = 40%+, Seats free = less.
- Wait time is whatever the restaurant posts. If customers can't sit and no wait is posted, it says
  "ask at the restaurant".
- Banks, hospitals and offices were removed for now; they can come back later.
