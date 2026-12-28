//
//  NavigationDestinations.swift
//  Tibia More
//

import SwiftUI

/// The screens that each group of routes opens. A tab's root view adds the groups that its screens need,
/// so the same screen can open in more than one tab.
extension View {
    
    func newsDestinations(navigationPath: Binding<NavigationPath>) -> some View {
        self
            .navigationDestination(for: NavigationRoutes.News.self) { route in
                switch route {
                case .all:
                    NewsListView()
                case .details(let id):
                    NewsDetailsView(newsID: id, navigationPath: navigationPath)
                case .browser(let url, let title):
                    if #available(iOS 26.0, *) {
                        BrowserWebView(navigationPath: navigationPath, url: url, title: title)
                    } else {
                        BrowserView(navigationPath: navigationPath, url: url)
                    }
                }
            }
    }
    
    func charactersDestinations(navigationPath: Binding<NavigationPath>) -> some View {
        self
            .navigationDestination(for: NavigationRoutes.Characters.self) { route in
                switch route {
                case .search:
                    CharactersSearchView(navigationPath: navigationPath)
                case .detailsFromSearch(let model):
                    CharacterSearchDetailsView(navigationPath: navigationPath,
                                               viewModel: CharacterSearchDetailsViewModel(model: model))
                case .details(let model):
                    CharacterSearchDetailsView(navigationPath: navigationPath,
                                               viewModel: CharacterSearchDetailsViewModel(model: model, isFromSearch: false))
                }
            }
    }
    
    func worldsDestinations(navigationPath: Binding<NavigationPath>) -> some View {
        self
            .navigationDestination(for: NavigationRoutes.Worlds.self, destination: { route in
                switch route {
                case .details(let world):
                    WorldsDetailsView(viewModel: WorldsDetailsViewModel(world: world), 
                                      navigationPath: navigationPath)
                case .characterDetails(let model):
                    CharacterSearchDetailsView(navigationPath: navigationPath,
                                               viewModel: CharacterSearchDetailsViewModel(model: model,
                                                                                          isFromWorlds: true))
                }
            })
    }
    
    func utilsDestinations(navigationPath: Binding<NavigationPath>) -> some View {
        self
            .navigationDestination(for: NavigationRoutes.Utils.self) { route in
                switch route {
                case .about:
                    AboutView(navigationPath: navigationPath)
                case .go(let destination):
                    switch destination {
                    case .worlds:
                        WorldsListView(navigationPath: navigationPath)
                    case .rashid:
                        RashidView(navigationPath: navigationPath)
                    case .creatures:
                        CreaturesView(navigationPath: navigationPath)
                    case .fansites:
                        FansitesView(navigationPath: navigationPath)
                    case .guilds:
                        GuildsView(navigationPath: navigationPath)
                    case .spells:
                        SpellsView()
                    case .boostedBoss:
                        BoostedBossView()
                    case .boostedCreature:
                        BoostedCreatureView()
                    case .highscores:
                        HighscoresView(navigationPath: navigationPath)
                    case .killStatistics:
                        KillStatisticsView()
                    }
                }
            }
            .navigationDestination(for: NavigationRoutes.Utils.Rashid.self, destination: { route in
                switch route {
                case .items:
                    RashidItemsView()
                }
            })
            .navigationDestination(for: NavigationRoutes.Utils.Creatures.self) { route in
                switch route {
                case .details(let race):
                    CreaturesDetailView(viewModel: CreaturesDetailViewModel(creatureRace: race))
                }
            }
            .navigationDestination(for: NavigationRoutes.Utils.Fansites.self) { route in
                switch route {
                case .details(let model):
                    FansitesDetailView(navigationPath: navigationPath, model: model)
                case .browser(let url, let name):
                    if #available(iOS 26.0, *) {
                        BrowserWebView(navigationPath: navigationPath, url: url, title: name)
                    } else {
                        BrowserView(navigationPath: navigationPath, url: url)
                    }
                }
            }
            .navigationDestination(for: NavigationRoutes.Utils.Guilds.self) { route in
                switch route {
                case .details(let name):
                    GuildDetailsView(viewModel: GuildDetailsViewModel(name: name))
                }
            }
            .navigationDestination(for: NavigationRoutes.Utils.About.self) { route in
                switch route {
                case .browser(let url, let title):
                    if #available(iOS 26.0, *) {
                        BrowserWebView(navigationPath: navigationPath, url: url, title: title)
                    } else {
                        BrowserView(navigationPath: navigationPath, url: url)
                    }
                }
            }
            .navigationDestination(for: NavigationRoutes.Utils.Highscores.self) { route in
                switch route {
                case .characterDetails(let model):
                    CharacterSearchDetailsView(navigationPath: navigationPath, viewModel: CharacterSearchDetailsViewModel(model: model, isFromHighscores: true))
                }
            }
    }
    
}
