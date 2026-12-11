import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stocklogger/config/app_config.dart';
import 'package:stocklogger/screens/connection_screen.dart';

void main() {
  testWidgets('connection form requires settings before connecting', (
    tester,
  ) async {
    AppConfig? connected;
    await tester.pumpWidget(
      MaterialApp(
        home: ConnectionScreen(onConnect: (config) async => connected = config),
      ),
    );
    await tester.tap(find.text('Connect warehouse'));
    await tester.pumpAndSettle();
    expect(find.text('This field is required.'), findsNWidgets(2));
    expect(connected, isNull);
  });

  testWidgets('valid settings connect with a normalized project URL', (
    tester,
  ) async {
    final connections = <AppConfig>[];
    await tester.pumpWidget(
      MaterialApp(
        home: ConnectionScreen(
          onConnect: (config) async => connections.add(config),
        ),
      ),
    );
    final inputs = find.byType(TextFormField);
    await tester.enterText(inputs.at(0), 'https://warehouse.supabase.co/');
    await tester.enterText(inputs.at(1), 'sb_publishable_public_client_key');
    await tester.tap(find.text('Connect warehouse'));
    await tester.pumpAndSettle();
    expect(connections, hasLength(1));
    expect(connections.single.supabaseUrl, 'https://warehouse.supabase.co');
    expect(connections.single.recoveryUrl, AppConfig.defaultRecoveryUrl);
  });

  testWidgets('invalid keys remain on setup with a useful error', (
    tester,
  ) async {
    var connected = false;
    await tester.pumpWidget(
      MaterialApp(
        home: ConnectionScreen(onConnect: (_) async => connected = true),
      ),
    );
    final inputs = find.byType(TextFormField);
    await tester.enterText(inputs.at(0), 'https://warehouse.supabase.co');
    await tester.enterText(inputs.at(1), 'sb_secret_do_not_embed');
    await tester.tap(find.text('Connect warehouse'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('service-role keys are not allowed'),
      findsOneWidget,
    );
    expect(connected, isFalse);
  });
}
