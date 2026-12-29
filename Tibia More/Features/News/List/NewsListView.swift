//
//  NewsListView.swift
//  Tibia More
//

import SwiftUI

/// All the latest news.
struct NewsListView: View {
    
    @State private var viewModel = NewsListViewModel()
    
    var body: some View {
        ThemeScreen(title: "News.Latest") {
            TodayCard(state: viewModel.news, retry: viewModel.load) { news in
                LazyVStack(spacing: 12) {
                    ForEach(news) { item in
                        NavigationLink(value: NavigationRoutes.News.details(of: item.id)) {
                            NewsListRowView(news: item)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .task {
            await viewModel.load()
        }
        .refreshable {
            await viewModel.load(isRefreshing: true)
        }
    }
    
}

#Preview("Light Mode") {
    NavigationStack {
        NewsListView()
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        NewsListView()
    }
    .preferredColorScheme(.dark)
}
