//
//  ExerciseCalculatorView.swift
//  Tibia More
//

import SwiftUI

struct ExerciseCalculatorView: View {
    
    @State private var viewModel: ExerciseCalculatorViewModel
    
    private let characterVocation: Vocation?
    
    init(vocation: Vocation? = nil) {
        self.characterVocation = vocation
        self._viewModel = State(initialValue: ExerciseCalculatorViewModel(vocation: vocation))
    }
    
    var body: some View {
        ThemeScreen(title: "Calculators.Exercise") {
            TrainingFieldsView(choices: $viewModel.choices, skills: viewModel.skills)
            
            FieldRow(spacing: 8) {
                ForEach(ExerciseWeapon.allCases, id: \.self) { weapon in
                    ExerciseWeaponButton(weapon: weapon,
                                         skill: viewModel.choices.skill(in: viewModel.skills),
                                         selection: $viewModel.choices.weapon)
                }
            }
            
            FieldRow(spacing: 8) {
                OptionToggle(title: "Exercise.PrivateDummy", value: "+10%", isOn: $viewModel.choices.hasPrivateDummy)
                OptionToggle(title: "Training.DoubleEvent", value: "×2", isOn: $viewModel.isDoubleEvent)
                LoyaltyMenu(percent: $viewModel.choices.loyaltyPercent)
            }
            
            result
        }
        .onChange(of: characterVocation) {
            viewModel.start(with: characterVocation)
        }
    }
    
    @ViewBuilder private var result: some View {
        if let training = viewModel.training {
            ResultCardView(result: Text(verbatim: training.weapons.formattedNumber + "×"),
                           detail: Text(verbatim: viewModel.choices.weapon.name + " Exercise Weapon"),
                           facts: [
                            ResultFact(title: "Exercise.Time", value: viewModel.time(for: training)),
                            ResultFact(title: "Exercise.Gold", value: training.gold.formattedKK),
                            ResultFact(title: "Exercise.StoreCoins", value: training.storeCoins.formattedNumber)
                           ],
                           color: .themeRed) {
                Image(.trainingDummy)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 88)
            }
            
            Text("Exercise.GoldInCoins \(viewModel.formattedCoinPrice) \(viewModel.coinsForGold(for: training).formattedNumber)")
                .appFont(.small)
                .foregroundStyle(.themeSecondaryText)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 6)
        } else {
            OutOfReachView(color: .themeRed)
        }
    }
    
}

#Preview("Light Mode") {
    NavigationStack {
        ExerciseCalculatorView()
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        ExerciseCalculatorView()
    }
    .preferredColorScheme(.dark)
}
