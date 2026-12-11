import 'package:flutter/material.dart';

import 'config/app_config.dart';
import 'screens/connection_screen.dart';
import 'screens/warehouse_screen.dart';
import 'services/config_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StockLoggerApp());
}

class StockLoggerApp extends StatelessWidget {
  const StockLoggerApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'StockLogger',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff1a1a1a),
        primary: const Color(0xff1a1a1a),
        surface: const Color(0xfff2f0ed),
      ),
      scaffoldBackgroundColor: const Color(0xfff2f0ed),
      fontFamily: 'monospace',
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.zero),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(shape: const RoundedRectangleBorder()),
      ),
    ),
    home: const _AppEntry(),
  );
}

class _AppEntry extends StatefulWidget {
  const _AppEntry();

  @override
  State<_AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<_AppEntry> {
  final _store = ConfigStore();
  AppConfig? _config;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    AppConfig? config;
    try {
      config = await _store.load();
    } on Object {
      // A damaged preferences file can be repaired through connection setup.
    }
    if (mounted) {
      setState(() {
        _config = config;
        _loading = false;
      });
    }
  }

  Future<void> _connect(AppConfig config) async {
    await _store.save(config);
    if (mounted) setState(() => _config = config);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_config == null) return ConnectionScreen(onConnect: _connect);
    return WarehouseScreen(config: _config!);
  }
}
