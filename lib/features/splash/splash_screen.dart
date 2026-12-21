import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/ambient_glow.dart';
import '../../core/widgets/downly_brand_mark.dart';

/// Approved mobile Splash composition in the active Light or Dark theme.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<double> _scale;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    final entrance = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _opacity = entrance;
    _scale = Tween<double>(begin: .965, end: 1).animate(entrance);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.of(context).disableAnimations) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final isDark = brightness == Brightness.dark;
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    final centerpiece = _SplashCenterpiece(isDark: isDark);
    final animatedCenterpiece = reduceMotion
        ? centerpiece
        : FadeTransition(
            key: const ValueKey('splash-entrance'),
            opacity: _opacity,
            child: ScaleTransition(scale: _scale, child: centerpiece),
          );

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        fit: StackFit.expand,
        children: [
          AmbientGlow(
            color: AppColors.coralRed.withValues(alpha: .15),
            size: 288,
            top: -96,
            right: -96,
          ),
          AmbientGlow(
            color: AppColors.indigo.withValues(alpha: .20),
            size: 288,
            bottom: -96,
            left: -96,
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: 430,
                        minHeight: constraints.maxHeight,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xl,
                          vertical: AppSpacing.xxxl,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: AppSpacing.xl),
                            animatedCenterpiece,
                            const SizedBox(height: AppSpacing.xxl),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashCenterpiece extends StatelessWidget {
  const _SplashCenterpiece({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final artwork = isDark
        ? 'assets/images/splash_3d_dark.jpg'
        : 'assets/images/splash_3d_light.jpg';
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 256,
          height: 256,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Opacity(
                opacity: isDark ? .90 : 1,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  child: ShaderMask(
                    blendMode: BlendMode.dstIn,
                    shaderCallback: (bounds) {
                      return const RadialGradient(
                        radius: .71,
                        colors: [Colors.white, Color(0x00FFFFFF)],
                        stops: [.52, .82],
                      ).createShader(bounds);
                    },
                    child: Image.asset(
                      artwork,
                      width: 256,
                      height: 256,
                      fit: BoxFit.cover,
                      semanticLabel: 'Sculpted 3D media geometry with Coral and Indigo lighting',
                    ),
                  ),
                ),
              ),
              DownlyBrandBadge(
                size: 64,
                radius: AppRadius.lg,
                markSize: 34,
                border: Border.all(color: Colors.white.withValues(alpha: .15)),
                shadow: AppShadows.xxl(theme.brightness),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Downly',
              style: AppTextStyles.displayLarge.copyWith(
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Your Media, Your Way.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyLarge.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
