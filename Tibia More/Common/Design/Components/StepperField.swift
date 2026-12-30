//
//  StepperField.swift
//  Tibia More
//

import SwiftUI

/// A number that can be typed, or changed with the minus and plus buttons. Holding a button repeats it.
struct StepperField: View {
    
    let title: LocalizedStringKey
    @Binding var value: Int
    let range: ClosedRange<Int>
    /// The buttons stop at multiples of this number.
    var step: Int = 1
    var format: (Int) -> String = { $0.formattedNumber }
    /// A longer explanation under the number.
    var note: LocalizedStringKey?
    
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(spacing: 2) {
            Text(title)
                .appFont(.small)
                .foregroundStyle(.themeSecondaryText)
                .multilineTextAlignment(.center)
                .accessibilityHidden(true)
            
            HStack(spacing: 4) {
                button("Stepper.Less", systemImage: .SFImages.minus, newValue: (value - 1) / step * step)
                    .disabled(value <= range.lowerBound)
                
                NumberField(title: title, value: $value, range: range, format: format, isFocused: $isFocused)
                    .appFont(.cardTitle)
                    .foregroundStyle(.themeText)
                
                button("Stepper.More", systemImage: .SFImages.plus, newValue: (value / step + 1) * step)
                    .disabled(value >= range.upperBound)
            }
            
            if let note {
                Text(note)
                    .appFont(.small)
                    .foregroundStyle(.themeSecondaryText)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(8)
        .frame(maxHeight: .infinity)
        .background(.themeCard, in: .rect(cornerRadius: 18))
        .accessibilityElement(children: .contain)
        .accessibilityLabel(title)
    }
    
    private func button(_ title: LocalizedStringKey, systemImage: String, newValue: Int) -> some View {
        Button {
            isFocused = false
            value = min(max(newValue, range.lowerBound), range.upperBound)
        } label: {
            Label(title, systemImage: systemImage)
                .labelStyle(.iconOnly)
                .fontWeight(.bold)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1) // Larger ones don't fit the circle
                .foregroundStyle(.themeAccent)
                .frame(width: 44, height: 44)
                .background(.themeTile, in: .circle)
        }
        .buttonStyle(.plain)
        .buttonRepeatBehavior(.enabled)
        .accessibilityValue(Text(verbatim: format(value)))
    }
    
}

private struct StepperFieldPreview: View {
    @State private var skill: Int = 100
    @State private var experience: Int = 5_000_000
    
    var body: some View {
        VStack {
            HStack {
                StepperField(title: "Level", value: $skill, range: 10...200)
                StepperField(title: "Level", value: .constant(200), range: 10...200)
            }
            
            StepperField(title: "Experience.PerHour", value: $experience, range: 0...100_000_000, step: 100_000, format: { $0.formattedKK })
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding()
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    StepperFieldPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    StepperFieldPreview()
        .preferredColorScheme(.dark)
}
