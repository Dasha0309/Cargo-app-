import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/startup_provider.dart';

class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final startup = context.watch<StartupProvider>();
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.local_shipping_outlined,
                  size: 72,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text('Карго', style: theme.textTheme.headlineMedium),
                const SizedBox(height: 24),
                switch (startup.state) {
                  StartupState.loading => const CircularProgressIndicator(),
                  StartupState.ready => const Text('Өгөгдлийн сан бэлэн'),
                  StartupState.error => Column(
                    children: [
                      const Text('Өгөгдлийн сан нээж чадсангүй'),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: startup.start,
                        child: const Text('Дахин оролдох'),
                      ),
                    ],
                  ),
                },
              ],
            ),
          ),
        ),
      ),
    );
  }
}
