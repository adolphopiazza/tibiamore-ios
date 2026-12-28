//
//  RashidItemsView.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 19/02/24.
//

import SwiftUI

struct RashidItemsView: View {
    
    @State private var searchText: String = ""
    @State private var items: [RashidModel] = []
    
    private var filteredItems: [RashidModel] {
        return items.matching(searchText, in: \.item)
    }
    
    var body: some View {
        ThemeScreen(title: "Rashid.Items.Desc") {
            SearchField(title: "Rashid.Items.Search", text: $searchText)
            
            if !filteredItems.isEmpty {
                ThemeList(filteredItems, id: \.item) { item in
                    ThemeRow {
                        Text(verbatim: item.item)
                            .appFont(.bodyBold)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Text(verbatim: "\(Int(item.value)?.formatted() ?? item.value) gp")
                            .appFont(.body)
                            .foregroundStyle(.themeGoldText)
                    }
                }
            } else if !items.isEmpty {
                NoResultsView()
            }
        }
        .task {
            do {
                items = try await UtilsService.shared.fetchRashidItems()
            } catch {
                print("Some error on RashidItemsView: \(error)")
            }
        }
    }
    
}

#Preview("Light Mode") {
    NavigationStack {
        RashidItemsView()
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        RashidItemsView()
    }
    .preferredColorScheme(.dark)
}
