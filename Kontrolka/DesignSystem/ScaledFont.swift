//
//  ScaledFont.swift
//  Kontrolka
//
//  Systémové písmo v pevné velikosti z Figmy, které se ale škáluje s Dynamic Type
//  (Nastavení › Zobrazení a jas › Velikost textu). Výchozí velikost odpovídá Figmě.
//  Celá appka má strop velikosti v KontrolkaApp (dashboard má widgety pevné výšky).
//

import SwiftUI

private struct ScaledSystemFont: ViewModifier {
    @ScaledMetric private var size: CGFloat
    private let weight: Font.Weight

    init(size: CGFloat, weight: Font.Weight) {
        // Velké titulky rostou pomaleji než běžný text, stejně jako systémové styly.
        _size = ScaledMetric(wrappedValue: size, relativeTo: size >= 22 ? .title2 : .body)
        self.weight = weight
    }

    func body(content: Content) -> some View {
        content.font(.system(size: size, weight: weight))
    }
}

extension View {
    /// Náhrada za `.font(.system(size:weight:))`, která respektuje Dynamic Type.
    func scaledFont(size: CGFloat, weight: Font.Weight = .regular) -> some View {
        modifier(ScaledSystemFont(size: size, weight: weight))
    }
}
