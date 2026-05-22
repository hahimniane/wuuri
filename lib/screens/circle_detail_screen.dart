import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../app/localization.dart';
import '../app/theme.dart';
import '../models/models.dart';
import '../widgets/wuuri_widgets.dart';

class CircleDetailScreen extends StatelessWidget {
  const CircleDetailScreen({
    super.key,
    required this.circleId,
  });

  final String circleId;

  @override
  Widget build(BuildContext context) {
    final controller = WuuriScope.of(context);
    final strings = context.strings;
    final circle = controller.circleById(circleId);
    final currentUser = circle.currentUserMember;

    return WuuriScaffold(
      title: circle.name,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          WuuriCard(
            color: const Color(0xFF173F31),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    StatusPill(
                      label: strings.circleType(circle.type),
                      color: WuuriColors.accent,
                    ),
                    CountdownPill(target: circle.nextDueDate),
                    if (circle.closed) StatusPill(label: strings.text('circleComplete'), color: WuuriColors.success),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  circle.story,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white70),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _HeroMetric(label: strings.text('currentPot'), value: formatCurrency(circle.currentPot)),
                    ),
                    Expanded(
                      child: _HeroMetric(label: strings.text('reserveFund'), value: formatCurrency(circle.reserveFund)),
                    ),
                    Expanded(
                      child: _HeroMetric(
                        label: strings.text('currentRecipient'),
                        value: circle.currentRecipient?.isCurrentUser == true
                            ? strings.text('you')
                            : (circle.currentRecipient?.name.split(' ').first ?? 'Pending'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (currentUser != null && currentUser.paymentStatus != PaymentStatus.paid && !circle.closed)
            FilledButton.icon(
              onPressed: () => controller.payContribution(circle.id),
              icon: const Icon(Icons.payments_outlined),
              label: Text('${strings.text('payContribution')} • ${formatCurrency(circle.contributionAmount)}'),
            ),
          if (currentUser != null && currentUser.paymentStatus != PaymentStatus.paid && !circle.closed) const SizedBox(height: 12),
          if (!circle.closed)
            FilledButton.tonalIcon(
              onPressed: circle.allContributionsReceived ? () => controller.sendPayout(circle.id) : null,
              icon: const Icon(Icons.account_balance_wallet_rounded),
              label: Text('${strings.text('sendPayout')} • ${formatCurrency(circle.targetPot)}'),
            ),
          if (!circle.closed) const SizedBox(height: 18),
          SectionHeader(
            title: strings.text('memberStatus'),
            subtitle: strings.text('allVisible'),
          ),
          const SizedBox(height: 12),
          WuuriCard(
            child: Column(
              children: [
                for (final member in circle.orderedMembers)
                  _MemberRow(
                    circle: circle,
                    member: member,
                    onReminder: circle.isCreatedByCurrentUser && member.paymentStatus != PaymentStatus.paid
                        ? () => controller.sendReminder(circle.id, member.id)
                        : null,
                    onUseDeposit: circle.isCreatedByCurrentUser &&
                            member.paymentStatus != PaymentStatus.paid &&
                            !circle.closed
                        ? () => controller.useSecurityDeposit(circle.id, member.id)
                        : null,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SectionHeader(
            title: strings.text('manageCircle'),
            subtitle: strings.text('securityHeld'),
          ),
          const SizedBox(height: 12),
          WuuriCard(
            color: const Color(0xFFF7E6CF),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DetailLine(label: strings.text('frequency'), value: strings.frequency(circle.frequency)),
                _DetailLine(label: strings.text('gracePeriod'), value: '${circle.gracePeriodDays} days'),
                _DetailLine(label: strings.text('securityDeposit'), value: formatCurrency(circle.securityDepositAmount)),
                _DetailLine(label: strings.text('missedAction'), value: strings.missedPolicy(circle.missedPaymentPolicy)),
                _DetailLine(label: strings.text('upNext'), value: circle.nextRecipient?.name ?? strings.text('circleComplete')),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SectionHeader(
            title: strings.text('liveLedger'),
            subtitle: strings.text('warmPromise'),
          ),
          const SizedBox(height: 12),
          WuuriCard(
            child: Column(
              children: [
                for (final entry in circle.ledger) LedgerTile(entry: entry),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({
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

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.circle,
    required this.member,
    this.onReminder,
    this.onUseDeposit,
  });

  final Circle circle;
  final CircleMember member;
  final VoidCallback? onReminder;
  final VoidCallback? onUseDeposit;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.black.withValues(alpha: 0.06))),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AvatarSeed(name: member.name, badge: member.badge),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member.isCurrentUser ? '${member.name} (${strings.text('you')})' : member.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${strings.badge(member.badge)} • Position ${member.payoutPosition}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (member.note != null) ...[
                      const SizedBox(height: 6),
                      Text(member.note!, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: WuuriColors.muted)),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusPill(
                label: strings.paymentStatus(member.paymentStatus),
                color: paymentColor(member.paymentStatus),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (onReminder != null)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onReminder,
                    icon: const Icon(Icons.notifications_active_outlined),
                    label: Text(strings.text('sendReminder')),
                  ),
                ),
              if (onReminder != null && onUseDeposit != null) const SizedBox(width: 10),
              if (onUseDeposit != null)
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: onUseDeposit,
                    icon: const Icon(Icons.savings_outlined),
                    label: Text(strings.text('useDeposit')),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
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
