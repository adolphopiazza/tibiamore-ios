//
//  OfflineTraining.swift
//  Tibia More
//

import Foundation

/// What it takes to reach a goal with offline training on a Premium Account. The rates come from "Training School" on TibiaWiki.
struct OfflineTraining {
    
    /// The most that a character can store.
    static let hoursPerNight: Double = 12
    
    let hours: Double
    let nights: Int
    
    /// `nil` when the goal is out of reach, such as a very high magic level for a knight.
    init?(goal: SkillGoal, isDoubleEvent: Bool = false) {
        let pointsPerMinute = goal.offlinePointsPerMinute * (isDoubleEvent ? 2 : 1)
        let hours = goal.points / pointsPerMinute / 60
        
        guard hours < 1_000_000_000 else { return nil }
        
        self.hours = hours
        self.nights = Int((hours / OfflineTraining.hoursPerNight).rounded(.up))
    }
    
}

private extension SkillGoal {
    var offlinePointsPerMinute: Double {
        switch skill {
        case .melee, .fist, .shielding:
            return 15
        case .distance:
            return 12
        case .magic:
            // Half of the mana that a promoted character regenerates. The wiki gives the result only for sorcerers and
            // druids, so the other three are worked out from it and haven't been checked in the game.
            switch vocation {
            case .sorcerer, .druid:
                return 30
            case .paladin, .monk:
                return 20
            case .knight:
                return 10
            }
        }
    }
}
