//
//  DemoData.swift
//  Kontrolka
//
//  Ukázková data pro snímky obrazovek (portfolio, App Store). Zapne se jen
//  spouštěcím argumentem `-demoData`, který posílá UI test DemoScreenshotTests.
//  Data žijí v paměti (in-memory store), skutečná data uživatele se nedotknou.
//  Notifikace se pro ukázková data záměrně neplánují: nic se neukládá
//  a po ukončení aplikace data zmizí, takže by zůstaly jen osiřelé notifikace.
//

import Foundation
import SwiftData

enum DemoData {
    static var isEnabled: Bool {
        ProcessInfo.processInfo.arguments.contains("-demoData")
    }

    @MainActor
    static func seed(into context: ModelContext) {
        let existing = (try? context.fetchCount(FetchDescriptor<TrackedItem>())) ?? 0
        guard existing == 0 else { return }

        func days(_ n: Int) -> Date {
            // Konec dne, ať počet dní sedí bez ohledu na hodinu, kdy se snímek fotí
            let start = Calendar.current.startOfDay(for: Date())
            let day = Calendar.current.date(byAdding: .day, value: n + 1, to: start) ?? start
            return day.addingTimeInterval(-60)
        }

        // Uživatel
        let person = Person(
            name: UserDefaults.standard.string(forKey: ProfileStorage.nameKey) ?? "Tomáš",
            birthDateISO: UserDefaults.standard.string(forKey: ProfileStorage.birthDateKey) ?? "",
            isPrimary: true
        )
        context.insert(person)

        // Vozidlo
        let car = TrackedThing(name: "Škoda Octavia", category: .vehicle)
        context.insert(car)
        let carItems: [(String, Int, String?)] = [
            ("Přezutí pneu", 3, "Zimní pneu jsou ve sklepě."),
            ("STK", 12, "Objednat v servisu na Vinohradské."),
            ("Dálniční známka", 54, nil),
            ("Povinné ručení", 140, nil),
            ("Výměna oleje", 210, nil),
        ]
        for (title, d, note) in carItems {
            context.insert(TrackedItem(title: title, category: .vehicle, subcategory: title, dueDate: days(d), note: note, thing: car))
        }

        // Domácnost
        let home = TrackedThing(name: "Byt", category: .homeMaintenance)
        context.insert(home)
        context.insert(TrackedItem(title: "Revize kotle", category: .homeMaintenance, subcategory: "Revize kotle", dueDate: days(25), thing: home))
        context.insert(TrackedItem(title: "Revize komína", category: .homeMaintenance, subcategory: "Revize komína", dueDate: days(90), thing: home))

        // Mazlíček
        let pet = TrackedThing(name: "Rex", category: .pet)
        context.insert(pet)
        context.insert(TrackedItem(title: "Očkování", category: .pet, subcategory: "Očkování", dueDate: days(20), thing: pet))
        context.insert(TrackedItem(title: "Odčervení", category: .pet, subcategory: "Odčervení", dueDate: days(45), thing: pet))

        // Doklady
        let docs: [(String, Int)] = [
            ("Cestovní pas", 60),
            ("Občanský průkaz", 400),
            ("Řidičský průkaz", 900),
        ]
        for (title, d) in docs {
            context.insert(TrackedItem(title: title, category: .document, subcategory: title, dueDate: days(d), person: person))
        }

        // Ploché kategorie
        context.insert(TrackedItem(title: "Cestovní pojištění", category: .insurance, subcategory: "Cestovní", dueDate: days(33)))
        context.insert(TrackedItem(title: "Záruka na pračku", category: .warranty, subcategory: "Spotřebič", dueDate: days(160)))
        context.insert(TrackedItem(title: "Vrátit knihy do knihovny", category: .other, dueDate: days(1)))
        context.insert(TrackedItem(title: "Zaplatit poplatek za odpad", category: .other, dueDate: days(0)))
        context.insert(TrackedItem(title: "Prodloužit parkovací kartu", category: .other, dueDate: days(-2)))

        try? context.save()
    }
}
