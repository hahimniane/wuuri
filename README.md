# Wuuri

Flutter prototype for a diaspora finance platform focused on the West African community in the United States, starting with the Tontine Circle product.

## What is in this build

- Onboarding flow with origin selection, identity checks, payment linking, and community vouching
- English and `Pular (beta)` language toggle infrastructure
- Home dashboard tying trust score, circles, wallet, and property access together
- Circle creation flow with contribution, grace period, reserve, and escrow rules
- Circle dashboard with member status, live ledger, reserve fund handling, and payout actions
- Wallet history and community trust breakdown
- Property tab as a gated preview tied to circle completion

## Product scope

This prototype intentionally prioritizes the Tontine flow first:

1. Onboarding and identity
2. Circle creation
3. Circle dashboard and ledger transparency
4. Contribution and payout mechanics

The property product is present as a narrative bridge, not a full implementation yet.

## Run locally

```bash
flutter pub get
flutter run
```

## Quality checks

```bash
flutter analyze
flutter test
```

## Architecture notes

- State is handled with a lightweight `ChangeNotifier` layer in [`lib/app/app_state.dart`](/Users/hashimniane/Tontine/lib/app/app_state.dart)
- Product models live in [`lib/models/models.dart`](/Users/hashimniane/Tontine/lib/models/models.dart)
- Screens are split by feature under [`lib/screens`](/Users/hashimniane/Tontine/lib/screens)
- Shared presentation widgets and formatters live in [`lib/widgets/wuuri_widgets.dart`](/Users/hashimniane/Tontine/lib/widgets/wuuri_widgets.dart)

## Next steps

- Replace seeded state with Firebase/Node real-time data
- Integrate Plaid, Stripe, and KYC provider APIs
- Add offline persistence and queued sync
- Replace beta Pular copy with community-reviewed translation
- Implement full property listing, escrow, and rental distribution flows
