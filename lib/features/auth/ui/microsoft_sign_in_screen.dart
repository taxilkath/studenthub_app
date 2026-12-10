import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/microsoft_sign_in.dart';
import '../../../l10n/app_localizations.dart';

/// Shows Microsoft's sign-in page and catches its answer before it reaches the web view.
class MicrosoftSignInScreen extends ConsumerStatefulWidget {
  const MicrosoftSignInScreen({super.key});

  @override
  ConsumerState<MicrosoftSignInScreen> createState() => _MicrosoftSignInScreenState();
}

class _MicrosoftSignInScreenState extends ConsumerState<MicrosoftSignInScreen> {
  late final WebViewController _web;
  double _progress = 0;
  bool _finishing = false;

  MicrosoftSignIn get _signIn => ref.read(microsoftSignInProvider);

  @override
  void initState() {
    super.initState();
    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) => setState(() => _progress = progress / 100),
          onNavigationRequest: _onNavigation,
        ),
      );
    _open();
  }

  Future<void> _open() async {
    try {
      await _web.loadRequest(await _signIn.start());
    } catch (_) {
      _fail();
    }
  }

  NavigationDecision _onNavigation(NavigationRequest request) {
    final url = Uri.parse(request.url);
    if (!_signIn.isCallback(url)) return NavigationDecision.navigate;

    _finish(url);
    return NavigationDecision.prevent;
  }

  Future<void> _finish(Uri callback) async {
    if (_finishing) return;
    setState(() => _finishing = true);
    try {
      await _signIn.complete(callback);
      await ref.read(authControllerProvider.notifier).refresh();
    } catch (_) {
      _fail();
      return;
    }
    if (!mounted) return;
    if (ref.read(authControllerProvider).value == null) {
      _fail();
      return;
    }
    Navigator.of(context).pop();
  }

  void _fail() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).microsoftSignInFailed)),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.signInWithMicrosoft),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: AnimatedOpacity(
            opacity: _progress < 1 || _finishing ? 1 : 0,
            duration: const Duration(milliseconds: 200),
            child: LinearProgressIndicator(
              value: _finishing ? null : _progress,
              minHeight: 3,
              color: Colors.white,
            ),
          ),
        ),
      ),
      body: AnimatedOpacity(
        opacity: _finishing ? 0.4 : 1,
        duration: const Duration(milliseconds: 200),
        child: WebViewWidget(controller: _web),
      ),
    );
  }
}
