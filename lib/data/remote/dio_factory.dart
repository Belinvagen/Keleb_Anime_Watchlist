import 'package:dio/dio.dart';

import 'jikan_api.dart';

/// Builds the [Dio] instance used for Jikan.
///
/// A plain function (not a provider) so the background worker in part 12 can
/// build its own instance in a separate isolate.
Dio createJikanDio() {
  return Dio(
    BaseOptions(
      baseUrl: jikanBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Accept': 'application/json'},
    ),
  );
}
