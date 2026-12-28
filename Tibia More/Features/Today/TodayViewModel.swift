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
    
    struct SavedCharacter: Identifiable {
        let name: String
        var state: CardState<CharacterModel> = .loading
        /// The API answered that there is no such character, for example because it was deleted.
        var isMissing: Bool = false
        
        var id: String { name }
    }
    
    private(set) var boss: CardState<BoostableBossesSpecificModel> = .loading
    private(set) var creature: CardState<CreaturesDetailsModel> = .loading
    private(set) var ticker: CardState<[NewsInformationModel]> = .loading
    private(set) var news: CardState<[NewsInformationModel]> = .loading
    private(set) var worlds: CardState<WorldsInfoModel> = .loading
    private(set) var characters: [SavedCharacter]
    
    init() {
        // Only the names, so that the card for players without characters doesn't show for a moment
        characters = Self.savedNames.map { SavedCharacter(name: $0) }
    }
    
    /// Each one costs up to two requests, so this screen shows only the first six. The Characters tab has all of them.
    private static var savedNames: ArraySlice<String> {
        return (DefaultStorage.shared.retrieveArray(key: .character) ?? []).prefix(6)
    }
    
    /// Safe to call every time the screen appears: the services keep the answers for a while.
    @MainActor
    func load(isRefreshing: Bool = false) async {
        async let boss: Void = loadBoss()
        async let creature: Void = loadCreature()
        async let ticker: Void = loadTicker(isRefreshing: isRefreshing)
        async let news: Void = loadNews(isRefreshing: isRefreshing)
        async let characters: Void = loadCharacters(isRefreshing: isRefreshing)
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
    
    @MainActor
    func loadCharacters(isRefreshing: Bool = false) async {
        let names = Self.savedNames
        
        characters = names.map { name in
            characters.first(where: { $0.name == name }) ?? SavedCharacter(name: name)
        }
        
        await withTaskGroup(of: Void.self) { group in
            for name in names {
                group.addTask { await self.loadCharacter(name: name, isRefreshing: isRefreshing) }
            }
        }
    }
    
    @MainActor
    func loadCharacter(name: String, isRefreshing: Bool = false) async {
        let result: Result<CharacterModel, Error>
        
        do {
            result = .success(try await CharactersService.shared.fetchWithStatus(name: name, isRefreshing: isRefreshing))
        } catch {
            print("Some error: \(error)")
            result = .failure(error)
        }
        
        // The list may have changed in the meantime
        guard let index = characters.firstIndex(where: { $0.name == name }) else { return }
        characters[index].isMissing = false
        
        switch result {
        case .success(let character):
            characters[index].state = .loaded(character)
        case .failure(APIErrors.errorOnAPI):
            characters[index].state = .failed
            characters[index].isMissing = true
        case .failure:
            if case .loaded(var character) = characters[index].state {
                character.isOnline = nil // It may have changed
                characters[index].state = .loaded(character)
            } else {
                characters[index].state = .failed
            }
        }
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
