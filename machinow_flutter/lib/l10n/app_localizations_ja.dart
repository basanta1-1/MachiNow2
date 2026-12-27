// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTagPreview => '試用版';

  @override
  String seatAlert(String name) {
    return '$name に空席が出ました';
  }

  @override
  String get seatAlertView => '見る';

  @override
  String get searchHint => 'カレー、モモ、ビリヤニ、店名で検索…';

  @override
  String get clearSearch => '検索をクリア';

  @override
  String get filterAll => 'すべて';

  @override
  String get filterSeatsFree => '空席あり';

  @override
  String resultsCount(int count) {
    return 'お店 $count件';
  }

  @override
  String get sortTooltip => '並べ替え';

  @override
  String get sortNearest => '近い順';

  @override
  String get sortSeatsFree => '空席ありを先に';

  @override
  String get useMyLocation => '現在地を使う';

  @override
  String get noResultsTitle => '該当するお店がありません';

  @override
  String get noResultsBody => '別の料理で探すか、条件を解除してください。';

  @override
  String get restoreTitle => 'サンプルのお店を元に戻しますか？';

  @override
  String get restoreBody => '架空のサンプル店を最初の状態に戻します。この端末で登録したあなたのお店はそのまま残ります。';

  @override
  String get cancel => 'キャンセル';

  @override
  String get restore => '元に戻す';

  @override
  String get previewNote => 'プレビュー版：お店と数字はサンプルです。';

  @override
  String get restoreSamples => 'サンプルのお店を元に戻す';

  @override
  String updatedAgo(String ago) {
    return '$agoに更新';
  }

  @override
  String get notJoinedShort => '未参加';

  @override
  String get noLongerListed => 'このお店は掲載されていません。';

  @override
  String get directions => '経路';

  @override
  String get notifyMe => '空席を通知';

  @override
  String willNotify(String name) {
    return 'MachiNowを開いている間、$name に空席が出たらお知らせします。';
  }

  @override
  String get notJoinedLong => 'このお店はまだ MachiNow に参加していないため、リアルタイム情報はありません。';

  @override
  String get closedNow => 'ただいま営業時間外です。';

  @override
  String get outdatedLong => 'しばらく更新がないため、古い情報は表示していません。';

  @override
  String get rightNow => 'いまの状況';

  @override
  String get metricSeatsOpen => '空席';

  @override
  String get metricWaiting => '待ち人数';

  @override
  String get metricWait => '待ち時間';

  @override
  String get metricNone => 'なし';

  @override
  String get metricAsk => '店頭で確認';

  @override
  String get usuallyBusy => '混みやすい時間';

  @override
  String trustJoined(String ago) {
    return '状況を更新できるのはこのお店のスタッフだけです。最終更新：$ago。';
  }

  @override
  String get trustNotJoined => '更新できるのはお店のスタッフだけなので、うその情報は投稿できません。';

  @override
  String get countSeatsTitle => '席数を正確に数える';

  @override
  String get countSeatsSubtitle => '任意。3つのボタンの代わりに − / + を使います。';

  @override
  String get undo => '取り消す';

  @override
  String get editSetup => '設定を編集';

  @override
  String get welcomeTitle => '空席をお客様に伝えましょう';

  @override
  String get welcomeBody => '最初に一度設定するだけ。あとはワンタップで、空席あり・混雑中・満席を近くのお客様に伝えられます。';

  @override
  String get welcomePoint1 => 'レジ横のスマホからワンタップで更新';

  @override
  String get welcomePoint2 => '状況を変えられるのはお店のスタッフだけ';

  @override
  String get welcomePoint3 => '待ち時間を出せば、来店前にわかります';

  @override
  String get setUpRestaurant => 'お店を登録する';

  @override
  String get open => '営業中';

  @override
  String get closed => '休業';

  @override
  String get customersSee => 'お客様の表示 ';

  @override
  String lastUpdate(String ago) {
    return '最終更新：$ago';
  }

  @override
  String get notVerifiedNote =>
      'MachiNowが電話またはGoogleマップの掲載情報でお店を確認すると、お客様に表示されます。通常1日以内に確認します。';

  @override
  String get outdatedWarning =>
      '3時間以上更新がないため、お客様には「最近の更新なし」と表示されています。下のボタンを押すと再び表示されます。';

  @override
  String get levelSeatsFree => '空席あり';

  @override
  String get levelGettingBusy => '混雑中';

  @override
  String get levelFull => '満席';

  @override
  String get howIsItNow => 'いまの状況は？';

  @override
  String get exactCounts => '正確な人数';

  @override
  String get seatsTaken => '使用中の席';

  @override
  String get allSeatsTaken => '満席';

  @override
  String seatsOpenCount(int count) {
    return '空席 $count';
  }

  @override
  String get peopleWaiting => '待っている人';

  @override
  String get countPeopleNotGroups => '組数ではなく人数で数えます';

  @override
  String minusOne(String label) {
    return '$label を1減らす';
  }

  @override
  String plusOne(String label) {
    return '$label を1増やす';
  }

  @override
  String get waitTimeOptional => '待ち時間（任意）';

  @override
  String get notSure => 'わからない';

  @override
  String get liveNow => 'MachiNow に掲載されました';

  @override
  String get setupSaved => '設定を保存しました';

  @override
  String get editSetupTitle => '設定を編集';

  @override
  String get restaurantName => '店名';

  @override
  String get enterName => '店名を入力してください';

  @override
  String get area => 'エリア';

  @override
  String get areaHint => '例：渋谷';

  @override
  String get enterArea => 'エリアを入力してください';

  @override
  String get numberOfSeats => '席数';

  @override
  String seatsRange(int max) {
    return '1〜$maxの数字を入力してください';
  }

  @override
  String get pricePerPerson => 'おひとりの予算';

  @override
  String get priceUnder1000 => '1,000円未満';

  @override
  String get price1000to2000 => '1,000〜2,000円';

  @override
  String get priceOver2000 => '2,000円以上';

  @override
  String get whatYouServe => '料理の種類';

  @override
  String get pickAtLeastOne => '1つ以上選んでください';

  @override
  String get usuallyBusyAt => '混みやすい時間';

  @override
  String get saveAndGoLive => '保存して公開';

  @override
  String get saveChanges => '変更を保存';

  @override
  String get location => '場所';

  @override
  String get notPinned => 'まだ設定されていません。お店の中でボタンを押してください。';

  @override
  String get pinnedSample => '渋谷駅（テスト用）に設定中。お客様に表示される距離は正しくありません。';

  @override
  String pinnedAt(String coords) {
    return '設定済み：$coords';
  }

  @override
  String get pinMissing => 'お客様が見つけられるよう、お店の場所を設定してください';

  @override
  String get pinHere => '現在地に設定する';

  @override
  String get pinAgain => 'ここに設定し直す';

  @override
  String get openSettings => '設定を開いて位置情報を許可';

  @override
  String get useSampleSpot => 'テスト用に渋谷駅を使う';

  @override
  String get locServiceOff => 'この端末の位置情報がオフです。オンにしてもう一度お試しください。';

  @override
  String get locDenied => 'お店の場所を設定するには位置情報の許可が必要です。';

  @override
  String get locDeniedForever => 'MachiNow の位置情報がブロックされています。';

  @override
  String get locUnavailable => '位置情報を取得できませんでした。窓の近くでもう一度お試しください。';

  @override
  String get statusSeatsFree => '空席あり';

  @override
  String get statusNormal => 'ふつう';

  @override
  String get statusBusy => '混雑';

  @override
  String get statusFull => '満席';

  @override
  String get statusClosed => '営業時間外';

  @override
  String get statusOutdated => '最近の更新なし';

  @override
  String get statusNoLiveData => '情報なし';

  @override
  String statusLabel(String status) {
    return '状況：$status';
  }

  @override
  String badgeSeatsTakenOf(int seats, int taken) {
    return '$taken/$seats席 使用中';
  }

  @override
  String get badgeSeatsAvailable => '空席あり';

  @override
  String get badgeGettingBusy => '混雑中';

  @override
  String get badgeAllTaken => '満席';

  @override
  String get sentenceSeatsFree => 'いま空席があります';

  @override
  String get sentenceGettingBusy => '混雑中。少し待つかもしれません';

  @override
  String get sentenceFull => 'ただいま満席です';

  @override
  String sentenceAllSeatsTaken(int seats) {
    return '$seats席すべて使用中';
  }

  @override
  String sentenceSeatsOpenOf(int count, int seats) {
    return '$seats席中 $count席空き';
  }

  @override
  String get askAtDoor => '店頭でご確認ください';

  @override
  String waitSuffix(String wait) {
    return '待ち$wait';
  }

  @override
  String get noWait => '待ちなし';

  @override
  String waitMinutes(int minutes) {
    return '約$minutes分';
  }

  @override
  String waitHours(int hours) {
    return '約$hours時間';
  }

  @override
  String waitHoursMinutes(int hours, int minutes) {
    return '約$hours時間$minutes分';
  }

  @override
  String get agoNever => 'なし';

  @override
  String get agoJustNow => 'たった今';

  @override
  String agoMinutes(int minutes) {
    return '$minutes分前';
  }

  @override
  String agoHours(int hours) {
    return '$hours時間前';
  }

  @override
  String agoDays(int days) {
    return '$days日前';
  }

  @override
  String hintQuieterFrom(int hour) {
    return '$hour時ごろから空きやすくなります';
  }

  @override
  String hintGoNow(int hour) {
    return '$hour時から混みます。今がおすすめ';
  }

  @override
  String get navExplore => 'さがす';

  @override
  String get navFeed => 'フィード';

  @override
  String get feedTitle => 'フィード';

  @override
  String get feedSubtitle => '近くのお店の今日のおすすめと空席';

  @override
  String get feedSeatsFreeNow => 'いま空席あり';

  @override
  String get feedFromSaved => '保存したお店から';

  @override
  String get feedNearby => '近くのお店';

  @override
  String get feedEmptyTitle => 'まだ投稿はありません';

  @override
  String get feedEmptyBody =>
      'フィードには、お店の今日のおすすめやお得情報が届きます。空席が出たお店も1時間表示されます。投稿は24時間で消えます。';

  @override
  String get feedSeatsFreeCaption => 'いま空席があります。今すぐどうぞ！';

  @override
  String get feedLike => 'いいね';

  @override
  String get postKindSpecial => '今日のおすすめ';

  @override
  String get postKindOffer => 'お得情報';

  @override
  String get postKindNewDish => '新メニュー';

  @override
  String get postKindNews => 'お知らせ';

  @override
  String get postPanelTitle => 'フィードに投稿';

  @override
  String get postPanelBody => '今日のおすすめやお得情報をシェアしましょう。近くのお客さんに24時間表示されます。';

  @override
  String get postPanelPending => 'お店が承認されると、お客さんに投稿が表示されます。';

  @override
  String get postNew => '新しく投稿';

  @override
  String postLimit(int count) {
    return '同時に投稿できるのは$count件までです。1件削除するとまた投稿できます。';
  }

  @override
  String get postHint => '本日限定 バターチキンセット ¥1,000！';

  @override
  String get postAddPhoto => '写真を追加';

  @override
  String get postRemovePhoto => '写真を外す';

  @override
  String get postSend => '投稿する';

  @override
  String get postDelete => '投稿を削除';

  @override
  String get postEmpty => '内容を入力してください。';

  @override
  String get postTooLong => '140文字以内にしてください。';

  @override
  String get postHasLink => '投稿にリンクは使えません。';

  @override
  String get postNoShop => '先にお店を登録してください。';

  @override
  String get postSent => '投稿しました！近くのお客さんに24時間表示されます。';

  @override
  String postHoursLeft(int hours) {
    return '残り$hours時間';
  }

  @override
  String get feedStories => '今日の投稿';

  @override
  String get storySeeShop => 'お店を見る';

  @override
  String get storyOpen => '今日の投稿を見る';

  @override
  String get detailToday => '今日の投稿';

  @override
  String get addPhoto => '追加';

  @override
  String get changePhoto => '変更';

  @override
  String get adminNoPermit => '営業許可番号なし';

  @override
  String get checkPhotosPrivate => 'これらの写真はMachiNow運営だけが見ます。審査には両方の写真が必要です。';

  @override
  String get flagNone => '気になる点なし';

  @override
  String get flagNoMapsLink => 'Googleマップのリンクなし';

  @override
  String get flagPinFar => 'ピンがマップの場所から離れています';

  @override
  String get flagShortLink => '短縮リンク: 開いて場所を確認';

  @override
  String get flagPhoneReused => '他のお店と同じ電話番号';

  @override
  String get flagMobilePhone => '携帯番号: 電話で確認';

  @override
  String get flagNoPermit => '営業許可なし';

  @override
  String get flagNoStorefront => '店頭の写真なし';

  @override
  String get flagSameName => '近くに同じ名前のお店';

  @override
  String get insightsTitle => 'お店の反応';

  @override
  String get insightsToday => '今日';

  @override
  String get insightsWeek => '7日間';

  @override
  String get insightViews => '閲覧';

  @override
  String get insightDirections => '道案内';

  @override
  String get insightShares => 'シェア';

  @override
  String get insightSaves => '保存';

  @override
  String get insightsPreviewNote =>
      '試用版: この端末の操作だけを数えます。正式版ではすべてのお客さんの数が見られます。';

  @override
  String get permitNumber => '飲食店営業許可番号（任意）';

  @override
  String get permitHint => '営業許可証に書かれた番号です。MachiNow運営だけが見ます。';

  @override
  String get permitInvalid => '番号だけを入力してください。';

  @override
  String get permitPhoto => '営業許可証の写真';

  @override
  String get storefrontPhoto => 'お店の外観の写真';

  @override
  String get settingsHeaderStyle => 'ヘッダーのデザイン';

  @override
  String get styleSunset => '夕焼け';

  @override
  String get styleSakura => '桜';

  @override
  String get styleMatcha => '抹茶';

  @override
  String get styleIndigo => '藍';

  @override
  String get styleMarigold => 'マリーゴールド';

  @override
  String get shortLinkNote =>
      '短縮リンクは運営が確認します。正確なピンには、パソコンのGoogleマップで店舗を開き、長いリンクを貼ってください。';

  @override
  String get useLinkPin => 'このリンクのピンを使う';

  @override
  String pinFarFromLink(int meters) {
    return 'ピンがGoogleマップの場所から${meters}m離れています。リンクのピンを使うか、お店でもう一度ピンを立ててください。';
  }

  @override
  String get specialDishLabel => '看板メニュー（任意）';

  @override
  String get specialDishHint => '例: ジョルモモ';

  @override
  String get specialDishInvalid => '料理名だけを入力してください。';

  @override
  String knownFor(String dish) {
    return '看板: $dish';
  }

  @override
  String get settingsHelp => 'ヘルプ';

  @override
  String get helpTitle => 'ヘルプとよくある質問';

  @override
  String get helpSubtitle => 'よくある質問への答え';

  @override
  String get helpFaq => 'よくある質問';

  @override
  String get helpStillStuck => '解決しない場合';

  @override
  String get helpContactBody => '何があったか教えてください。すべてのメッセージを読み、連絡先があれば1日以内に返信します。';

  @override
  String get helpReport => '問題を報告';

  @override
  String get helpWhatHappened => '何がありましたか？';

  @override
  String get helpWhatHappenedHint => '例: 満席を押したのに、お客さんには空席ありと表示される';

  @override
  String get helpEmpty => '内容を書いてください。';

  @override
  String get helpContactLabel => 'メールまたはLINE ID（任意）';

  @override
  String get helpContactHelper => '返信が必要な場合だけ。MachiNow運営だけが見ます。';

  @override
  String helpAttached(String role) {
    return 'アプリのバージョン、端末の種類、利用モード（$role）だけを添付します。';
  }

  @override
  String get helpSend => '送信';

  @override
  String get helpSent => '送信しました。ありがとうございます！';

  @override
  String get helpTooLong => '長すぎて送信できません。短くしてください。';

  @override
  String get topicBug => '不具合';

  @override
  String get topicAccount => 'ログイン・アカウント';

  @override
  String get topicMyShop => '自分のお店';

  @override
  String get topicIdea => 'アイデア';

  @override
  String get topicOther => 'その他';

  @override
  String get inboxTitle => 'ユーザーからのメッセージ';

  @override
  String get inboxEmpty => 'まだメッセージはありません。';

  @override
  String get tipShortcuts =>
      '忙しい時は、MachiNowのアプリアイコンを長押しすると、この画面を開かずに空席あり・混雑・満席を選べます。';

  @override
  String get tipDismiss => 'OK';

  @override
  String get faqCustomerQ1 => '「空席あり」はリアルタイム？';

  @override
  String get faqCustomerA1 =>
      'はい。お店のスタッフだけが変更でき、カードに最終更新時刻が出ます。3時間更新がないと「情報が古い」と表示されます。';

  @override
  String get faqCustomerQ2 => '空いたら知らせてほしい';

  @override
  String get faqCustomerA2 =>
      'お店のページで「空席を通知」をタップしてください。MachiNowを開いている間、空席ありになった時にお知らせします。アプリを閉じている間はまだ通知できません。ハートはお店の保存だけに使います。';

  @override
  String get faqCustomerQ3 => 'アカウントは必要？';

  @override
  String get faqCustomerA3 =>
      '不要です。閲覧・保存・通知・シェアはアカウントなしで使えます。席の予約機能が始まったら、その時だけ必要です。';

  @override
  String get faqCustomerQ4 => 'お店が怪しい・情報が違う';

  @override
  String get faqCustomerA4 => 'お店のページ右上の⋯から「このお店を報告」を選んでください。運営がすべて確認します。';

  @override
  String get faqCustomerQ5 => 'お店が見つからない';

  @override
  String get faqCustomerA5 =>
      '店名・エリア・料理名（例: モモ）・ジャンルで検索できます。新しいお店は運営の承認後に表示されます。見つからなければ、アプリから招待してください！';

  @override
  String get faqOwnerQ1 => '一番早い更新方法は？';

  @override
  String get faqOwnerA1 =>
      '空席あり・混雑・満席をワンタップ。さらに早く：アプリアイコンを長押しして選べば、アプリを開く必要もありません。';

  @override
  String get faqOwnerQ2 => 'お店がまだ表示されないのはなぜ？';

  @override
  String get faqOwnerA2 =>
      '新しいお店は運営が確認してから公開します（通常1日以内）。Googleマップに載っている番号にお電話することがあります。営業許可証と外観の写真があると早くなります。';

  @override
  String get faqOwnerQ3 => '今日のおすすめを投稿するには？';

  @override
  String get faqOwnerA3 =>
      'お店の画面の「フィードに投稿」から「新しく投稿」を押します。近くのお客さんに24時間表示されます。同時に3件まで。';

  @override
  String get faqOwnerQ4 => 'お店の状況を変えられるのは誰？';

  @override
  String get faqOwnerA4 => 'お店のアカウントでログインした人だけです。お客さんは変更できません。';

  @override
  String get faqOwnerQ5 => '「お店の反応」の数字の意味は？';

  @override
  String get faqOwnerA5 =>
      '閲覧：お店のページを開いた人。道案内：道順を開いた人。シェア・保存：友だちに送った人、保存した人の数です。';

  @override
  String get navSaved => '保存';

  @override
  String get navSettings => '設定';

  @override
  String get heroHiAnon => 'こんにちは 👋';

  @override
  String get heroTitle => '今日はどこで食べる？';

  @override
  String heroSeatsFree(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '近くの$count軒に空席あり',
      zero: 'いま空席のあるお店はありません',
    );
    return '$_temp0';
  }

  @override
  String get saveTooltip => '保存';

  @override
  String get unsaveTooltip => '保存を解除';

  @override
  String get savedTitle => '保存したお店';

  @override
  String get savedSubtitle => 'ハートをつけたお店です。空席の通知は、お店のページの「空席を通知」から設定できます。';

  @override
  String get savedEmptyTitle => 'まだ保存したお店はありません';

  @override
  String get savedEmptyBody => 'お店のハートをタップすると、ここに保存されます。';

  @override
  String get savedExplore => 'お店をさがす';

  @override
  String get share => 'シェア';

  @override
  String get shareCopied => 'コピーしました！LINEやメッセンジャーに貼り付けてください。';

  @override
  String shareRestaurantText(
    String area,
    String link,
    String name,
    String status,
  ) {
    return 'MachiNowで$nameをチェック：いま「$status」（$area）\n地図: $link';
  }

  @override
  String get inviteTitle => 'まだMachiNowに参加していません';

  @override
  String get inviteBody => 'お店の方をご存じなら招待してみましょう。行く前に空席がわかるようになります。';

  @override
  String get inviteButton => '招待する';

  @override
  String inviteText(String name) {
    return '$nameさんへ：MachiNowに参加しませんか？近くのお客さんに空席状況を伝えられます。無料で2分で始められます。';
  }

  @override
  String get staffShareStatus => '空席状況をシェア';

  @override
  String staffShareText(String link, String name, String status) {
    return '$name：いま「$status」です！ぜひお越しください 🍛\n$link';
  }

  @override
  String get photoAdd => 'カバー写真を追加';

  @override
  String get photoChange => '写真を変更';

  @override
  String get photoRemove => '写真を削除';

  @override
  String get photoHint => '料理やお店の外観の明るい写真がおすすめ。カードに表示されます。';

  @override
  String get photoTooBig => '写真が大きすぎます。別の写真をお試しください。';

  @override
  String get photoFailed => '写真を開けませんでした。';

  @override
  String get coverPhoto => 'カバー写真';

  @override
  String get settingsAppearance => '表示';

  @override
  String get settingsTheme => 'テーマ';

  @override
  String get themeSystem => '端末に合わせる';

  @override
  String get themeLight => 'ライト';

  @override
  String get themeDark => 'ダーク';

  @override
  String get settingsLanguage => '言語';

  @override
  String get settingsNotifications => '通知';

  @override
  String get settingsSeatAlerts => '空席のお知らせ';

  @override
  String get settingsSeatAlertsBody =>
      '「空席を通知」をオンにしたお店が対象です。MachiNowを開いている間に通知します。';

  @override
  String get settingsLocation => '位置情報';

  @override
  String get settingsLocationOn => '現在地を使用中';

  @override
  String get settingsLocationOff => '基準：渋谷駅';

  @override
  String get settingsPrivacy => 'プライバシー';

  @override
  String get settingsWhatWeStore => '保存しているデータ';

  @override
  String get settingsWhatWeStoreBody =>
      'アカウント登録は不要です。保存したお店と設定はこの端末内にだけ保存されます。位置情報は距離の計算にのみ使い、保存も送信もしません。';

  @override
  String get settingsDeleteData => 'データを削除';

  @override
  String get deleteDataTitle => 'データを削除しますか？';

  @override
  String get deleteDataBody => '保存したお店と設定をこの端末から削除します。登録したお店はそのまま残ります。';

  @override
  String get delete => '削除';

  @override
  String get dataDeleted => 'データを削除しました';

  @override
  String get settingsAbout => 'アプリについて';

  @override
  String get settingsVersion => 'バージョン';

  @override
  String get settingsLicenses => 'オープンソースライセンス';

  @override
  String get settingsTellFriend => '友だちにMachiNowを教える';

  @override
  String get tellFriendText => 'MachiNowで近くのお店の空席がリアルタイムでわかるよ。使ってみて！';

  @override
  String get settingsSamples => 'サンプルのお店';

  @override
  String get pendingReview => '審査中';

  @override
  String get reportShop => 'このお店を報告';

  @override
  String get reportTitle => 'どんな問題ですか？';

  @override
  String get reportFake => '偽物・存在しないお店';

  @override
  String get reportWrongPlace => '場所や情報が違う';

  @override
  String get reportWrongStatus => '空席情報がよく間違っている';

  @override
  String get reportOther => 'その他';

  @override
  String get reportSend => '報告する';

  @override
  String get reportThanks => 'ありがとうございます。このお店を確認します。';

  @override
  String get reportAlready => 'このお店はすでに報告済みです。';

  @override
  String get reportPrivate => '報告は匿名です。お店に送信者が知られることはありません。';

  @override
  String get reportNoteRequired => 'どんな問題か教えてください';

  @override
  String get reportNoteOptional => '詳細（任意）';

  @override
  String get reportNoteHint => '例：先月閉店した、写真が別のお店のもの';

  @override
  String get reportNoteMissing => 'どんな問題か入力してください。';

  @override
  String get reportNoteTooLong => '300文字以内で入力してください。';

  @override
  String get reportNoteHasLink => 'リンクは入力できません。問題を言葉で教えてください。';

  @override
  String get modWarnOwner => 'オーナーに警告する';

  @override
  String get modWarnHelp => 'オーナーが「確認しました」を押すまで、お店の画面の一番上に表示されます。';

  @override
  String get modWarnLabel => 'オーナーへのメッセージ';

  @override
  String get modWarnEmpty => 'オーナーへのメッセージを入力してください。';

  @override
  String get modWarnSend => '警告を送る';

  @override
  String get modWarnSent => 'オーナーに警告を送りました。';

  @override
  String get modHide => 'お客さんに非表示';

  @override
  String modHideTitle(String name) {
    return '$nameを非表示にしますか？';
  }

  @override
  String get modHideBody => 'お店の審査で再び承認するまで、お客さんにはこのお店が表示されません。';

  @override
  String get modHidden => '非表示にしました。お店の審査に戻りました。';

  @override
  String get modHiddenTag => '非表示';

  @override
  String get modDismiss => '問題なし：報告を消す';

  @override
  String get modDismissed => '報告を消しました。';

  @override
  String get modDelete => 'お店を削除';

  @override
  String modDeleteTitle(String name) {
    return '$nameを削除しますか？';
  }

  @override
  String get modDeleteBody => 'お店、写真、報告、警告がすべて削除されます。元に戻せません。';

  @override
  String get modDeleted => 'お店を削除しました。';

  @override
  String modReportCount(int count) {
    return '$count件の報告';
  }

  @override
  String modReportsLabel(int count) {
    return '$count件の報告';
  }

  @override
  String modWarnedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '警告$count回',
      one: '警告1回',
    );
    return '$_temp0';
  }

  @override
  String get modWarningSeen => '確認済み';

  @override
  String get modWarningUnseen => '未確認';

  @override
  String get modSuggestFake =>
      'お店が実在しない、または閉店しているという報告がありました。情報が正しいか確認してください。確認できない場合、MachiNowから削除されることがあります。';

  @override
  String get modSuggestWrongPlace => '場所や情報が違うという報告がありました。お店の設定から修正してください。';

  @override
  String get modSuggestWrongStatus =>
      '空席情報がよく間違っているという報告がありました。お客さんが困らないよう、最新の状態に保ってください。';

  @override
  String get modSuggestOther =>
      'お店について報告がありました。情報とサービスを確認してください。報告が続く場合、お店が非表示になることがあります。';

  @override
  String get ownerWarningTitle => 'MachiNowチームからのお知らせ';

  @override
  String get ownerWarningHelp => 'ご質問はヘルプ＞問題を報告からどうぞ。';

  @override
  String get ownerWarningOk => '確認しました';

  @override
  String get setupMissing => '必須の項目が足りません。赤く表示された項目を確認してください。';

  @override
  String get photoRequired => '必須';

  @override
  String get photoRequiredMissing => '必須：審査に送るには写真を追加してください';

  @override
  String get postNeedsPhoto => '投稿するには写真を追加してください。フィードの投稿には写真が必要です。';

  @override
  String get postPhotoRequired => '必須';

  @override
  String get moreOptions => 'その他の操作';

  @override
  String get welcomeHeadline => '近くのネパール・インド料理店の空席がリアルタイムでわかる';

  @override
  String get roleHungry => 'お腹すいた！';

  @override
  String get roleHungryBody => 'いま座れるお店をさがす';

  @override
  String get roleOwner => 'お店を経営しています';

  @override
  String get roleOwnerBody => '近くのお客様に空席を伝える';

  @override
  String get roleSwitchLater => 'あとから設定でいつでも切り替えられます。';

  @override
  String get settingsRole => '利用モード';

  @override
  String get roleCustomerName => 'お客様';

  @override
  String get roleOwnerName => '飲食店オーナー';

  @override
  String get switchToOwner => '飲食店オーナーに切り替え';

  @override
  String get switchToCustomer => 'お客様モードに切り替え';

  @override
  String get ownerHomeTitle => 'MachiNow 飲食店向け';

  @override
  String get verifyPanelTitle => 'お店の確認のために';

  @override
  String get verifyPanelBody =>
      'MachiNow運営がお店の確認に使います。電話番号は、表示を選ばない限り公開されません。一度お電話するかGoogleマップの掲載情報と照合し、確認後に公開されます。';

  @override
  String get shopPhone => 'お店の電話番号';

  @override
  String get enterPhone => '連絡可能な電話番号を入力してください';

  @override
  String get mapsLinkLabel => 'GoogleマップのURL（任意）';

  @override
  String get mapsLinkHint => 'Googleマップの「共有」→「リンクをコピー」';

  @override
  String get mapsLinkInvalid => 'GoogleマップのURLを貼り付けてください';

  @override
  String get sentForReview => '審査に送信しました。確認後に公開されます。';

  @override
  String get pendingBody =>
      'お店はまだお客様に表示されていません。新しいお店は1〜2日以内に確認します。その間に準備を進められます。';

  @override
  String get notApproved => '承認されませんでした';

  @override
  String get rejectedBody =>
      'お店を確認できませんでした。「設定を編集」で電話番号とマップURLを確認し、保存して再送信してください。';

  @override
  String get adminSection => 'MachiNow運営';

  @override
  String get adminReview => '新しいお店を審査';

  @override
  String get adminReviewBody => '試用版のみ。正式版では管理者アカウントだけに表示されます。';

  @override
  String get adminEmpty => '審査待ちのお店はありません。新しい登録がここに表示されます。';

  @override
  String adminPendingCount(int count) {
    return '審査待ち $count件';
  }

  @override
  String get adminCall => '電話';

  @override
  String get adminOpenMaps => 'マップURL';

  @override
  String get adminPinMap => '登録位置';

  @override
  String get adminApprove => '承認';

  @override
  String get adminReject => '却下';

  @override
  String adminApproved(String name) {
    return '$nameを公開しました';
  }

  @override
  String adminRejected(String name) {
    return '$nameを却下しました';
  }

  @override
  String adminSubmitted(String ago) {
    return '$agoに登録';
  }

  @override
  String get adminNoMapsLink => 'マップURLなし';

  @override
  String get adminChecklist =>
      '確認事項：電話でお店の方と話せる／店名と住所がGoogleマップと一致／位置がお店の場所と一致';

  @override
  String get sortNearestShort => '近い順';

  @override
  String get sortSeatsFreeShort => '空席順';

  @override
  String get exploreNoSignIn => 'ログインせずに使う';

  @override
  String get logInOrSignUp => 'ログイン・新規登録';

  @override
  String get customerAccountWhy =>
      'アカウントは不要です。アカウントがあると保存したお店をどの端末でも使え、今後の座席予約にも必要になります。';

  @override
  String get ownerSignUp => 'お店を新規登録';

  @override
  String get ownerLogIn => 'アカウントをお持ちの方：ログイン';

  @override
  String get ownerAccountWhy => 'お店の状況を変更できるのがご本人だけになるよう、オーナーはログインが必要です。';

  @override
  String get back => '戻る';

  @override
  String get signUpTitle => 'アカウントを作成';

  @override
  String get logInTitle => 'おかえりなさい';

  @override
  String get continueWithGoogle => 'Googleで続ける';

  @override
  String get continueWithApple => 'Appleで続ける';

  @override
  String get continueWithLine => 'LINEで続ける';

  @override
  String get continueWithEmail => 'メールで続ける';

  @override
  String get haveAccountLogIn => 'アカウントをお持ちの方はログイン';

  @override
  String get newHereSignUp => 'はじめての方は新規登録';

  @override
  String get authPreviewNote =>
      '試用版：まだ実際のログインは行いません。正式版でFirebaseに接続します。パスワードを私たちが見ることはありません。';

  @override
  String signedInPreview(String provider) {
    return '$providerでログイン中（試用版）';
  }

  @override
  String get settingsAccount => 'アカウント';

  @override
  String get notSignedIn => 'ログインしていません';

  @override
  String get logOut => 'ログアウト';

  @override
  String get providerEmail => 'メール';

  @override
  String adminSeats(int count) {
    return '$count席';
  }

  @override
  String get appTagLive => '東京';

  @override
  String get settingsPrivacyPolicy => 'プライバシーポリシー';

  @override
  String get settingsTerms => '利用規約';

  @override
  String signedInAs(String account) {
    return '$accountでログイン中';
  }

  @override
  String get emailLabel => 'メールアドレス';

  @override
  String get passwordLabel => 'パスワード（8文字以上）';

  @override
  String get createAccountAction => 'アカウントを作成';

  @override
  String get logInAction => 'ログイン';

  @override
  String get authLiveNote =>
      'ログインはGoogle Firebaseで行います。MachiNowがGoogleのパスワードを見ることはありません。';

  @override
  String get signInWrongPassword => 'メールアドレスまたはパスワードが違います。';

  @override
  String get signInEmailInUse => 'このメールアドレスは登録済みです。ログインしてください。';

  @override
  String get signInWeakPassword => '8文字以上にしてください。';

  @override
  String get signInBadEmail => 'メールアドレスの形式が正しくありません。';

  @override
  String get signInNetwork => '接続できません。もう一度お試しください。';

  @override
  String get signInOther => 'ログインできませんでした。もう一度お試しください。';

  @override
  String helpEmailUs(String email) {
    return 'メールで問い合わせ：$email';
  }

  @override
  String get adminReviewBodyLive => '管理者アカウントだけに表示されます。';

  @override
  String get settingsWhatWeStoreBodyLive =>
      'ログインは不要です。保存したお店と設定はこの端末に保存されます。位置情報は距離の計算にだけ使い、送信しません。お店の情報はサーバーに保存されます。';

  @override
  String get inboxShopReports => 'お店への報告';

  @override
  String get inboxMessages => 'お問い合わせ';

  @override
  String inboxReply(String email) {
    return '$email に返信';
  }

  @override
  String get inboxUnknownShop => '掲載されていないお店';

  @override
  String get insightsLiveNote => 'すべてのお客さんの数です。約1分ごとに更新されます。';

  @override
  String get noShopsYetTitle => 'まだお店がありません';

  @override
  String get noShopsYetBody =>
      'MachiNowは始まったばかりです。参加したお店がここに表示されます。お店を経営している方は、設定からオーナーに切り替えてください。';

  @override
  String get postNotApproved => 'お店が承認されると投稿できます。';

  @override
  String get sendFailed => '送信できませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get deleteAccount => 'アカウントを削除';

  @override
  String get deleteAccountSubtitle => 'ログイン情報、お店、写真、投稿、分析データを削除します';

  @override
  String get deleteAccountTitle => 'アカウントを削除しますか？';

  @override
  String get deleteAccountBody =>
      'お店、写真、投稿、分析データを完全に削除し、その後ログイン情報も削除します。元に戻せません。MachiNow運営チームへ送ったメッセージは運営チームに残ります。';

  @override
  String get deleteAccountGoogleNote => 'ご本人確認のため、もう一度ログインしていただきます。';

  @override
  String get deleteAccountPassword => 'パスワード';

  @override
  String get deleteAccountDone => 'アカウントを削除しました';

  @override
  String get signInDifferentAccount => '別のアカウントでした。削除したいアカウントでログインしてください。';

  @override
  String get resultsNearestYou => '現在地から近い順';

  @override
  String get resultsNearestShibuya => '渋谷駅から近い順';

  @override
  String get resultsFreeFirst => '空席あり優先・近い順';

  @override
  String clearFilters(int count) {
    return '絞り込みを解除（$count）';
  }

  @override
  String get filterUnder1000 => '1,000円以下';

  @override
  String get filterLateNight => '深夜営業';

  @override
  String get filterNoMatch => 'まだ該当するお店がありません';

  @override
  String moreTags(int count) {
    return '+$count';
  }

  @override
  String get locating => '現在地を確認中…';

  @override
  String youAreNear(String area) {
    return '$area付近にいます';
  }

  @override
  String get updateLocation => '更新';

  @override
  String get locationFound => '現在地からの距離に切り替えました。';

  @override
  String locationFoundNear(String area) {
    return '現在地（$area付近）からの距離に切り替えました。';
  }

  @override
  String get locationDenied => '位置情報が許可されなかったため、渋谷駅からの距離のままです。';

  @override
  String get locationBlockedWeb =>
      'ブラウザでMachiNowの位置情報がブロックされています。アドレスバー横のサイト設定で許可してから、もう一度お試しください。';

  @override
  String get locationBlockedApp =>
      'MachiNowの位置情報がブロックされています。端末の設定で許可してから、もう一度お試しください。';

  @override
  String get locationNotFound => '現在地を取得できませんでした。渋谷駅からの距離のままです。';

  @override
  String get locationNotUpdated => '現在地を更新できませんでした。前回の位置を使います。';

  @override
  String distanceFromYou(String distance) {
    return '現在地から$distance';
  }

  @override
  String distanceFromYouWalk(String distance, int minutes) {
    return '現在地から$distance・徒歩$minutes分';
  }

  @override
  String distanceFromShibuya(String distance) {
    return '渋谷駅から$distance';
  }

  @override
  String distanceFromShibuyaWalk(String distance, int minutes) {
    return '渋谷駅から$distance・徒歩$minutes分';
  }

  @override
  String get directionsNote => 'Googleマップを新しいタブで開きます。';

  @override
  String get directionsNoteApp => '地図アプリを開きます。';

  @override
  String get directionsNoteShibuya => '経路は渋谷駅ではなく、現在地から始まります。';

  @override
  String get notifyOn => '通知オン';

  @override
  String savedToast(String name) {
    return '$name を保存しました';
  }

  @override
  String unsavedToast(String name) {
    return '$name を保存から外しました';
  }

  @override
  String stoppedNotifying(String name) {
    return '$name の通知をオフにしました';
  }

  @override
  String get notifyButOff => '設定で空席通知がオフになっています。';

  @override
  String get turnOn => 'オンにする';

  @override
  String get notifyNote => '通知はMachiNowを開いている間だけ届きます。';

  @override
  String get savedAlertsOnly => '通知のみオンのお店';

  @override
  String get infoTitle => 'お店の情報';

  @override
  String get infoAddress => '住所';

  @override
  String get infoHours => '営業時間';

  @override
  String get infoPhone => '電話';

  @override
  String get infoPrice => '1人あたりの予算';

  @override
  String get infoMenu => 'メニュー';

  @override
  String infoClosedOn(String days) {
    return '定休日：$days';
  }

  @override
  String get infoClosedToday => '本日定休日';

  @override
  String infoMissing(String items) {
    return 'お店がまだ登録していない情報：$items';
  }

  @override
  String get infoMenuNote => '価格はお店が入力したもので、変わる場合があります。';

  @override
  String get busyLegendBusy => '混みやすい時間';

  @override
  String get busyLegendQuiet => '比較的空いている時間';

  @override
  String get busyLegendNow => '現在';

  @override
  String get busyLegendSource => 'お店が登録した混みやすい時間帯です。リアルタイムの数値ではありません。';

  @override
  String get demoTag => 'デモ';

  @override
  String get demoNote => 'MachiNowの使い方を紹介するための架空のお店です。';

  @override
  String get adminMarkDemo => 'デモとして表示';

  @override
  String get adminUnmarkDemo => 'デモ表示を外す';

  @override
  String get feedRefresh => '更新';

  @override
  String get feedUpToDate => 'フィードは最新です。';

  @override
  String get feedRefreshFailed => '更新できませんでした。通信状況を確認してもう一度お試しください。';

  @override
  String get ownerIntroFree => 'お店の利用は無料です。カード登録も不要です。';

  @override
  String get ownerIntroHow => '掲載までの流れ';

  @override
  String get ownerIntroStep1 => 'アカウントを作成（お店の情報を変更できるのはご本人だけになります）';

  @override
  String get ownerIntroStep2 => 'お店の情報と、営業許可証・店頭の写真を登録';

  @override
  String get ownerIntroStep3 => '運営がご本人のお店か確認（通常1〜2日）';

  @override
  String get ownerIntroStep4 => '公開後はワンタップで空席を更新';

  @override
  String get setupCustomerInfo => 'お店のページに表示（任意）';

  @override
  String get setupCustomerInfoBody => 'お客様が来店前に確認する情報です。';

  @override
  String get setupAddress => '住所';

  @override
  String get setupAddressHint => '例：板橋区大山町1-2-3';

  @override
  String get setupNoLinks => 'リンクは入力できません。';

  @override
  String get setupOpens => '開店';

  @override
  String get setupCloses => '閉店';

  @override
  String get setupBreak => 'ランチとディナーの間に休憩あり';

  @override
  String get setupBreakStarts => '休憩開始';

  @override
  String get setupBreakEnds => '休憩終了';

  @override
  String get setupHoursInvalid => '時間を確認してください。前の時刻より後の時刻を選んでください。';

  @override
  String get setupClosedOn => '定休日';

  @override
  String get setupMenu => 'メニュー（1行に1品）';

  @override
  String get setupMenuHint => 'チキンモモ 800円\nターリーセット 1,200円';

  @override
  String setupMenuTooLong(int lines) {
    return '$lines品までにしてください。';
  }

  @override
  String get setupShowPhone => '電話番号をお客様に表示する';

  @override
  String get setupNotSaved => '保存できませんでした。通信状況を確認してもう一度お試しください。';

  @override
  String get notSetTime => '未設定';

  @override
  String closedOpensToday(String time) {
    return 'ただいま営業時間外です。$timeに開店します。';
  }

  @override
  String closedOpensTomorrow(String time) {
    return 'ただいま営業時間外です。明日$timeに開店します。';
  }

  @override
  String closedOpensOn(String day, String time) {
    return 'ただいま営業時間外です。$day曜日の$timeに開店します。';
  }

  @override
  String get saveWaiting => 'まだサーバーに届いていません。アプリを開いたままにすると、接続後に送信されます。';

  @override
  String get statusNotSaved => '保存できませんでした。お客様には前の状態が表示されています。もう一度お試しください。';

  @override
  String get outsideHoursWarning =>
      '登録した営業時間外のため、お客様には「営業時間外」と表示されています。営業中の場合は「設定を編集」で営業時間を変更してください。';

  @override
  String get shopChangedMeanwhile => 'お店の情報が変更されました。もう一度確認してから承認してください。';
}
