//
//  ThemeScreen.swift
//  Tibia More
//

import SwiftUI

/// A scrolling screen in the app's colours. Its title uses the app's font, which the system's own titles can't.
struct ThemeScreen<Content: View, Actions: View>: View {
    
    let title: LocalizedStringKey
    /// The first screen of a tab has a large title and no navigation bar.
    var isRoot: Bool = false
    @ViewBuilder let content: Content
    /// Buttons beside the large title. Other screens use the toolbar.
    @ViewBuilder let actions: Actions
    
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                if isRoot {
                    HStack(spacing: 8) {
                        Text(title)
                            .appFont(.screenTitle)
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .accessibilityAddTraits(.isHeader)
                        
                        actions
                    }
                    .padding(.horizontal, 4)
                }
                
                content
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .frame(maxWidth: 640) // For iPad
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
        .foregroundStyle(.themeText)
        .background {
            Color.themeBackground
                .ignoresSafeArea() // Also behind the keyboard
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(isRoot ? .hidden : .automatic, for: .navigationBar)
        .hidesBackButtonTitle()
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(title)
                    .appFont(.sectionTitle)
                    .foregroundStyle(.themeText)
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge) // Larger ones don't fit the bar
                    .accessibilityAddTraits(.isHeader)
            }
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            if isRoot {
                // Without a navigation bar, the content would scroll behind the clock.
                Color.clear
                    .frame(height: 0)
                    .background(.themeBackground)
            }
        }
    }
    
}

extension ThemeScreen where Actions == EmptyView {
    
    init(title: LocalizedStringKey, isRoot: Bool = false, @ViewBuilder content: () -> Content) {
        self.init(title: title, isRoot: isRoot, content: content, actions: { EmptyView() })
    }
    
}

extension View {
    
    /// Before iOS 26, the back button shows the name of the previous screen, which stays in the old language after a change.
    @ViewBuilder
    func hidesBackButtonTitle() -> some View {
        if #available(iOS 26, *) {
            self // Already only an arrow. The role would also move the title to the side
        } else {
            toolbarRole(.editor)
        }
    }
    
}

/// A round button with only an icon, for `ThemeScreen`'s actions.
struct ThemeIconButton: View {
    
    let title: LocalizedStringKey
    let systemImage: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .labelStyle(.iconOnly)
                .font(.body.weight(.medium))
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .foregroundStyle(.themeAccent)
                .frame(width: 44, height: 44)
                .background(.themeCard, in: .circle)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
    }
    
}

private struct ThemeScreenPreview: View {
    var body: some View {
        TabView {
            ThemeScreen(title: "TabBar.Calculators", isRoot: true) {
                Text("News.Ticker")
                    .themeCard()
            } actions: {
                ThemeIconButton(title: "Character.Search", systemImage: .SFImages.magnifyingglass) {}
            }
            
            NavigationStack {
                ThemeScreen(title: "Calculators.Experience") {
                    Text("News.Ticker")
                        .themeCard()
                }
            }
        }
        .tabViewStyle(.page)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    ThemeScreenPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    ThemeScreenPreview()
        .preferredColorScheme(.dark)
}
