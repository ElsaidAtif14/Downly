import 'package:material_ui/material_ui.dart';

/// Compact icon control for mobile screens.
///
/// Keeps the approved visual size while guaranteeing a 44x44 minimum touch
/// target for the interactive area.
class MobileIconButton extends StatelessWidget {
  const MobileIconButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.iconSize = 20,
    this.visualSize = 40,
    this.backgroundColor = Colors.transparent,
    this.foregroundColor,
    this.borderColor,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;
  final double iconSize;
  final double visualSize;
  final Color backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final iconColor = foregroundColor ?? colors.onSurface;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        minimumSize: const Size(44, 44),
        fixedSize: const Size(44, 44),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        backgroundColor: Colors.transparent,
        foregroundColor: iconColor,
        shape: const CircleBorder(),
      ),
      icon: Container(
        width: visualSize,
        height: visualSize,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
          border: borderColor == null ? null : Border.all(color: borderColor!),
        ),
        child: Icon(icon, size: iconSize, color: iconColor),
      ),
    );
  }
}
