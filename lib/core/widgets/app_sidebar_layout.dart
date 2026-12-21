import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

/// Shared desktop sidebar layout that keeps the header and footer actions
/// visible while the navigation list scrolls when height is constrained.
class AppSidebarLayout extends StatelessWidget {
  const AppSidebarLayout({
    super.key,
    required this.header,
    required this.navigation,
    required this.footer,
  });

  final Widget header;
  final List<Widget> navigation;
  final List<Widget> footer;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        const SizedBox(height: AppSpacing.xl),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: navigation,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        ...footer,
      ],
    );
  }
}
