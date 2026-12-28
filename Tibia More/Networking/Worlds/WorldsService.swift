//
//  WorldsService.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 06/01/24.
//

import Foundation

final class WorldsService {
    
    static let shared: WorldsService = WorldsService()
    
    init() {}
    
    func fetch(isRefreshing: Bool = false) async throws -> WorldsInfoModel {
        do {
            return try await ResponseCache.shared.value(for: .Endpoints.Worlds.all, lasting: .minutes(2), isRefreshing: isRefreshing) {
                let result = try await NetworkService<WorldsModel>().fetch(url: .Endpoints.Worlds.all)
                
                guard let worldsInfo = result.worlds else {
                    throw APIErrors.errorOnAPI
                }
                
                return worldsInfo
            }
        } catch {
            print("Some error occured on the worlds service: \(error)")
            throw error
        }
    }
    
    func fetch(world: String, isRefreshing: Bool = false) async throws -> SpecificWorldInfoModel {
        let endpoint = String.Endpoints.Worlds.world + world
        
        do {
            return try await ResponseCache.shared.value(for: endpoint, lasting: .minutes(2), isRefreshing: isRefreshing) {
                let result = try await NetworkService<SpecificWorldModel>().fetch(url: endpoint)
                
                guard let worldsSpecificInfo = result.world else {
                    throw APIErrors.errorOnAPI
                }
                
                return worldsSpecificInfo
            }
        } catch {
            print("Some error occured on the worlds specific service: \(error)")
            throw error
        }
    }
    
}
