# NextBite 🍽️

An AI recipe app built with Flutter (one codebase for Android and iOS). Tell it what's in your kitchen and Google Gemini suggests recipes you can make now. It writes the full recipe and draws a photo of the dish.

## How it works

1. **Welcome / Login**: logo, Google / Facebook / Apple / email sign-up. New users enter name, email and phone number. Returning users log in with email + phone.
2. **Discover**: a 5-step guide:
   - **Meal**: dropdown with Short breakfast, Breakfast, Brunch, Lunch, Early dinner, Dinner and Midnight meal. It picks one from the time of day. Next comes **Type of recipe**: 60+ cuisines grouped as Popular (Indian, Continental, Indo-Chinese…), Indian regional (Punjabi, Hyderabadi, Chettinad, Bengali, Gujarati, Kerala…), Asian, Continental & European, Middle East & Africa, Americas and Style (Dhaba, restaurant-style, healthy bowls…). Then diet, time available and servings.
   - **Pantry**: type an ingredient and tap **Add** (or add several at once, separated by commas). There are also quick-pick chips by category. The app remembers your pantry.
   - **Method**: pick one or more of Fry with Oil, Sauté, Air Fry, Boil, Steam, Bake, Tandoor, Grill, Pressure Cook, Stir-fry, Roast, Slow Cook, Microwave and No-cook. Also your cooking skill.
   - **Flavour**: spice level, spices, dairy and oils/sauces. You can add your own items.
   - **Review**: goals (high-protein, kid-friendly…), allergies, notes and a summary.
3. **Recipe ideas**: 3–5 Gemini suggestions shown as cards with photo, time, kcal, the ingredients each one uses and optional extras.
   - **Show me new ideas** clears the current set and asks for different dishes.
   - **Tick the checkbox** on a card to open the full recipe.
4. **Recipe page**: an **AI-generated photo of the dish** (Gemini image model) plus an ingredient checklist with amounts, numbered steps you can tick off, chef tips, nutrition, what to serve it with and how to store leftovers. You can copy the recipe to share it.
5. **My Bites**: every recipe you select is saved with its **date and time**, grouped by day. You can filter, mark favourites and swipe to delete (with undo).
6. **Restart search** is on the results page, the recipe page and the app bar.

## Gemini API key

Get a free key at https://aistudio.google.com/apikey and paste it in **Profile → AI settings**.
- Recipe model (default): `gemini-2.5-flash`
- Image model (default): `gemini-2.5-flash-image`

You can change both model names in the app. To build a key into the app instead:

```
flutter build apk --release --dart-define=GEMINI_API_KEY=your_key
```

## Build the Android APK

### Option A: GitHub Actions (no local setup)
1. Push this folder to a GitHub repository (it can be private).
2. The **Build NextBite** workflow (`.github/workflows/build.yml`) runs automatically. It generates the Android and iOS project folders, creates the app icons from `assets/icon.png` and builds the app.
3. Open the run in the repository's **Actions** tab and download **NextBite-android-apk** (the APK) and **NextBite-ios-unsigned** (an iOS build that compiles but isn't signed yet).

### Option B: Locally
On a machine with Flutter installed:

```
flutter create --org com.nextbite --project-name nextbite --platforms android,ios .
flutter pub get
dart run flutter_launcher_icons
flutter build apk --release
```

Add `<uses-permission android:name="android.permission.INTERNET"/>` to `android/app/src/main/AndroidManifest.xml` before building the release APK. The APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

> On Windows 11 with **Smart App Control** on, the newest Flutter release (3.50.x) is blocked because its new `dartvm.exe` has no reputation with Microsoft yet. Use Option A, or build on a machine where it isn't blocked.

## Build for iOS

The same code runs on iOS. Building for iOS needs **a Mac with Xcode**, because Apple does not allow iOS builds on Windows. The GitHub Actions workflow checks that the iOS build compiles on a Mac runner.

1. Install Flutter and Xcode on the Mac, then run `sudo gem install cocoapods` (or `brew install cocoapods`).
2. Copy this project to the Mac. Run `flutter create --org com.nextbite --platforms android,ios .`, then `flutter pub get` and `dart run flutter_launcher_icons`, then `cd ios && pod install`.
3. Open `ios/Runner.xcworkspace` in Xcode. Under **Signing & Capabilities**, pick your Apple ID team and a unique bundle ID (e.g. `com.yourname.nextbite`).
4. Run on a connected iPhone with `flutter run --release`. To build for the App Store or TestFlight, use `flutter build ipa` (this needs a paid Apple Developer account, $99/yr).

If you don't have a Mac, cloud CI services can build the iOS app for you, for example Codemagic, GitHub Actions macOS runners or Bitrise.

## About social sign-in

The Google/Facebook/Apple buttons run in **local mode**: they take you to the sign-up form, and your profile is stored on the device. To make them real OAuth sign-ins:
1. Create a Firebase project and add the Android and iOS apps.
2. Add `firebase_auth`, `google_sign_in`, `flutter_facebook_auth` and `sign_in_with_apple`.
3. Replace the `_open(...)` calls in `lib/screens/welcome_screen.dart` with the provider sign-in, then ask for the phone number when the provider doesn't supply one.

## Project layout

```
lib/
  main.dart                  app entry, theme, auth gate
  theme.dart                 colours, typography, date helpers
  models.dart                User, SearchCriteria, Recipe, SavedRecipe
  data/options.dart          meal types, methods, spices, dairy, etc.
  data/images.dart           curated Unsplash food photography
  state/app_state.dart       persisted state (SharedPreferences)
  services/gemini_service.dart  recipe ideas + full recipe (Gemini)
  services/image_service.dart   AI dish photo (Gemini image model)
  screens/…                  welcome, auth, discover, results, detail, history, profile
  widgets/common.dart        shared UI components
```

Food photos on the browse screens come from Unsplash and are free to use under the Unsplash License.
