#  # Sports League Browser

## 1. Project Overview

Sports League Browser is an iOS application developed using SwiftUI.

Users can browse sports leagues, search by league name, view league details, and manage their favorite leagues.

The app also saves league information locally using Core Data. Users can view previously saved leagues when the internet is unavailable.

## 2. Features

- Display a list of sports leagues.
- Search leagues by name.
- View league details.
- Display sport, country, season, website, and description when available.
- Add and remove favorite leagues.
- Show only favorite leagues.
- Save league data using Core Data.
- Display cached leagues when offline.
- Show loading, error, and empty states.

## 3. Technologies Used

- Swift
- SwiftUI
- MVVM Architecture
- URLSession
- async/await
- Codable
- Core Data
- XCTest

## 4. Project Architecture

I have used MVVM architecture in this project.

**Models:** Contains the data models used for league information and API responses.

**Views:** Contains the SwiftUI screens, such as the league list and league detail screens.

**ViewModels:** Handles the screen logic, API calls, loading states, and error handling.

**Services:** Contains the API service and network protocol.

**Persistence:** Handles local data storage using Core Data.

**Utilities:** Contains common types such as API errors.

## 5. API Integration

I used TheSportsDB API to fetch sports league information.

League list API:

https://www.thesportsdb.com/api/v1/json/123/all_leagues.php

League details API:

https://www.thesportsdb.com/api/v1/json/123/lookupleague.php?id=4328

The selected league ID is passed dynamically to fetch its details.

## 6. Offline Support

I used Core Data to save league information locally.

When the internet is unavailable, the app tries to load previously saved league information instead of showing an empty screen.

## 7. Unit Testing

I used XCTest to test the LeagueViewModel.

The following test cases are implemented:

1. Test successful league fetching.
2. Test API failure handling.
3. Test an empty API response.

I used a mock network service to test the ViewModel without making real API calls.

## 8. How to Run the Project

1. Open SportsLeagueBrowser.xcodeproj in Xcode.
2. Select an iOS Simulator.
3. Press Cmd + R to build and run the app.

To run unit tests, press Cmd + U.

## 9. Future Improvements

- Add Combine debounce for search.
- Add English and Hindi localization.
- Improve cache management.
- Add more unit tests and UI tests.
- Improve offline synchronization.

