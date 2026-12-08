//
//  LeagueDetail.swift
//  SportsLeagueBrowser
//
//  Created by Mac on 08/12/26.
//


import Foundation

struct LeagueDetail: Decodable, Identifiable {
    let idLeague: String
    let strLeague: String
    let strSport: String
    
    let strCountry: String?
    let intFormedYear: String?
    let strDescriptionEN: String?
    let strBadge: String?
    
    let strCurrentSeason: String?
    let strWebsite: String?
    
    var id: String {
        idLeague
    }
}

