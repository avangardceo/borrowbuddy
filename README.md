# 🤝 BorrowBuddy — v2 Dark Edition

App Flutter moderna per tenere traccia dei tuoi debitori e debiti.

## Design
- **Dark mode** completa con palette `#0A0A12`
- **Verde menta** `#1FFFB0` per i crediti
- **Rosso corallo** `#FF5C7A` per i debiti
- **Viola** `#A78BFA` come accent primario
- Font **DM Sans + DM Mono** (Google Fonts)

## Funzionalità
- Hero card con saldo netto in grande
- Due tab: Debitori e Debiti con badge contatore
- Swipe a sinistra per eliminare (con conferma)
- FAB ad angoli arrotondati per aggiungere
- Salvataggio automatico locale (SharedPreferences)
- Haptic feedback al tap del FAB

## Setup

```bash
cd borrowbuddy2
flutter pub get
flutter run
```

### Build APK
```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

## Struttura
```
lib/
├── main.dart
├── app.dart
├── theme/
│   └── colors.dart
├── models/
│   └── entry.dart
├── services/
│   └── storage_service.dart
├── screens/
│   └── home_screen.dart
└── widgets/
    ├── hero_balance_card.dart
    ├── entry_card.dart
    └── add_entry_sheet.dart
```
