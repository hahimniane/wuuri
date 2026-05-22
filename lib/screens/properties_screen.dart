import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../app/localization.dart';
import '../app/theme.dart';
import '../widgets/wuuri_widgets.dart';

class PropertiesScreen extends StatelessWidget {
  const PropertiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = WuuriScope.of(context);
    final strings = context.strings;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Text(strings.text('properties'), style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 30)),
        const SizedBox(height: 6),
        Text(
          strings.text('openPropertyNarrative'),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        if (!controller.propertiesUnlocked)
          const EmptyStateCard(
            title: 'Property investing stays locked until the first circle closes cleanly.',
            body: 'The property tab is here so members understand the wealth loop, but access should come after trust is earned inside the circle.',
          ),
        if (!controller.propertiesUnlocked) const SizedBox(height: 16),
        for (final property in controller.properties) ...[
          WuuriCard(
            color: controller.propertiesUnlocked ? null : const Color(0xFFF5EAD6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(property.title, style: Theme.of(context).textTheme.titleLarge)),
                    StatusPill(
                      label: controller.propertiesUnlocked ? strings.text('featuredListings') : strings.text('previewOnly'),
                      color: controller.propertiesUnlocked ? WuuriColors.primary : WuuriColors.warning,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(property.location, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  minHeight: 10,
                  value: property.fundingProgress,
                  backgroundColor: WuuriColors.shell,
                  color: WuuriColors.primary,
                  borderRadius: BorderRadius.circular(999),
                ),
                const SizedBox(height: 12),
                Text(
                  '${formatCurrency(property.sharePrice)} per share • ${formatCurrency(property.monthlyRentPerShare)} monthly rent/share',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(property.timeline, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 6),
                Text(property.riskLine, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 14),
                Text('Property manager: ${property.managerName}', style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
