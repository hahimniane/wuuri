import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../app/localization.dart';
import '../models/models.dart';
import '../widgets/wuuri_widgets.dart';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = WuuriScope.of(context);
    final strings = context.strings;
    final profile = controller.profile!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Text(strings.text('community'), style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 30)),
        const SizedBox(height: 16),
        WuuriCard(
          child: Row(
            children: [
              AvatarSeed(name: profile.fullName, badge: profile.badge, size: 58),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(profile.fullName, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(strings.badge(profile.badge), style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
              StatusPill(label: '${profile.trustScore}', color: badgeColor(profile.badge)),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SectionHeader(
          title: strings.text('trustBreakdown'),
          subtitle: strings.text('communityPromise'),
        ),
        const SizedBox(height: 12),
        WuuriCard(
          child: Column(
            children: [
              _TrustRow(label: strings.text('completedCirclesCount'), value: '${profile.completedCircles}'),
              _TrustRow(label: strings.text('onTimePayments'), value: '${profile.onTimePayments}'),
              _TrustRow(label: strings.text('missedPayments'), value: '${profile.missedPayments}'),
              _TrustRow(label: strings.text('vouches'), value: '${profile.vouchers.length}'),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SectionHeader(title: strings.text('vouches')),
        const SizedBox(height: 12),
        WuuriCard(
          child: profile.vouchers.isEmpty
              ? Text('No vouches yet.', style: Theme.of(context).textTheme.bodyMedium)
              : Column(
                  children: [
                    for (final voucher in profile.vouchers)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          border: Border(bottom: BorderSide(color: Colors.black.withValues(alpha: 0.06))),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.verified_user_outlined),
                            const SizedBox(width: 12),
                            Expanded(child: Text(voucher, style: Theme.of(context).textTheme.titleMedium)),
                            const StatusPill(label: '+6 trust', color: Colors.green),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 24),
        SectionHeader(title: strings.text('language')),
        const SizedBox(height: 12),
        WuuriCard(
          child: SegmentedButton<AppLanguage>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: AppLanguage.english, label: Text(strings.text('english'))),
              ButtonSegment(value: AppLanguage.pular, label: Text(strings.text('pular'))),
            ],
            selected: {controller.language},
            onSelectionChanged: (selection) => controller.setLanguage(selection.first),
          ),
        ),
        const SizedBox(height: 16),
        const EmptyStateCard(
          title: 'Pular copy in this prototype is a beta draft.',
          body: 'The language system is wired and ready, but community review should sharpen the copy before release.',
        ),
      ],
    );
  }
}

class _TrustRow extends StatelessWidget {
  const _TrustRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(child: Text(label, style: Theme.of(context).textTheme.bodyMedium)),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}
