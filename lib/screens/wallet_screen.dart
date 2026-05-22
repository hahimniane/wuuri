import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../app/localization.dart';
import '../app/theme.dart';
import '../widgets/wuuri_widgets.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = WuuriScope.of(context);
    final strings = context.strings;
    final profile = controller.profile!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Text(strings.text('wallet'), style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 30)),
        const SizedBox(height: 6),
        Text(
          'Every movement between contributions, security holds, and payouts shows up here in one place.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        WuuriCard(
          color: const Color(0xFF173F31),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(strings.text('linkedAccount'), style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70)),
              const SizedBox(height: 6),
              Text(profile.paymentMethodLabel, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white)),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _WalletMetric(
                      label: strings.text('pendingPayouts'),
                      value: formatCurrency(controller.pendingPayouts),
                    ),
                  ),
                  Expanded(
                    child: _WalletMetric(
                      label: strings.text('earnings'),
                      value: formatCurrency(controller.totalEarnings),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SectionHeader(
          title: strings.text('history'),
          subtitle: strings.text('warmPromise'),
        ),
        const SizedBox(height: 12),
        WuuriCard(
          child: Column(
            children: [
              for (final entry in controller.walletHistory)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: Colors.black.withValues(alpha: 0.06))),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: (entry.isIncoming ? WuuriColors.success : WuuriColors.secondary).withValues(alpha: 0.14),
                        ),
                        child: Icon(
                          entry.isIncoming ? Icons.south_west_rounded : Icons.north_east_rounded,
                          color: entry.isIncoming ? WuuriColors.success : WuuriColors.secondary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(entry.title, style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 4),
                            Text(entry.detail, style: Theme.of(context).textTheme.bodyMedium),
                            const SizedBox(height: 4),
                            Text(formatRelativeTime(entry.timestamp), style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${entry.isIncoming ? '+' : '-'}${formatCurrency(entry.amount)}',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: entry.isIncoming ? WuuriColors.success : WuuriColors.secondary,
                                ),
                          ),
                          if (entry.pending)
                            Text(
                              'Pending',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: WuuriColors.warning),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WalletMetric extends StatelessWidget {
  const _WalletMetric({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white54)),
        const SizedBox(height: 6),
        Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white)),
      ],
    );
  }
}
