//
//  ExerciseWeaponButton.swift
//  Tibia More
//

import SwiftUI

struct ExerciseWeaponButton: View {
    
    let weapon: ExerciseWeapon
    /// Which kind of weapon to draw.
    let skill: Skill
    @Binding var selection: ExerciseWeapon
    
    private var isSelected: Bool {
        return weapon == selection
    }
    
    var body: some View {
        Button {
            selection = weapon
        } label: {
            VStack(spacing: 0) {
                pictures
                
                Text(verbatim: weapon.name)
                    .appFont(.bodyBold)
                
                Text("Exercise.Charges \(weapon.charges.formattedNumber)")
                    .appFont(.small)
                    .foregroundStyle(.themeSecondaryText)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(8)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.themeCard, in: .rect(cornerRadius: 16))
            .overlay {
                if isSelected {
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(.themeGoldText, lineWidth: 2.5)
                }
            }
            .contentShape(.rect(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
    
    private var pictures: some View {
        HStack(spacing: 0) {
            ForEach(0..<weapon.size, id: \.self) { _ in
                skill.image
                    .resizable()
                    .scaledToFit()
                    .frame(width: 21, height: 21)
            }
        }
        .frame(height: 24)
        .foregroundStyle(isSelected ? .themeAccent : .themeSecondaryText)
        .accessibilityHidden(true)
    }
    
}

extension ExerciseWeapon {
    
    /// A name from the game, so it isn't translated.
    var name: String {
        return rawValue.capitalized
    }
    
}

private extension ExerciseWeapon {
    
    /// How many weapons the picture shows.
    var size: Int {
        switch self {
        case .regular:
            return 1
        case .durable:
            return 2
        case .lasting:
            return 3
        }
    }
    
}

private extension Skill {
    var image: Image {
        switch self {
        case .magic:
            return Image(.vocationSorcerer)
        case .melee:
            return Image(.vocationKnight)
        case .fist:
            return Image(.vocationMonk)
        case .distance:
            return Image(.vocationPaladin)
        case .shielding:
            return Image(systemName: .SFImages.shield)
        }
    }
}

private struct ExerciseWeaponPreview: View {
    @State private var weapon: ExerciseWeapon = .durable
    
    var body: some View {
        FieldRow(spacing: 8) {
            ForEach(ExerciseWeapon.allCases, id: \.self) {
                ExerciseWeaponButton(weapon: $0, skill: .melee, selection: $weapon)
            }
        }
        .padding()
        .frame(maxHeight: .infinity)
        .background(.themeBackground)
    }
}

#Preview("Light Mode") {
    ExerciseWeaponPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    ExerciseWeaponPreview()
        .preferredColorScheme(.dark)
}
