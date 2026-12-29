//
//  WorldsListView.swift
//  Tibia More
//

import SwiftUI

struct WorldsListView: View {
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var viewModel = WorldsListViewModel()
    
    private var columns: [GridItem] {
        if horizontalSizeClass == .regular { // As many as fit on iPad
            return [GridItem(.adaptive(minimum: dynamicTypeSize.isAccessibilitySize ? 420 : 280), spacing: 12)]
        }
        
        return Array(repeating: GridItem(spacing: 12), count: dynamicTypeSize.isAccessibilitySize ? 1 : 2)
    }
    
    var body: some View {
        ThemeScreen(title: "TabBar.Worlds", isWide: true) {
            TodayCard(state: viewModel.worlds, retry: viewModel.load) { worlds in
                SearchField(title: "Worlds.Search", text: $viewModel.searchText)
                
                if !viewModel.isSearching {
                    WorldsSummaryView(worlds: worlds)
                }
                
                list(of: worlds.worlds(matching: viewModel.searchText))
            }
        }
        .task {
            await viewModel.load()
        }
        .refreshable {
            await viewModel.load(isRefreshing: true)
        }
    }
    
    @ViewBuilder
    private func list(of worlds: [WorldModel]) -> some View {
        if worlds.isEmpty {
            ContentUnavailableView {
                Label("World.NoFound", systemImage: .SFImages.globe)
                    .appFont(.sectionTitle)
            } description: {
                Text("World.ErrorDescription")
                    .appFont(.body)
                    .foregroundStyle(.themeSecondaryText)
            }
        } else {
            VStack(spacing: 9) {
                HStack(alignment: .firstTextBaseline) {
                    SectionTitle(viewModel.isSearching ? "TabBar.Worlds" : "Worlds.All")
                    
                    Text(verbatim: String(worlds.count))
                        .appFont(.body)
                        .foregroundStyle(.themeSecondaryText)
                }
                .padding(.horizontal, 4)
                
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(worlds, id: \.name) { world in
                        NavigationLink(value: NavigationRoutes.Worlds.details(of: world.name)) {
                            WorldTileView(world: world)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
    
}

#Preview("Light Mode") {
    NavigationStack {
        WorldsListView()
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        WorldsListView()
    }
    .preferredColorScheme(.dark)
}
