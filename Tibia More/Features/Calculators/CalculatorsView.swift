//
//  CalculatorsView.swift
//  Tibia More
//

import SwiftUI

struct CalculatorsView: View {
    
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Binding var navigationPath: NavigationPath
    @State private var viewModel = CalculatorsViewModel()
    
    private var columns: [GridItem] {
        Array(repeating: GridItem(spacing: 12), count: dynamicTypeSize.isAccessibilitySize ? 1 : 2)
    }
    
    var body: some View {
        NavigationStack(path: $navigationPath) {
            ThemeScreen(title: "TabBar.Calculators", isRoot: true) {
                link(to: .exercise) {
                    ExerciseBannerView()
                }
                
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(Calculator.allCases.filter { $0 != .exercise }, id: \.self) { calculator in
                        link(to: calculator) {
                            CalculatorTileView(calculator: calculator)
                        }
                    }
                }
                
                sharingCard
            }
            .task(id: scenePhase) {
                // Also when the player comes back to the app, maybe with a higher level
                guard scenePhase == .active else { return }
                await viewModel.loadCharacter()
            }
            .navigationDestination(for: NavigationRoutes.Calculators.self) { route in
                switch route {
                case .go(let calculator):
                    switch calculator {
                    case .exercise:
                        ExerciseCalculatorView(vocation: viewModel.character?.vocation)
                    case .coins:
                        CoinsCalculatorView()
                    case .party:
                        PartyHuntView()
                    case .experience:
                        ExperienceCalculatorView(level: viewModel.character?.level)
                    case .offline:
                        OfflineCalculatorView(vocation: viewModel.character?.vocation)
                    }
                }
            }
        }
    }
    
    /// With more than one character it always shows, so that the player can pick another one if this one can't be loaded.
    @ViewBuilder
    private var sharingCard: some View {
        if viewModel.character != nil || viewModel.names.count > 1 {
            VStack(spacing: 12) {
                if let character = viewModel.character {
                    link(to: .experience) {
                        CharacterSharingView(character: character)
                    }
                } else if viewModel.hasError {
                    Text("Calculators.CharacterError \(viewModel.selectedName ?? "")")
                        .appFont(.body)
                        .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    ProgressView()
                        .frame(maxWidth: .infinity, minHeight: 50)
                }
                
                if viewModel.names.count > 1 {
                    Divider()
                    
                    CharacterMenu(names: viewModel.names, selectedName: viewModel.selectedName) { name in
                        Task { await viewModel.select(name: name) }
                    }
                }
            }
            .themeCard(padding: 14)
        }
    }
    
    private func link(to calculator: Calculator, @ViewBuilder label: () -> some View) -> some View {
        NavigationLink(value: NavigationRoutes.Calculators.go(to: calculator), label: label)
            .buttonStyle(.plain)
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
