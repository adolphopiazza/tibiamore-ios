//
//  WikiView.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 19/02/24.
//

import SwiftUI

struct WikiView: View {
    
    @Environment(\.scenePhase) private var scenePhase
    @State private var viewModel = WikiViewModel()
    @Binding var navigationPath: NavigationPath
    
    var body: some View {
        NavigationStack(path: $navigationPath) {
            ThemeScreen(title: "TabBar.Wiki", isRoot: true) {
                SearchField(title: "Wiki.Search", text: $viewModel.searchTerm)
                
                if viewModel.currentSearch.text.isEmpty {
                    VStack(spacing: 20) {
                        if !viewModel.recentPages.isEmpty {
                            recentPages
                        }
                        
                        ThemeSection("Wiki.Library") {
                            WikiLibraryView()
                        }
                        
                        ThemeSection("Wiki.Today") {
                            today
                        }
                    }
                    .padding(.top, 4)
                } else {
                    TodayCard(state: viewModel.results, retry: viewModel.load) { pages in
                        WikiResultsView(pages: pages) { page in
                            viewModel.saveRecentPage(page)
                            navigationPath.append(NavigationRoutes.Wiki.page(page))
                        }
                    }
                }
            }
            .task(id: viewModel.currentSearch) {
                await viewModel.search()
            }
            .task(id: scenePhase) {
                // Also when the player comes back to the app, maybe on another day
                guard scenePhase == .active else { return }
                await viewModel.loadToday()
            }
            .wikiDestinations(navigationPath: $navigationPath)
        }
    }
    
    private var recentPages: some View {
        VStack(spacing: 4) {
            HStack(alignment: .firstTextBaseline) {
                SectionTitle("Wiki.Recent")
                
                Button {
                    viewModel.clearRecentPages()
                } label: {
                    Text("Wiki.ClearRecent")
                        .appFont(.bodyBold)
                        .foregroundStyle(.themeAccent)
                        .frame(minHeight: 44)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .padding(.vertical, -8)
            }
            .padding(.horizontal, 4)
            
            ScrollView(.horizontal) {
                HStack(spacing: 8) {
                    ForEach(viewModel.recentPages, id: \.self) { page in
                        NavigationLink(value: NavigationRoutes.Wiki.page(page)) {
                            recentPage(page)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
            }
            .scrollIndicators(.hidden)
            .padding(.horizontal, -16) // Scrolls to the edges of the screen
        }
    }
    
    private func recentPage(_ page: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: .SFImages.clock)
                .foregroundStyle(.themeAccent)
                .accessibilityHidden(true)
            
            Text(verbatim: page)
                .lineLimit(1)
        }
        .appFont(.bodyBold)
        .padding(.horizontal, 14)
        .frame(minHeight: 44)
        .background(.themeCard, in: .capsule)
        .contentShape(.capsule)
    }
    
    private var today: some View {
        FieldRow(spacing: 10) {
            NavigationLink(value: NavigationRoutes.Wiki.page("Rashid")) {
                UtilsArch(title: Text(verbatim: "Rashid"), icon: .moneyBag)
            }
            
            monster(viewModel.boss, title: "Today.BoostedBoss", icon: .utilsBoss)
            monster(viewModel.creature, title: "Today.BoostedCreature", icon: .utilsCreature)
        }
        .buttonStyle(.plain)
    }
    
    /// Until the name loads, it says only what it is, and doesn't open anything.
    private func monster(_ name: String?, title: LocalizedStringKey, icon: ImageResource) -> some View {
        NavigationLink(value: name.map(NavigationRoutes.Wiki.page)) {
            if let name {
                UtilsArch(title: Text(verbatim: name), icon: icon)
                    .keepsWordsWhole(in: name)
            } else {
                UtilsArch(title: Text(title), icon: icon)
            }
        }
        .disabled(name == nil)
        .accessibilityHint(name == nil ? Text(verbatim: "") : Text(title))
    }
    
}

#Preview("Light Mode") {
    WikiView(navigationPath: Binding.constant(NavigationPath()))
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    WikiView(navigationPath: Binding.constant(NavigationPath()))
        .preferredColorScheme(.dark)
}
