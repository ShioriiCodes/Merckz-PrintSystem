# merczprintsystem

Internal multi-branch printing shop monitoring app (UI-only).

## What’s inside

- Material 3 premium dashboard UI (phone + 10" tablet responsive)
- Multi-branch UI access rules (Admin branch selector; Staff locked)
- Orders: list/search/filter, add order (fast one-screen form), order details
- Payment monitoring: payment status badge + add payment dialog + history
- Reports: filter UI + simulated Excel export
- Settings: profile card, app info, support contact, “How to use” accordion
- In-memory repositories + fake data (no Firebase)

## Run steps

```bash
flutter pub get
flutter run
```

## Notes

- No backend yet (mock/in-memory only).
- “Export Excel” shows a dummy file path via snackbar.

