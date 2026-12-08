//
//  MockNetworkService.swift
//  SportsLeagueBrowserTests
//
//  Created by Mac on 09/12/26.
//


import Foundation
@testable import SportsLeagueBrowser

final class MockNetworkService: NetworkProtocol {

    var leaguesToReturn: [League] = []
    var shouldReturnError = false

    func fetchLeagues() async throws -> [League] {

        if shouldReturnError {
            throw APIError.invalidResponse
        }

        return leaguesToReturn
    }

    func fetchLeagueDetails(id: String) async throws -> LeagueDetail {
        
        throw APIError.invalidResponse
    }
}

