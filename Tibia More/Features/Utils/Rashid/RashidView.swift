//
//  RashidView.swift
//  Tibia More
//
//  Created by Adolpho Francisco Zimmermann Piazza on 14/01/24.
//

import SwiftUI

struct RashidView: View {
    var body: some View {
        ThemeScreen(title: "Rashid") {
            // The city changes at the server save
            TimelineView(.everyMinute) { context in
                let today = RashidLocation(date: context.date)
                
                VStack(spacing: 20) {
                    window(for: today)
                    
                    NavigationLink("Rashid.Items", value: NavigationRoutes.Utils.Rashid.items)
                        .buttonStyle(ThemePrimaryButtonStyle())
                    
                    schedule(today: today)
                    about
                }
            }
        }
    }
    
    private func window(for today: RashidLocation) -> some View {
        ArchedWindow(color: .themeBlue) {
            VStack(spacing: 0) {
                Image(.rashid)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 150)
                    .accessibilityHidden(true)
                
                Text("Rashid.Location")
                    .appFont(.body)
                    .padding(.top, 8)
                
                Text(verbatim: today.city)
                    .appFont(.cardTitle)
            }
        }
        .frame(maxWidth: 280)
        .accessibilityElement(children: .combine)
    }
    
    private func schedule(today: RashidLocation) -> some View {
        ThemeSection("Schedule") {
            ThemeList(RashidLocation.week, id: \.self) { location in
                ThemeRow {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(location.day)
                            .appFont(location == today ? .bodyBold : .body)
                        
                        if location == today {
                            Text("TabBar.Today")
                                .appFont(.secondaryBold)
                                .foregroundStyle(.themeAccent)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Text(verbatim: location.city)
                        .appFont(.bodyBold)
                        .multilineTextAlignment(.trailing)
                }
            }
        }
    }
    
    private var about: some View {
        ThemeSection("About") {
            VStack(alignment: .leading, spacing: 12) {
                Text("Rashid.Description")
                Text("Rashid.Alert")
            }
            .appFont(.body)
            .themeCard()
        }
    }
}

#Preview("Light Mode") {
    NavigationStack {
        RashidView()
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        RashidView()
    }
    .preferredColorScheme(.dark)
}
