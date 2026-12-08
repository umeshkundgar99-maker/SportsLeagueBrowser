//
//  APIService.swift
//  SportsLeagueBrowser
//
//  Created by Mac on 08/12/26.
//

import Foundation


final class APIService: NetworkProtocol{
    
    
    
    
    private let baseURL = "https://www.thesportsdb.com/api/v1/json/123/all_leagues.php"
    
    func fetchLeagues() async throws -> [League] {
        
        //Step 1:- create a URL
        guard let url = URL(string: baseURL) else {
            throw APIError.invalidURL
        }
        let (data,response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
            throw APIError.invalidResponse
        }
        let decodeResponse = try JSONDecoder().decode(LeagueResponse.self, from: data)
        
        return decodeResponse.leagues
    }
    
    func fetchLeagueDetails(id: String) async throws -> LeagueDetail {

        let urlString = "https://www.thesportsdb.com/api/v1/json/123/lookupleague.php?id=\(id)"

        guard let url = URL(string: urlString) else {
            throw APIError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw APIError.invalidResponse
        }

        let decodedResponse = try JSONDecoder().decode(
            LeagueDetailResponse.self,
            from: data
        )

        guard let leagueDetail = decodedResponse.leagues.first else {
            throw APIError.invalidResponse
        }

        return leagueDetail
    }

}
