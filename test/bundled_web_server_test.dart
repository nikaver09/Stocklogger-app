import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:stocklogger/config/app_config.dart';
import 'package:stocklogger/services/bundled_web_server.dart';

void main() {
  const config = AppConfig(
    supabaseUrl: 'https://warehouse.supabase.co',
    publishableKey: 'sb_publishable_public_client_key',
  );

  test(
    'asset routing allows only compiled app files and rejects traversal',
    () {
      expect(BundledWebServer.assetKey('/'), 'assets/web_app/index.html');
      expect(BundledWebServer.assetKey('/app.html'), 'assets/web_app/app.html');
      expect(
        BundledWebServer.assetKey('/assets/main.js'),
        'assets/web_app/assets/main.js',
      );
      for (final path in [
        '/../project.json',
        '/assets/../../project.json',
        '/assets/%2e%2e/project.json',
        '/assets/main\\file.js',
        '/config/project.json',
        '/src/main.ts',
      ]) {
        expect(BundledWebServer.assetKey(path), isNull, reason: path);
      }
    },
  );

  test(
    'HTTP host serves assets and public configuration with correct types',
    () async {
      var scriptLoads = 0;
      final server = BundledWebServer(
        loadAsset: (key) async {
          if (key.endsWith('index.html')) {
            return ByteData.sublistView(
              utf8.encode('<html>StockLogger</html>'),
            );
          }
          if (key.endsWith('/assets/main.js')) {
            scriptLoads++;
            return ByteData.sublistView(utf8.encode('console.log("ready");'));
          }
          throw StateError('missing asset');
        },
      );
      final client = HttpClient();
      addTearDown(() async {
        client.close(force: true);
        await server.stop();
      });
      final origin = await server.start(config, port: 0);
      expect(server.contains(origin.resolve('/app.html')), isTrue);
      expect(server.contains(Uri.parse('https://example.com')), isFalse);
      expect(server.contains(Uri.parse('http://127.0.0.1:1')), isFalse);

      final index = await (await client.getUrl(origin)).close();
      expect(index.statusCode, 200);
      expect(index.headers.contentType?.mimeType, 'text/html');
      expect(await utf8.decoder.bind(index).join(), contains('StockLogger'));

      final settings = await (await client.getUrl(
        origin.resolve('/mobile-config.js'),
      )).close();
      expect(settings.headers.contentType?.mimeType, 'application/javascript');
      expect(settings.headers.value('cache-control'), 'no-store');
      final script = await utf8.decoder.bind(settings).join();
      expect(script, contains(config.supabaseUrl));
      expect(script, contains(config.recoveryUrl));

      for (var i = 0; i < 2; i++) {
        final asset = await (await client.getUrl(
          origin.resolve('/assets/main.js'),
        )).close();
        expect(
          asset.headers.value('cache-control'),
          'public, max-age=31536000, immutable',
        );
        await asset.drain<void>();
      }
      expect(
        scriptLoads,
        1,
        reason: 'Repeated asset reads should reuse bytes.',
      );

      final missing = await (await client.getUrl(
        origin.resolve('/assets/missing.js'),
      )).close();
      expect(missing.statusCode, 404);
      await missing.drain<void>();

      final mutation = await (await client.postUrl(origin)).close();
      expect(mutation.statusCode, 405);
      await mutation.drain<void>();
    },
  );

  test('missing bundle fails before binding a server', () async {
    final server = BundledWebServer(
      loadAsset: (_) async {
        throw StateError('bundle not built');
      },
    );
    await expectLater(server.start(config, port: 0), throwsStateError);
    await server.stop();
  });
}
