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
  String get modeCustomer => 'お店をさがす';

  @override
  String get modeStaff => 'お店の方';

  @override
  String get languageToggle => 'English';

  @override
  String get languageToggleTooltip => '言語を切り替え';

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
  String get filterFollowing => 'フォロー中';

  @override
  String resultsCount(int count) {
    return '近くのお店 $count件';
  }

  @override
  String get sortTooltip => '並べ替え';

  @override
  String get sortNearest => '近い順';

  @override
  String get sortSeatsFree => '空席ありを先に';

  @override
  String get yourName => 'お名前';

  @override
  String get signIn => 'サインイン';

  @override
  String get signOut => 'サインアウト';

  @override
  String hiName(String name) {
    return 'こんにちは、$nameさん';
  }

  @override
  String get distancesFromYou => '現在地からの距離';

  @override
  String get distancesFromShibuya => '渋谷駅からの距離';

  @override
  String get useMyLocation => '現在地を使う';

  @override
  String get noResultsTitle => '該当するお店がありません';

  @override
  String get noResultsBody => '別の料理で探すか、絞り込みを解除してください。';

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
  String distanceWalk(String distance, int minutes) {
    return '$distance・徒歩$minutes分';
  }

  @override
  String aboutWalk(int minutes) {
    return '徒歩約$minutes分';
  }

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
  String get following => 'フォロー中';

  @override
  String stoppedFollowing(String name) {
    return '$name のフォローをやめました';
  }

  @override
  String willNotify(String name) {
    return '$name に空席が出たらお知らせします';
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
      'まだ確認されていません。MachiNow の公開時にお店を一度確認し、確認済みのお店には青いバッジが付きます。';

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
  String get verifiedTooltip => 'MachiNow 確認済み';

  @override
  String get verified => '確認済み';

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
}
