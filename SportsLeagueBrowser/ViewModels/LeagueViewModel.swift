//
//  LeagueViewModel.swift
//  SportsLeagueBrowser
//
//  Created by Mac on 08/12/26.
//

import Foundation
import Network

@MainActor
final class LeagueViewModel: ObservableObject {

    // MARK: - Published Properties

    @Published private(set) var leagues: [League] = []
    @Published private(set) var isLoading = false
    @Published var errorMessage: String?
    @Published private(set) var isOffline = false
    @Published private(set) var favoriteIDs: Set<String> = []
    
    private let networkMonitor = NWPathMonitor()
    private let monitorQueue = DispatchQueue(label: "NetworkMonitor")

    // MARK: - Cache Configuration

    private let cacheTimestampKey = "lastSuccessfulLeagueFetch"
    private let cacheDuration: TimeInterval = 15 * 60

    // MARK: - Dependencies

    private let networkService: NetworkProtocol
    private let repository: LeagueRepository

    // MARK: - Initializer

    init(
        networkService: NetworkProtocol = APIService(),
        repository: LeagueRepository = LeagueRepository()
    ) {
        self.networkService = networkService
        self.repository = repository

        networkMonitor.pathUpdateHandler = { [weak self] path in

            let isConnected = path.status == .satisfied

            Task { @MainActor [weak self] in
                guard let self else { return }
                self.isOffline = !isConnected
            }
        }

        networkMonitor.start(queue: monitorQueue)
    }

    // MARK: - Fetch Leagues

    func fetchLeagues() async {

        isLoading = true
        errorMessage = nil
       // isOffline = false

        defer {
            isLoading = false
        }

        // Step 1: Check cache freshness

        if let lastFetchDate = UserDefaults.standard.object(
            forKey: cacheTimestampKey
        ) as? Date,
           Date().timeIntervalSince(lastFetchDate) < cacheDuration {

            do {
                let cachedLeagues = try await repository.fetchLeagues()

                if !cachedLeagues.isEmpty {
                    leagues = cachedLeagues
                    favoriteIDs = (try? await repository.fetchFavoriteIDs()) ?? []

                    print("Using fresh cached leagues")
                    return
                }

            } catch {
                print("Cache read failed:", error.localizedDescription)
            }
        }

        // Step 2: Fetch from network

        do {
            let fetchedLeagues = try await networkService.fetchLeagues()

            leagues = fetchedLeagues

            // Step 3: Save fetched data to Core Data

            do {
                try await repository.saveLeagues(fetchedLeagues)

                UserDefaults.standard.set(
                    Date(),
                    forKey: cacheTimestampKey
                )

                print("Leagues successfully saved to Core Data")

            } catch {
                print("Cache save failed:", error.localizedDescription)
            }

            favoriteIDs = (try? await repository.fetchFavoriteIDs()) ?? []

        } catch {

            // Step 4: If network fails, load cached data

            print("Network Error:", error.localizedDescription)

            do {
                let cachedLeagues = try await repository.fetchLeagues()

                print("Cached leagues count:", cachedLeagues.count)

                if cachedLeagues.isEmpty {
                    errorMessage = error.localizedDescription
                } else {
                    leagues = cachedLeagues
                    isOffline = true
                }

                favoriteIDs = (try? await repository.fetchFavoriteIDs()) ?? []

            } catch {
                print("Core Data Fetch Error:", error.localizedDescription)
                errorMessage = error.localizedDescription
            }
        }
    }

    // MARK: - Check Favorite

    func isFavorite(_ league: League) -> Bool {
        favoriteIDs.contains(league.idLeague)
    }

    // MARK: - Toggle Favorite

    func toggleFavorite(for league: League) async {

        do {
            try await repository.updateFavoriteStatus(id: league.idLeague)

            if favoriteIDs.contains(league.idLeague) {
                favoriteIDs.remove(league.idLeague)
            } else {
                favoriteIDs.insert(league.idLeague)
            }

        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Favorite Leagues

    var favoriteLeagues: [League] {
        leagues.filter {
            favoriteIDs.contains($0.idLeague)
        }
    }
}
