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
    @State private var contentHeight: CGFloat = 240
    
    init(news: NewsInformationModel, openLink: @escaping (URL) -> Void) {
        self.news = news
        self.openLink = openLink
        self._viewModel = State(initialValue: NewsDetailsViewModel(newsID: news.id))
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                header
                
                TodayCard(state: viewModel.news, retry: viewModel.load) { news in
                    NewsContentView(blocks: news.blocks)
                        .themeCard()
                }
            }
            .padding(16)
            .onGeometryChange(for: CGFloat.self, of: { $0.size.height }, action: { contentHeight = $0 })
        }
        .foregroundStyle(.themeText)
        .environment(\.openURL, OpenURLAction { url in
            dismiss()
            openLink(url)
            return .handled
        })
        .task {
            await viewModel.load()
        }
        .presentationDetents([.height(contentHeight)]) // Most of them are short. A long one scrolls.
        .presentationDragIndicator(.visible)
        .presentationBackground(.themeBackground)
    }
    
    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 0) {
                SectionTitle("News.Ticker")
                
                Text(verbatim: news.date.formatDate(with: .yyyyMMdd))
                    .appFont(.secondary)
                    .foregroundStyle(.themeSecondaryText)
            }
            
            Button {
                dismiss()
            } label: {
                Label("App.Close", systemImage: .SFImages.xmark)
                    .labelStyle(.iconOnly)
                    .fontWeight(.semibold)
                    .foregroundStyle(.themeAccent)
                    .frame(width: 44, height: 44)
                    .background(.themeTile, in: .circle)
            }
        }
        .padding(.top, 8)
        .padding(.leading, 4)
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
