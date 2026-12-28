//
//  SpellsViewModel.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 18/02/24.
//

import Foundation

@Observable
final class SpellsViewModel {
    
    enum Order: CaseIterable {
        case name
        case level
    }
    
    /// `nil` shows the spells of every vocation.
    var vocation: Vocation?
    var order: Order = .name
    var spells: [SpellsModel] = []
    
    var filteredSpells: [SpellsModel] {
        var filtered = spells
        
        if let vocation {
            filtered = filtered.filter { $0.spellInformation.vocation.contains(vocation.name) }
        }
        
        return order == .level ? filtered.sorted { $0.spellInformation.level < $1.spellInformation.level } : filtered
    }
    
    @MainActor
    func load() async {
        do {
            spells = try await UtilsService.shared.fetchSpells()
        } catch {
            print("Error fetching on SpellsViewModel: \(error)")
        }
    }
    
}
