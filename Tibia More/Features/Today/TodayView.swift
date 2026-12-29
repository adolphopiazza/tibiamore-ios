//
//  TodayView.swift
//  Tibia More
//

import SwiftUI

/// It doesn't use `ThemeScreen`, because the castle goes behind the clock.
struct TodayView: View {
    
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Binding var navigationPath: NavigationPath
    let showCharacters: () -> Void
    
    @State private var viewModel = TodayViewModel()
    @State private var isSearching: Bool = false
    @State private var headerHeight: CGFloat = 112
    /// Where the header is on the screen, to know what is behind the clock.
    @State private var headerTop: CGFloat = .infinity
    
    private let sceneryOverlap: CGFloat = 46 // The first card covers the bottom of the hills
    
    init(navigationPath: Binding<NavigationPath>, showCharacters: @escaping () -> Void) {
        self._navigationPath = navigationPath
        self.showCharacters = showCharacters
        /// https://www.hackingwithswift.com/forums/swiftui/alert-button-color-conforming-to-accentcolor/7193/7198
        UIView.appearance(whenContainedInInstancesOf: [UIAlertController.self]).tintColor = UIColor(Color.accent)
    }
    
    var body: some View {
        NavigationStack(path: $navigationPath) {
            GeometryReader { proxy in
                ScrollView {
                    cards(topPadding: topPadding(safeArea: proxy.safeAreaInsets.top), isWide: proxy.size.width >= .wideContent)
                        .background(alignment: .top) {
                            scenery(safeArea: proxy.safeAreaInsets.top, isWide: proxy.size.width >= .wideContent)
                        }
                }
                .overlay(alignment: .top) {
                    statusBarBackground(safeArea: proxy.safeAreaInsets.top)
                }
            }
            .foregroundStyle(.themeText)
            .background {
                Color.themeBackground
                    .ignoresSafeArea()
            }
            .navigationTitle(Text("TabBar.Today", bundle: .app)) // Also changes the back button's language
            .navigationBarTitleDisplayMode(.inline)
            .modifier(RootNavigationBarModifier())
            .refreshable {
                await viewModel.load(isRefreshing: true)
            }
            .task(id: scenePhase) {
                // Also when the player comes back to the app, maybe on another day
                guard scenePhase == .active else { return }
                await viewModel.load()
                await viewModel.keepBoostedUpToDate()
            }
            .characterSearchSheet(isPresented: $isSearching, navigationPath: $navigationPath)
            .newsDestinations(navigationPath: $navigationPath)
            .charactersDestinations(navigationPath: $navigationPath)
            .worldsDestinations()
            .utilsDestinations(navigationPath: $navigationPath)
        }
    }
    
    /// On a wide iPad, Rashid is beside the boosted boss and creature.
    private func cards(topPadding: CGFloat, isWide: Bool) -> some View {
        let rashidLayout = isWide ? AnyLayout(HStackLayout(spacing: 12)) : AnyLayout(VStackLayout(spacing: 12))
        
        return VStack(spacing: 20) {
            VStack(spacing: 12) {
                // The countdown, and Rashid's city at the server save
                TimelineView(.everyMinute) { context in
                    VStack(spacing: 12) {
                        TodayHeaderView(date: context.date)
                            .onGeometryChange(for: CGRect.self, of: { $0.frame(in: .global) }, action: {
                                headerHeight = $0.height
                                headerTop = $0.minY
                            })
                        
                        rashidLayout {
                            NavigationLink(value: NavigationRoutes.Utils.go(to: .rashid)) {
                                RashidCardView(today: RashidLocation(date: context.date))
                            }
                            .buttonStyle(.plain)
                            
                            boosted
                        }
                        .fixedSize(horizontal: false, vertical: true)
                    }
                }
                
                TodayCard(state: viewModel.ticker, retry: viewModel.loadTicker) { news in
                    NewsTickerView(news: news) { url in
                        navigationPath.append(NavigationRoutes.News(url: url))
                    }
                }
            }
            
            VStack(spacing: 9) {
                HStack(alignment: .firstTextBaseline) {
                    SectionTitle("News.Latest")
                    
                    NavigationLink(value: NavigationRoutes.News.all) {
                        Text("News.SeeAll")
                            .appFont(.bodyBold)
                            .foregroundStyle(.themeAccent)
                            .frame(minHeight: 44)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .padding(.vertical, -8)
                }
                .padding(.horizontal, 4)
                
                TodayCard(state: viewModel.news, retry: viewModel.loadNews) { news in
                    LatestNewsView(news: news)
                }
            }
            
            TodayCharactersView(characters: viewModel.savedCharacters.list, showAll: showCharacters, search: {
                isSearching = true
            }, retry: { name in
                await viewModel.savedCharacters.loadCharacter(name: name)
            })
            
            TodayCard(state: viewModel.worlds, retry: viewModel.loadWorlds) { worlds in
                NavigationLink(value: NavigationRoutes.Utils.go(to: .worlds)) {
                    PlayersOnlineView(worlds: worlds)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, topPadding)
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
        .frame(maxWidth: isWide ? .wideContent : .content)
        .frame(maxWidth: .infinity)
    }
    
    private var boosted: some View {
        let layout = dynamicTypeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 12)) : AnyLayout(HStackLayout(spacing: 12))
        
        return layout {
            BoostedMonsterView(title: "Today.BoostedBoss",
                               monster: viewModel.boss.map { .init(name: $0.boosted.name, imageUrl: $0.boostedImageUrl) },
                               silhouette: .boostedBoss,
                               color: .themeRed,
                               route: .go(to: .boostedBoss),
                               retry: viewModel.loadBoss)
            
            BoostedMonsterView(title: "Today.BoostedCreature",
                               monster: viewModel.creature.map { .init(name: $0.boosted.name, imageUrl: $0.boostedImageUrl) },
                               silhouette: .boostedCreature,
                               color: .themeGreen,
                               route: .go(to: .boostedCreature),
                               retry: viewModel.loadCreature)
        }
    }
    
    /// The castle needs the same space at the top on every device, also where the clock takes less.
    private func topPadding(safeArea: CGFloat) -> CGFloat {
        return max(68 - safeArea, 8)
    }
    
    private func scenery(safeArea: CGFloat, isWide: Bool) -> some View {
        TodaySceneryView(showsCastle: !dynamicTypeSize.isAccessibilitySize, maxWidth: isWide ? .wideContent : .content)
            .frame(height: safeArea + topPadding(safeArea: safeArea) + headerHeight + sceneryOverlap)
            .offset(y: -safeArea)
    }
    
    /// Keeps the cards from showing behind the clock.
    private func statusBarBackground(safeArea: CGFloat) -> some View {
        let isSceneryGone = headerTop + headerHeight < safeArea
        
        return (isSceneryGone ? Color.themeBackground : Color.themeSky)
            .frame(height: safeArea)
            .opacity(headerTop < safeArea ? 1 : 0)
            .offset(y: -safeArea)
            .accessibilityHidden(true)
            .allowsHitTesting(false)
    }
    
}

private extension CardState {
    
    func map<NewValue>(_ transform: (Value) -> NewValue) -> CardState<NewValue> {
        switch self {
        case .loading:
            return .loading
        case .loaded(let value):
            return .loaded(transform(value))
        case .failed:
            return .failed
        }
    }
    
}

#Preview("Light Mode") {
    TodayView(navigationPath: Binding.constant(NavigationPath())) {}
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    TodayView(navigationPath: Binding.constant(NavigationPath())) {}
        .preferredColorScheme(.dark)
}
