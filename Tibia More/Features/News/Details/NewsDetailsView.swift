//
//  NewsDetailsView.swift
//  Tibia More
//

import SwiftUI

/// A whole news to read in the app.
struct NewsDetailsView: View {
    
    @Binding var navigationPath: NavigationPath
    @State private var viewModel: NewsDetailsViewModel
    
    init(newsID: Int, navigationPath: Binding<NavigationPath>) {
        self._navigationPath = navigationPath
        self._viewModel = State(initialValue: NewsDetailsViewModel(newsID: newsID))
    }
    
    var body: some View {
        ThemeScreen(title: "News.Details") {
            TodayCard(state: viewModel.news, retry: viewModel.load) { news in
                card(for: news)
            }
        }
        .environment(\.openURL, OpenURLAction { url in
            navigationPath.append(NavigationRoutes.News(url: url))
            return .handled
        })
        .task {
            await viewModel.load()
        }
        .refreshable {
            // In its own task, because SwiftUI can cancel this one when the content changes
            await Task { await viewModel.load(isRefreshing: true) }.value
        }
    }
    
    private func card(for news: NewsDetailsViewModel.News) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            NewsBanner(category: news.category)
            
            VStack(alignment: .leading, spacing: 4) {
                NewsCategoryLabel(category: news.category, date: news.date)
                
                if let title = news.title {
                    Text(verbatim: title)
                        .appFont(.cardTitle, size: 28)
                        .accessibilityAddTraits(.isHeader)
                }
                
                NewsContentView(blocks: news.blocks)
                    .padding(.top, 8)
            }
            .padding(18)
        }
        .background(.themeCard)
        .clipShape(.rect(cornerRadius: 20))
    }
    
}

#Preview("Light Mode") {
    NavigationStack {
        NewsDetailsView(newsID: 9084, navigationPath: Binding.constant(NavigationPath()))
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        NewsDetailsView(newsID: 9084, navigationPath: Binding.constant(NavigationPath()))
    }
    .preferredColorScheme(.dark)
}
