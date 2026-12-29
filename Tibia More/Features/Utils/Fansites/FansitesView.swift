//
//  FansitesView.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 20/01/24.
//

import SwiftUI

struct FansitesView: View {
    
    @State private var viewModel = FansitesViewModel()
    
    var body: some View {
        ThemeScreen(title: "Fansites") {
            TodayCard(state: viewModel.fansites, retry: viewModel.load) { fansites in
                VStack(spacing: 20) {
                    section("Promoted", fansites: fansites.promoted ?? [], placeholder: .promotedfansites)
                    section("Supported", fansites: fansites.supported ?? [], placeholder: .supportedfansite)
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
    
    @ViewBuilder
    private func section(_ title: LocalizedStringKey, fansites: [FansiteModel], placeholder: ImageResource) -> some View {
        if !fansites.isEmpty {
            ThemeSection(title) {
                ThemeList(fansites, id: \.name) { fansite in
                    NavigationLink(value: NavigationRoutes.Utils.Fansites.details(of: fansite)) {
                        ThemeRow(isLink: true) {
                            RemotePicture(url: fansite.logoUrl, placeholder: placeholder)
                                .frame(width: 72, height: 48)
                            
                            Text(verbatim: fansite.name)
                                .appFont(.bodyBold)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
}

#Preview("Light Mode") {
    NavigationStack {
        FansitesView()
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        FansitesView()
    }
    .preferredColorScheme(.dark)
}
