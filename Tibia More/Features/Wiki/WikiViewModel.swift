//
//  WikiViewModel.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 19/02/24.
//

import Foundation

@Observable
final class WikiViewModel {
    
    /// What the results are for. The wiki depends on the language, so changing it searches again.
    struct Search: Hashable {
        let text: String
        let language: AppLanguage.Languages
    }
    
    struct RecentPage: Codable, Equatable {
        let name: String
        let language: AppLanguage.Languages
    }
    
    var searchTerm: String = ""
    /// The names of the pages found.
    private(set) var results: CardState<[String]> = .loading
    
    /// Today's boosted monsters. `nil` until they load.
    private(set) var boss: String?
    private(set) var creature: String?
    
    private let recentPagesLimit = 10
    private var savedPages: [RecentPage] = DefaultStorage.shared.retrieveModel(key: .recentWikiPages) ?? []
    /// So that coming back from a page doesn't search again.
    private var loadedSearch: Search?
    
    var currentSearch: Search {
        return Search(text: searchTerm.trimmingCharacters(in: .whitespaces), language: AppLanguage.shared.language)
    }
    
    /// Pages opened from the search, with the last one first. Each wiki has its own, because the names can be different.
    var recentPages: [String] {
        return savedPages.filter { $0.language == AppLanguage.shared.language }.map(\.name)
    }
    
    /// Called for each letter. A new letter cancels the search before it, and only a short pause sends a request.
    @MainActor
    func search() async {
        let search = currentSearch
        
        guard !search.text.isEmpty else {
            results = .loading
            loadedSearch = nil
            return
        }
        
        guard search != loadedSearch else { return }
        
        // Pages of the other wiki can't stay, and "No results" isn't true for the new text yet
        if case .loaded(let pages) = results, pages.isEmpty || search.language != loadedSearch?.language {
            results = .loading
            loadedSearch = nil
        }
        
        guard (try? await Task.sleep(for: .milliseconds(350))) != nil else { return }
        await load()
    }
    
    /// Until the new results arrive, the old ones stay on the screen.
    @MainActor
    func load() async {
        let search = currentSearch
        
        if case .failed = results {
            results = .loading
        }
        
        do {
            let pages = try await WikiService.shared.fetch(text: search.text, in: search.language)
            guard search == currentSearch else { return }
            results = .loaded(pages)
            loadedSearch = search
        } catch {
            guard !Task.isCancelled, search == currentSearch else { return }
            results = .failed
            loadedSearch = nil
        }
    }
    
    /// The services keep the answers until the server save, so this rarely makes a request.
    @MainActor
    func loadToday() async {
        async let boss: Void = loadBoss()
        async let creature: Void = loadCreature()
        
        _ = await (boss, creature)
    }
    
    @MainActor
    private func loadBoss() async {
        boss = try? await UtilsService.shared.fetchBoostableBosses().boosted.name
    }
    
    @MainActor
    private func loadCreature() async {
        creature = try? await UtilsService.shared.fetchCreatures().boosted.name
    }
    
    @MainActor
    func saveRecentPage(_ page: String) {
        let names = [page] + recentPages.filter { $0 != page }
        replaceRecentPages(with: Array(names.prefix(recentPagesLimit)))
    }
    
    @MainActor
    func clearRecentPages() {
        replaceRecentPages(with: [])
    }
    
    /// The other language's pages stay.
    @MainActor
    private func replaceRecentPages(with names: [String]) {
        let language = AppLanguage.shared.language
        savedPages = names.map { RecentPage(name: $0, language: language) } + savedPages.filter { $0.language != language }
        DefaultStorage.shared.saveModel(key: .recentWikiPages, value: savedPages)
    }
    
}
