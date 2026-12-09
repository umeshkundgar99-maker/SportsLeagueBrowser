//
//  APIService.swift
//  SportsLeagueBrowser
//
//  Created by Mac on 08/12/26.
//

import Foundation

final class APIService: NetworkProtocol {

    private let baseURL = "https://www.thesportsdb.com/api/v1/json/123/all_leagues.php"

    private let placeholderURL = "https://jsonplaceholder.typicode.com/users"

    // MARK: - Fetch Leagues

    func fetchLeagues() async throws -> [League] {

        do {
            // First try TheSportsDB
            return try await fetchSportsDBLeagues()

        } catch {
            // If TheSportsDB fails, use JSONPlaceholder
            print("TheSportsDB failed. Trying JSONPlaceholder...")

            return try await fetchPlaceholderLeagues()
        }
    }

    // MARK: - Fetch TheSportsDB Leagues

    private func fetchSportsDBLeagues() async throws -> [League] {

        guard let url = URL(string: baseURL) else {
            throw APIError.invalidURL
        }

        let data = try await fetchData(from: url)

        let decodedResponse = try JSONDecoder().decode(
            LeagueResponse.self,
            from: data
        )

        return decodedResponse.leagues
    }

    // MARK: - Fetch JSONPlaceholder Leagues

    private func fetchPlaceholderLeagues() async throws -> [League] {

        guard let url = URL(string: placeholderURL) else {
            throw APIError.invalidURL
        }

        let data = try await fetchData(from: url)

        let users = try JSONDecoder().decode(
            [PlaceholderUser].self,
            from: data
        )

        return users.map { user in
            League(
                idLeague: "user-\(user.id)",
                strLeague: user.name,
                strSport: "Placeholder",
                strLeagueAlternate: user.username
            )
        }
    }

    // MARK: - Fetch League Details

    func fetchLeagueDetails(id: String) async throws -> LeagueDetail {

        // Check whether this is a JSONPlaceholder user
        if id.hasPrefix("user-") {

            let userID = String(id.dropFirst("user-".count))

            return try await fetchPlaceholderDetails(id: userID)
        }

        let urlString = "https://www.thesportsdb.com/api/v1/json/123/lookupleague.php?id=\(id)"

        guard let url = URL(string: urlString) else {
            throw APIError.invalidURL
        }

        let data = try await fetchData(from: url)

        let decodedResponse = try JSONDecoder().decode(
            LeagueDetailResponse.self,
            from: data
        )

        guard let leagueDetail = decodedResponse.leagues.first else {
            throw APIError.invalidResponse
        }

        return leagueDetail
    }

    // MARK: - Fetch JSONPlaceholder Details

    private func fetchPlaceholderDetails(id: String) async throws -> LeagueDetail {

        let urlString = "https://jsonplaceholder.typicode.com/users/\(id)"

        guard let url = URL(string: urlString) else {
            throw APIError.invalidURL
        }

        let data = try await fetchData(from: url)

        let user = try JSONDecoder().decode(
            PlaceholderUser.self,
            from: data
        )

        return LeagueDetail(
            idLeague: "user-\(user.id)",
            strLeague: user.name,
            strSport: "Placeholder",
            strCountry: nil,
            intFormedYear: nil,
            strDescriptionEN: """
            Username: \(user.username)
            Email: \(user.email)
            City: \(user.address.city)
            Company: \(user.company.name)
            \(user.company.catchPhrase)
            Phone: \(user.phone)
            """,
            strBadge: nil,
            strCurrentSeason: nil,
            strWebsite: user.website
        )
    }

    // MARK: - Common Network Method

    private func fetchData(from url: URL) async throws -> Data {

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw APIError.invalidResponse
        }

        return data
    }
}
