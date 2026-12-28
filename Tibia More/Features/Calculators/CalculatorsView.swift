//
//  CalculatorsView.swift
//  Tibia More
//

import SwiftUI

struct CalculatorsView: View {
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Binding var navigationPath: NavigationPath
    
    private var columns: [GridItem] {
        Array(repeating: GridItem(spacing: 12), count: dynamicTypeSize.isAccessibilitySize ? 1 : 2)
    }
    
    var body: some View {
        NavigationStack(path: $navigationPath) {
            ThemeScreen(title: "TabBar.Calculators", isRoot: true) {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(Calculator.allCases, id: \.self) { calculator in
                        NavigationLink(value: NavigationRoutes.Calculators.go(to: calculator)) {
                            CalculatorTileView(calculator: calculator)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .navigationDestination(for: NavigationRoutes.Calculators.self) { route in
                switch route {
                case .go(let calculator):
                    switch calculator {
                    case .coins:
                        CoinsCalculatorView()
                    case .experience:
                        ExperienceCalculatorView()
                    }
                }
            }
        }
    }
    
}

#Preview("Light Mode") {
    CalculatorsView(navigationPath: Binding.constant(NavigationPath()))
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    CalculatorsView(navigationPath: Binding.constant(NavigationPath()))
        .preferredColorScheme(.dark)
}
