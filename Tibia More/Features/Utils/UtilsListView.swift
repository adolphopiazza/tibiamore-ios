//
//  UtilsListView.swift
//  Tibia More
//

import SwiftUI

struct UtilsListView: View {
    
    @State private var viewModel = UtilsListViewModel()
    @State private var isChoosingLanguage: Bool = false
    @Binding var navigationPath: NavigationPath
    
    var body: some View {
        NavigationStack(path: $navigationPath) {
            ThemeScreen(title: "TabBar.Utils", isRoot: true) {
                HighscoresPodiumView(state: viewModel.podium, retry: viewModel.loadPodium)
                
                FieldRow {
                    link(to: .worlds) {
                        UtilsPictureTile(title: "TabBar.Worlds", color: .themeBlue, picture: .worldsSkyline) {
                            if let playersOnline = viewModel.playersOnline {
                                Text("Utils.PlayersOnline \(playersOnline.formattedNumber)")
                            }
                        }
                    }
                    
                    link(to: .creatures) {
                        UtilsPictureTile(title: "Creatures", color: .themeGreen, picture: .boostedCreature) {}
                    }
                }
                
                FieldRow {
                    tile(for: .spells, title: "Spells", icon: Image(systemName: .SFImages.wand))
                    tile(for: .guilds, title: "Guilds", icon: Image(systemName: .SFImages.flag))
                }
                
                FieldRow {
                    tile(for: .killStatistics, title: "Kill Statistics", icon: Image(systemName: .SFImages.chartBar))
                    tile(for: .fansites, title: "Fansites", icon: Image(systemName: .SFImages.star))
                }
                
                FieldRow(spacing: 10) {
                    arch(for: .rashid, title: "Rashid", icon: .moneyBag)
                    arch(for: .boostedBoss, title: "Today.BoostedBoss", icon: .utilsBoss)
                    arch(for: .boostedCreature, title: "Today.BoostedCreature", icon: .utilsCreature)
                }
            } actions: {
                ThemeIconButton(title: "About.Language", systemImage: .SFImages.globe) {
                    isChoosingLanguage = true
                }
                
                ThemeIconButton(title: "About", systemImage: .SFImages.infoCircle) {
                    navigationPath.append(NavigationRoutes.Utils.about)
                }
            }
            .task {
                await viewModel.load()
            }
            .refreshable {
                await viewModel.load(isRefreshing: true)
            }
            .languageSheet(isPresented: $isChoosingLanguage)
            .utilsDestinations(navigationPath: $navigationPath)
            .worldsDestinations()
            .charactersDestinations(navigationPath: $navigationPath)
        }
    }
    
    private func tile(for item: UtilsListViewModel.Utils, title: LocalizedStringKey, icon: Image) -> some View {
        link(to: item) {
            UtilsTile(title: title, icon: icon)
        }
    }
    
    private func arch(for item: UtilsListViewModel.Utils, title: LocalizedStringKey, icon: ImageResource) -> some View {
        link(to: item) {
            UtilsArch(title: Text(title), icon: icon)
        }
    }
    
    private func link(to item: UtilsListViewModel.Utils, @ViewBuilder label: () -> some View) -> some View {
        NavigationLink(value: NavigationRoutes.Utils.go(to: item), label: label)
            .buttonStyle(.plain)
    }
    
}

#Preview("Light Mode") {
    UtilsListView(navigationPath: Binding.constant(NavigationPath()))
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    UtilsListView(navigationPath: Binding.constant(NavigationPath()))
        .preferredColorScheme(.dark)
}
