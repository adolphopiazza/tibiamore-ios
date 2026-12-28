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
struct ResultCardView<Picture: View>: View {
    
    let result: LocalizedStringKey
    let detail: String
    let facts: [ResultFact]
    let color: Color
    @ViewBuilder let picture: Picture
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(result)
                        .appFont(.number, size: 56)
                        .lineLimit(1)
                        .minimumScaleFactor(0.4)
                    
                    Text(verbatim: detail)
                        .appFont(.bodyBold)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
                
                if !dynamicTypeSize.isAccessibilitySize {
                    picture
                        .accessibilityHidden(true)
                }
            }
            
            Rectangle()
                .fill(.themeCream.opacity(0.28))
                .frame(height: 1)
            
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
        .foregroundStyle(.themeCream)
        .padding(16)
        .background(color, in: .rect(cornerRadius: 22))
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
        ResultCardView(result: "Experience.Days \(13)",
                       detail: "186,847,500 EXP",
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
