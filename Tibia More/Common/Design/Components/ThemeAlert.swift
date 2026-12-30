//
//  ThemeAlert.swift
//  Tibia More
//

import SwiftUI

extension View {
    
    /// Asks before something that can't be undone. It covers the whole screen, with the tab bar, like the system's alert.
    func themeAlert(_ title: LocalizedStringKey,
                    message: LocalizedStringKey,
                    systemImage: String,
                    confirmTitle: LocalizedStringKey,
                    isPresented: Binding<Bool>,
                    confirm: @escaping () -> Void) -> some View {
        modifier(ThemeAlertModifier(isPresented: isPresented, confirm: confirm, alert: { finish in
            ThemeAlert(title: title, message: message, systemImage: systemImage, confirmTitle: confirmTitle, finish: finish)
        }))
    }
    
}

/// The cover appears at once, without sliding up, so that the alert can fade in by itself.
private struct ThemeAlertModifier: ViewModifier {
    
    @Binding var isPresented: Bool
    let confirm: () -> Void
    let alert: (_ finish: @escaping (_ isConfirmed: Bool) -> Void) -> ThemeAlert
    
    @State private var isCovering: Bool = false
    @State private var isConfirmed: Bool = false
    
    func body(content: Content) -> some View {
        content
            .onChange(of: isPresented) {
                cover(isPresented)
            }
            .fullScreenCover(isPresented: $isCovering, onDismiss: finish) {
                alert { isConfirmed in
                    self.isConfirmed = isConfirmed
                    cover(false)
                }
                .presentationBackground(.clear)
            }
    }
    
    private func cover(_ isCovering: Bool) {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        
        withTransaction(transaction) {
            self.isCovering = isCovering
        }
    }
    
    /// Only after the cover is gone, because confirming may also close the screen behind it.
    private func finish() {
        isPresented = false
        
        if isConfirmed {
            isConfirmed = false
            confirm()
        }
    }
    
}

private struct ThemeAlert: View {
    
    let title: LocalizedStringKey
    let message: LocalizedStringKey
    let systemImage: String
    let confirmTitle: LocalizedStringKey
    /// Called after the alert has faded out.
    let finish: (_ isConfirmed: Bool) -> Void
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isVisible: Bool = false
    @AccessibilityFocusState private var isTitleFocused: Bool
    
    var body: some View {
        ZStack {
            Color.black
                .opacity(isVisible ? 0.55 : 0)
                .ignoresSafeArea()
                .accessibilityHidden(true)
            
            ViewThatFits(in: .vertical) {
                card
                
                ScrollView { // Only for very large text
                    card
                }
            }
            .padding(24)
            .opacity(isVisible ? 1 : 0)
            .scaleEffect(isVisible || reduceMotion ? 1 : 0.92)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.2)) {
                isVisible = true
            }
            isTitleFocused = true
        }
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape) {
            close(isConfirmed: false)
        }
    }
    
    private var card: some View {
        VStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.title2.weight(.medium))
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .foregroundStyle(.themeCream)
                .frame(width: 60, height: 60)
                .background(.themeRed, in: .circle)
                .accessibilityHidden(true)
            
            VStack(spacing: 6) {
                Text(title)
                    .appFont(.sectionTitle)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityFocused($isTitleFocused)
                
                Text(message)
                    .appFont(.body)
                    .foregroundStyle(.themeSecondaryText)
            }
            
            FieldRow(spacing: 10) {
                Button("App.Cancel", role: .cancel) {
                    close(isConfirmed: false)
                }
                .buttonStyle(ThemeSecondaryButtonStyle())
                
                Button(confirmTitle, role: .destructive) {
                    close(isConfirmed: true)
                }
                .buttonStyle(ThemePrimaryButtonStyle())
            }
            .padding(.top, 6)
        }
        .foregroundStyle(.themeText)
        .multilineTextAlignment(.center)
        .padding(20)
        .frame(maxWidth: 360)
        .background(.themeCard, in: .rect(cornerRadius: 24))
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .strokeBorder(.themeLine)
        }
    }
    
    private func close(isConfirmed: Bool) {
        guard isVisible else { return }
        
        withAnimation(.easeIn(duration: 0.15)) {
            isVisible = false
        } completion: {
            finish(isConfirmed)
        }
    }
    
}

private struct ThemeAlertPreview: View {
    @State private var isPresented: Bool = false
    
    var body: some View {
        Button("Characters.ClearAll") {
            isPresented = true
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.themeBackground)
        .themeAlert("Characters.Clear",
                    message: "Error.Undone",
                    systemImage: .SFImages.trash,
                    confirmTitle: "Characters.ClearAll",
                    isPresented: $isPresented) {}
        .onAppear {
            isPresented = true
        }
    }
}

#Preview("Light Mode") {
    ThemeAlertPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    ThemeAlertPreview()
        .preferredColorScheme(.dark)
}
