//
//  ResultCardView.swift
//  Tibia More
//

import SwiftUI

struct ResultFact {
    let title: LocalizedStringKey
    let value: String
}

/// The answer of a calculator: one big number, and the facts that go with it.
struct ResultCardView<Picture: View, Extra: View>: View {
    
    let caption: LocalizedStringKey?
    let result: Text
    let detail: Text
    let facts: [ResultFact]
    let color: Color
    let picture: Picture
    let extra: Extra
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    init(caption: LocalizedStringKey? = nil,
         result: Text,
         detail: Text,
         facts: [ResultFact],
         color: Color,
         @ViewBuilder picture: () -> Picture,
         @ViewBuilder extra: () -> Extra = { EmptyView() }) {
        self.caption = caption
        self.result = result
        self.detail = detail
        self.facts = facts
        self.color = color
        self.picture = picture()
        self.extra = extra()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 0) {
                    if let caption {
                        Text(caption)
                            .appFont(.secondary)
                    }
                    
                    result
                        .appFont(.number, size: 56)
                        .lineLimit(1)
                        .minimumScaleFactor(0.4)
                    
                    detail
                        .appFont(.bodyBold)
                        .fixedSize(horizontal: false, vertical: true) // Otherwise the largest text sizes cut it
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
                
                if !dynamicTypeSize.isAccessibilitySize {
                    picture
                        .accessibilityHidden(true)
                }
            }
            
            extra
            
            if !facts.isEmpty {
                Rectangle()
                    .fill(.themeCream.opacity(0.28))
                    .frame(height: 1)
                
                factsRow
            }
        }
        .foregroundStyle(.themeCream)
        .padding(16)
        .background(color, in: .rect(cornerRadius: 22))
    }
    
    private var factsRow: some View {
        factsLayout {
            ForEach(facts.indices, id: \.self) { index in
                if index > 0 {
                    Spacer(minLength: 0)
                }
                
                VStack(alignment: .leading, spacing: 0) {
                    Text(facts[index].title)
                        .appFont(.small)
                    
                    Text(verbatim: facts[index].value)
                        .appFont(.bodyBold)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
    
    private var factsLayout: AnyLayout {
        if dynamicTypeSize.isAccessibilitySize {
            return AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
        }
        
        return AnyLayout(HStackLayout(alignment: .top, spacing: 8))
    }
    
}

private struct ResultCardPreview: View {
    var body: some View {
        ResultCardView(result: Text("Experience.Days \(13)"),
                       detail: Text(verbatim: "186,847,500 EXP"),
                       facts: [ResultFact(title: "Experience.HuntingTime", value: "37h 22min")],
                       color: .themeGreen) {
            Image(.levelStairs)
        }
        .padding()
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    ResultCardPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    ResultCardPreview()
        .preferredColorScheme(.dark)
}
