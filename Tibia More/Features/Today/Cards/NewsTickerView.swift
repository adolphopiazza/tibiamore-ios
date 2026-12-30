//
//  NewsTickerView.swift
//  Tibia More
//

import SwiftUI

/// The short news, one at a time.
struct NewsTickerView: View {
    
    let news: [NewsInformationModel]
    let openLink: (URL) -> Void
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var visibleID: Int?
    @State private var openNews: NewsInformationModel?
    
    private var currentID: Int? {
        return visibleID ?? news.first?.id
    }
    
    var body: some View {
        VStack(spacing: 8) {
            ScrollView(.horizontal) {
                HStack(spacing: 12) {
                    ForEach(news, id: \.id) { item in
                        Button {
                            openNews = item
                        } label: {
                            card(for: item)
                        }
                        .buttonStyle(.plain)
                        .containerRelativeFrame(.horizontal)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $visibleID)
            .scrollIndicators(.hidden)
            .scrollClipDisabled()
            
            dots
        }
        .sheet(item: $openNews) { item in
            NewsTickerSheetView(news: item, openLink: openLink)
        }
    }
    
    private func card(for item: NewsInformationModel) -> some View {
        HStack(spacing: 12) {
            if !dynamicTypeSize.isAccessibilitySize {
                Image(systemName: .SFImages.megaphone)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 22, height: 22)
                    .foregroundStyle(.themeAccent)
                    .frame(width: 44, height: 44)
                    .background(.themeTile, in: .circle)
                    .accessibilityHidden(true)
            }
            
            VStack(alignment: .leading, spacing: 1) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline) {
                        title
                        Spacer()
                        date(of: item)
                    }
                    
                    VStack(alignment: .leading, spacing: 0) {
                        title
                        date(of: item)
                    }
                }
                
                Text(verbatim: item.news)
                    .appFont(.bodyBold)
            }
            .multilineTextAlignment(.leading)
        }
        .frame(maxHeight: .infinity)
        .themeCard(padding: 14)
        .contentShape(.rect(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }
    
    private var title: some View {
        Text("News.Ticker")
            .appFont(.secondaryBold)
            .foregroundStyle(.themeAccent)
    }
    
    private func date(of item: NewsInformationModel) -> some View {
        Text(verbatim: item.date.formatDate(with: .yyyyMMdd))
            .appFont(.secondary)
            .foregroundStyle(.themeSecondaryText)
    }
    
    private var dots: some View {
        HStack(spacing: 6) {
            ForEach(news, id: \.id) { item in
                Capsule()
                    .fill(item.id == currentID ? .themeAccent : .themeLine)
                    .frame(width: item.id == currentID ? 18 : 6, height: 6)
            }
        }
        .animation(.default, value: currentID)
        .accessibilityHidden(true)
    }
    
}

private struct NewsTickerPreview: View {
    
    private let news = [
        "Happy ninth anniversary, TibiaQA.com! Congratulations and best wishes ...",
        "For the next few days, Ned Nobel will be selling his fireworks rockets..."
    ]
    
    var body: some View {
        NewsTickerView(news: news.enumerated().map { index, text in
            NewsInformationModel(category: "community", date: "2026-12-28", id: index, news: text, type: "ticker", url: "", urlApi: "")
        }, openLink: { _ in })
        .padding()
        .foregroundStyle(.themeText)
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    NewsTickerPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NewsTickerPreview()
        .preferredColorScheme(.dark)
}
