//
//  APIError.swift
//  SportsLeagueBrowser
//
//  Created by Mac on 08/12/26.
//


import Foundation

enum APIError: LocalizedError {

    case invalidURL
    case invalidResponse

    var errorDescription: String? {
        switch self {

        case .invalidURL:
            return "Invalid API URL"

        case .invalidResponse:
            return "Invalid server response"
        }
    }
}

