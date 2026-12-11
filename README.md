# Muna's Recipe Explorer

**Student:** Gaire Muna
**Student ID:** 2025791004
**Course:** Mobile App Design [2026-2] — Final Project
**Flutter version used:** Flutter 3.50.3 (Dart 3.14.3)

Recipe Explorer is a Flutter app for discovering meals. You can browse
recipe categories, open a meal to read its ingredients and cooking
instructions, search for meals by name, and save your favorite recipes
on your device so they are still there when you reopen the app.

## Screenshots

| Home | Meal list | Meal detail |
| --- | --- | --- |
| <img src="screenshots/home.png" width="220" alt="Home screen with category grid"> | <img src="screenshots/meal_list.png" width="220" alt="Meal list for the Beef category"> | <img src="screenshots/meal_detail.png" width="220" alt="Recipe detail with ingredients"> |

| Search | Favorites |
| --- | --- |
| <img src="screenshots/search.png" width="220" alt="Search results for chicken"> | <img src="screenshots/favorites.png" width="220" alt="Saved favorite meals"> |

## Features

- **Home** — grid of all meal categories (image + name) from the API.
- **Meal list** — meals inside the tapped category, with thumbnails.
- **Meal detail** — large image, name, category, area (cuisine),
  ingredients with measures, and full cooking instructions.
- **Search** — find meals by name; empty input and "no results" are
  handled with clear messages instead of errors.
- **Favorites** — tap the heart on a recipe to save it. Favorites are
  stored on the device with SharedPreferences and survive closing and
  reopening the app.
- **Bottom navigation** — Home, Search, and Favorites tabs.
- **Loading and error states** — a spinner while data loads, and a
  readable error message with a Retry button if a request fails.
- **About screen** — student name, student ID, and app information.

### Optional extensions implemented

- Random recipe button on the Home screen (`random.php` endpoint).
- Dark mode switch (moon icon in the Home app bar).
- Pull-to-refresh on the category grid and meal list.

## API used

[TheMealDB](https://www.themealdb.com) — a free recipe database.
Base URL (with the public test key): `https://www.themealdb.com/api/json/v1/1`

| Endpoint | Used for |
| --- | --- |
| `categories.php` | Category grid on Home |
| `filter.php?c=<category>` | Meals in one category |
| `lookup.php?i=<id>` | Full recipe details |
| `search.php?s=<name>` | Search by name |
| `random.php` | Random recipe button |

All requests check for HTTP status 200 before parsing JSON. When a
search finds nothing the API returns `{"meals": null}`, which the app
turns into an empty list. Ingredients arrive as 20 separate
`strIngredient`/`strMeasure` field pairs; blank pairs are skipped.

## Packages used

- [`http`](https://pub.dev/packages/http) — API requests.
- [`shared_preferences`](https://pub.dev/packages/shared_preferences) —
  saving favorite meals on the device.
- Flutter's built-in Material widgets (`package:flutter/material.dart`) —
  used directly, so no extra UI package is needed.
- [`cupertino_icons`](https://pub.dev/packages/cupertino_icons) — iOS
  style icons.

## How to run

```bash
flutter pub get
flutter run
```

Run it on an Android or iOS emulator (or a real device) with internet
access, because recipes are loaded from TheMealDB. No API key signup
is needed.

To run the tests:

```bash
flutter test
```

## Project structure

```
lib/
  main.dart                     App entry, theme, bottom navigation
  models/
    category.dart               Category model + fromJson
    meal.dart                   Meal + Ingredient models + fromJson/toJson
  services/
    api_service.dart            All TheMealDB calls in one class
  screens/
    home_screen.dart            Category grid + random recipe
    meal_list_screen.dart       Meals in one category
    meal_detail_screen.dart     Full recipe + favorite heart
    search_screen.dart          Search by name
    favorites_screen.dart       Saved meals
    about_screen.dart           Student name / ID / app info
  state/
    favorites_provider.dart     Favorites state + SharedPreferences
  widgets/
    category_card.dart          One cell of the category grid
    meal_card.dart              One row in a meal list
    recipe_image.dart           Network image with fallback
    state_views.dart            Loading / error / empty views
test/
  models_test.dart              JSON parsing tests
  api_service_test.dart         API tests with a fake HTTP client
  favorites_provider_test.dart  Favorites persistence tests
  widget_test.dart              Screen flow tests with a fake API
```
