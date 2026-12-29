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
    /// For grids, which can use the whole iPad. Other content would be hard to read that wide.
    var isWide: Bool = false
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
            .frame(maxWidth: isWide ? .wideContent : .content)
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
        .foregroundStyle(.themeText)
        .background {
            Color.themeBackground
                .ignoresSafeArea() // Also behind the keyboard
        }
        .navigationTitle(Text(title, bundle: .app)) // With only the key, the back button of the next screen keeps the old language
        .navigationBarTitleDisplayMode(.inline)
        .hidesBackButtonTitle()
        .toolbar {
            if !isRoot {
                ToolbarItem(placement: .principal) {
                    Text(title)
                        .appFont(.sectionTitle)
                        .foregroundStyle(.themeText)
                        .dynamicTypeSize(...DynamicTypeSize.xxxLarge) // Larger ones don't fit the bar
                        .accessibilityAddTraits(.isHeader)
                }
            }
        }
        .modifier(RootNavigationBarModifier(isRoot: isRoot))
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
    
    init(title: LocalizedStringKey, isRoot: Bool = false, isWide: Bool = false, @ViewBuilder content: () -> Content) {
        self.init(title: title, isRoot: isRoot, isWide: isWide, content: content, actions: { EmptyView() })
    }
    
}

/// The most that the content of a screen grows, for iPad.
extension CGFloat {
    
    static let content: CGFloat = 640
    static let wideContent: CGFloat = 1000
    
}

/// The first screen of a tab has its own large title, so it needs no navigation bar.
struct RootNavigationBarModifier: ViewModifier {
    
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    
    var isRoot: Bool = true
    
    func body(content: Content) -> some View {
        if isRoot {
            content
                // iPad keeps the bar, but empty. Without it, the screen moves under the tab bar when the player comes back to it.
                .toolbar(horizontalSizeClass == .regular ? .visible : .hidden, for: .navigationBar)
                .toolbarBackground(.hidden, for: .navigationBar)
                .modifier(RemovedTitleModifier())
        } else {
            content
        }
    }
    
    private struct RemovedTitleModifier: ViewModifier {
        
        func body(content: Content) -> some View {
            if #available(iOS 18, *) {
                content.toolbar(removing: .title)
            } else {
                content.navigationTitle(Text(verbatim: ""))
            }
        }
        
    }
    
}

/// Before iOS 26, the back button shows the name of the previous screen, which leaves less space for the title.
private struct HiddenBackButtonTitleModifier: ViewModifier {
    
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    
    func body(content: Content) -> some View {
        if #available(iOS 26, *) {
            content // Already only an arrow. The role would also move the title to the side
        } else {
            // On iPad, the title would have to fit between the arrow and the tab bar
            content.toolbarRole(horizontalSizeClass == .regular ? .automatic : .editor)
        }
    }
    
}

extension View {
    
    func hidesBackButtonTitle() -> some View {
        modifier(HiddenBackButtonTitleModifier())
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
