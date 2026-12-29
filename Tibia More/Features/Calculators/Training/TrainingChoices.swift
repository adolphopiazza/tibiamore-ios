//
//  TrainingChoices.swift
//  Tibia More
//

import Foundation

/// What the player chose in the two training calculators. Both use the same skills, so the current ones are typed only once.
struct TrainingChoices: Codable {
    
    static let highestSkill = 200
    
    var vocation: Vocation
    var skill: Skill = .melee
    /// The bonus from loyalty points, from 0 to 50.
    var loyaltyPercent: Int = 0
    var weapon: ExerciseWeapon = .regular
    var hasPrivateDummy: Bool = false
    
    /// One for each vocation and skill that the player changed.
    private var goals: [SkillGoal] = []
    
    init(vocation: Vocation) {
        self.vocation = vocation
    }
    
    /// The goal of the chosen vocation in this skill, with the loyalty bonus.
    subscript(skill: Skill) -> SkillGoal {
        get {
            var goal = goals.first { $0.vocation == vocation && $0.skill == skill } ?? defaultGoal(for: skill)
            goal.loyaltyPercent = Double(loyaltyPercent)
            return goal
        }
        set {
            var goal = newValue
            goal.to = max(goal.to, goal.from + 1)
            
            goals.removeAll { $0.vocation == vocation && $0.skill == skill }
            goals.append(goal)
        }
    }
    
    /// The chosen skill, or the vocation's main one when a calculator doesn't have it.
    func skill(in skills: [Skill]) -> Skill {
        return skills.contains(skill) ? skill : vocation.mainSkill
    }
    
    private func defaultGoal(for skill: Skill) -> SkillGoal {
        let from: Int
        
        switch (skill, vocation) {
        case (.magic, .sorcerer), (.magic, .druid):
            from = 90
        case (.magic, .paladin), (.magic, .monk):
            from = 25
        case (.magic, .knight):
            from = 8
        case (.shielding, .sorcerer), (.shielding, .druid):
            from = 30
        default:
            from = 100
        }
        
        return SkillGoal(vocation: vocation, skill: skill, from: from, to: from + 1)
    }
    
}

// MARK: - Saving
extension TrainingChoices {
    
    /// The last choices, or new ones for the vocation when there are none.
    static func saved(defaultVocation: Vocation?) -> TrainingChoices {
        return DefaultStorage.shared.retrieveModel(key: .trainingChoices) ?? TrainingChoices(vocation: defaultVocation ?? .knight)
    }
    
    static var areSaved: Bool {
        let choices: TrainingChoices? = DefaultStorage.shared.retrieveModel(key: .trainingChoices)
        return choices != nil
    }
    
    func save() {
        DefaultStorage.shared.saveModel(key: .trainingChoices, value: self)
    }
    
}

// MARK: - Skills to train
extension Vocation {
    
    var mainSkill: Skill {
        switch self {
        case .knight:
            return .melee
        case .paladin:
            return .distance
        case .sorcerer, .druid:
            return .magic
        case .monk:
            return .fist
        }
    }
    
    var exerciseSkills: [Skill] {
        return mainSkill == .magic ? [.magic, .shielding] : [mainSkill, .shielding, .magic]
    }
    
    /// Magic is only for sorcerers and druids. The speed of the other vocations hasn't been checked in the game.
    var offlineSkills: [Skill] {
        return [mainSkill, .shielding]
    }
    
}
