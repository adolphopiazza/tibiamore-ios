//
//  OptionCard.swift
//  Tibia More
//

import SwiftUI

/// A small card with a name, a value and a sign that shows what a tap does.
struct OptionCard<Sign: View>: View {
    
    let title: LocalizedStringKey
    let value: String
    @ViewBuilder let sign: Sign
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .appFont(.small)
                .foregroundStyle(.themeSecondaryText)
                .multilineTextAlignment(.leading)
            
            Spacer(minLength: 0)
            
            HStack(spacing: 4) {
                Text(verbatim: value)
                    .appFont(.bodyBold)
                    .foregroundStyle(.themeText)
                
                Spacer(minLength: 0)
                
                sign
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(.themeCard, in: .rect(cornerRadius: 16))
        .contentShape(.rect(cornerRadius: 16))
    }
    
}

/// A card that can be on or off.
struct OptionToggle: View {
    
    let title: LocalizedStringKey
    let value: String
    @Binding var isOn: Bool
    
    var body: some View {
        Button {
            isOn.toggle()
        } label: {
            OptionCard(title: title, value: value) {
                Image(systemName: isOn ? .SFImages.checkmarkCircleFill : .SFImages.circle)
                    .font(.title3)
                    .foregroundStyle(isOn ? .themeOnline : .themeSecondaryText)
            }
        }
        .buttonStyle(.plain)
        .accessibilityRepresentation {
            Toggle(isOn: $isOn) {
                Text(title)
                Text(verbatim: value)
            }
        }
    }
    
}

private struct OptionCardPreview: View {
    @State private var isOn: Bool = true
    
    var body: some View {
        FieldRow(spacing: 8) {
            OptionToggle(title: "Exercise.PrivateDummy", value: "+10%", isOn: $isOn)
            OptionToggle(title: "Training.DoubleEvent", value: "×2", isOn: .constant(false))
            
            OptionCard(title: "Training.Loyalty", value: "10%") {
                Image(systemName: .SFImages.chevronDown)
                    .foregroundStyle(.themeAccent)
            }
        }
        .padding()
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    OptionCardPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    OptionCardPreview()
        .preferredColorScheme(.dark)
}
