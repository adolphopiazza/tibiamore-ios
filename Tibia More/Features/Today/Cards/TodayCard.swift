//
//  TodayCard.swift
//  Tibia More
//

import SwiftUI

/// Shows a card's content when it is loaded, and until then a spinner or an error with a button to try again.
struct TodayCard<Value, Content: View>: View {
    
    let state: CardState<Value>
    let retry: () async -> Void
    @ViewBuilder let content: (Value) -> Content
    
    init(state: CardState<Value>, retry: @escaping () async -> Void, @ViewBuilder content: @escaping (Value) -> Content) {
        self.state = state
        self.retry = retry
        self.content = content
    }
    
    /// For the view model's methods that can also refresh.
    init(state: CardState<Value>, retry: @escaping (Bool) async -> Void, @ViewBuilder content: @escaping (Value) -> Content) {
        self.init(state: state, retry: { await retry(false) }, content: content)
    }
    
    var body: some View {
        switch state {
        case .loading:
            ProgressView()
                .frame(maxWidth: .infinity, minHeight: 56)
                .themeCard()
        case .loaded(let value):
            content(value)
        case .failed:
            LoadErrorView(retry: retry)
                .themeCard()
        }
    }
    
}

struct LoadErrorView: View {
    
    let retry: () async -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            Text("Today.LoadError")
                .appFont(.body)
            
            Button {
                Task { await retry() }
            } label: {
                Text("App.TryAgain")
                    .appFont(.bodyBold)
                    .foregroundStyle(.themeAccent)
                    .padding(.horizontal, 16)
                    .frame(minHeight: 44)
                    .contentShape(.rect)
            }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
    }
    
}

private struct TodayCardPreview: View {
    var body: some View {
        VStack {
            TodayCard(state: CardState<String>.loading, retry: {}) { Text(verbatim: $0) }
            TodayCard(state: CardState<String>.failed, retry: {}) { Text(verbatim: $0) }
        }
        .padding()
        .foregroundStyle(.themeText)
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    TodayCardPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    TodayCardPreview()
        .preferredColorScheme(.dark)
}
