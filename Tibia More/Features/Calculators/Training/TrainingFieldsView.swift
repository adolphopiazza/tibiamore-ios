//
//  TrainingFieldsView.swift
//  Tibia More
//

import SwiftUI

/// The fields that both training calculators start with.
struct TrainingFieldsView: View {
    
    @Binding var choices: TrainingChoices
    /// The skills that the calculator can train for the chosen vocation.
    let skills: [Skill]
    
    private var skill: Skill {
        return choices.skill(in: skills)
    }
    
    private var goal: Binding<SkillGoal> {
        return $choices[skill]
    }
    
    private var percentDone: Binding<Double> {
        return Binding {
            goal.wrappedValue.percentDone
        } set: {
            goal.wrappedValue.percentDone = $0.rounded()
        }
    }
    
    var body: some View {
        VocationPicker(selection: $choices.vocation)
        
        SegmentedChoice(options: skills, selection: Binding { skill } set: { choices.skill = $0 }) { $0.title }
        
        FieldRow {
            StepperField(title: "Training.CurrentSkill",
                         value: goal.from,
                         range: skill.lowestLevel...(TrainingChoices.highestSkill - 1))
            StepperField(title: "Training.TargetSkill",
                         value: goal.to,
                         range: (goal.wrappedValue.from + 1)...TrainingChoices.highestSkill)
        }
        .id(choices.vocation.rawValue + skill.rawValue) // New fields for each goal, so that a number being typed stays in its own
        
        progress
    }
    
    private var progress: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Training.Progress")
                    .appFont(.secondary)
                    .foregroundStyle(.themeSecondaryText)
                
                Spacer()
                
                Text(verbatim: percentDone.wrappedValue.formattedPercent)
                    .appFont(.secondaryBold)
            }
            .accessibilityHidden(true)
            
            Slider(value: percentDone, in: 0...99) {
                Text("Training.Progress")
            }
            .tint(.themeGold)
            .accessibilityValue(Text(verbatim: percentDone.wrappedValue.formattedPercent))
        }
        .padding(.horizontal, 6)
    }
    
}

struct LoyaltyMenu: View {
    
    @Binding var percent: Int
    
    var body: some View {
        Menu {
            Picker("Training.Loyalty", selection: $percent) {
                ForEach(Array(stride(from: 0, through: 50, by: 5)), id: \.self) { percent in
                    Text(verbatim: Double(percent).formattedPercent)
                }
            }
        } label: {
            OptionCard(title: "Training.Loyalty", value: Double(percent).formattedPercent) {
                Image(systemName: .SFImages.chevronDown)
                    .fontWeight(.semibold)
                    .foregroundStyle(.themeAccent)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Training.Loyalty")
        .accessibilityValue(Text(verbatim: Double(percent).formattedPercent))
    }
    
}

extension Skill {
    
    var title: LocalizedStringKey {
        switch self {
        case .magic:
            return "Skill.Magic"
        case .melee:
            return "Skill.Melee"
        case .fist:
            return "Skill.Fist"
        case .distance:
            return "Skill.Distance"
        case .shielding:
            return "Skill.Shielding"
        }
    }
    
}

private extension Double {
    /// 35 is 35%.
    var formattedPercent: String {
        return (self / 100).formatted(.percent.precision(.fractionLength(0)).locale(.app))
    }
}

private struct TrainingFieldsPreview: View {
    @State private var choices = TrainingChoices(vocation: .knight)
    
    var body: some View {
        VStack(spacing: 12) {
            TrainingFieldsView(choices: $choices, skills: choices.vocation.exerciseSkills)
            LoyaltyMenu(percent: $choices.loyaltyPercent)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding()
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    TrainingFieldsPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    TrainingFieldsPreview()
        .preferredColorScheme(.dark)
}
