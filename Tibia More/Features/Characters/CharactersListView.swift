//
//  CharactersListView.swift
//  Tibia More
//

import SwiftUI

struct CharactersListView: View {
    
    @State private var viewModel = CharactersListViewModel()
    @State private var isClearing: Bool = false
    @State private var isSearching: Bool = false
    @Binding var navigationPath: NavigationPath
    
    var body: some View {
        NavigationStack(path: $navigationPath) {
            ThemeScreen(title: "Characters.ViewTitle", isRoot: true) {
                if let selected = viewModel.selected {
                    CharacterPickerView(characters: viewModel.savedCharacters.list, selectedName: selected.name, select: { name in
                        viewModel.selectedName = name
                    }, add: {
                        isSearching = true
                    })
                    
                    card(for: selected)
                } else {
                    empty
                }
            } actions: {
                if viewModel.selected != nil {
                    ThemeIconButton(title: "Characters.ClearAll", systemImage: .SFImages.trash) {
                        isClearing = true
                    }
                }
                
                ThemeIconButton(title: "Character.Search", systemImage: .SFImages.magnifyingglass) {
                    isSearching = true
                }
            }
            .task {
                await viewModel.load()
            }
            .refreshable {
                await viewModel.load(isRefreshing: true)
            }
            .themeAlert("Characters.Clear",
                        message: "Error.Undone",
                        systemImage: .SFImages.trash,
                        confirmTitle: "Characters.ClearAll",
                        isPresented: $isClearing) {
                viewModel.clear()
            }
            .characterSearchSheet(isPresented: $isSearching, navigationPath: $navigationPath)
            .charactersDestinations(navigationPath: $navigationPath)
        }
    }
    
    @ViewBuilder
    private func card(for character: CharacterEntry) -> some View {
        if character.isMissing {
            MissingCharacterView(name: character.name) {
                viewModel.remove(name: character.name)
            }
        } else {
            TodayCard(state: character.state, retry: {
                await viewModel.savedCharacters.loadCharacter(name: character.name)
            }) { model in
                CharacterCardView(character: model) {
                    facts(of: model.character)
                    
                    NavigationLink("Characters.View", value: NavigationRoutes.Characters.details(of: character.name))
                        .buttonStyle(ThemePrimaryButtonStyle())
                }
            }
        }
    }
    
    private func facts(of character: CharacterInfoModel) -> some View {
        VStack(spacing: 8) {
            FieldRow(spacing: 8) {
                InfoTile(title: "World", value: character.world.map { Text(verbatim: $0) } ?? Text("World.NoFound"), systemImage: .SFImages.globe)
                InfoTile(title: "Account", value: Text((character.accountStatus ?? "Account.Status.NoFound").localized), systemImage: .SFImages.crown)
            }
            
            FieldRow(spacing: 8) {
                InfoTile(title: "Sex", value: Text((character.sex ?? "Sex.NoFound").localized), systemImage: .SFImages.person)
                InfoTile(title: "Last.Seen", value: character.lastLoginText, systemImage: .SFImages.clock)
            }
        }
    }
    
    private var empty: some View {
        VStack(spacing: 12) {
            ShieldShape()
                .stroke(.themeSecondaryText, style: StrokeStyle(lineWidth: 2.5, dash: [7, 6]))
                .frame(width: 96, height: 96 * ShieldShape.ratio)
                .overlay {
                    Image(systemName: .SFImages.person2)
                        .font(.largeTitle)
                        .dynamicTypeSize(.large)
                        .foregroundStyle(.themeAccent)
                }
                .accessibilityHidden(true)
            
            Text("Characters.NoFound")
                .appFont(.sectionTitle)
            
            Text("Today.NoCharacters")
                .appFont(.body)
                .foregroundStyle(.themeSecondaryText)
            
            Button("Character.Search") {
                isSearching = true
            }
            .buttonStyle(ThemePrimaryButtonStyle())
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .themeCard(padding: 20)
    }
    
}

#Preview("Light Mode") {
    CharactersListView(navigationPath: Binding.constant(NavigationPath()))
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    CharactersListView(navigationPath: Binding.constant(NavigationPath()))
        .preferredColorScheme(.dark)
}
