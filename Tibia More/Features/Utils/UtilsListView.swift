//
//  UtilsListView.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 13/01/24.
//

import SwiftUI

struct UtilsListView: View {
    
    @State private var viewModel = UtilsListViewModel()
    @Binding var navigationPath: NavigationPath
    
    var body: some View {
        NavigationStack(path: $navigationPath) {
            List(viewModel.menuItems, id: \.self) { item in
                Button {
                    navigationPath.append(NavigationRoutes.Utils.go(to: item))
                } label: {
                    UtilsListRowView(menuItem: item)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("About", systemImage: .SFImages.infoCircle) {
                        navigationPath.append(NavigationRoutes.Utils.about)
                    }
                }
            }
            .navigationTitle(viewModel.viewTitle.localized)
            .utilsDestinations(navigationPath: $navigationPath)
            .worldsDestinations()
            .charactersDestinations(navigationPath: $navigationPath)
        }
    }
}

#Preview {
    UtilsListView(navigationPath: Binding.constant(NavigationPath()))
}
