import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

import '../config/app_config.dart';

typedef AssetLoader = Future<ByteData> Function(String key);

/// Serves the compiled UI on loopback only. A stable origin preserves Supabase
/// sessions and rack positions across launches without depending on web hosting.
class BundledWebServer {
  BundledWebServer({AssetLoader? loadAsset})
    : _loadAsset = loadAsset ?? rootBundle.load;

  static const defaultPort = 18765;
  static const assetRoot = 'assets/web_app';
  final AssetLoader _loadAsset;
  final _assetCache = <String, ByteData>{};
  HttpServer? _server;

  Uri get origin => Uri.parse('http://127.0.0.1:${_server!.port}');

  Future<Uri> start(AppConfig config, {int port = defaultPort}) async {
    if (config.validationError != null) {
      throw ArgumentError(config.validationError);
    }
    if (_server != null) return origin;
    // Detect missing/stale packaging before presenting an empty WebView.
    await _loadAsset('$assetRoot/index.html');
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
    _server = server;
    server.listen((request) => unawaited(_respond(request, config)));
    return origin;
  }

  bool contains(Uri uri) =>
      _server != null &&
      uri.scheme == 'http' &&
      uri.host == '127.0.0.1' &&
      uri.port == _server!.port &&
      uri.userInfo.isEmpty;

  Future<void> _respond(HttpRequest request, AppConfig config) async {
    final response = request.response;
    response.headers.set(HttpHeaders.cacheControlHeader, 'no-store');
    response.headers.set('X-Content-Type-Options', 'nosniff');
    response.headers.set('Referrer-Policy', 'no-referrer');
    response.headers.set('X-Frame-Options', 'DENY');
    try {
      final host = request.headers.value(HttpHeaders.hostHeader);
      if (host != '127.0.0.1:${_server?.port}') {
        response.statusCode = HttpStatus.forbidden;
        return;
      }
      if (request.method != 'GET' && request.method != 'HEAD') {
        response.statusCode = HttpStatus.methodNotAllowed;
        response.headers.set(HttpHeaders.allowHeader, 'GET, HEAD');
        return;
      }
      final path = request.uri.path;
      if (path == '/mobile-config.js') {
        response.headers.contentType = ContentType('application', 'javascript');
        if (request.method == 'GET') {
          response.write(
            'window.stockLoggerConfig = '
            '${jsonEncode(config.toJson())};',
          );
        }
        return;
      }
      final key = assetKey(path);
      if (key == null) {
        response.statusCode = HttpStatus.notFound;
        return;
      }
      ByteData bytes;
      try {
        bytes = _assetCache[key] ?? await _loadAsset(key);
      } on Object {
        response.statusCode = HttpStatus.notFound;
        return;
      }
      if (path.startsWith('/assets/')) {
        response.headers.set(
          HttpHeaders.cacheControlHeader,
          'public, max-age=31536000, immutable',
        );
        if (_assetCache.length < 32) _assetCache[key] = bytes;
      }
      response.headers.contentType = _contentType(key);
      response.contentLength = bytes.lengthInBytes;
      if (request.method == 'GET') {
        response.add(
          bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
        );
      }
    } on Object {
      // A WebView may cancel a request during navigation or app shutdown.
    } finally {
      try {
        await response.close();
      } on Object {
        // The peer has already disconnected.
      }
    }
  }

  static String? assetKey(String path) {
    if (path == '/') return '$assetRoot/index.html';
    final segments = path.split('/');
    if (!path.startsWith('/') ||
        segments.any((part) => part == '..' || part == '.') ||
        path.contains('\\') ||
        path.contains('%') ||
        path.contains('\u0000')) {
      return null;
    }
    if (const {
          '/index.html',
          '/app.html',
          '/reset-password.html',
          '/favicon.svg',
        }.contains(path) ||
        (path.startsWith('/assets/') && segments.length == 3)) {
      return '$assetRoot$path';
    }
    return null;
  }

  static ContentType _contentType(String key) {
    final extension = key.split('.').last;
    return switch (extension) {
      'html' => ContentType.html,
      'js' => ContentType('application', 'javascript', charset: 'utf-8'),
      'css' => ContentType('text', 'css', charset: 'utf-8'),
      'svg' => ContentType('image', 'svg+xml'),
      'woff2' => ContentType('font', 'woff2'),
      'woff' => ContentType('font', 'woff'),
      'png' => ContentType('image', 'png'),
      _ => ContentType.binary,
    };
  }

  Future<void> stop() async {
    final server = _server;
    _server = null;
    _assetCache.clear();
    await server?.close(force: true);
  }
}
