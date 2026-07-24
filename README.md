# PlaceIt AI — Flutter Project

## Setup

This archive contains `lib/` and `assets/` only — no generated native
platform folders. Before running:

```bash
flutter pub get
flutter create .          # generates android/, ios/, web/, etc. in place
```

Then add camera permissions (required for the AR Camera screen):

**Android** — add to `android/app/src/main/AndroidManifest.xml`, inside `<manifest>`:
```xml
<uses-permission android:name="android.permission.CAMERA" />
```

**iOS** — add to `ios/Runner/Info.plist`:
```xml
<key>NSCameraUsageDescription</key>
<string>PlaceIt AI needs your camera to preview furniture in your room.</string>
```

Then:
```bash
flutter run
```

## Architecture

```
UI (screens/widgets)
   ↓ watches
Providers (Riverpod) — business logic lives here, not in widgets
   ↓ calls
Repositories — the only thing providers talk to
   ↓ calls
Services — ApiService / ProductService / AuthService
   ↓ (currently) mock data, (later) real HTTP calls
```

To connect a real backend: rewrite the method bodies in
`lib/core/services/*.dart` to call your API (e.g. via `package:http` or
`package:dio`), keeping the same method signatures. Nothing above the
service layer needs to change.

## What's real vs. mocked right now

| Feature | Status |
|---|---|
| Navigation (all screens reachable, no dead buttons) | Real |
| Wishlist (instant heart toggle, persisted in-memory) | Real |
| Cart (add/remove/quantity/subtotal/tax/delivery/total) | Real |
| Search (live filter as you type) | Real |
| Checkout → Order placed → Order history | Real |
| Saved AR designs (add/delete) | Real |
| Notifications feed (read/unread) | Real |
| Auth (login/signup/logout) | Mock validation, no real backend yet |
| Product/category data | In-memory mock catalog, backend-shaped interface |
| AR Camera | Real camera feed + real move/rotate/scale gestures + real screenshot capture. **Not** true ARKit/ARCore plane detection — see the doc comment at the top of `lib/features/ar_camera/ar_camera_screen.dart` for what would be needed to add that. |
| Dark Mode toggle in Settings | Stored, but has no second theme to switch to yet (the Figma design only has one theme) |
| Payment Methods / Addresses rows | Show a "coming soon" sheet — no dedicated screen design was supplied for these |

## Known gaps / things worth doing next

- No `StatefulShellRoute` — each bottom-nav tab is a full route push rather
  than a persisted `IndexedStack`, so switching tabs doesn't preserve
  scroll position. Fine for now; worth upgrading if that matters to you.
- No route guards — Home/Cart/etc. are reachable without logging in
  (there's a "Continue as Guest" button on Login by design).
- Not run through `flutter analyze` or on a device/emulator — this
  environment doesn't have the Flutter SDK. Every file was hand-checked
  for import correctness and brace balance, but please run
  `flutter analyze` yourself before shipping.
