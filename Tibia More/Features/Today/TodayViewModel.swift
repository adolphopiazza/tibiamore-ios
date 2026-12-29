//
//  TodayViewModel.swift
//  Tibia More
//

import Foundation

/// Each card has its own state, so one failed request doesn't hide the others.
enum CardState<Value> {
    case loading
    case loaded(Value)
    case failed
}

@Observable
final class TodayViewModel {
    
    private(set) var boss: CardState<BoostableBossesSpecificModel> = .loading
    private(set) var creature: CardState<CreaturesDetailsModel> = .loading
    private(set) var ticker: CardState<[NewsInformationModel]> = .loading
    private(set) var news: CardState<[NewsInformationModel]> = .loading
    private(set) var worlds: CardState<WorldsInfoModel> = .loading
    /// Each one costs up to two requests, so this screen shows only the first six. The Characters tab has all of them.
    let savedCharacters = SavedCharacters(limit: 6)
    
    /// Safe to call every time the screen appears: the services keep the answers for a while.
    @MainActor
    func load(isRefreshing: Bool = false) async {
        async let boss: Void = loadBoss()
        async let creature: Void = loadCreature()
        async let ticker: Void = loadTicker(isRefreshing: isRefreshing)
        async let news: Void = loadNews(isRefreshing: isRefreshing)
        async let characters: Void = savedCharacters.load(isRefreshing: isRefreshing)
        async let worlds: Void = loadWorlds(isRefreshing: isRefreshing)
        
        _ = await (boss, creature, ticker, news, characters, worlds)
    }
    
    /// The boosted monsters change at the server save, also while the player looks at the screen.
    /// Asking often is fine, because the services only make a request when there can be new ones.
    @MainActor
    func keepBoostedUpToDate() async {
        while (try? await Task.sleep(for: .seconds(60))) != nil {
            if case .loaded = boss { await loadBoss() }
            if case .loaded = creature { await loadCreature() }
        }
    }
    
    @MainActor
    func loadBoss() async {
        await load(\.boss, keepsOldValue: false) { try await UtilsService.shared.fetchBoostableBosses().boosted }
    }
    
    @MainActor
    func loadCreature() async {
        await load(\.creature, keepsOldValue: false) { try await UtilsService.shared.fetchCreatures().boosted }
    }
    
    @MainActor
    func loadTicker(isRefreshing: Bool = false) async {
        await load(\.ticker) {
            let news = try await NewsService.shared.fetch(endpoint: .Endpoints.News.ticker, isRefreshing: isRefreshing)
            return Array(news.prefix(5))
        }
    }
    
    @MainActor
    func loadNews(isRefreshing: Bool = false) async {
        await load(\.news) {
            let news = try await NewsService.shared.fetch(isRefreshing: isRefreshing)
            return Array(news.prefix(5))
        }
    }
    
    @MainActor
    func loadWorlds(isRefreshing: Bool = false) async {
        await load(\.worlds) { try await WorldsService.shared.fetch(isRefreshing: isRefreshing) }
    }
    
    /// When a reload fails, the card keeps what it already shows, unless that can be from another day.
    @MainActor
    private func load<Value>(_ card: ReferenceWritableKeyPath<TodayViewModel, CardState<Value>>,
                             keepsOldValue: Bool = true,
                             from fetch: () async throws -> Value) async {
        if case .failed = self[keyPath: card] {
            self[keyPath: card] = .loading
        }
        
        do {
            self[keyPath: card] = .loaded(try await fetch())
        } catch {
            print("Some error: \(error)")
            if keepsOldValue, case .loaded = self[keyPath: card] { return }
            self[keyPath: card] = .failed
        }
    }
    
}
