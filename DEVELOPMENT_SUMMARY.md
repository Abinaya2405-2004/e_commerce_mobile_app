# Development Summary

## 1. Overview

MediaWave is a responsive Flutter e-commerce demonstration combining live FakeStore catalog data with local SQLite persistence. It supports Android phones and tablets and includes light and dark themes.

## 2. Implemented screens

Login, registration, home, categories, product details, wishlist, cart, checkout, order success, addresses, orders, order details, and profile.

## 3. Features

The app supports local registration, session restoration, live product search and category browsing, wishlist persistence, cart quantities, address CRUD, payment selection, order placement, order history, and order details.

## 4. User flow

Unauthenticated users are redirected to login. After authentication, the bottom navigation provides home, categories, wishlist, cart, and profile. Product cards open details. Checkout validates the cart and address, creates the order, clears the cart, and opens the success screen.

## 5. Clean Architecture

Presentation contains Cubits and widgets, data contains models and repositories, and core contains Dio/Sqflite infrastructure. UI depends on state; state depends on repositories; repositories isolate HTTP and database details.

## 6. Folder structure

- `lib/core/services`: API and database services
- `lib/data/models`: typed models
- `lib/data/repositories`: feature repositories
- `lib/presentation/blocs`: state management
- `lib/presentation/screens`: route screens
- `lib/presentation/widgets`: reusable product UI
- `lib/app.dart`: theme and GoRouter

## 7. BLoC implementation

`AuthCubit` manages authentication, `CatalogCubit` manages API catalog state, and `ShopCubit` manages cart and wishlist state. Loading, success, error, and empty UI states are represented in the relevant screens.

## 8. API integration

`FakeStoreService` centralizes Dio configuration, base URL, endpoints, and 15-second timeouts. Catalog repositories parse JSON into typed `Product` models.

## 9. API endpoints

- `GET /products`
- `GET /products/{id}`
- `GET /products/categories`
- `GET /products/category/{category}`
- `POST /auth/login`

## 10. JSON parsing

`Product.fromJson` parses numeric IDs/prices, text fields, image URLs, rating, and review count. The app does not invent missing API fields.

## 11. Database design

`ecommerce.db` contains `users`, `cart`, `wishlist`, `addresses`, `orders`, and `order_items`. Orders store subtotal, discount, delivery fee, payment method, status, date, address snapshot, and relational items.

## 12. Session management

SharedPreferences stores the active user ID and display fields only. Password hashes are stored in Sqflite and plain-text passwords are never stored in preferences.

## 13. Authentication

Registration is local because FakeStore does not provide registration. Local login uses the registered SQLite account. FakeStore `/auth/login` is used by a separately labeled demo fallback. A successful demo token starts a local demo session; it is not presented as a real profile backend.

## 14. Cart calculations

Subtotal is quantity-adjusted. A labeled 10% demo discount applies at 50 or more. Delivery is free at 100 or more and costs 9.99 otherwise. Final total is subtotal minus discount plus delivery.

## 15. Wishlist

Wishlist items are persisted per user with a unique user/product constraint.

## 16. Address management

Addresses support add, edit, delete, persistence, and checkout selection.

## 17. Checkout

Checkout validates cart contents and address selection, offers COD, UPI, and card UI-only choices, displays calculation details, and places the order locally.

## 18. Orders

Placement writes order and item records before clearing cart. The order number is unique by timestamp. Status is demo-local `Order Placed`. Order history and details read persisted rows.

## 19. Responsive design

MediaQuery selects phone/tablet grid columns, login uses constrained width, and product details switch to a wide layout at tablet widths.

## 20. Error handling

The app displays progress, API errors, empty states, form validation, and checkout save failures.

## 21. Packages

dio, flutter_bloc, go_router, sqflite, shared_preferences, cached_network_image, crypto, cupertino_icons.

## 22. Running

Run `flutter pub get`, `flutter analyze`, and `flutter run`.

## 23. APK

Run `flutter build apk --release`. An attempted build was blocked by Windows Application Control against Flutter compiler binaries.

## 24. Known limitations

FakeStore does not implement registration, real payments, real delivery updates, or order backend operations. These are local/demo implementations.

## 25. Interview preparation

- **Why Clean Architecture?** Separation makes network and database changes independent from UI.
- **Why Cubit?** It provides direct state transitions with less boilerplate than event-based Bloc.
- **Why repositories?** They isolate state/UI code from implementation details.
- **Why Sqflite?** It is suited to relational cart, address, and order data.
- **Why SharedPreferences?** It stores non-sensitive session flags, not passwords.
- **Why GoRouter?** Central routes and refresh-aware authentication guards are maintainable.
- **How are orders safe?** The order and items are written before the cart is cleared.
- **Are demo statuses real?** No. Status transitions are illustrative local demo values.
