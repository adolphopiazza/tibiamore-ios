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
                case .details(let name, let isFromSearch):
                    CharacterDetailsView(name: name, isFromSearch: isFromSearch, navigationPath: navigationPath)
                }
            }
    }
    
    func worldsDestinations() -> some View {
        self
            .navigationDestination(for: NavigationRoutes.Worlds.self, destination: { route in
                switch route {
                case .details(let world):
                    WorldsDetailsView(world: world)
                }
            })
    }
    
    func utilsDestinations(navigationPath: Binding<NavigationPath>) -> some View {
        self
            .navigationDestination(for: NavigationRoutes.Utils.self) { route in
                switch route {
                case .about:
                    AboutView()
                case .go(let destination):
                    switch destination {
                    case .worlds:
                        WorldsListView()
                    case .rashid:
                        RashidView()
                    case .creatures:
                        CreaturesView()
                    case .fansites:
                        FansitesView()
                    case .guilds:
                        GuildsView()
                    case .spells:
                        SpellsView()
                    case .boostedBoss:
                        BoostedBossView()
                    case .boostedCreature:
                        CreaturesDetailView(navigationPath: navigationPath)
                    case .highscores:
                        HighscoresView()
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
                    CreaturesDetailView(race: race, navigationPath: navigationPath)
                case .browser(let url, let title):
                    if #available(iOS 26.0, *) {
                        BrowserWebView(navigationPath: navigationPath, url: url, title: title)
                    } else {
                        BrowserView(navigationPath: navigationPath, url: url)
                    }
                }
            }
            .navigationDestination(for: NavigationRoutes.Utils.Fansites.self) { route in
                switch route {
                case .details(let model):
                    FansitesDetailView(model: model)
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
                    GuildDetailsView(name: name)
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
    }
    
    func wikiDestinations(navigationPath: Binding<NavigationPath>) -> some View {
        self
            .navigationDestination(for: NavigationRoutes.Wiki.self) { route in
                switch route {
                case .browser(let url, let title):
                    if #available(iOS 26.0, *) {
                        BrowserWebView(navigationPath: navigationPath, url: url, title: title)
                    } else {
                        BrowserView(navigationPath: navigationPath, url: url)
                    }
                }
            }
    }
    
}
