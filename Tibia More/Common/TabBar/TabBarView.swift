//
//  TabBarView.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 04/12/23.
//

import SwiftUI

struct TabBarView: View {
    
    @State private var selectedIndex: Int = 0
    
    @State private var todayPath: NavigationPath = NavigationPath()
    @State private var charactersPath: NavigationPath = NavigationPath()
    @State private var calculatorsPath: NavigationPath = NavigationPath()
    @State private var utilsPath: NavigationPath = NavigationPath()
    @State private var wikiPath: NavigationPath = NavigationPath()
    
    var selectionBinding: Binding<Int> { Binding(
        get: {
            self.selectedIndex
        },
        set: {
            if $0 == selectedIndex {
                switch $0 {
                case TabBarItem.today.rawValue:
                    todayPath.removeLast(todayPath.count)
                case TabBarItem.characters.rawValue:
                    charactersPath.removeLast(charactersPath.count)
                case TabBarItem.calculators.rawValue:
                    calculatorsPath.removeLast(calculatorsPath.count)
                case TabBarItem.utils.rawValue:
                    utilsPath.removeLast(utilsPath.count)
                case TabBarItem.wiki.rawValue:
                    wikiPath.removeLast(wikiPath.count)
                default:
                    break
                }
            }
            
            self.selectedIndex = $0
        }
    )}
    
    var body: some View {
        TabView(selection: selectionBinding) {
            TabBarItem.today.view(path: $todayPath, showCharacters: {
                charactersPath = NavigationPath()
                selectedIndex = TabBarItem.characters.rawValue
            })
                .tabItem {
                    Label(TabBarItem.today.title.localized,
                          image: TabBarItem.today.image)
                }
                .tag(TabBarItem.today.rawValue)
            
            TabBarItem.characters.view(path: $charactersPath)
                .tabItem {
                    Label(TabBarItem.characters.title.localized,
                          image: TabBarItem.characters.image)
                }
                .tag(TabBarItem.characters.rawValue)
            
            TabBarItem.calculators.view(path: $calculatorsPath)
                .tabItem {
                    Label(TabBarItem.calculators.title.localized,
                          image: TabBarItem.calculators.image)
                }
                .tag(TabBarItem.calculators.rawValue)
            
            TabBarItem.utils.view(path: $utilsPath)
                .tabItem {
                    Label(TabBarItem.utils.title.localized,
                          image: TabBarItem.utils.image)
                }
                .tag(TabBarItem.utils.rawValue)
            
            TabBarItem.wiki.view(path: $wikiPath)
                .tabItem {
                    Label(TabBarItem.wiki.title.localized,
                          image: TabBarItem.wiki.image)
                }
                .tag(TabBarItem.wiki.rawValue)
        }
        .tint(.themeAccent)
        .environment(\.locale, .app)
    }
    
}

#Preview {
    TabBarView()
}
