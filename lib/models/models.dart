import 'package:flutter/material.dart';

enum AppLanguage { english, pular }

enum OriginCountry { guinea, liberia }

enum CircleType { privateCircle, openCircle }

enum ContributionFrequency { weekly, monthly }

enum PaymentStatus { paid, gracePeriod, missed, pending }

enum MissedPaymentPolicy {
  moveToBack,
  suspendUntilCaughtUp,
  removeAfterRepeatedMisses,
}

enum LedgerEntryType { contribution, payout, reminder, reserve, deposit, join, system }

enum TrustBadge { newMember, trusted, communityPillar }

enum ActivityTone { neutral, positive, caution }

class UserProfile {
  UserProfile({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.email,
    required this.origin,
    required this.paymentMethodLabel,
    required this.identityVerified,
    required this.autoDebitEnabled,
    required this.completedCircles,
    required this.onTimePayments,
    required this.missedPayments,
    required this.vouchers,
    required this.memberSince,
  });

  final String id;
  final String fullName;
  final String phone;
  final String email;
  final OriginCountry origin;
  final String paymentMethodLabel;
  final bool identityVerified;
  final bool autoDebitEnabled;
  int completedCircles;
  int onTimePayments;
  int missedPayments;
  final List<String> vouchers;
  final DateTime memberSince;

  int get trustScore {
    final score = 52 + (completedCircles * 12) + (onTimePayments * 2) + (vouchers.length * 6) - (missedPayments * 9);
    return score.clamp(20, 98);
  }

  TrustBadge get badge {
    if (trustScore >= 80) {
      return TrustBadge.communityPillar;
    }
    if (trustScore >= 62) {
      return TrustBadge.trusted;
    }
    return TrustBadge.newMember;
  }

  String get initials {
    final pieces = fullName.trim().split(RegExp(r'\s+'));
    if (pieces.length == 1) {
      return pieces.first.substring(0, 1).toUpperCase();
    }
    return '${pieces.first.substring(0, 1)}${pieces.last.substring(0, 1)}'.toUpperCase();
  }
}

class OnboardingDraft {
  String fullName = '';
  String phone = '';
  String email = '';
  String password = '';
  OriginCountry? origin;
  bool uploadedId = false;
  bool selfieMatched = false;
  bool linkedBank = true;
  bool linkedCard = false;
  String voucherName = '';
}

class CreateCircleDraft {
  String name = '';
  double contributionAmount = 200;
  ContributionFrequency frequency = ContributionFrequency.monthly;
  int memberLimit = 10;
  CircleType type = CircleType.privateCircle;
  int gracePeriodDays = 3;
  MissedPaymentPolicy missedPaymentPolicy = MissedPaymentPolicy.moveToBack;
  double securityDepositAmount = 100;
  String story = '';
}

class CircleMember {
  CircleMember({
    required this.id,
    required this.name,
    required this.badge,
    required this.paymentStatus,
    required this.payoutPosition,
    required this.hasReceivedPayout,
    required this.accountLabel,
    this.isCurrentUser = false,
    this.isCreator = false,
    this.payoutSuspended = false,
    this.coveredByDeposit = false,
    this.note,
  });

  final String id;
  final String name;
  final TrustBadge badge;
  PaymentStatus paymentStatus;
  int payoutPosition;
  bool hasReceivedPayout;
  final String accountLabel;
  final bool isCurrentUser;
  final bool isCreator;
  bool payoutSuspended;
  bool coveredByDeposit;
  String? note;

  String get initials {
    final pieces = name.trim().split(RegExp(r'\s+'));
    if (pieces.length == 1) {
      return pieces.first.substring(0, 1).toUpperCase();
    }
    return '${pieces.first.substring(0, 1)}${pieces.last.substring(0, 1)}'.toUpperCase();
  }
}

class LedgerEntry {
  LedgerEntry({
    required this.id,
    required this.title,
    required this.detail,
    required this.amount,
    required this.timestamp,
    required this.type,
    this.tone = ActivityTone.neutral,
  });

  final String id;
  final String title;
  final String detail;
  final double amount;
  final DateTime timestamp;
  final LedgerEntryType type;
  final ActivityTone tone;
}

class WalletEntry {
  WalletEntry({
    required this.id,
    required this.title,
    required this.detail,
    required this.amount,
    required this.timestamp,
    required this.isIncoming,
    this.pending = false,
  });

  final String id;
  final String title;
  final String detail;
  final double amount;
  final DateTime timestamp;
  final bool isIncoming;
  final bool pending;
}

class PropertyPreview {
  PropertyPreview({
    required this.id,
    required this.title,
    required this.location,
    required this.managerName,
    required this.sharePrice,
    required this.monthlyRentPerShare,
    required this.fundingTarget,
    required this.currentRaised,
    required this.riskLine,
    required this.timeline,
    required this.earlyAccessOnly,
  });

  final String id;
  final String title;
  final String location;
  final String managerName;
  final double sharePrice;
  final double monthlyRentPerShare;
  final double fundingTarget;
  final double currentRaised;
  final String riskLine;
  final String timeline;
  final bool earlyAccessOnly;

  double get fundingProgress => currentRaised / fundingTarget;
}

class Circle {
  Circle({
    required this.id,
    required this.name,
    required this.story,
    required this.type,
    required this.frequency,
    required this.contributionAmount,
    required this.memberLimit,
    required this.gracePeriodDays,
    required this.missedPaymentPolicy,
    required this.securityDepositAmount,
    required this.reserveFund,
    required this.nextDueDate,
    required this.minimumTrustScore,
    required this.autoDebitRequired,
    required this.members,
    required this.ledger,
    required this.currentPayoutIndex,
    required this.joinedByCurrentUser,
    required this.isCreatedByCurrentUser,
    this.closed = false,
  });

  final String id;
  final String name;
  final String story;
  final CircleType type;
  final ContributionFrequency frequency;
  final double contributionAmount;
  final int memberLimit;
  final int gracePeriodDays;
  final MissedPaymentPolicy missedPaymentPolicy;
  final double securityDepositAmount;
  double reserveFund;
  DateTime nextDueDate;
  final int minimumTrustScore;
  final bool autoDebitRequired;
  final List<CircleMember> members;
  final List<LedgerEntry> ledger;
  int currentPayoutIndex;
  bool joinedByCurrentUser;
  final bool isCreatedByCurrentUser;
  bool closed;

  List<CircleMember> get orderedMembers {
    final cloned = [...members];
    cloned.sort((a, b) => a.payoutPosition.compareTo(b.payoutPosition));
    return cloned;
  }

  CircleMember? get currentRecipient {
    if (currentPayoutIndex < 0 || currentPayoutIndex >= orderedMembers.length) {
      return null;
    }
    return orderedMembers[currentPayoutIndex];
  }

  CircleMember? get nextRecipient {
    if (currentPayoutIndex + 1 >= orderedMembers.length) {
      return null;
    }
    return orderedMembers[currentPayoutIndex + 1];
  }

  int get spotsRemaining => memberLimit - members.length;

  int get paidCount => members.where((member) => member.paymentStatus == PaymentStatus.paid).length;

  int get graceCount => members.where((member) => member.paymentStatus == PaymentStatus.gracePeriod).length;

  int get missedCount => members.where((member) => member.paymentStatus == PaymentStatus.missed).length;

  int get pendingCount => members.where((member) => member.paymentStatus == PaymentStatus.pending).length;

  double get currentPot => paidCount * contributionAmount;

  double get targetPot => members.length * contributionAmount;

  bool get allContributionsReceived => members.every((member) => member.paymentStatus == PaymentStatus.paid);

  CircleMember? get currentUserMember {
    for (final member in members) {
      if (member.isCurrentUser) {
        return member;
      }
    }
    return null;
  }
}

Color badgeColor(TrustBadge badge) {
  switch (badge) {
    case TrustBadge.newMember:
      return const Color(0xFFB06B2B);
    case TrustBadge.trusted:
      return const Color(0xFF14665B);
    case TrustBadge.communityPillar:
      return const Color(0xFF234F95);
  }
}
