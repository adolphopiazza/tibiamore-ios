//
//  TabBarItem.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 04/12/23.
//

import SwiftUI

enum TabBarItem: Int {
    case today
    case characters
    case calculators
    case utils
    case wiki
    
    var title: String {
        switch self {
        case .today:
            return "TabBar.Today"
        case .characters:
            return "TabBar.Characters"
        case .calculators:
            return "TabBar.Calculators"
        case .utils:
            return "TabBar.Utils"
        case .wiki:
            return "TabBar.Wiki"
        }
    }
    
    var image: ImageResource {
        switch self {
        case .today:
            return .tabToday
        case .characters:
            return .tabCharacters
        case .calculators:
            return .tabCalculators
        case .utils:
            return .tabUtils
        case .wiki:
            return .tabWiki
        }
    }
    
    func view(path: Binding<NavigationPath>, showCharacters: @escaping () -> Void = {}) -> AnyView {
        switch self {
        case .today:
            return AnyView(TodayView(navigationPath: path, showCharacters: showCharacters))
        case .characters:
            return AnyView(CharactersListView(navigationPath: path))
        case .calculators:
            return AnyView(CalculatorsView(navigationPath: path))
        case .utils:
            return AnyView(UtilsListView(navigationPath: path))
        case .wiki:
            return AnyView(WikiView(navigationPath: path))
        }
    }
}
