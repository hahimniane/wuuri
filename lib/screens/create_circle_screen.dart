import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../app/localization.dart';
import '../models/models.dart';
import '../widgets/wuuri_widgets.dart';

class CreateCircleScreen extends StatefulWidget {
  const CreateCircleScreen({super.key});

  @override
  State<CreateCircleScreen> createState() => _CreateCircleScreenState();
}

class _CreateCircleScreenState extends State<CreateCircleScreen> {
  final CreateCircleDraft _draft = CreateCircleDraft()
    ..name = 'New Community Circle'
    ..story = 'For dependable members who want clear rules, visible contributions, and a warm reminder system.';
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return WuuriScaffold(
      title: strings.text('createCircle'),
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Text(
              'Set the contribution amount, grace window, and reserve rules once. Every member sees the same agreement before the circle opens.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            TextFormField(
              initialValue: _draft.name,
              decoration: InputDecoration(labelText: 'Circle name'),
              validator: (value) => (value == null || value.trim().isEmpty) ? 'Circle name is required.' : null,
              onChanged: (value) => _draft.name = value,
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: _draft.story,
              maxLines: 3,
              decoration: InputDecoration(labelText: strings.text('story')),
              onChanged: (value) => _draft.story = value,
            ),
            const SizedBox(height: 16),
            WuuriCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(strings.text('contributionAmount'), style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 6),
                  Text(formatCurrency(_draft.contributionAmount), style: Theme.of(context).textTheme.headlineMedium),
                  Slider(
                    min: 50,
                    max: 1000,
                    divisions: 19,
                    value: _draft.contributionAmount,
                    label: formatCurrency(_draft.contributionAmount),
                    onChanged: (value) => setState(() => _draft.contributionAmount = value.roundToDouble()),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            WuuriCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<ContributionFrequency>(
                    key: ValueKey(_draft.frequency),
                    initialValue: _draft.frequency,
                    decoration: InputDecoration(labelText: strings.text('frequency')),
                    items: ContributionFrequency.values
                        .map(
                          (frequency) => DropdownMenuItem(
                            value: frequency,
                            child: Text(strings.frequency(frequency)),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _draft.frequency = value!),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<CircleType>(
                    key: ValueKey(_draft.type),
                    initialValue: _draft.type,
                    decoration: InputDecoration(labelText: strings.text('circleType')),
                    items: CircleType.values
                        .map(
                          (type) => DropdownMenuItem(
                            value: type,
                            child: Text(strings.circleType(type)),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _draft.type = value!),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            WuuriCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${strings.text('members')}: ${_draft.memberLimit}', style: Theme.of(context).textTheme.titleLarge),
                  Slider(
                    min: 5,
                    max: 50,
                    divisions: 45,
                    value: _draft.memberLimit.toDouble(),
                    label: '${_draft.memberLimit}',
                    onChanged: (value) => setState(() => _draft.memberLimit = value.round()),
                  ),
                  const SizedBox(height: 8),
                  Text('${strings.text('gracePeriod')}: ${_draft.gracePeriodDays} days', style: Theme.of(context).textTheme.titleMedium),
                  Slider(
                    min: 1,
                    max: 5,
                    divisions: 4,
                    value: _draft.gracePeriodDays.toDouble(),
                    label: '${_draft.gracePeriodDays}',
                    onChanged: (value) => setState(() => _draft.gracePeriodDays = value.round()),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            WuuriCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<MissedPaymentPolicy>(
                    key: ValueKey(_draft.missedPaymentPolicy),
                    initialValue: _draft.missedPaymentPolicy,
                    decoration: InputDecoration(labelText: strings.text('missedAction')),
                    items: MissedPaymentPolicy.values
                        .map(
                          (policy) => DropdownMenuItem(
                            value: policy,
                            child: Text(strings.missedPolicy(policy)),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _draft.missedPaymentPolicy = value!),
                  ),
                  const SizedBox(height: 12),
                  Text('${strings.text('securityDeposit')}: ${formatCurrency(_draft.securityDepositAmount)}', style: Theme.of(context).textTheme.titleMedium),
                  Slider(
                    min: 25,
                    max: 500,
                    divisions: 19,
                    value: _draft.securityDepositAmount,
                    label: formatCurrency(_draft.securityDepositAmount),
                    onChanged: (value) => setState(() => _draft.securityDepositAmount = value.roundToDouble()),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            WuuriCard(
              color: const Color(0xFFE4F0E8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(strings.text('copiedRules'), style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  Text(
                    '${formatCurrency(_draft.contributionAmount)} ${strings.frequency(_draft.frequency).toLowerCase()}, '
                    '${_draft.memberLimit} members, ${_draft.gracePeriodDays}-day grace, '
                    '${formatCurrency(_draft.securityDepositAmount)} held in escrow.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(strings.missedPolicy(_draft.missedPaymentPolicy), style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () {
                if (!(_formKey.currentState?.validate() ?? false)) {
                  return;
                }
                final circleId = WuuriScope.of(context).createCircle(_draft);
                Navigator.pop(context, circleId);
              },
              child: Text(strings.text('createCircle')),
            ),
          ],
        ),
      ),
    );
  }
}
