//
//  LeagueViewModelTests.swift
//  SportsLeagueBrowserTests
//
//  Created by Mac on 09/12/26.
//


import CoreData
import XCTest
@testable import SportsLeagueBrowser

@MainActor
final class LeagueViewModelTests: XCTestCase {

    // MARK: - Test 1: Successful Fetch

    func testFetchLeaguesSuccessfully() async throws {

        // Arrange
        let mockService = MockNetworkService()

        mockService.leaguesToReturn = [
            League(
                idLeague: "4328",
                strLeague: "English Premier League",
                strSport: "Soccer",
                strLeagueAlternate: nil
            )
        ]

        let repository = try await makeInMemoryRepository()

        let viewModel = LeagueViewModel(
            networkService: mockService,
            repository: repository
        )

        // Act
        await viewModel.fetchLeagues()

        // Assert
        XCTAssertEqual(viewModel.leagues.count, 1)

        XCTAssertEqual(
            viewModel.leagues.first?.strLeague,
            "English Premier League"
        )

        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isLoading)
    }

    // MARK: - Test 2: Network Failure

    func testFetchLeaguesFailure() async throws {

        // Arrange
        let mockService = MockNetworkService()
        mockService.shouldReturnError = true

        let repository = try await makeInMemoryRepository()

        let viewModel = LeagueViewModel(
            networkService: mockService,
            repository: repository
        )

        // Act
        await viewModel.fetchLeagues()

        // Assert
        XCTAssertTrue(viewModel.leagues.isEmpty)
        XCTAssertNotNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isLoading)
    }

    // MARK: - Test 3: Empty Response

    func testFetchLeaguesWithEmptyResponse() async throws {

        // Arrange
        let mockService = MockNetworkService()
        mockService.leaguesToReturn = []

        let repository = try await makeInMemoryRepository()

        let viewModel = LeagueViewModel(
            networkService: mockService,
            repository: repository
        )

        // Act
        await viewModel.fetchLeagues()

        // Assert
        XCTAssertTrue(viewModel.leagues.isEmpty)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isLoading)
    }

    // MARK: - In-Memory Core Data

    private func makeInMemoryRepository() async throws -> LeagueRepository {

        let container = NSPersistentContainer(
            name: "SportsLeagueModel"
        )

        let description = NSPersistentStoreDescription()
        description.type = NSInMemoryStoreType

        container.persistentStoreDescriptions = [description]

        try await withCheckedThrowingContinuation {
            (continuation: CheckedContinuation<Void, Error>) in

            container.loadPersistentStores { _, error in

                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume()
                }
            }
        }

        return LeagueRepository(container: container)
    }
}


