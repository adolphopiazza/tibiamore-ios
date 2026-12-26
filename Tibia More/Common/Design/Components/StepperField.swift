//
//  StepperField.swift
//  Tibia More
//

import SwiftUI

/// A number that can be typed, or changed with the minus and plus buttons. Holding a button repeats it.
/// The number pad has no Return key, so the screen must offer a way to close it, such as `scrollDismissesKeyboard`.
struct StepperField: View {
    
    let title: LocalizedStringKey
    @Binding var value: Int
    let range: ClosedRange<Int>
    var step: Int = 1
    
    @State private var text: String = ""
    @State private var valueBeforeTyping: Int?
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(spacing: 2) {
            Text(title)
                .appFont(.small)
                .foregroundStyle(.themeSecondaryText)
                .multilineTextAlignment(.center)
                .accessibilityHidden(true)
            
            HStack(spacing: 4) {
                button("Stepper.Less", systemImage: .SFImages.minus, change: -step)
                    .disabled(value <= range.lowerBound)
                
                // The hidden number keeps the height the same while the field is empty.
                Text(verbatim: formattedValue)
                    .appFont(.cardTitle)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .frame(maxWidth: .infinity)
                    .hidden()
                    .overlay {
                        textField
                    }
                
                button("Stepper.More", systemImage: .SFImages.plus, change: step)
                    .disabled(value >= range.upperBound)
            }
        }
        .padding(8)
        .background(.themeCard, in: .rect(cornerRadius: 18))
        .accessibilityElement(children: .contain)
        .accessibilityLabel(title)
        .onChange(of: value, initial: true) {
            // While typing, the text is the user's. It can be too small for the range on the way to a valid number.
            guard !isFocused else { return }
            text = formattedValue
        }
        .onChange(of: text) {
            readText()
        }
        .onChange(of: isFocused) {
            // Starts empty, so that a new number replaces the old one, which stays behind it as the prompt.
            valueBeforeTyping = isFocused ? value : nil
            text = isFocused ? "" : formattedValue
        }
    }
    
    private var textField: some View {
        TextField(title, text: $text, prompt: Text(verbatim: formattedValue))
            .appFont(.cardTitle)
            .foregroundStyle(.themeText)
            .multilineTextAlignment(.center)
            .minimumScaleFactor(0.5)
            .keyboardType(.numberPad)
            .focused($isFocused)
    }
    
    /// Short numbers such as levels have no separators, as in the game.
    private var formattedValue: String {
        value.formatted(.number.grouping(value < 10_000 ? .never : .automatic))
    }
    
    private func button(_ title: LocalizedStringKey, systemImage: String, change: Int) -> some View {
        Button {
            isFocused = false
            value = min(max(value + change, range.lowerBound), range.upperBound)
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
        .accessibilityValue(Text(verbatim: formattedValue))
    }
    
    private func readText() {
        guard isFocused else { return }
        
        let digits = text.filter(\.isWholeNumber)
        
        guard let number = Int(digits) else {
            value = valueBeforeTyping ?? value
            text = ""
            return
        }
        
        if number > range.upperBound {
            value = range.upperBound
            text = String(range.upperBound)
        } else {
            value = max(number, range.lowerBound)
            text = digits
        }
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
            
            StepperField(title: "Level", value: $experience, range: 0...100_000_000, step: 100_000)
        }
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
