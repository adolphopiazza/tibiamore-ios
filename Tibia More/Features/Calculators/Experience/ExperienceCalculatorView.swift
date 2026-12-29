//
//  ExperienceCalculatorView.swift
//  Tibia More
//

import SwiftUI

struct ExperienceCalculatorView: View {
    
    @State private var viewModel: ExperienceCalculatorViewModel
    
    private let characterLevel: Int?
    
    init(level: Int? = nil) {
        self.characterLevel = level
        self._viewModel = State(initialValue: ExperienceCalculatorViewModel(level: level))
    }
    
    var body: some View {
        ThemeScreen(title: "Calculators.Experience") {
            FieldRow {
                StepperField(title: "Experience.YourLevel", value: $viewModel.level, range: viewModel.levelRange)
                StepperField(title: "Experience.TargetLevel", value: $viewModel.target, range: viewModel.targetRange)
            }
            
            FieldRow {
                StepperField(title: "Experience.PerHour",
                             value: $viewModel.experiencePerHour,
                             range: viewModel.experiencePerHourRange,
                             step: 100_000,
                             format: { $0.formattedKK })
                StepperField(title: "Experience.HoursPerDay",
                             value: $viewModel.hoursPerDay,
                             range: viewModel.hoursPerDayRange)
            }
            
            ResultCardView(result: Text("Experience.Days \(viewModel.days)"),
                           detail: Text(verbatim: viewModel.experienceNeeded.formattedNumber + " EXP"),
                           facts: facts,
                           color: .themeGreen) {
                Image(.levelStairs)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 96)
            }
            
            SharingRangeView(level: viewModel.level, range: viewModel.sharingRange)
        }
        .onChange(of: characterLevel) {
            viewModel.start(at: characterLevel)
        }
    }
    
    private var facts: [ResultFact] {
        var facts = [ResultFact(title: "Experience.HuntingTime", value: viewModel.huntingTime)]
        
        if let date = viewModel.finishDate() {
            facts.append(ResultFact(title: "Experience.LevelOn \(viewModel.target.formattedNumber)",
                                    value: date.formatted(.dateTime.day().month().year().locale(.app))))
        }
        
        return facts
    }
    
}

#Preview("Light Mode") {
    NavigationStack {
        ExperienceCalculatorView()
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        ExperienceCalculatorView()
    }
    .preferredColorScheme(.dark)
}
