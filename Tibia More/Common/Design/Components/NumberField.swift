//
//  NumberField.swift
//  Tibia More
//

import SwiftUI

/// A whole number that can be typed. The number pad has no Return key, so the field adds a button to close it.
struct NumberField: View {
    
    let title: LocalizedStringKey
    @Binding var value: Int
    let range: ClosedRange<Int>
    /// How the number looks when it isn't being typed.
    var format: (Int) -> String = { $0.formattedNumber }
    var alignment: TextAlignment = .center
    var isFocused: FocusState<Bool>.Binding
    
    @State private var text: String = ""
    @State private var valueBeforeTyping: Int?
    
    var body: some View {
        // The hidden number keeps the height the same while the field is empty.
        Text(verbatim: format(value))
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .frame(maxWidth: .infinity)
            .hidden()
            .overlay(alignment: Alignment(horizontal: .center, vertical: .firstTextBaseline)) {
                textField
            }
            .onChange(of: format(value), initial: true) { // Also changes with the app's language
                // While typing, the text is the user's. It can be too small for the range on the way to a valid number.
                guard !isFocused.wrappedValue else { return }
                text = format(value)
            }
            .onChange(of: text) {
                readText()
            }
            .onChange(of: isFocused.wrappedValue) { _, isFocused in
                // Starts empty, so that a new number replaces the old one, which stays behind it as the prompt.
                valueBeforeTyping = isFocused ? value : nil
                text = isFocused ? "" : format(value)
            }
    }
    
    private var textField: some View {
        TextField(title, text: $text, prompt: Text(verbatim: format(value)))
            .multilineTextAlignment(alignment)
            .minimumScaleFactor(0.5)
            .keyboardType(.asciiCapableNumberPad) // The other one types Arabic digits in some regions
            .focused(isFocused)
            .toolbar {
                if isFocused.wrappedValue {
                    ToolbarItemGroup(placement: .keyboard) {
                        Spacer()
                        
                        Button("App.Done") {
                            isFocused.wrappedValue = false
                        }
                        .appFont(.button)
                    }
                }
            }
    }
    
    private func readText() {
        guard isFocused.wrappedValue else { return }
        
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

private struct NumberFieldPreview: View {
    @State private var gold: Int = 9_950_000
    @FocusState private var isFocused: Bool
    
    var body: some View {
        NumberField(title: "Coins.Have", value: $gold, range: 0...100_000_000, alignment: .leading, isFocused: $isFocused)
            .appFont(.number)
            .foregroundStyle(.themeText)
            .themeCard()
            .padding()
            .frame(maxHeight: .infinity)
            .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    NumberFieldPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NumberFieldPreview()
        .preferredColorScheme(.dark)
}
