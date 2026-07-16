//
//  Theme.swift
//  PetPet
//

import SwiftUI

extension Color {
    /// Brand purple from the design's colour scheme (#735084).
    static let brand = Color(red: 0x73 / 255, green: 0x50 / 255, blue: 0x84 / 255)
    static let brandLight = Color(red: 0xA8 / 255, green: 0x8B / 255, blue: 0xB8 / 255)
    static let cream = Color(red: 0xF7 / 255, green: 0xF3 / 255, blue: 0xEE / 255)
    static let card = Color(red: 0xFF / 255, green: 0xFD / 255, blue: 0xFB / 255)
    static let ink = Color(red: 0x2D / 255, green: 0x2A / 255, blue: 0x32 / 255)
}

struct CardBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Color.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .shadow(color: .black.opacity(0.05), radius: 8, y: 3)
    }
}

extension View {
    func petCard() -> some View { modifier(CardBackground()) }
}
