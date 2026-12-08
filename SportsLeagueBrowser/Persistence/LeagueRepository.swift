//
//  LeagueRepository.swift
//  SportsLeagueBrowser
//
//  Created by Mac on 09/12/26.
//


import CoreData

final class LeagueRepository {

    private let container: NSPersistentContainer

    init(container: NSPersistentContainer = PersistenceController.shared.container) {
        self.container = container
    }

    func saveLeagues(_ leagues: [League]) async throws {

        let context = container.newBackgroundContext()

        try await context.perform {
            for league in leagues {

                let request = NSFetchRequest<LeagueEntity>(
                    entityName: "LeagueEntity"
                )

                request.predicate = NSPredicate(
                    format: "idLeague == %@",
                    league.idLeague
                )

                let existingLeague = try context.fetch(request).first

                let entity = existingLeague ?? LeagueEntity(context: context)

                entity.idLeague = league.idLeague
                entity.strLeague = league.strLeague
                entity.strSport = league.strSport
                entity.strLeagueAlternate = league.strLeagueAlternate
                
            }

            if context.hasChanges {
                try context.save()
            }
        }
    }

    func fetchLeagues() async throws -> [League] {

        let context = container.viewContext

        return try await context.perform {

            let request = NSFetchRequest<LeagueEntity>(
                entityName: "LeagueEntity"
            )

            let entities = try context.fetch(request)

            return entities.map { entity in
                League(
                    idLeague: entity.idLeague ?? "",
                    strLeague: entity.strLeague ?? "",
                    strSport: entity.strSport ?? "",
                    strLeagueAlternate: entity.strLeagueAlternate
                )
            }
        }
    }
    
    
    func updateFavoriteStatus(id: String) async throws {

        let context = container.newBackgroundContext()

        try await context.perform {

            let request = NSFetchRequest<LeagueEntity>(
                entityName: "LeagueEntity"
            )

            request.predicate = NSPredicate(
                format: "idLeague == %@",
                id
            )

            guard let league = try context.fetch(request).first else {
                return
            }

            league.isFavorite.toggle()

            if context.hasChanges {
                try context.save()
            }
        }
    }

    func fetchFavoriteIDs() async throws -> Set<String> {

        let context = container.viewContext

        return try await context.perform {

            let request = NSFetchRequest<LeagueEntity>(
                entityName: "LeagueEntity"
            )

            request.predicate = NSPredicate(
                format: "isFavorite == YES"
            )

            let entities = try context.fetch(request)

            return Set(entities.compactMap { $0.idLeague })
        }
    }

}

