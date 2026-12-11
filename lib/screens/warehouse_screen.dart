import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../config/app_config.dart';
import '../services/bundled_web_server.dart';

class WarehouseScreen extends StatefulWidget {
  const WarehouseScreen({super.key, required this.config});

  final AppConfig config;

  @override
  State<WarehouseScreen> createState() => _WarehouseScreenState();
}

class _WarehouseScreenState extends State<WarehouseScreen>
    with WidgetsBindingObserver {
  final _server = BundledWebServer();
  WebViewController? _controller;
  String? _error;
  int _progress = 0;
  bool _starting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_start());
  }

  Future<void> _start() async {
    if (_starting) return;
    _starting = true;
    setState(() {
      _error = null;
      _progress = 0;
    });
    try {
      final origin = await _server.start(widget.config);
      if (!mounted) {
        await _server.stop();
        return;
      }
      final controller = WebViewController();
      await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      await controller.setBackgroundColor(const Color(0xfff2f0ed));
      await controller.setOnJavaScriptConfirmDialog((request) async {
        if (!mounted) return false;
        return await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('StockLogger'),
                content: Text(request.message),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Confirm'),
                  ),
                ],
              ),
            ) ??
            false;
      });
      await controller.setOnJavaScriptAlertDialog((request) async {
        if (!mounted) return;
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('StockLogger'),
            content: Text(request.message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      });
      await controller.setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            if (mounted) setState(() => _progress = progress);
          },
          onPageStarted: (_) {
            if (mounted) setState(() => _error = null);
          },
          onWebResourceError: (error) {
            if (mounted && error.isForMainFrame == true) {
              setState(
                () => _error =
                    'The workspace could not be opened. '
                    'Please try loading it again.',
              );
            }
          },
          onNavigationRequest: (request) async {
            final uri = Uri.tryParse(request.url);
            if (uri != null && _server.contains(uri)) {
              return NavigationDecision.navigate;
            }
            if (request.isMainFrame &&
                uri != null &&
                const {'https', 'tel', 'mailto'}.contains(uri.scheme)) {
              try {
                if (!await launchUrl(
                  uri,
                  mode: LaunchMode.externalApplication,
                )) {
                  _showMessage('No application could open this link.');
                }
              } on Object {
                _showMessage('Unable to open this link. Please try again.');
              }
            }
            return NavigationDecision.prevent;
          },
        ),
      );
      if (!mounted) return;
      setState(() => _controller = controller);
      await controller.loadRequest(origin.resolve('/app.html'));
    } on Object {
      if (mounted) {
        setState(
          () => _error =
              'Unable to start the bundled workspace. '
              'Close any other StockLogger instance and retry.',
        );
      }
    } finally {
      _starting = false;
    }
  }

  void _showMessage(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  Future<void> _back() async {
    final controller = _controller;
    if (controller != null && _error == null) {
      final url = await controller.currentUrl();
      final uri = url == null ? null : Uri.tryParse(url);
      if (uri?.path == '/app.html' && uri!.hasFragment) {
        await controller.runJavaScript("window.location.hash = '';");
        return;
      }
      if (uri != null &&
          const {'/', '/index.html', '/app.html'}.contains(uri.path)) {
        await SystemNavigator.pop();
        return;
      }
      if (await controller.canGoBack()) {
        await controller.goBack();
        return;
      }
    }
    await SystemNavigator.pop();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null) return;
    unawaited(_setAppVisible(controller, state == AppLifecycleState.resumed));
  }

  Future<void> _setAppVisible(
    WebViewController controller,
    bool visible,
  ) async {
    try {
      await controller.runJavaScript(
        'window.stockLoggerAppVisible = $visible;'
        'window.dispatchEvent(new Event("stocklogger:visibility"));',
      );
    } on Object {
      // The old page may be unloading when Android backgrounds the activity.
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_server.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) unawaited(_back());
    },
    child: Scaffold(
      appBar: AppBar(
        toolbarHeight: 40,
        title: const Text(
          'STOCKLOGGER',
          style: TextStyle(fontSize: 12, letterSpacing: 2),
        ),
        actions: [
          IconButton(
            tooltip: 'Reload workspace',
            onPressed: _starting ? null : _reload,
            icon: const Icon(Icons.refresh, size: 20),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: _error != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.cloud_off_outlined, size: 48),
                      const SizedBox(height: 20),
                      Text(_error!, textAlign: TextAlign.center),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: _start,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              )
            : Stack(
                children: [
                  if (_controller != null)
                    WebViewWidget(controller: _controller!),
                  if (_controller == null)
                    const Center(child: CircularProgressIndicator()),
                  if (_progress < 100)
                    LinearProgressIndicator(
                      value: _progress == 0 ? null : _progress / 100,
                    ),
                ],
              ),
      ),
    ),
  );

  Future<void> _reload() async {
    if (_controller == null || _error != null) {
      await _start();
    } else {
      await _controller!.reload();
    }
  }
}
