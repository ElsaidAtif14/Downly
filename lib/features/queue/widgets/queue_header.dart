import 'package:material_ui/material_ui.dart';

class QueueHeader extends StatelessWidget {
  const QueueHeader({super.key, required this.summary});

  final String summary;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Queue', style: Theme.of(context).textTheme.headlineLarge),
      const SizedBox(height: 4),
      Text(
        summary,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    ],
  );
}
