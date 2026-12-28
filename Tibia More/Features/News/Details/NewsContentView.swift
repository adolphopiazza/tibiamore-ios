//
//  NewsContentView.swift
//  Tibia More
//

import SwiftUI

/// The text, images and links of a news. Links go to `openURL`, so each screen decides how to open them.
struct NewsContentView: View {
    
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    let blocks: [NewsBlock]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(Array(blocks.enumerated()), id: \.offset) { _, block in
                view(for: block)
            }
        }
        .appFont(.body)
        .tint(.themeAccent) // The links
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    @ViewBuilder
    private func view(for block: NewsBlock) -> some View {
        switch block {
        case .paragraph(let text):
            Text(underliningLinks(in: text))
                .textSelection(.enabled)
        case .heading(let text):
            Text(underliningLinks(in: text))
                .appFont(.tileTitle)
                .accessibilityAddTraits(.isHeader)
        case .listItem(let text, let marker, let level):
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(verbatim: marker)
                    .opacity(marker == "•" ? 0 : 1)
                    .overlay {
                        if marker == "•" {
                            Circle() // The font's own is too small to see
                                .frame(width: 6, height: 6)
                        }
                    }
                    .frame(minWidth: 14, alignment: .leading)
                    .foregroundStyle(.themeAccent)
                    .accessibilityHidden(marker == "•" || marker.isEmpty)
                
                Text(underliningLinks(in: text))
                    .textSelection(.enabled)
            }
            .padding(.leading, CGFloat(level - 1) * (dynamicTypeSize.isAccessibilitySize ? 8 : 20))
        case .image(let url, let title, let link):
            image(url: url, title: title, link: link)
        case .video(let url):
            Button("News.WatchVideo", systemImage: .SFImages.playFill) {
                openURL(url)
            }
            .buttonStyle(ThemePrimaryButtonStyle())
        case .row(let cells):
            row(cells)
        }
    }
    
    /// So that a link doesn't depend on its colour.
    private func underliningLinks(in text: AttributedString) -> AttributedString {
        var text = text
        
        for run in text.runs where run.link != nil {
            text[run.range].underlineStyle = .single
        }
        
        return text
    }
    
    private func image(url: URL, title: String?, link: URL?) -> some View {
        VStack(spacing: 4) {
            if let link {
                Button {
                    openURL(link)
                } label: {
                    NewsImageView(url: url)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("News.OpenImage")
            } else {
                NewsImageView(url: url)
                    .accessibilityHidden(true)
            }
            
            if let title {
                Text(verbatim: title)
                    .appFont(.secondary)
                    .foregroundStyle(.themeSecondaryText)
                    .multilineTextAlignment(.center)
            }
        }
    }
    
    private func row(_ cells: [AttributedString]) -> some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 12))
        
        return VStack(spacing: 8) {
            layout {
                ForEach(Array(cells.enumerated()), id: \.offset) { _, cell in
                    Text(underliningLinks(in: cell))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            
            Divider()
        }
        .appFont(.secondary)
        .accessibilityElement(children: .combine)
    }
    
}

/// In its own size, or smaller when it doesn't fit.
private struct NewsImageView: View {
    
    let url: URL
    
    var body: some View {
        AsyncImage(url: url) { phase in
            switch phase {
            case .success(let image):
                ViewThatFits(in: .horizontal) {
                    image
                    
                    image
                        .resizable()
                        .scaledToFit()
                }
                .clipShape(.rect(cornerRadius: 8))
            case .failure:
                EmptyView()
            default:
                ProgressView()
                    .frame(height: 120)
            }
        }
        .frame(maxWidth: .infinity)
    }
    
}

private struct NewsContentPreview: View {
    var body: some View {
        ScrollView {
            NewsContentView(blocks: NewsParser.blocks(from: """
            <h2>Winter Update</h2><p>This is <b>bold</b>, <i>italic</i> and a <a href="https://www.tibia.com">link</a>.</p>
            <ul><li>First</li><li>Second<ul><li>Inside</li></ul></li></ul><ol><li>One</li><li>Two</li></ol>
            <table><tr><td>250 Tibia Coins</td><td>9.95 EUR</td></tr></table>
            <iframe src="https://www.youtube-nocookie.com/embed/abc"></iframe>
            """))
            .themeCard()
            .padding()
        }
        .foregroundStyle(.themeText)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    NewsContentPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NewsContentPreview()
        .preferredColorScheme(.dark)
}
