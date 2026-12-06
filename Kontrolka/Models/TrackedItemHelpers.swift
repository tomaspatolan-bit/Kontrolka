//
//  TrackedItemHelpers.swift
//  Kontrolka
//
//  Created by Tomáš PATOLÁN on 04.09.2026.
//

import SwiftUI
import Foundation

enum Urgency: Equatable {
    case critical  // < 7 dní
    case warning   // < 30 dní
    case normal    // 30+ dní
    
    /// Barva pro ikony, tečky a další plochy (brand color)
    var color: Color {
        switch self {
        case .critical: return .urgencyCriticalFill
        case .warning: return .urgencyWarningFill
        case .normal: return .urgencyNormalFill
        }
    }
    
    /// Barva pro text s lepším kontrastem (brand color)
    var textColor: Color {
        switch self {
        case .critical: return .urgencyCriticalText
        case .warning: return .urgencyWarningText
        case .normal: return .urgencyNormalText
        }
    }
}

extension Category {
    /// Název ilustrace v asset katalogu (nil = kategorie nemá vlastní ilustraci)
    var illustrationName: String? {
        switch self {
        case .vehicle: return "IllustrationCar"
        case .pet: return "IllustrationPet"
        case .homeMaintenance: return "IllustrationHouse"
        case .document: return "IllustrationDocuments"
        case .other: return "IllustrationOther"
        case .insurance, .warranty: return nil
        }
    }

    /// Titulek widgetu na Domů (může se lišit od rawValue)
    var widgetTitle: String {
        switch self {
        case .document: return "Doklady"
        default: return rawValue
        }
    }
}

/// České skloňování počtu dní po předložce „za“: 1 den / 2–4 dny / 5+ dní.
func czechDays(_ n: Int) -> String {
    switch n {
    case 1: return "1 den"
    case 2...4: return "\(n) dny"
    default: return "\(n) dní"
    }
}

extension TrackedItem {
    /// Počet kalendářních dní do termínu (od dnešní půlnoci k půlnoci dne termínu).
    /// Nezávisí na hodině: termín pozítří je „za 2 dny“ ráno i večer.
    var daysUntilDue: Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let due = calendar.startOfDay(for: dueDate)
        return calendar.dateComponents([.day], from: today, to: due).day ?? 0
    }

    /// Kompaktní text termínu pro widgety ("za 5 dní", "zítra", "po termínu")
    var shortDeadline: String {
        let days = daysUntilDue
        if days < 0 { return "po termínu" }
        if days == 0 { return "dnes" }
        if days == 1 { return "zítra" }
        return "za \(czechDays(days))"
    }

    /// Krátká platnost dokladu jako „MM/RR" (např. „10/32") — doklady mají obvykle jen měsíc a rok.
    var validityShort: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "cs_CZ")
        formatter.dateFormat = "MM/yy"
        return formatter.string(from: dueDate)
    }

    /// Sloupcový formát pro karty: do 30 dní počet dní, jinak přímo datum.
    var compactDeadline: String {
        let days = daysUntilDue
        if days < 0 { return "po termínu" }
        if days == 0 { return "dnes" }
        if days == 1 { return "zítra" }
        if days <= 30 { return "za \(czechDays(days))" }
        return dueDate.formatted(date: .abbreviated, time: .omitted)
    }

    var urgency: Urgency {
        let daysRemaining = daysUntilDue
        
        if daysRemaining < 7 {
            return .critical
        } else if daysRemaining < 30 {
            return .warning
        } else {
            return .normal
        }
    }
    
    var dueDateFormatted: String {
        let daysRemaining = daysUntilDue
        
        if daysRemaining < 0 {
            let ago = abs(daysRemaining)
            return ago == 1 ? "Vypršelo včera" : "Vypršelo před \(ago) dny"
        } else if daysRemaining == 0 {
            return "Vyprší dnes"
        } else if daysRemaining == 1 {
            return "Vyprší zítra"
        } else if daysRemaining <= 30 {
            return "Vyprší za \(czechDays(daysRemaining))"
        } else {
            return dueDate.formatted(date: .abbreviated, time: .omitted)
        }
    }
}
