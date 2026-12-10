import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/config/app_config.dart';
import '../../../core/theme/brand_colors.dart';
import '../../../l10n/app_localizations.dart';
import 'microsoft_sign_in_screen.dart';

/// Sign-in as on the web mobile app (design 2c): the logo, name and a line on what Student Hub
/// is for on the application colour, then a white card with Microsoft first and
/// "Admin / local login" opening the username and password form.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _login = TextEditingController();
  final _password = TextEditingController();
  bool _showPasswordForm = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _login.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authControllerProvider.notifier).signIn(login: _login.text.trim(), password: _password.text);
    } on LoginFailure catch (failure) {
      setState(() => _error = failure.message);
    } catch (_) {
      setState(() => _error = AppLocalizations.of(context).signInNetworkError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final appColor = ref.watch(appColorProvider);
    final config = ref.watch(appConfigProvider).value;
    final microsoft = config?.microsoftSignIn ?? false;
    final passwordFormOpen = _showPasswordForm || !microsoft;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: appColor,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _BrandHeader(compact: passwordFormOpen),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: AnimatedSize(
                            duration: 250.ms,
                            curve: Curves.easeOutCubic,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  l10n.welcomeBack,
                                  style: Theme.of(context).textTheme.headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 4),
                                Text(l10n.useWorkOrSchoolAccount, style: const TextStyle(color: BrandColors.textDim)),
                                const SizedBox(height: 24),
                                if (microsoft) ...[
                                  FilledButton.icon(
                                    onPressed: _busy ? null : () => _openMicrosoftSignIn(context),
                                    icon: const _MicrosoftLogo(),
                                    label: Text(l10n.signInWithMicrosoft),
                                  ),
                                  const SizedBox(height: 16),
                                  if (!passwordFormOpen)
                                    TextButton(
                                      onPressed: () => setState(() => _showPasswordForm = true),
                                      child: Text(l10n.adminLocalLogin),
                                    ),
                                ],
                                if (passwordFormOpen) _passwordForm(l10n, microsoft),
                              ],
                            ),
                          ),
                        ),
                      ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.08, curve: Curves.easeOutCubic),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _passwordForm(AppLocalizations l10n, bool afterMicrosoft) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (afterMicrosoft) ...[
            Row(
              children: [
                const Expanded(child: Divider()),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text(l10n.or)),
                const Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 16),
          ],
          TextFormField(
            controller: _login,
            autofillHints: const [AutofillHints.username],
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(prefixIcon: const Icon(Icons.person_outline), hintText: l10n.usernameOrEmail),
            validator: (value) => (value ?? '').trim().isEmpty ? l10n.required : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _password,
            obscureText: true,
            autofillHints: const [AutofillHints.password],
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _signIn(),
            decoration: InputDecoration(prefixIcon: const Icon(Icons.lock_outline), hintText: l10n.password),
            validator: (value) => (value ?? '').isEmpty ? l10n.required : null,
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: BrandColors.danger)).animate().shakeX(hz: 4, amount: 4),
          ],
          const SizedBox(height: 20),
          // Outlined when Microsoft comes first, as on the web app.
          if (afterMicrosoft)
            OutlinedButton(onPressed: _busy ? null : _signIn, child: _signInLabel(l10n))
          else
            FilledButton(onPressed: _busy ? null : _signIn, child: _signInLabel(l10n)),
        ],
      ),
    );
  }

  Widget _signInLabel(AppLocalizations l10n) {
    if (!_busy) return Text(l10n.signIn);
    return const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5));
  }

  void _openMicrosoftSignIn(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(fullscreenDialog: true, builder: (_) => const MicrosoftSignInScreen()));
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 8),
      child: Column(
        children: [
          AnimatedContainer(
            duration: 250.ms,
            curve: Curves.easeOutCubic,
            width: compact ? 72 : 112,
            child: Hero(tag: 'logo', child: Image.asset('assets/branding/student_hub_logo.png')),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.productName,
            style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.tagline,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 15),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }
}

class _MicrosoftLogo extends StatelessWidget {
  const _MicrosoftLogo();

  @override
  Widget build(BuildContext context) {
    Widget square(int colour) => Container(width: 8, height: 8, color: Color(colour));

    return SizedBox.square(
      dimension: 18,
      child: Wrap(
        spacing: 2,
        runSpacing: 2,
        children: [square(0xFFF25022), square(0xFF7FBA00), square(0xFF00A4EF), square(0xFFFFB900)],
      ),
    );
  }
}
