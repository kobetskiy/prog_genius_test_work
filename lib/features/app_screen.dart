import 'package:flutter/material.dart';
import 'package:prog_genius_test_work/features/draggable_modal.dart';
import 'package:webview_flutter/webview_flutter.dart';

class AppScreen extends StatefulWidget {
  const AppScreen({super.key, required this.url});

  final String url;

  @override
  State<AppScreen> createState() => _AppScreenState();
}

class _AppScreenState extends State<AppScreen> {
  late final WebViewController _webViewController;

  @override
  void initState() {
    super.initState();
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(widget.url));
  }

  void _onPressed() {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        pageBuilder: (_, _, _) => Material(
          color: Colors.transparent,
          child: DraggableModal(
            child: WebViewWidget(controller: _webViewController),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Копія Telegram Mini App')),
      body: Center(
        child: ElevatedButton(
          style: ButtonStyle(
            backgroundColor: WidgetStatePropertyAll(Colors.black),
            foregroundColor: WidgetStatePropertyAll(Colors.white),
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
          onPressed: _onPressed,
          child: const Text('Відкрити вікно'),
        ),
      ),
    );
  }
}
