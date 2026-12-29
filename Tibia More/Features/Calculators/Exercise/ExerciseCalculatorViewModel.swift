//
//  ExerciseCalculatorViewModel.swift
//  Tibia More
//

import Foundation

@Observable
final class ExerciseCalculatorViewModel {
    
    var choices: TrainingChoices {
        didSet {
            choices.save()
        }
    }
    /// Not saved, because an event lasts only a few days.
    var isDoubleEvent: Bool = false
    
    private let coinPrice = CoinsCalculatorViewModel.savedPrice
    
    init(vocation: Vocation? = nil) {
        self.choices = .saved(defaultVocation: vocation)
    }
    
    /// For a character that loads after the screen opens. It doesn't replace what the player chose.
    func start(with vocation: Vocation?) {
        guard let vocation, !TrainingChoices.areSaved else { return }
        
        choices = TrainingChoices(vocation: vocation)
        DefaultStorage.shared.clear(key: .trainingChoices) // The player hasn't chosen anything yet
    }
    
    var skills: [Skill] {
        return choices.vocation.exerciseSkills
    }
    
    /// `nil` when the goal is out of reach.
    var training: ExerciseTraining? {
        return ExerciseTraining(goal: choices[choices.skill(in: skills)],
                                weapon: choices.weapon,
                                hasPrivateDummy: choices.hasPrivateDummy,
                                isDoubleEvent: isDoubleEvent)
    }
    
    func time(for training: ExerciseTraining) -> String {
        return Duration.seconds(training.seconds)
            .formatted(.units(allowed: [.days, .hours, .minutes], width: .narrow, maximumUnitCount: 2).locale(.app))
    }
    
    /// How many Tibia Coins the gold is worth, to compare with the price in the Store.
    func coinsForGold(for training: ExerciseTraining) -> Int {
        return Int((Double(training.gold) / Double(coinPrice)).rounded(.up))
    }
    
    var formattedCoinPrice: String {
        return coinPrice.formattedKK
    }
    
}
