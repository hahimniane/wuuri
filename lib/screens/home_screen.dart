import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../app/localization.dart';
import '../app/theme.dart';
import '../models/models.dart';
import '../widgets/wuuri_widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onOpenCircle,
    required this.onOpenCirclesTab,
    required this.onOpenPropertiesTab,
  });

  final ValueChanged<Circle> onOpenCircle;
  final VoidCallback onOpenCirclesTab;
  final VoidCallback onOpenPropertiesTab;

  @override
  Widget build(BuildContext context) {
    final controller = WuuriScope.of(context);
    final strings = context.strings;
    final profile = controller.profile!;
    final featuredCircle = controller.myCircles.first;
    final propertyPreview = controller.properties.first;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Text(
          strings.text('appName'),
          style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 32),
        ),
        const SizedBox(height: 4),
        Text(
          'Assalamu alaikum, ${profile.fullName.split(' ').first}.',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        WuuriCard(
          color: const Color(0xFF163D30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StatusPill(label: strings.badge(profile.badge), color: WuuriColors.accent),
              const SizedBox(height: 14),
              Text(
                strings.text('mission'),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 10),
              Text(
                strings.text('halalLine'),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white70),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: WuuriColors.primary),
                      onPressed: onOpenCirclesTab,
                      child: Text(strings.text('startCircle')),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(color: Colors.white.withValues(alpha: 0.4)),
                      ),
                      onPressed: onOpenPropertiesTab,
                      child: Text(strings.text('browseProperties')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            MetricTile(label: strings.text('trustScore'), value: '${profile.trustScore}', accent: badgeColor(profile.badge)),
            const SizedBox(width: 12),
            MetricTile(label: strings.text('activeCircles'), value: '${controller.myCircles.length}'),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            MetricTile(label: strings.text('nextPayout'), value: formatCurrency(featuredCircle.targetPot), accent: WuuriColors.secondary),
            const SizedBox(width: 12),
            MetricTile(
              label: strings.text('propertyPreview'),
              value: controller.propertiesUnlocked ? 'Unlocked' : strings.text('notUnlocked'),
              accent: controller.propertiesUnlocked ? WuuriColors.success : WuuriColors.warning,
            ),
          ],
        ),
        const SizedBox(height: 24),
        SectionHeader(
          title: strings.text('activeCircles'),
          subtitle: strings.text('openLedger'),
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: () => onOpenCircle(featuredCircle),
          borderRadius: BorderRadius.circular(28),
          child: WuuriCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(featuredCircle.name, style: Theme.of(context).textTheme.titleLarge),
                    ),
                    CountdownPill(target: featuredCircle.nextDueDate),
                  ],
                ),
                const SizedBox(height: 8),
                Text(featuredCircle.story, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _SummaryRow(
                        label: strings.text('currentPot'),
                        value: '${formatCurrency(featuredCircle.currentPot)} / ${formatCurrency(featuredCircle.targetPot)}',
                      ),
                    ),
                    Expanded(
                      child: _SummaryRow(
                        label: strings.text('currentRecipient'),
                        value: featuredCircle.currentRecipient?.isCurrentUser == true
                            ? strings.text('you')
                            : (featuredCircle.currentRecipient?.name ?? 'Pending'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        SectionHeader(
          title: strings.text('featuredListings'),
          subtitle: strings.text('openPropertyNarrative'),
          action: TextButton(onPressed: onOpenPropertiesTab, child: Text(strings.text('properties'))),
        ),
        const SizedBox(height: 12),
        WuuriCard(
          color: controller.propertiesUnlocked ? null : const Color(0xFFF5EAD6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!controller.propertiesUnlocked)
                StatusPill(label: strings.text('notUnlocked'), color: WuuriColors.warning),
              if (!controller.propertiesUnlocked) const SizedBox(height: 12),
              Text(propertyPreview.title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(propertyPreview.location, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 14),
              LinearProgressIndicator(
                minHeight: 10,
                value: propertyPreview.fundingProgress,
                backgroundColor: WuuriColors.shell,
                color: WuuriColors.primary,
                borderRadius: BorderRadius.circular(999),
              ),
              const SizedBox(height: 12),
              Text(
                '${formatCurrency(propertyPreview.sharePrice)} per share • ${formatCurrency(propertyPreview.monthlyRentPerShare)} monthly rent/share',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SectionHeader(
          title: strings.text('recentActivity'),
          subtitle: strings.text('warmPromise'),
        ),
        const SizedBox(height: 12),
        WuuriCard(
          child: Column(
            children: [
              for (final entry in controller.recentActivity) LedgerTile(entry: entry),
            ],
          ),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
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
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 4),
        Text(value, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}
