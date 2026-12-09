# Sports League Browser

## 1. Project Overview

Sports League Browser is an iOS application developed using SwiftUI and MVVM architecture.

Users can browse sports leagues, search leagues, view league details, and manage favorite leagues.

The app supports offline access using Core Data caching.

## 2. Features

- Display a list of sports leagues.
- Search leagues using Combine debounce.
- View detailed information about selected leagues.
- Add and remove favorite leagues.
- Filter favorite leagues.
- Persist favorite status using Core Data.
- Cache league information for offline access.
- Display cached data when the network is unavailable.
- Monitor network connectivity using NWPathMonitor.
- Display loading, error, and empty states.
- Use JSONPlaceholder as a fallback API if TheSportsDB is unavailable.

## 3. Technologies Used

- Swift 5.9+
- SwiftUI
- MVVM Architecture
- URLSession
- async/await
- Codable
- Combine
- Core Data
- NWPathMonitor
- XCTest

## 4. Project Architecture

The project follows MVVM architecture.

**Models:** Contains league models and API response models.

**Views:** Contains SwiftUI screens, including league list and detail screens.

**ViewModels:** Handles UI state, business logic, API requests, and error handling.

**Services:** Handles API communication through URLSession and NetworkProtocol.

**Persistence:** Manages local data storage using Core Data.

**Utilities:** Contains reusable types such as APIError.

## 5. API Integration

Primary API – TheSportsDB

League list:
https://www.thesportsdb.com/api/v1/json/123/all_leagues.php

League details:
https://www.thesportsdb.com/api/v1/json/123/lookupleague.php?id=4328

The selected league ID is passed dynamically when requesting league details.

Fallback API – JSONPlaceholder

https://jsonplaceholder.typicode.com/users

If TheSportsDB is unavailable, JSONPlaceholder users are mapped to the League model so the app can demonstrate its functionality.

## 6. Offline Support and Caching

- Core Data stores league information locally.
- League data is saved using a background context.
- Cached data is reused while the 15-minute cache period is valid.
- NWPathMonitor monitors network connectivity.
- When offline, previously saved leagues are displayed with an offline indicator.

## 7. Unit Testing

XCTest is used to test LeagueViewModel.

Implemented test cases:

1. Successful league fetching.
2. API failure handling.
3. Empty API response.

A mock network service is injected through NetworkProtocol, so these tests do not make real network requests.

An in-memory Core Data store is used to isolate test data.

## 8. How to Run the Project

1. Clone or download the repository.
2. Open SportsLeagueBrowser.xcodeproj in Xcode.
3. Select an iOS Simulator.
4. Press Cmd + R to run the application.
5. Press Cmd + U to run the tests.



