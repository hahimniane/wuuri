import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../app/localization.dart';
import '../app/theme.dart';
import '../models/models.dart';
import '../widgets/wuuri_widgets.dart';

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  final OnboardingDraft _draft = OnboardingDraft()
    ..fullName = 'Aissatou Diallo'
    ..phone = '(973) 555-0148'
    ..email = 'aissatou@example.com'
    ..password = 'wuuri-demo'
    ..voucherName = 'Mariama Diallo';

  int _step = 0;

  bool get _canContinue {
    switch (_step) {
      case 0:
        return true;
      case 1:
        return _draft.origin != null;
      case 2:
        return _draft.fullName.isNotEmpty && _draft.phone.isNotEmpty && _draft.email.isNotEmpty && _draft.password.isNotEmpty;
      case 3:
        return _draft.uploadedId && _draft.selfieMatched;
      case 4:
        return _draft.linkedBank || _draft.linkedCard;
      case 5:
        return true;
    }
    return false;
  }

  void _continue() {
    if (_step < 5) {
      setState(() => _step += 1);
      return;
    }
    WuuriScope.of(context).completeOnboarding(_draft);
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final controller = WuuriScope.of(context);
    return WuuriScaffold(
      child: ScreenPadding(
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    strings.text('appName'),
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 34),
                  ),
                ),
                SegmentedButton<AppLanguage>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: AppLanguage.english, label: Text(strings.text('english'))),
                    ButtonSegment(value: AppLanguage.pular, label: Text(strings.text('pular'))),
                  ],
                  selected: {controller.language},
                  onSelectionChanged: (selection) => controller.setLanguage(selection.first),
                ),
              ],
            ),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                minHeight: 8,
                value: (_step + 1) / 6,
                backgroundColor: Colors.white.withValues(alpha: 0.65),
                color: WuuriColors.primary,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                child: ListView(
                  key: ValueKey(_step),
                  children: [_buildStep(context, strings)],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                if (_step > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => setState(() => _step -= 1),
                      child: const Text('Back'),
                    ),
                  ),
                if (_step > 0) const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: _canContinue ? _continue : null,
                    child: Text(_step == 5 ? strings.text('finish') : strings.text('continue')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(BuildContext context, WuuriStrings strings) {
    switch (_step) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            WuuriCard(
              color: Colors.white.withValues(alpha: 0.92),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          WuuriColors.primary.withValues(alpha: 0.95),
                          WuuriColors.secondary.withValues(alpha: 0.9),
                        ],
                      ),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(Icons.groups_rounded, color: Colors.white, size: 34),
                  ),
                  const SizedBox(height: 18),
                  Text(strings.text('welcomeTitle'), style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 10),
                  Text(strings.text('welcomeBody'), style: Theme.of(context).textTheme.bodyLarge),
                  const SizedBox(height: 18),
                  StatusPill(
                    label: strings.text('mission'),
                    color: WuuriColors.secondary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            WuuriCard(
              color: const Color(0xFF163D30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.text('warmPromise'),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    strings.text('communityPromise'),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(strings.text('chooseOrigin'), style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'Wuuri starts with Guinea and Liberia because the product has to sound like home before it can earn trust.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            _OriginOption(
              label: strings.text('guinea'),
              subtitle: 'Fula, Manding, and broader Guinean diaspora communities',
              selected: _draft.origin == OriginCountry.guinea,
              onTap: () => setState(() => _draft.origin = OriginCountry.guinea),
            ),
            const SizedBox(height: 12),
            _OriginOption(
              label: strings.text('liberia'),
              subtitle: 'Liberian families saving together across the US',
              selected: _draft.origin == OriginCountry.liberia,
              onTap: () => setState(() => _draft.origin = OriginCountry.liberia),
            ),
          ],
        );
      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(strings.text('accountTitle'), style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: _draft.fullName,
              decoration: InputDecoration(labelText: strings.text('fullName')),
              onChanged: (value) => _draft.fullName = value,
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: _draft.phone,
              decoration: InputDecoration(labelText: strings.text('phone')),
              onChanged: (value) => _draft.phone = value,
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: _draft.email,
              decoration: InputDecoration(labelText: strings.text('email')),
              onChanged: (value) => _draft.email = value,
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: _draft.password,
              obscureText: true,
              decoration: InputDecoration(labelText: strings.text('password')),
              onChanged: (value) => _draft.password = value,
            ),
          ],
        );
      case 3:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(strings.text('identityTitle'), style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(strings.text('identityBody'), style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 18),
            _TaskCard(
              icon: Icons.badge_outlined,
              title: strings.text('uploadId'),
              done: _draft.uploadedId,
              onTap: () => setState(() => _draft.uploadedId = !_draft.uploadedId),
            ),
            const SizedBox(height: 12),
            _TaskCard(
              icon: Icons.face_retouching_natural,
              title: strings.text('selfieMatch'),
              done: _draft.selfieMatched,
              onTap: () => setState(() => _draft.selfieMatched = !_draft.selfieMatched),
            ),
          ],
        );
      case 4:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(strings.text('paymentTitle'), style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(strings.text('paymentBody'), style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 18),
            CheckboxListTile(
              value: _draft.linkedBank,
              contentPadding: EdgeInsets.zero,
              title: Text(strings.text('linkBank')),
              subtitle: const Text('Required for open circles and payout routing'),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
              onChanged: (value) => setState(() => _draft.linkedBank = value ?? false),
            ),
            CheckboxListTile(
              value: _draft.linkedCard,
              contentPadding: EdgeInsets.zero,
              title: Text(strings.text('linkCard')),
              subtitle: const Text('Optional backup funding source'),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
              onChanged: (value) => setState(() => _draft.linkedCard = value ?? false),
            ),
          ],
        );
      case 5:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(strings.text('vouchTitle'), style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(strings.text('vouchBody'), style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: _draft.voucherName,
              decoration: InputDecoration(
                labelText: strings.text('voucherName'),
                hintText: 'Mariama Diallo',
              ),
              onChanged: (value) => _draft.voucherName = value,
            ),
            const SizedBox(height: 18),
            WuuriCard(
              color: const Color(0xFFF7E6CF),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(strings.text('vouchHelp'), style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(
                    'This prototype keeps the vouch in your trust profile and uses it to unlock eligible open circles.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        );
    }
    return const SizedBox.shrink();
  }
}

class _OriginOption extends StatelessWidget {
  const _OriginOption({
    required this.label,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: WuuriCard(
        color: selected ? const Color(0xFFE4F0E8) : null,
        child: Row(
          children: [
            Icon(
              selected ? Icons.check_circle_rounded : Icons.circle_outlined,
              color: selected ? WuuriColors.primary : WuuriColors.muted,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 6),
                  Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.icon,
    required this.title,
    required this.done,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(26),
      child: WuuriCard(
        color: done ? const Color(0xFFE7F3EA) : null,
        child: Row(
          children: [
            Icon(icon, color: done ? WuuriColors.success : WuuriColors.primary),
            const SizedBox(width: 16),
            Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
            Icon(
              done ? Icons.check_circle : Icons.arrow_forward_ios_rounded,
              color: done ? WuuriColors.success : WuuriColors.muted,
            ),
          ],
        ),
      ),
    );
  }
}
