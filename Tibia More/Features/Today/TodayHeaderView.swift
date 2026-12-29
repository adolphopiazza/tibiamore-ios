//
//  TodayHeaderView.swift
//  Tibia More
//

import SwiftUI

struct TodayHeaderView: View {
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    let date: Date
    
    private var timeToServerSave: String {
        let seconds = ServerSave.next(after: date).timeIntervalSince(date)
        return Duration.seconds(seconds).formatted(.units(allowed: [.hours, .minutes], width: .narrow).locale(.app))
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("TabBar.Today")
                .appFont(.screenTitle)
                .accessibilityAddTraits(.isHeader)
            
            Text(date, format: .dateTime.weekday(.wide).day().month(.wide))
                .appFont(.bodyBold)
                .padding(.top, 3)
            
            HStack(spacing: 6) {
                Image(systemName: .SFImages.hourglass)
                    .foregroundStyle(.themeAccent)
                    .accessibilityHidden(true)
                
                Text("Today.ServerSave \(timeToServerSave)")
            }
            .appFont(.secondaryBold)
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .background(.themeCard, in: .rect(cornerRadius: 15))
            .padding(.top, 7)
        }
        .padding(.leading, 4)
        .padding(.trailing, dynamicTypeSize.isAccessibilitySize ? 4 : 140) // The castle
        .frame(maxWidth: .infinity, minHeight: 112, alignment: .topLeading)
    }
    
}

private struct TodayHeaderPreview: View {
    var body: some View {
        TodayHeaderView(date: .now)
            .padding()
            .foregroundStyle(.themeText)
            .frame(maxHeight: .infinity)
            .background(.themeSky)
    }
}

#Preview("Light Mode") {
    TodayHeaderPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    TodayHeaderPreview()
        .preferredColorScheme(.dark)
}
