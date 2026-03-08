# Tech Gadol Flutter Developer Assessment

Product catalog app built with Flutter using DummyJSON, a reusable design system, Cubit-based state management, and responsive phone/tablet layouts.

## Setup & Run Instructions

### Environment
- Flutter: `3.41.3` (stable)
- Dart: `3.11.1`

### Install
```bash
flutter pub get
```

### Run
```bash
flutter run
```

### Verify
```bash
flutter analyze
flutter test
```

## Architecture Overview

The project follows a layered structure:

- `lib/core`: app constants, theme, utilities, and failure types
- `lib/data`: API service (`dio`), DTO models, repository implementation
- `lib/domain`: entities and repository contracts
- `lib/presentation`: Cubits, responsive screens, and design system components
- `lib/routing`: centralized `go_router` configuration

### State Management

- `ProductListCubit`: initial load, pagination, search, category filtering, combined search+category filtering, empty/error states
- `ProductDetailCubit`: detail fetch and retry
- `CategoriesCubit`: category fetch for filter chips

### Navigation

- Centralized routes in `lib/routing/app_router.dart`
- Deep link route: `/products/:id`
- Responsive behavior:
  - `< 768px`: list screen and pushed detail screen
  - `>= 768px`: master-detail layout (list left, detail right)

## Design System Rationale

Reusable components are in `lib/presentation/design_system` and used across screens:

- `ProductCard`
- `CategoryChip`
- `SearchBar` (debounced)
- `SkeletonLoader`
- `ErrorStateWidget`
- `EmptyStateWidget`
- button primitives

The component APIs are intentionally simple and composable (callbacks + optional behavior flags). All components inherit from app theme tokens (`AppTheme`) and support light/dark theme usage.

## Assessment Requirement Coverage

Implemented:
- Product list with pagination and bottom loader
- Search + category filtering working together
- Loading/error/empty states
- Product detail with image gallery, stock/rating/category/discount info
- Deep linking via `/products/:id`
- Tablet master-detail layout with prompt when no selection
- Data validation:
  - Invalid/missing image URLs fallback to placeholder behavior and warnings are logged
  - Missing/negative prices log errors and show `Price unavailable`
  - Missing fields mapped to safe defaults
- Image loading with caching (`cached_network_image`)
- Debounced search
- Unit tests for Cubit/model parsing and widget tests for design-system components

## Limitations

- No offline persistence layer (only network + image cache)
- No optional `/showcase` screen yet
- No optional animation/polish enhancements (Hero/staggered/pull-to-refresh custom animation)
- Widget tests focus on components and Cubit logic; no full integration flow test yet

## AI Tools Usage

AI assistance was used for:
- generating initial boilerplate for Cubits/widgets/tests
- refactoring repetitive UI/state code
- improving requirement alignment and identifying missing edge cases

All generated output was manually reviewed and adjusted for architecture consistency, error handling, and testability.
