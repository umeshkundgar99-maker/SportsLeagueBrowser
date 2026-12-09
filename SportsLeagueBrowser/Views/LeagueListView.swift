//
//  LeagueListView.swift
//  SportsLeagueBrowser
//
//  Created by Mac on 08/12/26.
//


import SwiftUI

struct LeagueListView: View {

    // MARK: - Properties

    @StateObject private var viewModel = LeagueViewModel()
    @StateObject private var searchViewModel = SearchViewModel()

    @State private var searchText = ""

    @State private var showFavoritesOnly = false

    // MARK: - Search Filter

    private var filteredLeagues: [League] {

        var result = viewModel.leagues

        // Apply debounced search
        if !searchViewModel.debouncedSearchText.isEmpty {
            result = result.filter {
                $0.strLeague.localizedCaseInsensitiveContains(
                    searchViewModel.debouncedSearchText
                )
            }
        }

        // Apply favorites filter
        if showFavoritesOnly {
            result = result.filter {
                viewModel.isFavorite($0)
            }
        }

        return result
    }

    // MARK: - Body

    var body: some View {

        NavigationStack {

            VStack(spacing: 0) {

                // Search Field
                TextField("Search leagues...", text: $searchViewModel.searchText)
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal)

                // Main Content
                if viewModel.isLoading {

                    ProgressView("Loading leagues...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)

                } else if let error = viewModel.errorMessage {

                    VStack(spacing: 20) {

                        Text(error)
                            .foregroundColor(.red)
                            .multilineTextAlignment(.center)

                        Button("Retry") {
                            Task {
                                await viewModel.fetchLeagues()
                            }
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                } else if filteredLeagues.isEmpty {

                    VStack(spacing: 12) {

                        Image(systemName: "sportscourt")
                            .font(.largeTitle)

                        Text(
                            showFavoritesOnly
                                ? "No favorite leagues found"
                            : searchViewModel.debouncedSearchText.isEmpty
                                    ? "No leagues available"
                                    : "No matching leagues found"
                        )
                        .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                } else {

                    List(filteredLeagues) { league in

                        
                        HStack {

                            // League Name and Sport
                            NavigationLink {
                                LeagueDetailView(leagueID: league.idLeague)
                            } label: {
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(league.strLeague)
                                        .font(.headline)

                                    Text(league.strSport)
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                                .padding(.vertical, 5)
                            }

                            Spacer()

                            // Favorite Star - Right Side
                            Button {
                                Task {
                                    await viewModel.toggleFavorite(for: league)
                                }
                            } label: {
                                Image(
                                    systemName: viewModel.isFavorite(league)
                                        ? "star.fill"
                                        : "star"
                                )
                                .foregroundColor(.yellow)
                                .font(.title3)
                            }
                            .buttonStyle(.borderless)
                        }

                    }
                }

                // Offline Indicator
                if viewModel.isOffline {

                    HStack {
                        Image(systemName: "wifi.slash")

                        Text("Offline Mode - Showing cached leagues")
                    }
                    .font(.caption)
                    .foregroundColor(.orange)
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                }
            }

            .navigationTitle("Sports Leagues")

            // Top Right Favorite Filter Button
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {

                    Button {
                        showFavoritesOnly.toggle()
                    } label: {

                        Image(
                            systemName: showFavoritesOnly
                                ? "star.fill"
                                : "star"
                        )
                        .font(.system(size: 20))
                        .foregroundColor(Color(
                            red: 22.0 / 255.0,
                            green: 131.0 / 255.0,
                            blue: 1.0
                        ))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Show favorite leagues")
                }
            }

            .task {
                await viewModel.fetchLeagues()
            }
        }
    }
}
