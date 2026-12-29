//
//  UtilsService.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 14/01/24.
//

import Foundation

final class UtilsService {
    
    static let shared: UtilsService = UtilsService()
    
    init() {}
    
    func fetchRashidItems() async throws -> [RashidModel] {
        guard let url = Bundle.main.url(forResource: "rashidItems", withExtension: "json") else {
            print("It seems that rashidItems.json does not exist")
            return []
        }
        
        do {
            let data = try Data(contentsOf: url)
            let rashidItems = try JSONDecoder().decode([RashidModel].self, from: data)
            
            return rashidItems
        } catch {
            print("Error reading JSON: \(error)")
            throw error
        }
    }
    
    func fetchCreatures(isRefreshing: Bool = false) async throws -> CreaturesInfoModel {
        do {
            return try await ResponseCache.shared.value(for: .Endpoints.Utils.creatures, lasting: .untilServerSave, isRefreshing: isRefreshing) {
                try await NetworkService<CreaturesModel>().fetch(url: .Endpoints.Utils.creatures).creatures
            }
        } catch {
            print("Some error on Utils service, fetchCreatures: \(error)")
            throw error
        }
    }
    
    func fetchCreature(race: String, isRefreshing: Bool = false) async throws -> SpecificCreatureInfoModel {
        let endpoint = String.Endpoints.Utils.creature + race
        
        do {
            return try await ResponseCache.shared.value(for: endpoint, lasting: .minutes(60), isRefreshing: isRefreshing) {
                try await NetworkService<SpecificCreatureModel>().fetch(url: endpoint).creature
            }
        } catch {
            print("Some error on Utils service, fetchCreatures: \(error)")
            throw error
        }
    }
    
    func fetchBoostableBosses(isRefreshing: Bool = false) async throws -> BoostableBossesInfoModel {
        do {
            return try await ResponseCache.shared.value(for: .Endpoints.Utils.boostable, lasting: .untilServerSave, isRefreshing: isRefreshing) {
                try await NetworkService<BoostableBossesModel>().fetch(url: .Endpoints.Utils.boostable).boostableBosses
            }
        } catch {
            print("Some error on Utils service, fetchBoostableBosses: \(error)")
            throw error
        }
    }
    
    /// The API itself updates them about once an hour.
    func fetchHighscores(world: String = "all", 
                         category: HighscoresCategories = .experience,
                         vocation: HighscoresVocations = .all,
                         isRefreshing: Bool = false) async throws -> HighscoresInfoModel {
        let world = world == "All" ? "all" : world // The same answer as for the podium in Utils
        let endpoint = "\(String.Endpoints.Utils.highscores)/\(world)/\(category.rawValue)/\(vocation.rawValue)/1"
        
        do {
            return try await ResponseCache.shared.value(for: endpoint, lasting: .minutes(60), isRefreshing: isRefreshing) {
                try await NetworkService<HighscoresModel>().fetch(url: endpoint).highscores
            }
        } catch {
            print("Some error on Utils service, fetchHighscores: \(error)")
            throw error
        }
    }
    
    func fetchKillStatistics(world: String, isRefreshing: Bool = false) async throws -> KillStatisticsInfoModel {
        let endpoint = String.Endpoints.Utils.killStatistics + world
        
        do {
            return try await ResponseCache.shared.value(for: endpoint, lasting: .minutes(60), isRefreshing: isRefreshing) {
                try await NetworkService<KillStatisticsModel>().fetch(url: endpoint).killstatistics.sortedByName
            }
        } catch {
            print("Some error on Utils service, fetchHighscores: \(error)")
            throw error
        }
    }
    
    func fetchFansites(isRefreshing: Bool = false) async throws -> FansitesInfoModel {
        let endpoint = String.Endpoints.Utils.fansites
        
        do {
            return try await ResponseCache.shared.value(for: endpoint, lasting: .minutes(60), isRefreshing: isRefreshing) {
                try await NetworkService<FansitesModel>().fetch(url: endpoint).fansites
            }
        } catch {
            print("Some error on Utils service, fetchHighscores: \(error)")
            throw error
        }
    }
    
    func fetchGuilds(of world: String, isRefreshing: Bool = false) async throws -> GuildsInfoModel {
        let endpoint = String.Endpoints.Utils.guilds + world
        
        do {
            return try await ResponseCache.shared.value(for: endpoint, lasting: .minutes(10), isRefreshing: isRefreshing) {
                try await NetworkService<GuildsModel>().fetch(url: endpoint).guilds
            }
        } catch {
            print("Some error on Utils service, fetchGuilds: \(error)")
            throw error
        }
    }
    
    func fetchGuild(name: String, isRefreshing: Bool = false) async throws -> SpecificGuildInfoModel {
        let endpoint = String.Endpoints.Utils.guild + name
        
        do {
            return try await ResponseCache.shared.value(for: endpoint, lasting: .minutes(10), isRefreshing: isRefreshing) {
                try await NetworkService<SpecificGuildModel>().fetch(url: endpoint).guild
            }
        } catch {
            print("Some error on Utils service, fetchGuilds: \(error)")
            throw error
        }
    }
    
    func fetchSpells() async throws -> [SpellsModel] {
        guard let url = Bundle.main.url(forResource: "spellList", withExtension: "json") else {
            print("It seems that spellList.json does not exist")
            return []
        }
        
        do {
            let data = try Data(contentsOf: url)
            let spellsData = try JSONDecoder().decode([SpellsModel].self, from: data)
            
            return spellsData
        } catch {
            print("Error reading JSON: \(error)")
            throw error
        }
    }
    
}
