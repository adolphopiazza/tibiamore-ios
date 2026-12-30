//
//  OfflineCalculatorViewModel.swift
//  Tibia More
//

import Foundation

@Observable
final class OfflineCalculatorViewModel {
    
    var choices: TrainingChoices {
        didSet {
            choices.save()
        }
    }
    /// Not saved, because an event lasts only a few days.
    var isDoubleEvent: Bool = false
    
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
        return choices.vocation.offlineSkills
    }
    
    /// `nil` when the goal is out of reach.
    var training: OfflineTraining? {
        return OfflineTraining(goal: choices[choices.skill(in: skills)], isDoubleEvent: isDoubleEvent)
    }
    
    func time(for training: OfflineTraining) -> String {
        let units: Set<Duration.UnitsFormatStyle.Unit> = training.hours < 100 ? [.hours, .minutes] : [.hours]
        return Duration.seconds(training.hours * 3600).formatted(.units(allowed: units, width: .narrow).locale(.app))
    }
    
    /// The morning after the last night, when the first one is today. `nil` when it is more than 100 years away.
    func finishDate(for training: OfflineTraining, from today: Date = .now) -> Date? {
        guard training.nights <= 36_500 else { return nil }
        return Calendar.current.date(byAdding: .day, value: training.nights, to: today)
    }
    
}
