//
//  RashidRouteView.swift
//  Tibia More
//

import SwiftUI

/// Rashid's week as a road from Monday to Sunday. The part already travelled is solid.
struct RashidRouteView: View {
    
    let today: RashidViewModel.RashidLocation
    
    private var todayIndex: Int {
        return RashidViewModel.RashidLocation.week.firstIndex(of: today) ?? 0
    }
    
    var body: some View {
        GeometryReader { proxy in
            let points = RashidViewModel.RashidLocation.week.indices.map { point(at: $0, width: proxy.size.width) }
            
            ZStack {
                road(through: points[...todayIndex])
                    .stroke(.themeGoldText, lineWidth: 3)
                
                road(through: points[todayIndex...])
                    .stroke(.themeGoldText, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [1, 7]))
                
                ForEach(Array(RashidViewModel.RashidLocation.week.enumerated()), id: \.element) { index, location in
                    stop(at: index)
                        .position(points[index])
                    
                    label(for: location)
                        .position(x: points[index].x, y: isHigh(index) ? 18 : 120)
                }
            }
        }
        .frame(height: 138)
    }
    
    private func isHigh(_ index: Int) -> Bool {
        return !index.isMultiple(of: 2)
    }
    
    private func point(at index: Int, width: CGFloat) -> CGPoint {
        return CGPoint(x: width * (0.095 + 0.135 * CGFloat(index)), y: isHigh(index) ? 52 : 88)
    }
    
    private func road(through points: ArraySlice<CGPoint>) -> Path {
        var path = Path()
        guard var last = points.first else { return path }
        path.move(to: last)
        
        for point in points.dropFirst() {
            let middle = (last.x + point.x) / 2
            path.addCurve(to: point,
                          control1: CGPoint(x: middle, y: last.y),
                          control2: CGPoint(x: middle, y: point.y))
            last = point
        }
        
        return path
    }
    
    @ViewBuilder
    private func stop(at index: Int) -> some View {
        if index == todayIndex {
            Image(.moneyBag)
                .resizable()
                .scaledToFit()
                .frame(width: 19, height: 19)
                .foregroundStyle(.black.opacity(0.85)) // On gold, in both modes
                .frame(width: 28, height: 28)
                .background(.themeGold, in: .circle)
                .padding(3)
                .background(.themeCard, in: .circle)
        } else {
            Circle()
                .fill(index < todayIndex ? .themeGoldText : .themeCard)
                .strokeBorder(.themeGoldText, lineWidth: 2.5)
                .frame(width: 14, height: 14)
        }
    }
    
    private func label(for location: RashidViewModel.RashidLocation) -> some View {
        VStack(spacing: -1) {
            Text(verbatim: location.shortDay)
            Text(verbatim: location.city)
        }
        .appFont(location == today ? .smallBold : .small)
        .foregroundStyle(location == today ? .themeText : .themeSecondaryText)
        .fixedSize()
    }
    
}

/// The same week as a list, for larger text.
struct RashidDaysView: View {
    
    let today: RashidViewModel.RashidLocation
    
    var body: some View {
        VStack(spacing: 6) {
            ForEach(RashidViewModel.RashidLocation.week, id: \.self) { location in
                HStack {
                    Text(verbatim: location.shortDay)
                    Spacer()
                    Text(verbatim: location.city)
                }
                .appFont(location == today ? .bodyBold : .body)
                .foregroundStyle(location == today ? .themeText : .themeSecondaryText)
            }
        }
    }
    
}

private extension RashidViewModel.RashidLocation {
    
    static let week: [Self] = [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday]
    
    var shortDay: String {
        return Calendar.current.shortStandaloneWeekdaySymbols[rawValue - 1]
    }
    
}

private struct RashidRoutePreview: View {
    var body: some View {
        VStack(spacing: 24) {
            RashidRouteView(today: .wednesday)
            RashidDaysView(today: .wednesday)
        }
        .frame(maxHeight: .infinity)
        .background(.themeCard)
    }
}

#Preview("Light Mode") {
    RashidRoutePreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    RashidRoutePreview()
        .preferredColorScheme(.dark)
}
