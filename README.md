# MachiNow (v0.6)

[日本語](#日本語) | [English](#english)

## 日本語

インド・ネパール料理のお店が今どれくらい混んでいるか、行く前に見られるAndroidアプリです。お客さん用とお店用の画面があります。

- お客さん用：近いお店から順に表示。「curry」「momo」などで検索できます。お店を開くと空席があるか、待ち時間、混む時間帯が見られます。
- お店用：最初に店名や席数などを設定して、あとは「空席あり／混雑中／満席」をタップするだけです。待ち時間も選べます。席数をちゃんと数えたいお店は＋／－ボタンも使えます。

まだサーバーはないので、データはスマホの中だけに保存しています。同じスマホならお店用で変えた状態がお客さん用に出ます。

### 使ったもの

- Java（Android）
- minSdk 24 / targetSdk 35
- AndroidX、RecyclerView、Material Components
- 位置情報はAndroidの LocationManager

### 動かし方

1. Android Studio で、`settings.gradle` があるフォルダを開く
2. Gradle sync が終わるまで待つ
3. エミュレーターかスマホを選んで Run

位置情報がないときは渋谷駅からの距離で表示します。

### メモ

- サンプルのお店は全部架空です
- 徒歩時間は 直線距離 × 1.3 ÷ 80m/分 で計算しています
- 予約機能はいったん外しました

---

## English

An Android app to check how busy an Indian or Nepali restaurant is before you go. It has a customer side and a restaurant side.

- Customers: see restaurants nearest first and search ("curry", "momo" etc). Open one to see if there are seats, the wait time and the usual busy hours.
- Restaurants: set up the name, seats etc once, then just tap "Seats free / Getting busy / Full". You can also pick a wait time. If you want to count seats exactly there are + / - buttons.

There is no server yet, so data is only saved on the phone. On the same phone, what you set on the restaurant side shows up on the customer side.

### Built with

- Java (Android)
- minSdk 24 / targetSdk 35
- AndroidX, RecyclerView, Material Components
- Android LocationManager for location

### How to run

1. Open the folder with `settings.gradle` in Android Studio
2. Wait for Gradle sync to finish
3. Pick an emulator or phone and press Run

If there is no location, distances are from Shibuya Station.

### Notes

- all sample restaurants are made up
- walking time = straight distance × 1.3 ÷ 80 m per min
- reservations are removed for now
