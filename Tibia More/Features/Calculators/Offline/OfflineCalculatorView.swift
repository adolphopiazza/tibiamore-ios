//
//  OfflineCalculatorView.swift
//  Tibia More
//

import SwiftUI

struct OfflineCalculatorView: View {
    
    @State private var viewModel: OfflineCalculatorViewModel
    
    private let characterVocation: Vocation?
    
    init(vocation: Vocation? = nil) {
        self.characterVocation = vocation
        self._viewModel = State(initialValue: OfflineCalculatorViewModel(vocation: vocation))
    }
    
    var body: some View {
        ThemeScreen(title: "Calculators.Offline") {
            TrainingFieldsView(choices: $viewModel.choices, skills: viewModel.skills)
            
            FieldRow(spacing: 8) {
                OptionToggle(title: "Training.DoubleEvent", value: "×2", isOn: $viewModel.isDoubleEvent)
                LoyaltyMenu(percent: $viewModel.choices.loyaltyPercent)
            }
            
            result
            
            Text("Offline.Premium")
                .appFont(.small)
                .foregroundStyle(.themeSecondaryText)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 6)
        }
        .onChange(of: characterVocation) {
            viewModel.start(with: characterVocation)
        }
    }
    
    @ViewBuilder private var result: some View {
        if let training = viewModel.training {
            ResultCardView(result: Text("Offline.Nights \(training.nights)"),
                           detail: Text("Offline.HoursEach"),
                           facts: facts(for: training),
                           color: .themeNight) {
                Image(.sleepingBed)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 80)
            } extra: {
                if training.nights <= NightsView.mostNights {
                    NightsView(count: training.nights)
                }
            }
        } else {
            OutOfReachView(color: .themeNight)
        }
    }
    
    private func facts(for training: OfflineTraining) -> [ResultFact] {
        var facts = [ResultFact(title: "Offline.Time", value: viewModel.time(for: training))]
        
        if let date = viewModel.finishDate(for: training) {
            facts.append(ResultFact(title: "Offline.ReadyOn", value: date.formatted(.dateTime.day().month().year().locale(.app))))
        }
        
        return facts
    }
    
}

#Preview("Light Mode") {
    NavigationStack {
        OfflineCalculatorView()
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        OfflineCalculatorView()
    }
    .preferredColorScheme(.dark)
}
