//
//  CharacterSearchSheetView.swift
//  Tibia More
//

import SwiftUI

extension View {
    
    /// Searches in a bottom sheet, and opens the character that was found.
    func characterSearchSheet(isPresented: Binding<Bool>, navigationPath: Binding<NavigationPath>) -> some View {
        sheet(isPresented: isPresented) {
            CharacterSearchSheetView { name in
                guard isPresented.wrappedValue else { return } // The player closed it just before the answer
                isPresented.wrappedValue = false
                navigationPath.wrappedValue.append(NavigationRoutes.Characters.details(of: name, isFromSearch: true))
            }
        }
    }
    
}

struct CharacterSearchSheetView: View {
    
    let open: (String) -> Void
    
    @State private var viewModel = CharacterSearchSheetViewModel()
    @State private var search: Task<Void, Never>?
    @FocusState private var isFocused: Bool
    
    var body: some View {
        ThemeSheet(title: "Character.Search.Find") {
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
            isFocused = true
        }
        .onDisappear {
            search?.cancel()
        }
    }
    
    private func find() {
        guard !viewModel.isLoading else { return }
        
        search = Task {
            // The player may have closed the sheet in the meantime
            let name = await viewModel.search()
            guard !Task.isCancelled else { return }
            
            guard let name else {
                if let error = viewModel.error {
                    AccessibilityNotification.Announcement(String(localized: error)).post()
                }
                return
            }
            
            open(name)
        }
    }
    
}

private struct CharacterSearchSheetPreview: View {
    var body: some View {
        Color.themeBackground
            .sheet(isPresented: .constant(true)) {
                CharacterSearchSheetView { _ in }
            }
    }
}

#Preview("Light Mode") {
    CharacterSearchSheetPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    CharacterSearchSheetPreview()
        .preferredColorScheme(.dark)
}
