# ForiMadad 🛠️

**A customer-only local service finder app built with Flutter and Firebase.**
Find trusted electricians, plumbers, tutors, barbers and more near you, check their ratings and reviews, see them on a map with your distance from them, and contact them directly by call or WhatsApp.

> *ForiMadad* means "instant help" in Urdu.

## 📥 Download

Android APK: **[Download latest release](https://github.com/musmanansari/ForiMadad/releases/latest)**

(Enable "Install from unknown sources" on your phone. Play Protect may show a warning because the app is not on the Play Store.)

## 📱 Screenshots

| Home | Category list | Provider detail |
| --- | --- | --- |
| ![Home](screenshots/home.png) | ![Category list](screenshots/category_list.png) | ![Provider detail](screenshots/provider_detail.png) |

| Map and reviews | Profile |
| --- | --- |
| ![Map and reviews](screenshots/map_reviews.png) | ![Profile](screenshots/profile.png) |

## ✨ Features

- **Authentication:** Firebase Email/Password sign up, login and logout with friendly error messages.
- **8 service categories:** Electrician, Plumber, Tutor, Barber, AC Technician, Painter, Maid/Cleaner, Pet Service.
- **Multi-skill providers:** one provider can belong to several categories and appears in each of them (Firestore `array-contains` query).
- **GPS distance:** shows how far each provider is from your current location, with graceful handling of denied, permanently denied and GPS-off states.
- **Google Maps:** provider location pin on the detail screen, plus an "Open in Maps" button.
- **Call and WhatsApp:** one tap to call, or open WhatsApp with a pre-filled message.
- **Ratings and reviews:** users can write one review per provider (and edit it). The provider's average updates in a Firestore transaction. The seeded rating counts as one vote, so old and new ratings merge.
- **Smart sorting:** providers in a category are ordered by a weighted score (Bayesian average), so one 5-star review does not beat many good reviews.
- **Favorites:** saved per user in Firestore, so they follow the account across devices.
- **Search:** by provider name, owner name or skill, case-insensitive.
- **Photo gallery:** providers can show a photo strip with a full-screen, zoomable viewer.
- **Suggest a provider:** users can recommend a new provider or even a new service type. Suggestions are stored for admin review.
- **Profile:** edit name, check location permission, log out.

## 🧰 Tech stack

| Area | Tools |
| --- | --- |
| Framework | Flutter, Dart |
| State management | Riverpod |
| Backend | Firebase Auth, Cloud Firestore |
| Maps and location | google_maps_flutter, geolocator |
| Other packages | url_launcher, cached_network_image, flutter_rating_bar |

## 🗂️ Project structure

Feature-based folders:

```
lib/
├── core/        # models, repositories, providers, services, theme, utils
├── features/
│   ├── auth/
│   ├── home/
│   ├── category/
│   ├── provider_detail/   # screens, widgets (reviews, gallery), providers
│   ├── search/
│   ├── favorites/
│   ├── profile/
│   └── suggest/
└── shared/widgets/
```

## 🔐 Security notes

- Firestore rules: providers are public to read, only rating fields can be updated by signed-in users (value must be 1 to 5), reviews are one per user, and `users/{uid}` is readable and writable only by its owner.
- Suggestions can be created by signed-in users but cannot be read by clients. They are reviewed in the Firebase Console.
- The Maps API key is restricted to this app's package name and SHA-1.

## 🚀 Run it yourself

1. Install Flutter and clone the repo.
2. Create a Firebase project, enable **Email/Password** auth and create a **Firestore** database.
3. Run `flutterfire configure --out=lib/core/firebase/firebase_options.dart`.
4. Publish `firestore.rules` in the Firebase Console.
5. Add your own Google Maps key in `android/app/src/main/AndroidManifest.xml`.
6. Add provider documents to the `providers` collection (see below).
7. `flutter pub get` then `flutter run`.

**Provider document fields:** `name`, `ownerName`, `phone` (+92 format), `skills` (array of category ids such as `electrician`, `pet_service`), `bio`, `profileImageUrl`, `gallery` (array of image links), `rating`, `latitude`, `longitude`, `address`, `availabilityStatus`.

## ⚠️ Known limitations and future work

- Rating averages are updated from the client inside a transaction. A production app should do this in Cloud Functions.
- Providers are added manually through the Firebase Console after reviewing suggestions. An in-app admin approval screen is planned.
- Video support in provider galleries is not implemented yet.
- Search loads all providers and filters locally, which is fine for a small dataset. A search service (Algolia or Typesense) would be needed at scale.

## 👤 Author

**Muhammad Usman**, [GitHub](https://github.com/musmanansari)
