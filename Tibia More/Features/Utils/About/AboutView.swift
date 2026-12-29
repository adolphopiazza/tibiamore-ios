//
//  AboutView.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 08/02/24.
//

import SwiftUI

struct AboutView: View {
    
    private let viewModel: AboutViewModel = AboutViewModel()
    @State private var isChoosingLanguage: Bool = false
    
    var body: some View {
        ThemeScreen(title: "About") {
            VStack(spacing: 20) {
                language
                appInformation
                section("Sources", links: viewModel.sources)
                section("Developer", links: viewModel.developer)
                tibia
            }
        }
        .languageSheet(isPresented: $isChoosingLanguage)
    }
    
    private var language: some View {
        Button {
            isChoosingLanguage = true
        } label: {
            ThemeRow(isLink: true) {
                Text("About.Language")
                    .appFont(.bodyBold)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                Text(verbatim: AppLanguage.shared.language.name)
                    .appFont(.body)
                    .foregroundStyle(.themeSecondaryText)
            }
            .themeCard(padding: 14)
        }
        .buttonStyle(.plain)
    }
    
    private var appInformation: some View {
        ThemeSection("App Info") {
            FieldRow(spacing: 8) {
                InfoTile(title: "Version", value: Text(verbatim: UIApplication.appVersion ?? ""), systemImage: .SFImages.infoCircle)
                InfoTile(title: "Build", value: Text(verbatim: UIApplication.buildVersionNumber ?? ""), systemImage: .SFImages.hammer)
            }
            .themeCard(padding: 12)
        }
    }
    
    private var tibia: some View {
        VStack(spacing: 12) {
            section("Tibia", links: [viewModel.cipSoft])
            
            Text("Tibia.CipSoft")
                .appFont(.small)
                .foregroundStyle(.themeSecondaryText)
                .multilineTextAlignment(.center)
        }
    }
    
    private func section(_ title: LocalizedStringKey, links: [AboutViewModel.Sources]) -> some View {
        ThemeSection(title) {
            ThemeList(links, id: \.title) { link in
                NavigationLink(value: NavigationRoutes.Utils.About.browser(with: link.url, title: link.title)) {
                    ThemeRow(isLink: true) {
                        Text(link.title.localized)
                            .appFont(.bodyBold)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }
    
}

extension UIApplication {
    static var appVersion: String? {
        return Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
    }
    
    static var buildVersionNumber: String? {
        return Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String
    }
}

#Preview("Light Mode") {
    NavigationStack {
        AboutView()
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        AboutView()
    }
    .preferredColorScheme(.dark)
}
