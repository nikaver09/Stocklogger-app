import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stocklogger/main.dart' as app;
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('bundled workspace opens the real sign-in page on Android', (
    tester,
  ) async {
    app.main();
    final deadline = DateTime.now().add(const Duration(seconds: 60));
    WebViewController? controller;
    var ready = false;
    while (DateTime.now().isBefore(deadline)) {
      await tester.pump(const Duration(milliseconds: 250));
      final view = find.byType(WebViewWidget);
      if (view.evaluate().isEmpty) continue;
      final widget = tester.widget<WebViewWidget>(view);
      final current = WebViewController.fromPlatform(
        widget.platform.params.controller,
      );
      controller = current;
      try {
        final result = await current.runJavaScriptReturningResult(
          "Boolean(document.getElementById('loginForm'))",
        );
        if (result == true || result.toString() == 'true') {
          ready = true;
          break;
        }
      } on Object {
        // Navigation is still replacing the initial authenticated entry page.
      }
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    expect(ready, isTrue, reason: 'The bundled sign-in page must load.');
    final settings = await controller!.runJavaScriptReturningResult(
      'Boolean(window.stockLoggerConfig?.supabaseUrl && '
      'window.stockLoggerConfig?.publishableKey)',
    );
    expect(settings == true || settings.toString() == 'true', isTrue);

    // A blank submit exercises the bundled module without contacting Auth or
    // creating fake accounts in the existing production database.
    await controller.runJavaScript(
      "document.getElementById('loginForm').requestSubmit();",
    );
    await Future<void>.delayed(const Duration(seconds: 1));
    final message = await controller.runJavaScriptReturningResult(
      "document.getElementById('loginMsg').textContent",
    );
    expect(message.toString(), contains('email and password'));

    await controller.reload();
    await Future<void>.delayed(const Duration(seconds: 2));
    final loaderHidden = await controller.runJavaScriptReturningResult(
      "document.getElementById('loadingOverlay').classList.contains('hidden')",
    );
    expect(loaderHidden == true || loaderHidden.toString() == 'true', isTrue);
  });
}
