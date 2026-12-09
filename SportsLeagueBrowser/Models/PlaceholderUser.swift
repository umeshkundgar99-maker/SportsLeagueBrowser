//
//  PlaceholderUser.swift
//  SportsLeagueBrowser
//
//  Created by Mac on 09/12/26.
//

import Foundation

struct PlaceholderUser: Decodable {
    let id: Int
    let name: String
    let username: String
    let email: String
    let address: Address
    let phone: String
    let website: String
    let company: Company

    struct Address: Decodable {
        let city: String
    }

    struct Company: Decodable {
        let name: String
        let catchPhrase: String
    }
}

