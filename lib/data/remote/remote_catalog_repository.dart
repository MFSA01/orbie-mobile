import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/entities/catalog_snapshot.dart';
import '../../domain/repositories/catalog_repository.dart';
import 'catalog_parser.dart';

const defaultApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8000',
);

String normalizeBaseUrl(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) {
    throw const FormatException('API_BASE_URL kosong');
  }
  return trimmed.endsWith('/')
      ? trimmed.substring(0, trimmed.length - 1)
      : trimmed;
}

class CatalogConnectionException implements Exception {
  const CatalogConnectionException(this.message);

  final String message;

  @override
  String toString() => 'CatalogConnectionException: $message';
}

class RemoteCatalogRepository implements CatalogRepository {
  RemoteCatalogRepository({
    http.Client? client,
    String baseUrl = defaultApiBaseUrl,
    this.timeout = const Duration(seconds: 10),
    this.parser = const CatalogParser(),
  }) : _client = client ?? http.Client(),
       _baseUrl = normalizeBaseUrl(baseUrl);

  final http.Client _client;
  final String _baseUrl;
  final Duration timeout;
  final CatalogParser parser;

  void close() => _client.close();

  @override
  Future<CatalogSnapshot> loadCatalog() async {
    final uri = Uri.parse('$_baseUrl/api/v1/catalog/active');
    final http.Response response;
    try {
      response = await _client
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(timeout);
    } on TimeoutException {
      throw const CatalogConnectionException('Permintaan katalog timeout');
    } on Exception catch (error) {
      throw CatalogConnectionException('Koneksi katalog gagal: $error');
    }
    if (response.statusCode != 200) {
      throw CatalogConnectionException(
        'Katalog membalas HTTP ${response.statusCode}',
      );
    }
    final String body;
    try {
      body = utf8.decode(response.bodyBytes);
    } on FormatException catch (e) {
      throw CatalogFormatException(
        'Respons bukan UTF-8 yang sah: ${e.message}',
      );
    }
    return parser.parse(body);
  }
}
