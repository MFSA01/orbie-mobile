import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../../domain/entities/catalog_snapshot.dart';
import '../../domain/repositories/catalog_repository.dart';
import 'catalog_parser.dart';

const defaultApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8000',
);

const bundledCatalogAsset = 'assets/catalog/catalog_snapshot.json';

Future<String> loadBundledCatalogSnapshot() =>
    rootBundle.loadString(bundledCatalogAsset);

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
    this.healthTimeout = const Duration(seconds: 5),
    Future<String> Function()? fallbackLoader,
    this.parser = const CatalogParser(),
  }) : _client = client ?? http.Client(),
       _baseUrl = normalizeBaseUrl(baseUrl),
       _fallbackLoader = fallbackLoader ?? loadBundledCatalogSnapshot;

  final http.Client _client;
  final String _baseUrl;
  final Duration timeout;
  final Duration healthTimeout;
  final Future<String> Function() _fallbackLoader;
  final CatalogParser parser;

  void close() => _client.close();

  @override
  Future<CatalogLoadResult> loadCatalog() async {
    try {
      final snapshot = await _fetchServer();
      return CatalogLoadResult(
        snapshot: snapshot,
        source: CatalogSource.server,
      );
    } on Object {
      return _loadFallback();
    }
  }

  Future<CatalogSnapshot> _fetchServer() async {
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

  Future<CatalogLoadResult> _loadFallback() async {
    final String body;
    try {
      body = await _fallbackLoader();
    } on Object catch (error) {
      throw CatalogConnectionException(
        'Salinan katalog cadangan gagal dibaca: $error',
      );
    }
    final snapshot = parser.parse(body);
    return CatalogLoadResult(
      snapshot: snapshot,
      source: CatalogSource.fallback,
    );
  }

  @override
  Future<bool> checkServer() async {
    final uri = Uri.parse('$_baseUrl/up');
    try {
      final response = await _client
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(healthTimeout);
      return response.statusCode == 200;
    } on Object {
      return false;
    }
  }
}
