//
//  ExerciseTraining.swift
//  Tibia More
//

import Foundation

enum ExerciseWeapon: String, CaseIterable, Codable {
    case regular
    case durable
    case lasting
    
    var charges: Int {
        switch self {
        case .regular:
            return 500
        case .durable:
            return 1_800
        case .lasting:
            return 14_400
        }
    }
    
    /// The price from the NPCs, since 1 October 2026.
    var gold: Int {
        switch self {
        case .regular:
            return 434_028
        case .durable:
            return 1_562_500
        case .lasting:
            return 12_500_000
        }
    }
    
    /// The price in the game's Store, in Tibia Coins.
    var storeCoins: Int {
        switch self {
        case .regular:
            return 25
        case .durable:
            return 90
        case .lasting:
            return 720
        }
    }
}

/// What it takes to reach a goal with exercise weapons. The numbers come from "Exercise Weapons" on TibiaWiki.
struct ExerciseTraining {
    
    let charges: Int
    let weapons: Int
    let gold: Int
    let storeCoins: Int
    let seconds: Int
    
    /// `nil` when the goal is out of reach, such as a very high magic level for a knight. The numbers would no longer fit in an `Int`.
    init?(goal: SkillGoal, weapon: ExerciseWeapon, hasPrivateDummy: Bool = false, isDoubleEvent: Bool = false) {
        let pointsPerCharge = goal.skill.pointsPerCharge * (hasPrivateDummy ? 1.1 : 1) * (isDoubleEvent ? 2 : 1)
        let charges = (goal.points / pointsPerCharge).rounded(.up)
        
        guard charges < 1_000_000_000_000 else { return nil }
        
        self.charges = Int(charges)
        self.weapons = (self.charges + weapon.charges - 1) / weapon.charges
        self.gold = weapons * weapon.gold
        self.storeCoins = weapons * weapon.storeCoins
        self.seconds = self.charges * 2
    }
    
}

private extension Skill {
    var pointsPerCharge: Double {
        switch self {
        case .magic:
            return 600
        case .melee, .fist:
            return 7.2
        case .distance:
            return 4.32
        case .shielding:
            return 14.4
        }
    }
}
