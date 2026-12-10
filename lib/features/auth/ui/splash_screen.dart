import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/brand_colors.dart';
import '../../../l10n/app_localizations.dart';

/// The web app's loading screen: the application colour, "Student Hub" and three dots in the
/// college colours (LSST, UKBC, FSB) bouncing one after the other.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appColor = ref.watch(appColorProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: appColor,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/branding/student_hub_logo.png', width: 96)
                  .animate()
                  .fadeIn(duration: 300.ms)
                  .scale(begin: const Offset(0.9, 0.9), curve: Curves.easeOutBack),
              const SizedBox(height: 20),
              Text(
                AppLocalizations.of(context).productName,
                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 20),
              const CollegeDots(),
            ],
          ),
        ),
      ),
    );
  }
}

class CollegeDots extends StatelessWidget {
  const CollegeDots({super.key});

  static const _colours = [BrandColors.lsst, BrandColors.ukbc, BrandColors.fsb];

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, colour) in _colours.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: _Dot(colour: colour, delay: (160 * index).ms, still: reduceMotion),
          ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.colour, required this.delay, required this.still});

  final Color colour;
  final Duration delay;
  final bool still;

  @override
  Widget build(BuildContext context) {
    final dot = DecoratedBox(
      decoration: BoxDecoration(color: colour, shape: BoxShape.circle),
      child: const SizedBox.square(dimension: 10),
    );
    if (still) return dot;

    return dot
        .animate(onPlay: (controller) => controller.repeat(reverse: true))
        .moveY(begin: 0, end: -8, delay: delay, duration: 420.ms, curve: Curves.easeInOut);
  }
}
