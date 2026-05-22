import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../app/localization.dart';
import '../app/theme.dart';
import '../models/models.dart';
import '../widgets/wuuri_widgets.dart';

class CirclesScreen extends StatelessWidget {
  const CirclesScreen({
    super.key,
    required this.onOpenCircle,
    required this.onCreateCircle,
  });

  final ValueChanged<Circle> onOpenCircle;
  final Future<void> Function() onCreateCircle;

  @override
  Widget build(BuildContext context) {
    final controller = WuuriScope.of(context);
    final strings = context.strings;
    final profile = controller.profile!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 112),
      children: [
        Text(strings.text('circles'), style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 30)),
        const SizedBox(height: 6),
        Text(
          'Digital tontines for people who already trust each other and for verified members earning trust inside the app.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        WuuriCard(
          color: const Color(0xFFF7E6CF),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(strings.text('trustScore'), style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Text('${profile.trustScore}', style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 38)),
              const SizedBox(height: 8),
              Text(strings.text('vouchHelp'), style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SectionHeader(
          title: strings.text('myCircles'),
          subtitle: strings.text('rulesPromise'),
          action: TextButton(onPressed: onCreateCircle, child: Text(strings.text('createCircle'))),
        ),
        const SizedBox(height: 12),
        for (final circle in controller.myCircles) ...[
          _CircleCard(
            circle: circle,
            onTap: () => onOpenCircle(circle),
          ),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 12),
        SectionHeader(
          title: strings.text('browseOpenCircles'),
          subtitle: 'Trust score and auto-debit rules shape access and payout position.',
        ),
        const SizedBox(height: 12),
        for (final circle in controller.discoverCircles) ...[
          _BrowseCircleCard(
            circle: circle,
            canJoin: controller.canJoinCircle(circle),
            onJoin: () => _showJoinSheet(context, circle),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Future<void> _showJoinSheet(BuildContext context, Circle circle) async {
    final controller = WuuriScope.of(context);
    final strings = context.strings;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final canJoin = controller.canJoinCircle(circle);
        return Container(
          decoration: const BoxDecoration(
            color: WuuriColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(circle.name, style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 8),
                Text(circle.story, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 18),
                WuuriCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(strings.text('circleRules'), style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 12),
                      _RuleRow(label: strings.text('contributionAmount'), value: formatCurrency(circle.contributionAmount)),
                      _RuleRow(label: strings.text('frequency'), value: strings.frequency(circle.frequency)),
                      _RuleRow(label: strings.text('gracePeriod'), value: '${circle.gracePeriodDays} days'),
                      _RuleRow(label: strings.text('securityDeposit'), value: formatCurrency(circle.securityDepositAmount)),
                      _RuleRow(label: strings.text('missedAction'), value: strings.missedPolicy(circle.missedPaymentPolicy)),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: canJoin
                      ? () {
                          controller.joinCircle(circle.id);
                          Navigator.pop(sheetContext);
                          onOpenCircle(controller.circleById(circle.id));
                        }
                      : null,
                  child: Text(canJoin ? strings.text('joinCircle') : '${strings.text('minimumTrust')}: ${circle.minimumTrustScore}+'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CircleCard extends StatelessWidget {
  const _CircleCard({
    required this.circle,
    required this.onTap,
  });

  final Circle circle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: WuuriCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(circle.name, style: Theme.of(context).textTheme.titleLarge)),
                StatusPill(
                  label: strings.circleType(circle.type),
                  color: circle.type == CircleType.privateCircle ? WuuriColors.secondary : WuuriColors.primary,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(circle.story, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _MiniInfo(label: strings.text('currentPot'), value: formatCurrency(circle.currentPot)),
                ),
                Expanded(
                  child: _MiniInfo(label: strings.text('members'), value: '${circle.members.length}/${circle.memberLimit}'),
                ),
                Expanded(
                  child: _MiniInfo(label: strings.text('dueDate'), value: formatDate(circle.nextDueDate)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BrowseCircleCard extends StatelessWidget {
  const _BrowseCircleCard({
    required this.circle,
    required this.canJoin,
    required this.onJoin,
  });

  final Circle circle;
  final bool canJoin;
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return WuuriCard(
      color: canJoin ? null : const Color(0xFFF5EAD6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(circle.name, style: Theme.of(context).textTheme.titleLarge)),
              if (circle.autoDebitRequired)
                StatusPill(label: strings.text('autoDebitRequired'), color: WuuriColors.primary),
            ],
          ),
          const SizedBox(height: 8),
          Text(circle.story, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              StatusPill(label: '${formatCurrency(circle.contributionAmount)} ${strings.frequency(circle.frequency).toLowerCase()}', color: WuuriColors.secondary),
              StatusPill(label: '${circle.spotsRemaining} ${strings.text('spotsLeft')}', color: WuuriColors.info),
              StatusPill(label: '${strings.text('minimumTrust')} ${circle.minimumTrustScore}', color: canJoin ? WuuriColors.success : WuuriColors.warning),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: canJoin ? onJoin : null,
            child: Text(canJoin ? strings.text('joinCircle') : strings.text('notUnlocked')),
          ),
        ],
      ),
    );
  }
}

class _MiniInfo extends StatelessWidget {
  const _MiniInfo({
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

class _RuleRow extends StatelessWidget {
  const _RuleRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: Theme.of(context).textTheme.bodyMedium)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ],
      ),
    );
  }
}
