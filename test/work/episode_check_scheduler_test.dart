import 'package:anime_watchlist/work/episode_check_scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workmanager/workmanager.dart';

void main() {
  test('Wi-Fi only needs an unmetered network, otherwise any connection', () {
    expect(
      EpisodeCheckScheduler.networkTypeFor(wifiOnly: true),
      NetworkType.unmetered,
    );
    expect(
      EpisodeCheckScheduler.networkTypeFor(wifiOnly: false),
      NetworkType.connected,
    );
  });
}
