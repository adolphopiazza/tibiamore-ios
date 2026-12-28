//
//  FansitesDetailView.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 20/01/24.
//

import SwiftUI

struct FansitesDetailView: View {
    
    let model: FansiteModel
    
    var body: some View {
        ThemeScreen(title: "Fansite") {
            VStack(spacing: 20) {
                header
                about
                
                if let specials = model.specials, !specials.isEmpty {
                    ThemeSection("Specials") {
                        ThemeList(specials, id: \.self) { special in
                            ThemeRow {
                                Text(verbatim: special)
                                    .appFont(.body)
                            }
                        }
                    }
                }
            }
        }
    }
    
    private var header: some View {
        VStack(spacing: 12) {
            RemotePicture(url: model.logoUrl, placeholder: .supportedfansite)
                .frame(height: 96)
            
            Text(verbatim: model.name)
                .appFont(.cardTitle)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
            
            NavigationLink("Website.Visit", value: NavigationRoutes.Utils.Fansites.browser(with: model.homepage, name: model.name))
                .buttonStyle(ThemePrimaryButtonStyle())
        }
        .frame(maxWidth: .infinity)
        .themeCard()
    }
    
    private var about: some View {
        ThemeSection("About") {
            VStack(spacing: 8) {
                InfoTile(title: "Contact", value: Text(verbatim: model.contact), systemImage: .SFImages.person)
                tile("Languages", values: model.languageNames, systemImage: .SFImages.globe)
                tile("Content.Type", values: model.contentType.names, systemImage: .SFImages.scroll)
                tile("Socials", values: model.socialMedia.names, systemImage: .SFImages.bubbleLeft)
                
                if model.fansiteItem {
                    fansiteItem
                }
            }
            .themeCard(padding: 12)
        }
    }
    
    @ViewBuilder
    private func tile(_ title: LocalizedStringKey, values: [String], systemImage: String) -> some View {
        InfoTile(title: title,
                 value: values.isEmpty ? Text("None") : Text(verbatim: values.joined(separator: ", ")),
                 systemImage: systemImage)
    }
    
    private var fansiteItem: some View {
        HStack {
            Text("Fansite Item")
                .appFont(.small)
                .foregroundStyle(.themeSecondaryText)
            
            Spacer()
            
            AsyncImage(url: URL(string: model.fansiteItemUrl)) { image in
                image
            } placeholder: {
                ProgressView()
            }
            .accessibilityHidden(true)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .frame(minHeight: 48)
        .background(.themeTile, in: .rect(cornerRadius: 14))
    }
    
}

private extension FansiteModel {
    
    /// The API sends codes, such as "pt".
    var languageNames: [String] {
        return (languages ?? []).map { Locale.app.localizedString(forLanguageCode: $0)?.capitalized ?? $0 }
    }
    
}

private extension FansiteContentModel {
    
    var names: [String] {
        return [statistics ? String(localized: "Statistics", bundle: .app) : nil,
                texts ? String(localized: "Texts", bundle: .app) : nil,
                tools ? String(localized: "Tools", bundle: .app) : nil,
                wiki ? "Wiki" : nil].compactMap { $0 }
    }
    
}

private extension FansiteSocialModel {
    
    var names: [String] {
        return [(discord, "Discord"),
                (facebook, "Facebook"),
                (instagram, "Instagram"),
                (reddit, "Reddit"),
                (twitch, "Twitch"),
                (twitter, "X"),
                (youtube, "YouTube")].filter(\.0).map(\.1)
    }
    
}

private struct FansitesDetailPreview: View {
    var body: some View {
        FansitesDetailView(model: FansiteModel(contact: "Bomdrax",
                    contentType: FansiteContentModel(statistics: false,
                                                     texts: true,
                                                     tools: false,
                                                     wiki: false),
                    fansiteItem: true,
                    fansiteItemUrl: "https://static.tibia.com/images/community/fansiteitems/BomDiaTibia.com.gif",
                    homepage: "https://www.bomdiatibia.com/",
                    languages: ["pt"],
                    logoUrl: "https://static.tibia.com/images/community/fansitelogos/BomDiaTibia.com.gif",
                    name: "BomDiaTibia.com",
                    socialMedia: FansiteSocialModel(discord: true,
                                                    facebook: true,
                                                    instagram: true,
                                                    reddit: false,
                                                    twitch: false,
                                                    twitter: false,
                                                    youtube: true),
                    specials: ["Podcasts. Also on Spotify.", "Entertainment through contests and events."]))
    }
}

#Preview("Light Mode") {
    NavigationStack {
        FansitesDetailPreview()
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        FansitesDetailPreview()
    }
    .preferredColorScheme(.dark)
}
