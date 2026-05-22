import 'package:flutter/material.dart';

import '../models/models.dart';
import 'app_state.dart';

extension WuuriLocalizationX on BuildContext {
  WuuriStrings get strings => WuuriStrings(WuuriScope.of(this).language);
}

class WuuriStrings {
  WuuriStrings(this.language);

  final AppLanguage language;

  bool get isPular => language == AppLanguage.pular;

  static const Map<String, String> _english = {
    'appName': 'Wuuri',
    'mission': 'Build your capital. Then put it to work.',
    'welcomeTitle': 'Community wealth, with the whole ledger in the open.',
    'welcomeBody':
        'Wuuri helps diaspora families save together, receive their circle payout safely, and prepare for shared property ownership back home.',
    'warmPromise': 'Every member sees the same truth. Every dollar has a trail.',
    'chooseOrigin': 'Choose your country of origin',
    'guinea': 'Guinea',
    'liberia': 'Liberia',
    'accountTitle': 'Create your account',
    'identityTitle': 'Verify your identity',
    'identityBody': 'Government ID and selfie match are required before any circle starts.',
    'paymentTitle': 'Link a payment method',
    'paymentBody': 'Open circles require auto-debit so the whole group is protected.',
    'vouchTitle': 'Bring a community vouch',
    'vouchBody': 'A trusted member can strengthen your score from day one.',
    'finish': 'Finish onboarding',
    'continue': 'Continue',
    'skipForNow': 'Skip for now',
    'fullName': 'Full name',
    'phone': 'Phone number',
    'email': 'Email address',
    'password': 'Password',
    'uploadId': 'Government ID uploaded',
    'selfieMatch': 'Selfie matched',
    'linkBank': 'US bank account linked',
    'linkCard': 'Debit card linked',
    'voucherName': 'Community member who vouched for you',
    'home': 'Home',
    'circles': 'Circles',
    'properties': 'Properties',
    'wallet': 'Wallet',
    'community': 'Community',
    'trustScore': 'Trust score',
    'activeCircles': 'Active circles',
    'propertyPreview': 'Property access',
    'recentActivity': 'Recent activity',
    'nextPayout': 'Next payout',
    'currentPot': 'Current pot',
    'halalLine': 'Halal by design. Reserve contributions stay with the circle.',
    'myCircles': 'My circles',
    'browseOpenCircles': 'Browse open circles',
    'createCircle': 'Create a circle',
    'circleRules': 'Circle rules',
    'joinCircle': 'Agree and join',
    'rulesPromise': 'Every member accepts the same rules before money moves.',
    'contributionAmount': 'Contribution amount',
    'frequency': 'Frequency',
    'members': 'Members',
    'circleType': 'Circle type',
    'gracePeriod': 'Grace period',
    'missedAction': 'Missed payment action',
    'securityDeposit': 'Security deposit',
    'story': 'Circle story',
    'weekly': 'Weekly',
    'monthly': 'Monthly',
    'privateCircle': 'Private',
    'openCircle': 'Open',
    'paid': 'Paid',
    'grace': 'Grace period',
    'missed': 'Missed',
    'pending': 'Pending',
    'reserveFund': 'Reserve fund',
    'liveLedger': 'Live ledger',
    'sendReminder': 'Send reminder',
    'payContribution': 'Pay contribution',
    'useDeposit': 'Use deposit',
    'sendPayout': 'Send payout',
    'circleComplete': 'Circle completed',
    'reminderSent': 'Reminder logged in the ledger.',
    'allVisible': 'All reserve contributions are visible to every member.',
    'featuredListings': 'Featured property previews',
    'lockedUntilCircle': 'Complete your first full circle to unlock property investing.',
    'previewOnly': 'Preview only in this build',
    'portfolio': 'Portfolio',
    'linkedAccount': 'Linked account',
    'pendingPayouts': 'Pending payouts',
    'history': 'History',
    'earnings': 'Earnings',
    'trustBreakdown': 'Trust breakdown',
    'vouches': 'Vouches',
    'completedCirclesCount': 'Completed circles',
    'onTimePayments': 'On-time payments',
    'missedPayments': 'Missed payments',
    'language': 'Language',
    'english': 'English',
    'pular': 'Pular (beta)',
    'settings': 'Settings',
    'notifications': 'Notifications',
    'warmReminder': 'Your circle is counting on you.',
    'startCircle': 'Start a circle',
    'browseProperties': 'Browse properties',
    'communityPromise': 'No hidden fees. No hidden ledgers. No person controls another member’s money.',
    'rotation': 'Payout rotation',
    'you': 'You',
    'spotsLeft': 'spots left',
    'minimumTrust': 'Minimum trust',
    'autoDebitRequired': 'Auto-debit required',
    'notUnlocked': 'Not unlocked yet',
    'openLedger': 'Open ledger',
    'privateInvites': 'Private invites only',
    'createdToday': 'Created today',
    'copiedRules': 'Rule summary',
    'memberStatus': 'Member status',
    'manageCircle': 'Manage circle',
    'dueDate': 'Due date',
    'currentRecipient': 'Current recipient',
    'upNext': 'Up next',
    'communityReserve': 'Community reserve',
    'securityHeld': 'Security held in escrow',
    'vouchHelp': 'Vouches can open earlier positions in trusted open circles.',
    'identityReady': 'Identity ready',
    'walletReady': 'Payout ready',
    'openPropertyNarrative': 'Trust inside the circle opens the door to property access.',
  };

  static const Map<String, String> _pular = {
    'appName': 'Wuuri',
    'mission': 'Build your capital. Then put it to work. / Demo Pular beta',
    'welcomeTitle': 'Community wealth, with the whole ledger in the open. / Pular beta',
    'welcomeBody':
        'Wuuri helps diaspora families save together and receive circle payouts with a clear record. / Pular beta',
    'warmPromise': 'Every member sees the same truth. / Pular beta',
    'chooseOrigin': 'Choose your country of origin / Pular beta',
    'guinea': 'Guinee',
    'liberia': 'Liberia',
    'accountTitle': 'Create your account / Pular beta',
    'identityTitle': 'Verify your identity / Pular beta',
    'identityBody': 'Government ID and selfie match are required. / Pular beta',
    'paymentTitle': 'Link a payment method / Pular beta',
    'paymentBody': 'Open circles require auto-debit. / Pular beta',
    'vouchTitle': 'Bring a community vouch / Pular beta',
    'vouchBody': 'A trusted member can strengthen your score. / Pular beta',
    'finish': 'Finish onboarding',
    'continue': 'Continue',
    'skipForNow': 'Skip for now',
    'fullName': 'Full name',
    'phone': 'Phone number',
    'email': 'Email address',
    'password': 'Password',
    'uploadId': 'Government ID uploaded',
    'selfieMatch': 'Selfie matched',
    'linkBank': 'US bank account linked',
    'linkCard': 'Debit card linked',
    'voucherName': 'Community member who vouched for you',
    'home': 'Home',
    'circles': 'Circles',
    'properties': 'Properties',
    'wallet': 'Wallet',
    'community': 'Community',
    'trustScore': 'Trust score',
    'activeCircles': 'Active circles',
    'propertyPreview': 'Property access',
    'recentActivity': 'Recent activity',
    'nextPayout': 'Next payout',
    'currentPot': 'Current pot',
    'halalLine': 'Halal by design. Reserve contributions stay with the circle.',
    'myCircles': 'My circles',
    'browseOpenCircles': 'Browse open circles',
    'createCircle': 'Create a circle',
    'circleRules': 'Circle rules',
    'joinCircle': 'Agree and join',
    'rulesPromise': 'Every member accepts the same rules. / Pular beta',
    'contributionAmount': 'Contribution amount',
    'frequency': 'Frequency',
    'members': 'Members',
    'circleType': 'Circle type',
    'gracePeriod': 'Grace period',
    'missedAction': 'Missed payment action',
    'securityDeposit': 'Security deposit',
    'story': 'Circle story',
    'weekly': 'Weekly',
    'monthly': 'Monthly',
    'privateCircle': 'Private',
    'openCircle': 'Open',
    'paid': 'Paid',
    'grace': 'Grace period',
    'missed': 'Missed',
    'pending': 'Pending',
    'reserveFund': 'Reserve fund',
    'liveLedger': 'Live ledger',
    'sendReminder': 'Send reminder',
    'payContribution': 'Pay contribution',
    'useDeposit': 'Use deposit',
    'sendPayout': 'Send payout',
    'circleComplete': 'Circle completed',
    'reminderSent': 'Reminder logged in the ledger.',
    'allVisible': 'All reserve contributions are visible to every member.',
    'featuredListings': 'Featured property previews',
    'lockedUntilCircle': 'Complete your first full circle to unlock property investing.',
    'previewOnly': 'Preview only in this build',
    'portfolio': 'Portfolio',
    'linkedAccount': 'Linked account',
    'pendingPayouts': 'Pending payouts',
    'history': 'History',
    'earnings': 'Earnings',
    'trustBreakdown': 'Trust breakdown',
    'vouches': 'Vouches',
    'completedCirclesCount': 'Completed circles',
    'onTimePayments': 'On-time payments',
    'missedPayments': 'Missed payments',
    'language': 'Language',
    'english': 'English',
    'pular': 'Pular (beta)',
    'settings': 'Settings',
    'notifications': 'Notifications',
    'warmReminder': 'Your circle is counting on you.',
    'startCircle': 'Start a circle',
    'browseProperties': 'Browse properties',
    'communityPromise': 'No hidden fees. No hidden ledgers. / Pular beta',
    'rotation': 'Payout rotation',
    'you': 'You',
    'spotsLeft': 'spots left',
    'minimumTrust': 'Minimum trust',
    'autoDebitRequired': 'Auto-debit required',
    'notUnlocked': 'Not unlocked yet',
    'openLedger': 'Open ledger',
    'privateInvites': 'Private invites only',
    'createdToday': 'Created today',
    'copiedRules': 'Rule summary',
    'memberStatus': 'Member status',
    'manageCircle': 'Manage circle',
    'dueDate': 'Due date',
    'currentRecipient': 'Current recipient',
    'upNext': 'Up next',
    'communityReserve': 'Community reserve',
    'securityHeld': 'Security held in escrow',
    'vouchHelp': 'Vouches can open earlier positions.',
    'identityReady': 'Identity ready',
    'walletReady': 'Payout ready',
    'openPropertyNarrative': 'Trust inside the circle opens property access.',
  };

  String text(String key) {
    final active = isPular ? _pular : _english;
    return active[key] ?? _english[key] ?? key;
  }

  String badge(TrustBadge badge) {
    switch (badge) {
      case TrustBadge.newMember:
        return isPular ? 'New member' : 'New member';
      case TrustBadge.trusted:
        return isPular ? 'Trusted' : 'Trusted';
      case TrustBadge.communityPillar:
        return isPular ? 'Community pillar' : 'Community pillar';
    }
  }

  String circleType(CircleType type) {
    switch (type) {
      case CircleType.privateCircle:
        return text('privateCircle');
      case CircleType.openCircle:
        return text('openCircle');
    }
  }

  String frequency(ContributionFrequency frequency) {
    switch (frequency) {
      case ContributionFrequency.weekly:
        return text('weekly');
      case ContributionFrequency.monthly:
        return text('monthly');
    }
  }

  String paymentStatus(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.paid:
        return text('paid');
      case PaymentStatus.gracePeriod:
        return text('grace');
      case PaymentStatus.missed:
        return text('missed');
      case PaymentStatus.pending:
        return text('pending');
    }
  }

  String missedPolicy(MissedPaymentPolicy policy) {
    switch (policy) {
      case MissedPaymentPolicy.moveToBack:
        return 'Move to the back of rotation';
      case MissedPaymentPolicy.suspendUntilCaughtUp:
        return 'Suspend payout until caught up';
      case MissedPaymentPolicy.removeAfterRepeatedMisses:
        return 'Remove after repeated misses';
    }
  }

  String dueIn(Duration duration) {
    final days = duration.inDays;
    final hours = duration.inHours.remainder(24);
    if (days > 0) {
      return 'Due in ${days}d ${hours}h';
    }
    return 'Due in ${duration.inHours}h';
  }
}
