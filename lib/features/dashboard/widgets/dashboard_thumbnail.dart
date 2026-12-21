import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';

class DashboardThumbnail extends StatelessWidget {
  const DashboardThumbnail({
    super.key,
    required this.path,
    required this.width,
    required this.height,
    this.radius = AppRadius.standard,
  });

  final String path;
  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: Image.asset(
      path,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        width: width,
        height: height,
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        alignment: Alignment.center,
        child: const Icon(Icons.movie_outlined, size: 20),
      ),
    ),
  );
}
