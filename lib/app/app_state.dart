import 'package:flutter/material.dart';

import '../models/models.dart';

class WuuriScope extends InheritedNotifier<WuuriController> {
  const WuuriScope({
    super.key,
    required WuuriController controller,
    required super.child,
  }) : super(notifier: controller);

  static WuuriController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<WuuriScope>();
    assert(scope != null, 'WuuriScope not found in widget tree.');
    return scope!.notifier!;
  }
}

class WuuriController extends ChangeNotifier {
  AppLanguage _language = AppLanguage.english;
  UserProfile? _profile;
  final List<Circle> _circles = [];
  final List<PropertyPreview> _properties = [];
  final List<WalletEntry> _walletHistory = [];

  AppLanguage get language => _language;
  UserProfile? get profile => _profile;
  bool get isOnboardingComplete => _profile != null;
  bool get propertiesUnlocked => (_profile?.completedCircles ?? 0) > 0;

  List<Circle> get myCircles {
    final items = _circles.where((circle) => circle.joinedByCurrentUser).toList();
    items.sort((a, b) => a.nextDueDate.compareTo(b.nextDueDate));
    return items;
  }

  List<Circle> get discoverCircles {
    final items = _circles.where((circle) => !circle.joinedByCurrentUser).toList();
    items.sort((a, b) => a.contributionAmount.compareTo(b.contributionAmount));
    return items;
  }

  List<PropertyPreview> get properties => List.unmodifiable(_properties);

  List<WalletEntry> get walletHistory {
    final items = [..._walletHistory];
    items.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return items;
  }

  List<LedgerEntry> get recentActivity {
    final items = <LedgerEntry>[];
    for (final circle in myCircles) {
      items.addAll(circle.ledger);
    }
    items.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return items.take(8).toList();
  }

  double get pendingPayouts => walletHistory
      .where((entry) => entry.isIncoming && entry.pending)
      .fold(0, (sum, entry) => sum + entry.amount);

  double get totalEarnings => walletHistory
      .where((entry) => entry.isIncoming && !entry.pending)
      .fold(0, (sum, entry) => sum + entry.amount);

  void setLanguage(AppLanguage language) {
    if (_language == language) {
      return;
    }
    _language = language;
    notifyListeners();
  }

  void completeOnboarding(OnboardingDraft draft) {
    final user = UserProfile(
      id: 'current-user',
      fullName: draft.fullName.trim(),
      phone: draft.phone.trim(),
      email: draft.email.trim(),
      origin: draft.origin!,
      paymentMethodLabel: draft.linkedBank ? 'Plaid bank •••• 2481' : 'Debit •••• 4402',
      identityVerified: draft.uploadedId && draft.selfieMatched,
      autoDebitEnabled: draft.linkedBank,
      completedCircles: 0,
      onTimePayments: 4,
      missedPayments: 0,
      vouchers: draft.voucherName.trim().isEmpty ? [] : [draft.voucherName.trim()],
      memberSince: DateTime.now().subtract(const Duration(days: 11)),
    );

    _profile = user;
    _circles
      ..clear()
      ..addAll(_buildSeedCircles(user));
    _properties
      ..clear()
      ..addAll(_buildPropertyPreviews(user));
    _walletHistory
      ..clear()
      ..addAll(_buildWalletSeedEntries());
    notifyListeners();
  }

  Circle circleById(String id) => _circles.firstWhere((circle) => circle.id == id);

  bool canJoinCircle(Circle circle) {
    if (_profile == null) {
      return false;
    }
    return _profile!.trustScore >= circle.minimumTrustScore && circle.spotsRemaining > 0;
  }

  String createCircle(CreateCircleDraft draft) {
    final profile = _profile!;
    final id = _stampId('circle');
    final circle = Circle(
      id: id,
      name: draft.name.trim(),
      story: draft.story.trim().isEmpty
          ? 'Built for people who want clear rules and a shared paper trail.'
          : draft.story.trim(),
      type: draft.type,
      frequency: draft.frequency,
      contributionAmount: draft.contributionAmount,
      memberLimit: draft.memberLimit,
      gracePeriodDays: draft.gracePeriodDays,
      missedPaymentPolicy: draft.missedPaymentPolicy,
      securityDepositAmount: draft.securityDepositAmount,
      reserveFund: 0,
      nextDueDate: DateTime.now().add(
        draft.frequency == ContributionFrequency.weekly ? const Duration(days: 7) : const Duration(days: 30),
      ),
      minimumTrustScore: 0,
      autoDebitRequired: draft.type == CircleType.openCircle,
      members: [
        CircleMember(
          id: profile.id,
          name: profile.fullName,
          badge: profile.badge,
          paymentStatus: PaymentStatus.pending,
          payoutPosition: 1,
          hasReceivedPayout: false,
          accountLabel: profile.paymentMethodLabel,
          isCurrentUser: true,
          isCreator: true,
        ),
      ],
      ledger: [
        LedgerEntry(
          id: _stampId('ledger'),
          title: 'Circle created',
          detail: 'Rules were published for every invited member before the circle opens.',
          amount: 0,
          timestamp: DateTime.now(),
          type: LedgerEntryType.system,
          tone: ActivityTone.positive,
        ),
      ],
      currentPayoutIndex: 0,
      joinedByCurrentUser: true,
      isCreatedByCurrentUser: true,
    );
    _circles.insert(0, circle);
    notifyListeners();
    return id;
  }

  void joinCircle(String circleId) {
    final profile = _profile;
    if (profile == null) {
      return;
    }

    final circle = circleById(circleId);
    if (circle.joinedByCurrentUser || !canJoinCircle(circle)) {
      return;
    }

    final insertPosition = profile.trustScore >= 78 && circle.members.length >= 4 ? circle.members.length : circle.members.length + 1;
    if (insertPosition <= circle.members.length) {
      for (final member in circle.members) {
        if (member.payoutPosition >= insertPosition) {
          member.payoutPosition += 1;
        }
      }
    }

    circle.members.add(
      CircleMember(
        id: profile.id,
        name: profile.fullName,
        badge: profile.badge,
        paymentStatus: PaymentStatus.pending,
        payoutPosition: insertPosition,
        hasReceivedPayout: false,
        accountLabel: profile.paymentMethodLabel,
        isCurrentUser: true,
      ),
    );
    circle.joinedByCurrentUser = true;
    circle.ledger.insert(
      0,
      LedgerEntry(
        id: _stampId('ledger'),
        title: 'New member joined',
        detail: '${profile.fullName} accepted the rules and funded the security hold.',
        amount: circle.securityDepositAmount,
        timestamp: DateTime.now(),
        type: LedgerEntryType.join,
        tone: ActivityTone.positive,
      ),
    );
    _walletHistory.insert(
      0,
      WalletEntry(
        id: _stampId('wallet'),
        title: 'Security hold placed',
        detail: '${circle.name} escrow',
        amount: circle.securityDepositAmount,
        timestamp: DateTime.now(),
        isIncoming: false,
        pending: true,
      ),
    );
    notifyListeners();
  }

  void sendReminder(String circleId, String memberId) {
    final circle = circleById(circleId);
    final member = _memberById(circle, memberId);
    if (member == null) {
      return;
    }
    circle.ledger.insert(
      0,
      LedgerEntry(
        id: _stampId('ledger'),
        title: 'Reminder sent',
        detail: 'Private reminder sent to ${member.name}.',
        amount: 0,
        timestamp: DateTime.now(),
        type: LedgerEntryType.reminder,
        tone: ActivityTone.caution,
      ),
    );
    notifyListeners();
  }

  void payContribution(String circleId, {String? memberId}) {
    final circle = circleById(circleId);
    final member = _memberById(circle, memberId ?? _profile!.id);
    if (member == null || member.paymentStatus == PaymentStatus.paid) {
      return;
    }

    final previousStatus = member.paymentStatus;
    member.paymentStatus = PaymentStatus.paid;
    member.coveredByDeposit = false;
    member.payoutSuspended = false;
    member.note = previousStatus == PaymentStatus.gracePeriod ? 'Posted during grace period.' : 'Posted to the shared ledger.';

    if (member.isCurrentUser) {
      if (previousStatus == PaymentStatus.pending) {
        _profile!.onTimePayments += 1;
      }
      _walletHistory.insert(
        0,
        WalletEntry(
          id: _stampId('wallet'),
          title: 'Circle contribution',
          detail: circle.name,
          amount: circle.contributionAmount,
          timestamp: DateTime.now(),
          isIncoming: false,
        ),
      );
    }

    circle.ledger.insert(
      0,
      LedgerEntry(
        id: _stampId('ledger'),
        title: 'Contribution received',
        detail: '${member.name} funded this cycle.',
        amount: circle.contributionAmount,
        timestamp: DateTime.now(),
        type: LedgerEntryType.contribution,
        tone: ActivityTone.positive,
      ),
    );
    notifyListeners();
  }

  void useSecurityDeposit(String circleId, String memberId) {
    final circle = circleById(circleId);
    final member = _memberById(circle, memberId);
    if (member == null || member.paymentStatus == PaymentStatus.paid) {
      return;
    }

    member.paymentStatus = PaymentStatus.paid;
    member.coveredByDeposit = true;
    member.payoutSuspended = true;
    member.note = 'Contribution covered from security hold. Deposit must be restored before the next circle.';
    circle.reserveFund += 5;

    if (circle.missedPaymentPolicy == MissedPaymentPolicy.moveToBack && !member.hasReceivedPayout) {
      _moveMemberToBack(circle, member);
    }

    if (member.isCurrentUser) {
      _profile!.missedPayments += 1;
    }

    circle.ledger.insert(
      0,
      LedgerEntry(
        id: _stampId('ledger'),
        title: 'Reserve contribution added',
        detail: '${member.name} triggered a \$5 reserve contribution.',
        amount: 5,
        timestamp: DateTime.now(),
        type: LedgerEntryType.reserve,
        tone: ActivityTone.caution,
      ),
    );
    circle.ledger.insert(
      0,
      LedgerEntry(
        id: _stampId('ledger'),
        title: 'Security hold used',
        detail: '${member.name} was covered so the circle could stay whole.',
        amount: circle.contributionAmount,
        timestamp: DateTime.now(),
        type: LedgerEntryType.deposit,
        tone: ActivityTone.caution,
      ),
    );
    notifyListeners();
  }

  void sendPayout(String circleId) {
    final circle = circleById(circleId);
    final recipient = circle.currentRecipient;
    if (circle.closed || recipient == null || !circle.allContributionsReceived) {
      return;
    }

    recipient.hasReceivedPayout = true;
    circle.ledger.insert(
      0,
      LedgerEntry(
        id: _stampId('ledger'),
        title: 'Payout sent',
        detail: '${recipient.name} received the full circle pot.',
        amount: circle.targetPot,
        timestamp: DateTime.now(),
        type: LedgerEntryType.payout,
        tone: ActivityTone.positive,
      ),
    );

    if (recipient.isCurrentUser) {
      _walletHistory.insert(
        0,
        WalletEntry(
          id: _stampId('wallet'),
          title: 'Circle payout',
          detail: circle.name,
          amount: circle.targetPot,
          timestamp: DateTime.now(),
          isIncoming: true,
        ),
      );
    }

    if (circle.nextRecipient == null) {
      circle.closed = true;
      _profile!.completedCircles += 1;
      circle.ledger.insert(
        0,
        LedgerEntry(
          id: _stampId('ledger'),
          title: 'Circle completed',
          detail: 'This rotation finished cleanly. Security holds can now be released.',
          amount: 0,
          timestamp: DateTime.now(),
          type: LedgerEntryType.system,
          tone: ActivityTone.positive,
        ),
      );
    } else {
      circle.currentPayoutIndex += 1;
      circle.nextDueDate = circle.nextDueDate.add(
        circle.frequency == ContributionFrequency.weekly ? const Duration(days: 7) : const Duration(days: 30),
      );
      for (final member in circle.members) {
        member.paymentStatus = PaymentStatus.pending;
        member.coveredByDeposit = false;
        member.payoutSuspended = false;
        member.note = null;
      }
      circle.ledger.insert(
        0,
        LedgerEntry(
          id: _stampId('ledger'),
          title: 'Next round opened',
          detail: 'Fresh contribution window started for the next recipient.',
          amount: 0,
          timestamp: DateTime.now(),
          type: LedgerEntryType.system,
        ),
      );
    }

    notifyListeners();
  }

  CircleMember? _memberById(Circle circle, String memberId) {
    for (final member in circle.members) {
      if (member.id == memberId) {
        return member;
      }
    }
    return null;
  }

  void _moveMemberToBack(Circle circle, CircleMember target) {
    final oldPosition = target.payoutPosition;
    final newPosition = circle.members.length;
    for (final member in circle.members) {
      if (member.id != target.id && member.payoutPosition > oldPosition) {
        member.payoutPosition -= 1;
      }
    }
    target.payoutPosition = newPosition;
  }

  String _stampId(String prefix) => '$prefix-${DateTime.now().microsecondsSinceEpoch}';

  List<Circle> _buildSeedCircles(UserProfile profile) {
    final now = DateTime.now();
    return [
      Circle(
        id: 'newark-market-circle',
        name: 'Newark Market Circle',
        story: 'A five-person circle for emergency cash, school fees, and family support with every entry visible to all members.',
        type: CircleType.privateCircle,
        frequency: ContributionFrequency.monthly,
        contributionAmount: 200,
        memberLimit: 5,
        gracePeriodDays: 3,
        missedPaymentPolicy: MissedPaymentPolicy.moveToBack,
        securityDepositAmount: 100,
        reserveFund: 15,
        nextDueDate: now.add(const Duration(days: 2, hours: 6)),
        minimumTrustScore: 0,
        autoDebitRequired: false,
        members: [
          CircleMember(
            id: profile.id,
            name: profile.fullName,
            badge: profile.badge,
            paymentStatus: PaymentStatus.pending,
            payoutPosition: 5,
            hasReceivedPayout: false,
            accountLabel: profile.paymentMethodLabel,
            isCurrentUser: true,
            isCreator: true,
          ),
          CircleMember(
            id: 'mariama',
            name: 'Mariama Diallo',
            badge: TrustBadge.communityPillar,
            paymentStatus: PaymentStatus.paid,
            payoutPosition: 1,
            hasReceivedPayout: true,
            accountLabel: 'Bank •••• 9081',
          ),
          CircleMember(
            id: 'ibrahima',
            name: 'Ibrahima Barry',
            badge: TrustBadge.trusted,
            paymentStatus: PaymentStatus.paid,
            payoutPosition: 2,
            hasReceivedPayout: true,
            accountLabel: 'Bank •••• 1740',
          ),
          CircleMember(
            id: 'hawa',
            name: 'Hawa Camara',
            badge: TrustBadge.trusted,
            paymentStatus: PaymentStatus.paid,
            payoutPosition: 3,
            hasReceivedPayout: true,
            accountLabel: 'Bank •••• 6644',
          ),
          CircleMember(
            id: 'fatu',
            name: 'Fatu Kaba',
            badge: TrustBadge.newMember,
            paymentStatus: PaymentStatus.gracePeriod,
            payoutPosition: 4,
            hasReceivedPayout: true,
            accountLabel: 'Debit •••• 9012',
          ),
        ],
        ledger: [
          LedgerEntry(
            id: 'ledger-1',
            title: 'Grace period started',
            detail: 'Fatu Kaba entered the agreed 3-day grace period.',
            amount: 0,
            timestamp: now.subtract(const Duration(hours: 4)),
            type: LedgerEntryType.system,
            tone: ActivityTone.caution,
          ),
          LedgerEntry(
            id: 'ledger-2',
            title: 'Contribution received',
            detail: 'Mariama Diallo funded this cycle.',
            amount: 200,
            timestamp: now.subtract(const Duration(hours: 10)),
            type: LedgerEntryType.contribution,
            tone: ActivityTone.positive,
          ),
          LedgerEntry(
            id: 'ledger-3',
            title: 'Contribution received',
            detail: 'Ibrahima Barry funded this cycle.',
            amount: 200,
            timestamp: now.subtract(const Duration(days: 1)),
            type: LedgerEntryType.contribution,
            tone: ActivityTone.positive,
          ),
          LedgerEntry(
            id: 'ledger-4',
            title: 'Contribution received',
            detail: 'Hawa Camara funded this cycle.',
            amount: 200,
            timestamp: now.subtract(const Duration(days: 1, hours: 6)),
            type: LedgerEntryType.contribution,
            tone: ActivityTone.positive,
          ),
        ],
        currentPayoutIndex: 4,
        joinedByCurrentUser: true,
        isCreatedByCurrentUser: true,
      ),
      Circle(
        id: 'family-build-circle',
        name: 'Family Build Circle',
        story: 'A slower monthly circle dedicated to materials for a future build back home.',
        type: CircleType.privateCircle,
        frequency: ContributionFrequency.monthly,
        contributionAmount: 100,
        memberLimit: 8,
        gracePeriodDays: 4,
        missedPaymentPolicy: MissedPaymentPolicy.suspendUntilCaughtUp,
        securityDepositAmount: 50,
        reserveFund: 5,
        nextDueDate: now.add(const Duration(days: 11)),
        minimumTrustScore: 0,
        autoDebitRequired: false,
        members: [
          CircleMember(
            id: profile.id,
            name: profile.fullName,
            badge: profile.badge,
            paymentStatus: PaymentStatus.paid,
            payoutPosition: 3,
            hasReceivedPayout: false,
            accountLabel: profile.paymentMethodLabel,
            isCurrentUser: true,
          ),
          CircleMember(
            id: 'abdoulaye',
            name: 'Abdoulaye Bah',
            badge: TrustBadge.trusted,
            paymentStatus: PaymentStatus.paid,
            payoutPosition: 1,
            hasReceivedPayout: true,
            accountLabel: 'Bank •••• 1159',
          ),
          CircleMember(
            id: 'kadijatou',
            name: 'Kadijatou Kromah',
            badge: TrustBadge.trusted,
            paymentStatus: PaymentStatus.pending,
            payoutPosition: 2,
            hasReceivedPayout: true,
            accountLabel: 'Bank •••• 5080',
          ),
        ],
        ledger: [
          LedgerEntry(
            id: 'ledger-5',
            title: 'Payout sent',
            detail: 'Kadijatou Kromah received the last full pot.',
            amount: 800,
            timestamp: now.subtract(const Duration(days: 27)),
            type: LedgerEntryType.payout,
            tone: ActivityTone.positive,
          ),
        ],
        currentPayoutIndex: 2,
        joinedByCurrentUser: true,
        isCreatedByCurrentUser: false,
      ),
      Circle(
        id: 'conakry-builders-open',
        name: 'Conakry Builders Open Circle',
        story: 'Platform-verified members only. Auto-debit required and payouts follow trust history.',
        type: CircleType.openCircle,
        frequency: ContributionFrequency.monthly,
        contributionAmount: 150,
        memberLimit: 10,
        gracePeriodDays: 2,
        missedPaymentPolicy: MissedPaymentPolicy.moveToBack,
        securityDepositAmount: 75,
        reserveFund: 30,
        nextDueDate: now.add(const Duration(days: 8)),
        minimumTrustScore: 60,
        autoDebitRequired: true,
        members: [
          CircleMember(
            id: 'sadio',
            name: 'Sadio Touray',
            badge: TrustBadge.communityPillar,
            paymentStatus: PaymentStatus.paid,
            payoutPosition: 1,
            hasReceivedPayout: true,
            accountLabel: 'Bank •••• 0074',
          ),
          CircleMember(
            id: 'yero',
            name: 'Yero Balde',
            badge: TrustBadge.trusted,
            paymentStatus: PaymentStatus.pending,
            payoutPosition: 2,
            hasReceivedPayout: false,
            accountLabel: 'Bank •••• 8872',
          ),
          CircleMember(
            id: 'lamine',
            name: 'Lamine Kamara',
            badge: TrustBadge.trusted,
            paymentStatus: PaymentStatus.pending,
            payoutPosition: 3,
            hasReceivedPayout: false,
            accountLabel: 'Bank •••• 9901',
          ),
          CircleMember(
            id: 'mai',
            name: 'Mai Wurie',
            badge: TrustBadge.newMember,
            paymentStatus: PaymentStatus.pending,
            payoutPosition: 4,
            hasReceivedPayout: false,
            accountLabel: 'Bank •••• 1028',
          ),
          CircleMember(
            id: 'finda',
            name: 'Finda Jalloh',
            badge: TrustBadge.trusted,
            paymentStatus: PaymentStatus.pending,
            payoutPosition: 5,
            hasReceivedPayout: false,
            accountLabel: 'Bank •••• 2033',
          ),
          CircleMember(
            id: 'saran',
            name: 'Saran Bility',
            badge: TrustBadge.newMember,
            paymentStatus: PaymentStatus.pending,
            payoutPosition: 6,
            hasReceivedPayout: false,
            accountLabel: 'Bank •••• 6701',
          ),
          CircleMember(
            id: 'moussa',
            name: 'Moussa Ceesay',
            badge: TrustBadge.trusted,
            paymentStatus: PaymentStatus.pending,
            payoutPosition: 7,
            hasReceivedPayout: false,
            accountLabel: 'Bank •••• 4140',
          ),
        ],
        ledger: [
          LedgerEntry(
            id: 'ledger-6',
            title: 'Circle opened',
            detail: 'Verified members only. Auto-debit and security holds are active.',
            amount: 0,
            timestamp: now.subtract(const Duration(days: 2)),
            type: LedgerEntryType.system,
          ),
        ],
        currentPayoutIndex: 1,
        joinedByCurrentUser: false,
        isCreatedByCurrentUser: false,
      ),
      Circle(
        id: 'monrovia-growth-open',
        name: 'Monrovia Growth Circle',
        story: 'Bigger open circle with stronger trust requirements and earlier access for proven members.',
        type: CircleType.openCircle,
        frequency: ContributionFrequency.weekly,
        contributionAmount: 75,
        memberLimit: 12,
        gracePeriodDays: 1,
        missedPaymentPolicy: MissedPaymentPolicy.removeAfterRepeatedMisses,
        securityDepositAmount: 40,
        reserveFund: 22,
        nextDueDate: now.add(const Duration(days: 4)),
        minimumTrustScore: 72,
        autoDebitRequired: true,
        members: List.generate(
          11,
          (index) => CircleMember(
            id: 'mg-$index',
            name: 'Verified member ${index + 1}',
            badge: index < 4 ? TrustBadge.trusted : TrustBadge.newMember,
            paymentStatus: PaymentStatus.pending,
            payoutPosition: index + 1,
            hasReceivedPayout: index < 3,
            accountLabel: 'Bank •••• ${1300 + index}',
          ),
        ),
        ledger: [
          LedgerEntry(
            id: 'ledger-7',
            title: 'Trust-based access',
            detail: 'Earlier payout spots opened first to higher-trust members.',
            amount: 0,
            timestamp: now.subtract(const Duration(days: 1, hours: 12)),
            type: LedgerEntryType.system,
          ),
        ],
        currentPayoutIndex: 3,
        joinedByCurrentUser: false,
        isCreatedByCurrentUser: false,
      ),
    ];
  }

  List<PropertyPreview> _buildPropertyPreviews(UserProfile profile) {
    final primaryLocation =
        profile.origin == OriginCountry.guinea ? 'Ratoma, Conakry, Guinea' : 'Congo Town, Monrovia, Liberia';
    final secondaryLocation =
        profile.origin == OriginCountry.guinea ? 'Sinkor, Monrovia, Liberia' : 'Lambanyi, Conakry, Guinea';
    return [
      PropertyPreview(
        id: 'ratoma-courtyard',
        title: 'Courtyard Homes',
        location: primaryLocation,
        managerName: profile.origin == OriginCountry.guinea ? 'Alpha Property Services' : 'Jallah Homes',
        sharePrice: 1800,
        monthlyRentPerShare: 22,
        fundingTarget: 80000,
        currentRaised: 48600,
        riskLine: 'Construction delays and vacancy can affect payout timing.',
        timeline: 'Land secured. Structure work starts after close.',
        earlyAccessOnly: true,
      ),
      PropertyPreview(
        id: 'diaspora-gardens',
        title: 'Diaspora Gardens',
        location: secondaryLocation,
        managerName: profile.origin == OriginCountry.guinea ? 'Monrovia Asset Steward' : 'Conakry Build Office',
        sharePrice: 1200,
        monthlyRentPerShare: 16,
        fundingTarget: 54000,
        currentRaised: 22100,
        riskLine: 'Currency shifts and permitting can affect projections.',
        timeline: 'Fundraising open. Legal packet already verified.',
        earlyAccessOnly: false,
      ),
    ];
  }

  List<WalletEntry> _buildWalletSeedEntries() {
    final now = DateTime.now();
    return [
      WalletEntry(
        id: 'wallet-1',
        title: 'Security hold placed',
        detail: 'Newark Market Circle escrow',
        amount: 100,
        timestamp: now.subtract(const Duration(days: 19)),
        isIncoming: false,
      ),
      WalletEntry(
        id: 'wallet-2',
        title: 'Circle contribution',
        detail: 'Family Build Circle',
        amount: 100,
        timestamp: now.subtract(const Duration(days: 8)),
        isIncoming: false,
      ),
      WalletEntry(
        id: 'wallet-3',
        title: 'Refund scheduled',
        detail: 'Security hold release after clean completion',
        amount: 100,
        timestamp: now.add(const Duration(days: 3)),
        isIncoming: true,
        pending: true,
      ),
    ];
  }
}
