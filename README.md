# MediaWave E-Commerce

MediaWave is a responsive Flutter e-commerce application built with Clean Architecture principles, BLoC/Cubit state management, Dio networking, Sqflite persistence, and GoRouter navigation.

## Features

- Local registration and session persistence
- FakeStore API login fallback and local login
- Product, category, search, and product-detail flows
- Wishlist and cart persistence
- Address add, edit, delete, and selection
- Checkout totals, payment selection, order placement, and order history
- Phone, tablet, light-theme, and dark-theme layouts
- Loading, error, empty, and route-guard states

## Architecture

The project separates UI and Cubits from repositories and local/network services:

- `lib/core/services`: Dio API client and Sqflite database
- `lib/data/models`: JSON and database models
- `lib/data/repositories`: repository implementations
- `lib/presentation/blocs`: authentication, catalog, and shop state
- `lib/presentation/screens`: application screens
- `lib/presentation/widgets`: reusable product UI
- `lib/app.dart`: routes and app theme

## API

Base URL: `https://fakestoreapi.com`

- `GET /products`
- `GET /products/{id}`
- `GET /products/categories`
- `GET /products/category/{category}`
- `POST /auth/login`

FakeStore is a demo catalog/authentication service. Registration, wishlist, cart, addresses, payment selection, and order management are implemented locally.

## Demo authentication

Use the local registration flow for a new account. The FakeStore demo login credentials are shown on the login screen:

- `mor_2314@demo.local`
- Password: `83r5^_`

The demo login calls the FakeStore endpoint. A successful token is represented by a locally persisted demo session; no real account or payment backend is claimed.

## Run

```sh
flutter pub get
dart format lib test
flutter analyze
flutter run
```

## Build APK

```sh
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk` when the host build policy permits Flutter AOT compiler binaries to execute.

## Verification status

- `flutter pub get`: succeeded
- `dart format`: succeeded
- `flutter analyze`: no issues found
- FakeStore API: reachable and product JSON verified
- Release APK: attempted, but blocked in this Windows environment by Application Control policy against Flutter `gen_snapshot.EXE` and `impellerc.exe`
- Flutter tests: attempted, but blocked in this Windows environment by Application Control policy against `flutter_tester.exe`
