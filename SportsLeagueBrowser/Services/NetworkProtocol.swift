//
//  NetworkProtocol.swift
//  SportsLeagueBrowser
//
//  Created by Mac on 08/12/26.
//

import Foundation

protocol NetworkProtocol{
    
    func fetchLeagues() async throws -> [League]
    
    func fetchLeagueDetails(id: String) async throws -> LeagueDetail
}
