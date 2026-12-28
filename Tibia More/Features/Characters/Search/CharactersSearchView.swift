//
//  CharactersSearchView.swift
//  Tibia More
//

import SwiftUI

struct CharactersSearchView: View {
    
    @State private var viewModel = CharactersSearchViewModel()
    @State private var search: Task<Void, Never>?
    @FocusState private var isFocused: Bool
    @Binding var navigationPath: NavigationPath
    
    var body: some View {
        ThemeScreen(title: "Character.Search.Find") {
            VStack(spacing: 16) {
                TextField("Character.Search.Name",
                          text: $viewModel.characterName,
                          prompt: Text("Character.Search.Name").foregroundStyle(.themeSecondaryText))
                    .appFont(.button)
                    .multilineTextAlignment(.center)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.words)
                    .submitLabel(.search)
                    .focused($isFocused)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .frame(minHeight: 50)
                    .background(.themeTile, in: .rect(cornerRadius: 16))
                    .onSubmit(find)
                
                Button(action: find) {
                    Text("exiva \"\(viewModel.trimmedName)\"")
                        .opacity(viewModel.isLoading ? 0 : 1)
                        .overlay {
                            if viewModel.isLoading {
                                ProgressView()
                                    .tint(.themeCream)
                            }
                        }
                }
                .buttonStyle(ThemePrimaryButtonStyle())
                .disabled(viewModel.trimmedName.isEmpty || viewModel.isLoading)
                
                if let error = viewModel.error {
                    Label { Text(error) } icon: { Image(systemName: .SFImages.exclamationmarkTriangle) }
                        .appFont(.body)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .themeCard()
        }
        .onAppear {
            isFocused = viewModel.characterName.isEmpty
        }
        .onDisappear {
            search?.cancel()
        }
    }
    
    private func find() {
        guard !viewModel.isLoading else { return }
        
        search = Task {
            // The player may have left the screen in the meantime
            let name = await viewModel.search()
            guard !Task.isCancelled else { return }
            
            guard let name else {
                if let error = viewModel.error {
                    AccessibilityNotification.Announcement(String(localized: error)).post()
                }
                return
            }
            
            navigationPath.append(NavigationRoutes.Characters.details(of: name, isFromSearch: true))
        }
    }
    
}

#Preview("Light Mode") {
    NavigationStack {
        CharactersSearchView(navigationPath: Binding.constant(NavigationPath()))
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        CharactersSearchView(navigationPath: Binding.constant(NavigationPath()))
    }
    .preferredColorScheme(.dark)
}
