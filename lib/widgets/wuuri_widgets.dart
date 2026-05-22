import 'dart:async';

import 'package:flutter/material.dart';

import '../app/localization.dart';
import '../app/theme.dart';
import '../models/models.dart';

String formatCurrency(double value) {
  final hasDecimals = value % 1 != 0;
  return '\$${value.toStringAsFixed(hasDecimals ? 2 : 0)}';
}

String formatDate(DateTime date) {
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}

String formatRelativeTime(DateTime time) {
  final delta = DateTime.now().difference(time);
  if (delta.inMinutes < 1) {
    return 'just now';
  }
  if (delta.inHours < 1) {
    return '${delta.inMinutes}m ago';
  }
  if (delta.inDays < 1) {
    return '${delta.inHours}h ago';
  }
  if (delta.inDays < 7) {
    return '${delta.inDays}d ago';
  }
  return formatDate(time);
}

Color paymentColor(PaymentStatus status) {
  switch (status) {
    case PaymentStatus.paid:
      return WuuriColors.success;
    case PaymentStatus.gracePeriod:
      return WuuriColors.warning;
    case PaymentStatus.missed:
      return WuuriColors.danger;
    case PaymentStatus.pending:
      return WuuriColors.info;
  }
}

class WuuriScaffold extends StatelessWidget {
  const WuuriScaffold({
    super.key,
    required this.child,
    this.title,
    this.actions,
    this.floatingActionButton,
  });

  final Widget child;
  final String? title;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: title == null
          ? null
          : AppBar(
              title: Text(title!),
              actions: actions,
            ),
      floatingActionButton: floatingActionButton,
      body: DecoratedBox(
        decoration: appBackgroundDecoration(),
        child: SafeArea(child: child),
      ),
    );
  }
}

class ScreenPadding extends StatelessWidget {
  const ScreenPadding({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: child,
    );
  }
}

class WuuriCard extends StatelessWidget {
  const WuuriCard({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color ?? Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.75)),
        boxShadow: [
          BoxShadow(
            color: WuuriColors.primary.withValues(alpha: 0.06),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      padding: padding,
      child: child,
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
  });

  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ],
          ),
        ),
        ?action,
      ],
    );
  }
}

class MetricTile extends StatelessWidget {
  const MetricTile({
    super.key,
    required this.label,
    required this.value,
    this.accent,
  });

  final String label;
  final String value;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: WuuriCard(
        color: Colors.white.withValues(alpha: 0.82),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: WuuriColors.muted)),
            const SizedBox(height: 10),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(color: accent ?? WuuriColors.ink),
            ),
          ],
        ),
      ),
    );
  }
}

class AvatarSeed extends StatelessWidget {
  const AvatarSeed({
    super.key,
    required this.name,
    required this.badge,
    this.size = 44,
  });

  final String name;
  final TrustBadge badge;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            badgeColor(badge).withValues(alpha: 0.85),
            WuuriColors.secondary.withValues(alpha: 0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        _initials(name),
        style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Colors.white),
      ),
    );
  }

  String _initials(String value) {
    final pieces = value.split(RegExp(r'\s+'));
    if (pieces.length == 1) {
      return pieces.first.substring(0, 1).toUpperCase();
    }
    return '${pieces.first.substring(0, 1)}${pieces.last.substring(0, 1)}'.toUpperCase();
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class CountdownPill extends StatefulWidget {
  const CountdownPill({
    super.key,
    required this.target,
  });

  final DateTime target;

  @override
  State<CountdownPill> createState() => _CountdownPillState();
}

class _CountdownPillState extends State<CountdownPill> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final remaining = widget.target.difference(DateTime.now());
    return StatusPill(
      label: strings.dueIn(remaining.isNegative ? Duration.zero : remaining),
      color: WuuriColors.primary,
    );
  }
}

class LedgerTile extends StatelessWidget {
  const LedgerTile({
    super.key,
    required this.entry,
  });

  final LedgerEntry entry;

  @override
  Widget build(BuildContext context) {
    final amountColor = switch (entry.tone) {
      ActivityTone.positive => WuuriColors.success,
      ActivityTone.caution => WuuriColors.warning,
      ActivityTone.neutral => WuuriColors.primary,
    };
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.black.withValues(alpha: 0.06))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 10,
            height: 10,
            margin: const EdgeInsets.only(top: 6),
            decoration: BoxDecoration(color: amountColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 3),
                Text(entry.detail, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 5),
                Text(formatRelativeTime(entry.timestamp), style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          if (entry.amount > 0)
            Text(
              formatCurrency(entry.amount),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: amountColor),
            ),
        ],
      ),
    );
  }
}

class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({
    super.key,
    required this.title,
    required this.body,
  });

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return WuuriCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lock_outline_rounded, color: WuuriColors.secondary.withValues(alpha: 0.9)),
          const SizedBox(height: 14),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(body, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
