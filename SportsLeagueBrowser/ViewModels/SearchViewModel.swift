//
//  SearchViewModel.swift
//  SportsLeagueBrowser
//
//  Created by Mac on 09/12/26.
//

import Foundation
import Combine

@MainActor
final class SearchViewModel: ObservableObject {

    // MARK: - Published Properties

    @Published var searchText = ""

    @Published private(set) var debouncedSearchText = ""

    // MARK: - Properties

    private var cancellables = Set<AnyCancellable>()

    // MARK: - Initializer

    init() {

        $searchText
            .debounce(
                for: .milliseconds(300),
                scheduler: RunLoop.main
            )
            .removeDuplicates()
            .sink { [weak self] value in
                self?.debouncedSearchText = value
            }
            .store(in: &cancellables)
    }
}

