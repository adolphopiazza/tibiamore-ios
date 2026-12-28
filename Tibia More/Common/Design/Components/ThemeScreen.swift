//
//  ThemeScreen.swift
//  Tibia More
//

import SwiftUI

/// A scrolling screen in the app's colours. Its title uses the app's font, which the system's own titles can't.
struct ThemeScreen<Content: View>: View {
    
    let title: LocalizedStringKey
    /// The first screen of a tab has a large title and no navigation bar.
    var isRoot: Bool = false
    @ViewBuilder let content: Content
    
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                if isRoot {
                    Text(title)
                        .appFont(.screenTitle)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 4)
                        .accessibilityAddTraits(.isHeader)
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

private struct ThemeScreenPreview: View {
    var body: some View {
        TabView {
            ThemeScreen(title: "TabBar.Calculators", isRoot: true) {
                Text("News.Ticker")
                    .themeCard()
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
