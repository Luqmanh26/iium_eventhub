# IIUM EventHub

**CSCI 4311 Mobile Application Development · Section 1 · Topic 3: Campus Events**
**Twist: live seat count per event**

One place for every IIUM club to post its events. Students can search and filter events, see how many seats are left, register in one tap, and keep favourites. All data is saved on the phone, so it is still there after the app restarts.

## How to run

```bash
flutter pub get
flutter run
```

Tested with Flutter 3.x (Dart 3). The only extra package is `shared_preferences`.

> If Android/iOS build files give an error on your Flutter version, run `flutter create .` inside this folder once to regenerate the platform folders, then `flutter run` again. The app code is all in `lib/`.

## Features checklist

### Core spec (all 7)

- [x] **1. Four screens + navigation**: Event List (home), Event Details, Add/Edit Event form, My Events & About. Connected with `Navigator.push` / `Navigator.pop`.
- [x] **2. Model with 5+ fields, list held in state**: `Event` has 11 fields (id, title, clubName, category, venue, dateTime, capacity, seatsTaken, description, isRegistered, isFavourite). The list `_events` lives in the state of `EventListScreen`.
- [x] **3. Full CRUD**: Create (New event form), Read (list + details), Update (edit icon on details → pre-filled form), Delete (bin icon on details with a **confirm dialog**).
- [x] **4. Data survives a restart**: `EventStorage` saves the list as JSON text with `shared_preferences` after every change and loads it in `initState`. First run shows the dummy data.
- [x] **5. Search / filter**: search box filters by event title or club name **as you type**, plus category chips (All, Talk, Workshop, Sports, Competition, Volunteering).
- [x] **6. Form validation (3 rules)**: title / club / venue must not be empty; capacity must be a whole number greater than 0; when editing, capacity cannot be less than the seats already taken.
- [x] **7. Custom widget reused in 2+ places**: `EventCard` is used on the Event List screen and on the My Events & About screen (registered events). `SeatBar` is also reused, inside `EventCard` and on the Event Details screen.

### Topic twist: live seat count

- [x] Every event shows **"N seats left"** or **FULL** with a coloured bar (green, orange when 80%+ full, red when full).
- [x] **Register** takes a seat and **Cancel registration** gives it back; the count updates instantly on every screen and is saved.
- [x] Register is disabled when an event is full ("Event full").

### Extensions (4 members → 3 required)

- [x] **E1 Favourites + "favourites only" filter**: star on each card and on the details screen; "Favourites" chip on the list.
- [x] **E4 Swipe to delete + Undo SnackBar**: swipe a card left to delete; tap UNDO to put it back in the same place.
- [x] **E7 Empty state**: friendly icon + message when there are no events, when a search finds nothing, and when you have no registrations.

## Project structure

```
lib/
├── main.dart                      App entry + theme (Luqman)
├── models/event.dart              Event model, toJson / fromJson, date helpers (Luqman)
├── data/dummy_events.dart         8 sample events for the first run (Luqman)
├── services/event_storage.dart    shared_preferences load / save (Luqman)
├── utils/app_style.dart           category colours + icons, card style (Luqman)
├── screens/
│   ├── event_list_screen.dart     Home: list, search, filters, swipe delete (Muaz)
│   ├── event_detail_screen.dart   Details, register / cancel, edit, delete (Naqib)
│   ├── event_form_screen.dart     Add / Edit form with validation (Syahmi)
│   └── profile_screen.dart        My Events & About: registered events, team (Luqman)
└── widgets/
    ├── event_card.dart            EventCard custom widget (Muaz)
    ├── empty_state.dart           EmptyState widget, E7 (Muaz)
    └── seat_bar.dart              SeatBar live seat count widget (Naqib)
```

## Contribution table

Ownership follows our proposal (26 Nov 2026).

| # | Member | Matric | Owns (from proposal) | Files | What they built |
|---|---|---|---|---|---|
| 1 | Muhammad Muaz bin Zulkifli | 2311157 | Event List screen (home), search bar, filter chips | `screens/event_list_screen.dart`, `widgets/event_card.dart`, `widgets/empty_state.dart` | List held in state, search as you type, category + favourites chips (E1), swipe to delete with Undo (E4), `EventCard` custom widget, empty state (E7) |
| 2 | Muhammad Naqib bin Rosli | 2310795 | Event Details screen, Register button | `screens/event_detail_screen.dart`, `widgets/seat_bar.dart` | Full event info, Register / Cancel with the live seat count, favourite, Edit button, Delete with confirm dialog, `SeatBar` widget |
| 3 | Muhammad Syahmi Aiman bin Mohd Amin | 2311469 | Add/Edit Event form, validation, date/time picker | `screens/event_form_screen.dart` | One form for add and edit, 3 validation rules, date and time picker, category dropdown |
| 4 | Muhammad Luqman Hakim bin Isman | 2318609 | My Events screen + data layer, local storage (save/load) | `main.dart`, `models/event.dart`, `data/dummy_events.dart`, `services/event_storage.dart`, `utils/app_style.dart`, `screens/profile_screen.dart` | Project skeleton + theme, `Event` model with `toJson` / `fromJson`, sample data, shared_preferences save / load, My Events & About screen (registered events, stats, team) |

## Changes from the proposal

- **Image picker and local notifications** (proposal extensions 3 and 4) were dropped to stay with the packages taught in class; the details screen uses a category banner instead of a poster.
- **Persistence and search/filter** turned out to be core spec items, so we picked E1, E4 and E7 from the brief's extension menu instead.
- The "My Events" screen is the **My Events & About** screen (`profile_screen.dart`), opened from the person icon on the home screen.

## Demo videos

Each member recorded one unlisted YouTube video of their part (links submitted on iTaleem).
