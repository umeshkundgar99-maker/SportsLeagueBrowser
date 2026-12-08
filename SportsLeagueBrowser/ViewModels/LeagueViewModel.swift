//
//  LeagueViewModel.swift
//  SportsLeagueBrowser
//
//  Created by Mac on 08/12/26.
//

import Foundation

@MainActor
class LeagueViewModel: ObservableObject{
    
    //MARK: Initializer
    @Published private(set) var leagues: [League] = []
    
    @Published private(set) var isLoading = false
    
    @Published  var errorMessage: String?
    
    @Published private(set) var isOffline = false
    
    // Favorite league IDs
       @Published private(set) var favoriteIDs: Set<String> = []
    
    private let networkService: NetworkProtocol
    
    private let repository: LeagueRepository
    // MARK: - Initializer
    
    init(networkService: NetworkProtocol = APIService(),repository: LeagueRepository = LeagueRepository()) {
        self.networkService = networkService
        self.repository = repository
    }
    //MARK: Fetch leauge
    func fetchLeagues() async {
            isLoading = true
            errorMessage = nil
            isOffline = false

            defer {
                isLoading = false
            }

            do {
                let fetchedLeagues = try await networkService.fetchLeagues()
                leagues = fetchedLeagues

                try? await repository.saveLeagues(fetchedLeagues)
                print("Leagues successfully saved to Core Data")
                favoriteIDs = (try? await repository.fetchFavoriteIDs()) ?? []

            } catch {

                print("Network or Core Data Error:", error.localizedDescription)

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

        // Check whether a league is favorite
        func isFavorite(_ league: League) -> Bool {
            favoriteIDs.contains(league.idLeague)
        }

        // Add or remove a favorite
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

        // Show only favorite leagues
        var favoriteLeagues: [League] {
            leagues.filter {
                favoriteIDs.contains($0.idLeague)
            }
        }
}
