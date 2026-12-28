//
//  CalculatorTileView.swift
//  Tibia More
//

import SwiftUI

struct CalculatorTileView: View {
    
    let calculator: Calculator
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            picture
                .frame(maxWidth: .infinity, minHeight: 58, alignment: .bottomTrailing)
                .accessibilityHidden(true)
            
            Spacer(minLength: 0)
            
            VStack(alignment: .leading, spacing: 0) {
                Text(calculator.title.localized)
                    .appFont(.tileTitle)
                
                Text(calculator.description.localized)
                    .appFont(.small)
            }
            .multilineTextAlignment(.leading)
        }
        .foregroundStyle(.themeCream)
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(calculator.color, in: .rect(cornerRadius: 20))
        .contentShape(.rect(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }
    
    @ViewBuilder private var picture: some View {
        switch calculator {
        case .coins:
            CoinPiles()
        case .exercise:
            Image(.trainingDummy)
                .resizable()
                .scaledToFit()
                .frame(height: 58)
        case .party:
            partyShields
        case .offline:
            Image(.sleepingBed)
                .resizable()
                .scaledToFit()
                .frame(height: 58)
        case .experience:
            Image(.levelStairs)
                .resizable()
                .scaledToFit()
                .frame(height: 56)
        }
    }
    
    private var partyShields: some View {
        HStack(alignment: .bottom, spacing: -5) {
            VocationShield(vocation: .druid, width: 38)
            VocationShield(vocation: .knight, width: 46)
                .zIndex(1)
            VocationShield(vocation: .paladin, width: 38)
        }
    }
    
}

private struct CalculatorTilePreview: View {
    var body: some View {
        LazyVGrid(columns: [GridItem(spacing: 12), GridItem()], spacing: 12) {
            ForEach(Calculator.allCases, id: \.self) { calculator in
                CalculatorTileView(calculator: calculator)
            }
        }
        .padding()
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    CalculatorTilePreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    CalculatorTilePreview()
        .preferredColorScheme(.dark)
}
