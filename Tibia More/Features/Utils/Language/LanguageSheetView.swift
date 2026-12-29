//
//  LanguageSheetView.swift
//  Tibia More
//

import SwiftUI

extension View {
    
    /// Changes the app's language in a bottom sheet, without leaving the app.
    func languageSheet(isPresented: Binding<Bool>) -> some View {
        sheet(isPresented: isPresented) {
            LanguageSheetView()
        }
    }
    
}

struct LanguageSheetView: View {
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ThemeSheet(title: "About.Language") {
            ChoiceList(options: AppLanguage.Languages.allCases, selection: AppLanguage.shared.language, name: \.name) { language in
                AppLanguage.shared.change(to: language)
                dismiss()
            }
        }
    }
    
}

private struct LanguageSheetPreview: View {
    var body: some View {
        Color.themeBackground
            .languageSheet(isPresented: .constant(true))
    }
}

#Preview("Light Mode") {
    LanguageSheetPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    LanguageSheetPreview()
        .preferredColorScheme(.dark)
}
