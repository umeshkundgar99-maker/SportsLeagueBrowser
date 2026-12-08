//
//  LeagueDetailViewModel.swift
//  SportsLeagueBrowser
//
//  Created by Mac on 08/12/26.
//


import Foundation

@MainActor
final class LeagueDetailViewModel: ObservableObject {

    @Published private(set) var leagueDetail: LeagueDetail?
    @Published private(set) var isLoading = false
    @Published var errorMessage: String?

    private let networkService: NetworkProtocol

    init(networkService: NetworkProtocol = APIService()) {
        self.networkService = networkService
    }

    func fetchLeagueDetails(id: String) async {

        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        do {
            let detail = try await networkService.fetchLeagueDetails(id: id)
            leagueDetail = detail

        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

