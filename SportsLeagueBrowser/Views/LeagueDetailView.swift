//
//  LeagueDetailView.swift
//  SportsLeagueBrowser
//
//  Created by Mac on 08/12/26.
//



import SwiftUI

struct LeagueDetailView: View {

    let leagueID: String

    @StateObject private var viewModel = LeagueDetailViewModel()

    var body: some View {

        Group {

            if viewModel.isLoading {

                ProgressView("Loading league details...")

            } else if let error = viewModel.errorMessage {

                VStack(spacing: 12) {

                    Text(error)
                        .foregroundColor(.red)

                    Button("Retry") {
                        Task {
                            await viewModel.fetchLeagueDetails(id: leagueID)
                        }
                    }
                }

            } else if let league = viewModel.leagueDetail {

                ScrollView {

                    VStack(alignment: .leading, spacing: 16) {

                        // League Name
                        Text(league.strLeague)
                            .font(.title)
                            .fontWeight(.bold)

                        // Sport
                        Text("Sport: \(league.strSport)")
                            

                        // Country
                        if let country = league.strCountry {
                            Text("Country: \(country)")
                        }

                        // Formed Year
                        if let year = league.intFormedYear {
                            Text("Formed Year: \(year)")
                        }

                        // Season
                        if let season = league.strCurrentSeason {
                            Text("Season: \(season)")
                        }

                        // Website
                        if let website = league.strWebsite,
                           !website.isEmpty {

                            let websiteURL = URL(
                                string: website.hasPrefix("http")
                                    ? website
                                    : "https://\(website)"
                            )

                            if let websiteURL {
                                Link(destination: websiteURL) {
                                    HStack {
                                        Text("Website:")
                                            .foregroundColor(.primary)

                                        Text(website)
                                            .foregroundColor(.blue)
                                            .underline()

                                        Image(systemName: "arrow.up.right.square")
                                            .foregroundColor(.blue)
                                    }
                                }
                            }
                        }

                        // Description
                        if let description = league.strDescriptionEN,
                           !description.isEmpty {

                            Text("Description")
                                .font(.headline)

                            Text(description)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding()
                }

            } else {

                ProgressView()
            }
        }
        .navigationTitle("League Details")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.fetchLeagueDetails(id: leagueID)
        }
    }
}
