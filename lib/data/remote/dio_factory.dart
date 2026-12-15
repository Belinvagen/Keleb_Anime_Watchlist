import 'package:dio/dio.dart';

import 'kitsu_api.dart';

/// Builds the [Dio] instance used for Kitsu.
///
/// A plain function (not a provider) so the background worker can build its
/// own instance in a separate isolate.
Dio createKitsuDio() {
  return Dio(
    BaseOptions(
      baseUrl: kitsuBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      // Kitsu speaks JSON:API; dio still decodes it as JSON.
      headers: {'Accept': 'application/vnd.api+json'},
    ),
  );
}
