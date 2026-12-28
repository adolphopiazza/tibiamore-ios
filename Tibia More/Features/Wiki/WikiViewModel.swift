//
//  WikiViewModel.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 19/02/24.
//

import Foundation

@Observable
final class WikiViewModel {
    
    var searchTerm: String = ""
    /// The names of the pages found.
    private(set) var results: CardState<[String]> = .loading
    /// Pages opened from the search, with the last one first.
    private(set) var recentPages: [String] = DefaultStorage.shared.retrieveArray(key: .recentWikiPages) ?? []
    
    /// Today's boosted monsters. `nil` until they load.
    private(set) var boss: String?
    private(set) var creature: String?
    
    private let recentPagesLimit = 10
    /// What `results` are for, so that coming back from a page doesn't search again.
    private var loadedText: String?
    
    var text: String {
        return searchTerm.trimmingCharacters(in: .whitespaces)
    }
    
    /// Called for each letter. A new letter cancels the search before it, and only a short pause sends a request.
    @MainActor
    func search() async {
        guard !text.isEmpty else {
            results = .loading
            loadedText = nil
            return
        }
        
        guard text != loadedText else { return }
        
        if case .loaded(let pages) = results, pages.isEmpty {
            results = .loading // "No results" isn't true for the new text yet
            loadedText = nil
        }
        
        guard (try? await Task.sleep(for: .milliseconds(350))) != nil else { return }
        await load()
    }
    
    /// Until the new results arrive, the old ones stay on the screen.
    @MainActor
    func load() async {
        let text = text
        
        if case .failed = results {
            results = .loading
        }
        
        do {
            let pages = try await WikiService.shared.fetch(text: text)
            guard text == self.text else { return }
            results = .loaded(pages)
            loadedText = text
        } catch {
            guard !Task.isCancelled, text == self.text else { return }
            results = .failed
            loadedText = nil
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
        recentPages = Array(([page] + recentPages.filter { $0 != page }).prefix(recentPagesLimit))
        DefaultStorage.shared.save(key: .recentWikiPages, value: recentPages)
    }
    
    @MainActor
    func clearRecentPages() {
        recentPages = []
        DefaultStorage.shared.clear(key: .recentWikiPages)
    }
    
}
