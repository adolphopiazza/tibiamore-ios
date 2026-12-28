//
//  CharacterDetailsView.swift
//  Tibia More
//

import SwiftUI

struct CharacterDetailsView: View {
    
    let isFromSearch: Bool
    @Binding var navigationPath: NavigationPath
    
    @State private var viewModel: CharacterDetailsViewModel
    @State private var isRemoving: Bool = false
    
    init(name: String, isFromSearch: Bool = false, navigationPath: Binding<NavigationPath>) {
        self.isFromSearch = isFromSearch
        self._navigationPath = navigationPath
        self._viewModel = State(initialValue: CharacterDetailsViewModel(name: name))
    }
    
    var body: some View {
        ThemeScreen(title: "Character.Detail.ViewTitle") {
            if viewModel.character.isMissing {
                MissingCharacterView(name: viewModel.character.name, remove: viewModel.savedName == nil ? nil : remove)
            } else {
                TodayCard(state: viewModel.character.state, retry: viewModel.load) { character in
                    VStack(spacing: 20) {
                        card(for: character)
                        CharacterInformationView(character: character.character)
                        CharacterAchievementsView(points: character.character.achievementPoints ?? 0,
                                                  achievements: character.achievements ?? [])
                        CharacterDeathsView(deaths: character.deaths ?? [])
                        CharacterAccountView(status: character.character.accountStatus, account: character.accountInformation)
                        CharacterOthersView(characters: character.otherCharacters ?? [], currentName: character.character.name)
                    }
                }
            }
        }
        .task {
            await viewModel.load()
        }
        .refreshable {
            await viewModel.load(isRefreshing: true)
        }
        .toolbar {
            if viewModel.savedName != nil {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Character.Remove", systemImage: .SFImages.trash) {
                        isRemoving = true
                    }
                }
            }
        }
        .themeAlert("Character.Detail.Remove",
                    message: "Error.Undone",
                    systemImage: .SFImages.trash,
                    confirmTitle: "App.Remove",
                    isPresented: $isRemoving,
                    confirm: remove)
    }
    
    private func card(for character: CharacterModel) -> some View {
        CharacterCardView(character: character) {
            if let comment = character.character.comment?.trimmingCharacters(in: .whitespacesAndNewlines), !comment.isEmpty {
                Text(verbatim: comment)
                    .appFont(.body)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(.themeTile, in: .rect(cornerRadius: 14))
                    .accessibilityElement()
                    .accessibilityLabel("Comment")
                    .accessibilityValue(Text(verbatim: comment))
            }
            
            if viewModel.savedName == nil {
                Button("Save.List", action: save)
                    .buttonStyle(ThemePrimaryButtonStyle())
            }
        }
    }
    
    private func save() {
        viewModel.save()
        
        if isFromSearch {
            goBack()
        }
    }
    
    private func remove() {
        viewModel.remove()
        goBack()
    }
    
    private func goBack() {
        if !navigationPath.isEmpty {
            navigationPath.removeLast()
        }
    }
    
}

#Preview("Light Mode") {
    NavigationStack {
        CharacterDetailsView(name: "Kharsek", navigationPath: Binding.constant(NavigationPath()))
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        CharacterDetailsView(name: "Kharsek", navigationPath: Binding.constant(NavigationPath()))
    }
    .preferredColorScheme(.dark)
}
