//
//  League.swift
//  SportsLeagueBrowser
//
//  Created by Mac on 08/12/26.
//


import Foundation

struct League: Codable, Identifiable, Hashable {

    let idLeague: String
    let strLeague: String
    let strSport: String
    let strLeagueAlternate: String?

    var id: String {
        idLeague
    }
}

