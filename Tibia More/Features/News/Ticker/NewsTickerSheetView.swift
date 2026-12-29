//
//  NewsTickerSheetView.swift
//  Tibia More
//

import SwiftUI

/// A short news in a bottom sheet.
struct NewsTickerSheetView: View {
    
    @Environment(\.dismiss) private var dismiss
    
    let news: NewsInformationModel
    let openLink: (URL) -> Void
    
    @State private var viewModel: NewsDetailsViewModel
    
    init(news: NewsInformationModel, openLink: @escaping (URL) -> Void) {
        self.news = news
        self.openLink = openLink
        self._viewModel = State(initialValue: NewsDetailsViewModel(newsID: news.id))
    }
    
    var body: some View {
        ThemeSheet(title: "News.Ticker", subtitle: Text(verbatim: news.date.formatDate(with: .yyyyMMdd))) {
            TodayCard(state: viewModel.news, retry: viewModel.load) { news in
                NewsContentView(blocks: news.blocks)
                    .themeCard()
            }
        }
        .environment(\.openURL, OpenURLAction { url in
            dismiss()
            openLink(url)
            return .handled
        })
        .task {
            await viewModel.load()
        }
    }
    
}

private struct NewsTickerSheetPreview: View {
    var body: some View {
        Color.themeBackground
            .sheet(isPresented: .constant(true)) {
                NewsTickerSheetView(news: NewsInformationModel(category: "community",
                                                               date: "2026-12-28",
                                                               id: 9013,
                                                               news: "Happy ninth anniversary, TibiaQA.com!",
                                                               type: "ticker",
                                                               url: "",
                                                               urlApi: ""),
                                    openLink: { _ in })
            }
    }
}

#Preview("Light Mode") {
    NewsTickerSheetPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NewsTickerSheetPreview()
        .preferredColorScheme(.dark)
}
