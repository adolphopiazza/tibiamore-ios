//
//  SegmentedChoice.swift
//  Tibia More
//

import SwiftUI

/// Picks one of a few options. They stack when their names don't fit side by side.
struct SegmentedChoice<Option: Hashable>: View {
    
    let options: [Option]
    @Binding var selection: Option
    let title: (Option) -> LocalizedStringKey
    
    var body: some View {
        ViewThatFits(in: .horizontal) {
            EqualWidthRow {
                buttons
            }
            
            VStack(spacing: 0) {
                buttons
            }
        }
        .padding(3)
        .background(.themeField, in: .rect(cornerRadius: 23))
        .accessibilityElement(children: .contain)
    }
    
    private var buttons: some View {
        ForEach(options, id: \.self) { option in
            let isSelected = option == selection
            
            Button {
                selection = option
            } label: {
                Text(title(option))
                    .appFont(isSelected ? .secondaryBold : .secondary)
                    .foregroundStyle(isSelected ? .themeText : .themeSecondaryText)
                    .padding(.horizontal, 8)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background {
                        if isSelected {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.themeSelected)
                                .shadow(color: .black.opacity(0.2), radius: 2, y: 1)
                        }
                    }
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(isSelected ? .isSelected : [])
        }
    }
    
}

/// Its ideal width gives every view as much room as the widest one needs, so a name never has to break to fit.
private struct EqualWidthRow: Layout {
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let widest = subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
        let width = proposal.width ?? widest * CGFloat(subviews.count)
        let column = ProposedViewSize(width: width / CGFloat(max(subviews.count, 1)), height: nil)
        let height = subviews.map { $0.sizeThatFits(column).height }.max() ?? 0
        
        return CGSize(width: width, height: height)
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let width = bounds.width / CGFloat(max(subviews.count, 1))
        
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + width * CGFloat(index), y: bounds.minY),
                          proposal: ProposedViewSize(width: width, height: bounds.height))
        }
    }
    
}

private struct SegmentedChoicePreview: View {
    @State private var vocation: Vocation = .knight
    
    var body: some View {
        VStack {
            SegmentedChoice(options: [.knight, .paladin, .druid], selection: $vocation) { $0.name.localized }
            SegmentedChoice(options: Vocation.allCases, selection: $vocation) { $0.name.localized }
                .frame(width: 300)
        }
        .padding()
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    SegmentedChoicePreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    SegmentedChoicePreview()
        .preferredColorScheme(.dark)
}
