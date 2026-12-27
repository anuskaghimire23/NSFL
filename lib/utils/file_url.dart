import 'package:nsfl/utils/dio_connector.dart';

/// Turns a backend image path into a full web address.
String? fileUrl(String? path) {
  if (path == null || path.isEmpty || path.startsWith('http')) return path;

  var p = path.startsWith('/') ? path.substring(1) : path;
  if (!p.startsWith('storage/') && !p.startsWith('api/')) p = 'storage/$p';

  return Uri.parse(DioConnector.dio.options.baseUrl).resolve('/$p').toString();
}