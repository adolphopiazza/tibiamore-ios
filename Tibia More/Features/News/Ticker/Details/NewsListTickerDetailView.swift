//
//  NewsListTickerDetailView.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 09/12/23.
//

import SwiftUI

struct NewsListTickerDetailView: View {
    
    @State var viewModel: NewsListDetailViewModel
    @Binding var navigationPath: NavigationPath
    
    var body: some View {
        ThemeScreen(title: "News.Ticker") {
            if !viewModel.isLoading && !viewModel.hasError {
                bodyContent
            }
        }
        .overlay {
            if viewModel.hasError && !viewModel.isLoading {
                ContentUnavailableView("Networking.Error.Title",
                                       systemImage: .SFImages.xmarkIcloud,
                                       description: Text("Networking.Error.Description"))
                .allowsHitTesting(false) // So that the screen can still be pulled
            }
            
            if viewModel.isLoading {
                ProgressView()
            }
        }
        .task {
            await viewModel.fetchIfNeeded()
        }
        .refreshable {
            // In its own task, because SwiftUI can cancel this one when the content changes
            await Task { await viewModel.fetch() }.value
        }
    }
    
    @ViewBuilder
    private var bodyContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(verbatim: viewModel.detailedNews.date.formatDate(with: .yyyyMMdd))
                .appFont(.secondary)
                .foregroundStyle(.themeSecondaryText)
            
            Text(verbatim: viewModel.detailedNews.content)
                .appFont(.body)
                .textSelection(.enabled)
        }
        .themeCard()
        
        Button("News.Row.TibiaWebsite") {
            let route = NavigationRoutes.News.browser(with: viewModel.detailedNews.url, title: viewModel.detailedNews.title ?? "News Ticker")
            self.navigationPath.append(route)
        }
        .buttonStyle(ThemePrimaryButtonStyle())
    }
    
}

#Preview("Light Mode") {
    NewsListTickerDetailView(viewModel: .init(newsID: 7750), navigationPath: Binding.constant(NavigationPath()))
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NewsListTickerDetailView(viewModel: .init(newsID: 7750), navigationPath: Binding.constant(NavigationPath()))
        .preferredColorScheme(.dark)
}
