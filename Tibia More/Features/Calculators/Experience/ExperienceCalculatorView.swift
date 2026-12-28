//
//  ExperienceCalculatorView.swift
//  Tibia More
//

import SwiftUI

struct ExperienceCalculatorView: View {
    
    @State private var viewModel = ExperienceCalculatorViewModel()
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    var body: some View {
        ThemeScreen(title: "Calculators.Experience") {
            fieldsLayout {
                StepperField(title: "Experience.YourLevel", value: $viewModel.level, range: viewModel.levelRange)
                StepperField(title: "Experience.TargetLevel", value: $viewModel.target, range: viewModel.targetRange)
            }
            
            fieldsLayout {
                StepperField(title: "Experience.PerHour",
                             value: $viewModel.experiencePerHour,
                             range: viewModel.experiencePerHourRange,
                             step: 100_000,
                             format: { $0.formattedKK })
                StepperField(title: "Experience.HoursPerDay",
                             value: $viewModel.hoursPerDay,
                             range: viewModel.hoursPerDayRange)
            }
            
            ResultCardView(result: "Experience.Days \(viewModel.days)",
                           detail: viewModel.experienceNeeded.formattedNumber + " EXP",
                           facts: facts,
                           color: .themeGreen) {
                Image(.levelStairs)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 96)
            }
            
            SharingRangeView(level: viewModel.level, range: viewModel.sharingRange)
        }
    }
    
    private var facts: [ResultFact] {
        var facts = [ResultFact(title: "Experience.HuntingTime", value: viewModel.huntingTime)]
        
        if let date = viewModel.finishDate() {
            facts.append(ResultFact(title: "Experience.LevelOn \(viewModel.target.formattedNumber)",
                                    value: date.formatted(.dateTime.day().month().year())))
        }
        
        return facts
    }
    
    private var fieldsLayout: AnyLayout {
        if dynamicTypeSize.isAccessibilitySize {
            return AnyLayout(VStackLayout(spacing: 12))
        }
        
        return AnyLayout(HStackLayout(spacing: 12))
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
