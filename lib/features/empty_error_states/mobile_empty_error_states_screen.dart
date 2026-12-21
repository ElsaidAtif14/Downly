import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import 'widgets/mobile_empty_downloads_state.dart';
import 'widgets/mobile_empty_error_header.dart';
import 'widgets/mobile_invalid_url_state.dart';
import 'widgets/mobile_no_internet_state.dart';

class MobileEmptyErrorStatesScreen extends StatelessWidget {
  const MobileEmptyErrorStatesScreen({
    super.key,
    required this.onBack,
    required this.onAddDownload,
    this.handleSystemBack = true,
  });

  final VoidCallback onBack;
  final VoidCallback onAddDownload;
  final bool handleSystemBack;

  @override
  Widget build(BuildContext context) {
    final scaffold = Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            MobileEmptyErrorHeader(onBack: onBack),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.sm,
                  AppSpacing.xl,
                  64,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    MobileEmptyDownloadsState(onAddDownload: onAddDownload),
                    const SizedBox(height: AppSpacing.lg),
                    const MobileInvalidUrlState(),
                    const SizedBox(height: AppSpacing.lg),
                    MobileNoInternetState(onRetry: () => _retry(context)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (!handleSystemBack) return scaffold;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) onBack();
      },
      child: scaffold,
    );
  }

  void _retry(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Connection retry is not connected. No network request was made.',
          ),
        ),
      );
  }
}
