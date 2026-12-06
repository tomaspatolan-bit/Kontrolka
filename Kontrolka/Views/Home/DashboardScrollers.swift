//
//  DashboardScrollers.swift
//  Kontrolka
//
//  Widget = JEDEN rámeček (rounded card). Uvnitř něj se vodorovně stránkuje
//  obsah (jedna „stránka" vyplní celý widget, žádné prosakování sousedů),
//  pod obsahem tečky (poslední = „+"). N reálných stránek + „přidat" stránka;
//  „nekonečný" wrap přes velký virtuální rozsah (stránka = index % (počet+1)).
//

import SwiftUI
import SwiftData

struct WrapScroller<Page: View>: View {
    let realCount: Int
    let height: CGFloat
    let page: (Int) -> Page

    @State private var scrollPos: Int?
    private let virtual = 10_000

    init(
        realCount: Int,
        height: CGFloat,
        @ViewBuilder page: @escaping (Int) -> Page
    ) {
        self.realCount = realCount
        self.height = height
        self.page = page
    }

    // Reálné stránky + 1 „přidat".
    private var total: Int { realCount + 1 }

    private var activeIndex: Int {
        (((scrollPos ?? 0) % total) + total) % total
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 0) {
                    ForEach(0..<virtual, id: \.self) { i in
                        page(i % total)
                            .containerRelativeFrame(.horizontal)
                            .id(i)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
            .scrollPosition(id: $scrollPos)
            .frame(maxHeight: .infinity)

            // Tečky mají vždy rezervované místo, ať mají prázdné i plné widgety stejnou výšku.
            Group {
                if total > 1 { dots } else { Color.clear }
            }
            .frame(height: 20)
            .padding(.top, 8)
        }
        .padding(16)
        .frame(height: height)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.surfaceCardBase)
        )
        .shadow(color: .black.opacity(0.06), radius: 15, y: 6)
        .onAppear {
            guard scrollPos == nil else { return }
            let mid = virtual / 2
            scrollPos = mid - (mid % total) // začni na první reálné stránce
        }
    }

    private var dots: some View {
        HStack(spacing: 6) {
            ForEach(0..<total, id: \.self) { i in
                if i == realCount {
                    Image(systemName: "plus")
                        .scaledFont(size: 8, weight: .black)
                        .foregroundStyle(i == activeIndex ? Color.brandTextPrimary : Color.brandTextSecondary.opacity(0.6))
                } else {
                    Circle()
                        .fill(i == activeIndex ? Color.brandTextPrimary : Color.brandTextSecondary.opacity(0.5))
                        .frame(width: 7, height: 7)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .animation(.snappy, value: activeIndex)
        // Aktivní tečka je neutrální, ať nesplývá s barvami naléhavosti (barva jen pro urgenci)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(activeIndex == realCount ? "Stránka přidat, \(activeIndex + 1) z \(total)" : "Stránka \(activeIndex + 1) z \(total)")
    }
}

// MARK: - Ilustrace kategorie

struct CategoryArt: View {
    let category: Category

    var body: some View {
        if let name = category.illustrationName {
            Image(name)
                .resizable()
                .scaledToFit()
                .accessibilityHidden(true)
        } else {
            Image(systemName: category.iconName)
                .scaledFont(size: 36)
                .foregroundStyle(Color.brandAccent)
                .accessibilityHidden(true)
        }
    }
}

// MARK: - „Přidat" stránka (obsah, bez pozadí — pozadí drží widget)

struct AddContent: View {
    let title: String

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "plus.circle.fill")
                .scaledFont(size: 34)
                .foregroundStyle(Color.brandAccent)
            Text(title)
                .scaledFont(size: 15, weight: .semibold)
                .foregroundStyle(Color.brandAccent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Obsah velké karty vozidla (ilustrace vlevo, sloupec termínů vpravo)

struct VehicleThingContent: View {
    let thing: TrackedThing
    /// Klik na „+" u nepřidaného standardního termínu (předá typ termínu).
    let onAddDeadline: (String) -> Void

    private var addedItems: [TrackedItem] {
        thing.items.sorted { $0.dueDate < $1.dueDate }
    }

    // Standardní typy termínů kategorie, které ještě nejsou přidané.
    private var missingTypes: [String] {
        let addedTitles = Set(addedItems.map { $0.title })
        return thing.category.subcategorySuggestions.filter { !addedTitles.contains($0) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Řádek s názvem vozidla
            Text(thing.name)
                .scaledFont(size: 17, weight: .bold)
                .foregroundStyle(Color.brandTextPrimary)
                .lineLimit(1)

            // Dva sloupce: auto vlevo, výpis termínů vpravo (max 3 řádky; přidané mají přednost).
            HStack(alignment: .top, spacing: 14) {
                Image("IllustrationCar")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 104)
                    .accessibilityHidden(true)

                VStack(spacing: 10) {
                    ForEach(addedItems.prefix(3)) { item in
                        dateRow(item)
                    }
                    ForEach(missingTypes.prefix(max(0, 3 - min(addedItems.count, 3))), id: \.self) { type in
                        plusRow(type)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    // Přidaný termín: typ + datum vypršení.
    private func dateRow(_ item: TrackedItem) -> some View {
        HStack(spacing: 8) {
            Text(item.title)
                .scaledFont(size: 13, weight: .medium)
                .foregroundStyle(Color.brandTextPrimary)
                .lineLimit(1)
            Spacer(minLength: 6)
            Text(item.compactDeadline)
                .scaledFont(size: 13, weight: .semibold)
                .foregroundStyle(item.urgency.textColor)
                .lineLimit(1)
        }
    }

    // Nepřidaný standardní termín: typ + „+" (přidá rovnou z widgetu).
    private func plusRow(_ type: String) -> some View {
        HStack(spacing: 8) {
            Text(type)
                .scaledFont(size: 13, weight: .medium)
                .foregroundStyle(Color.brandTextSecondary)
                .lineLimit(1)
            Spacer(minLength: 6)
            Button {
                onAddDeadline(type)
            } label: {
                Image(systemName: "plus.circle.fill")
                    .scaledFont(size: 16)
                    .foregroundStyle(Color.brandAccent)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Přidat termín \(type)")
        }
    }
}

// MARK: - Obsah malé karty věci (mazlíček, domácnost): jméno + nejbližší termín

struct SmallThingContent: View {
    let thing: TrackedThing

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            CategoryArt(category: thing.category)
                .frame(maxWidth: .infinity)
                .frame(height: 64)

            Text(thing.name)
                .scaledFont(size: 15, weight: .semibold)
                .foregroundStyle(Color.brandTextPrimary)
                .lineLimit(1)

            if let nearest = thing.nearestItem {
                HStack(spacing: 5) {
                    Circle().fill(nearest.urgency.color).frame(width: 7, height: 7)
                    TitleDeadlineText(title: nearest.title, deadline: nearest.compactDeadline)
                        .scaledFont(size: 13, weight: .semibold)
                        .foregroundStyle(nearest.urgency.textColor)
                        .lineLimit(1)
                }
            } else {
                Text("Zatím žádný termín")
                    .scaledFont(size: 13)
                    .foregroundStyle(Color.brandTextSecondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

// MARK: - Obsah malé karty ploché položky (doklad, ostatní)

struct SmallItemContent: View {
    let item: TrackedItem

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            CategoryArt(category: item.category)
                .frame(maxWidth: .infinity)
                .frame(height: 64)

            Text(item.title)
                .scaledFont(size: 15, weight: .semibold)
                .foregroundStyle(Color.brandTextPrimary)
                .lineLimit(1)

            HStack(spacing: 5) {
                Circle().fill(item.urgency.color).frame(width: 7, height: 7)
                Text(item.compactDeadline)
                    .scaledFont(size: 13, weight: .semibold)
                    .foregroundStyle(item.urgency.textColor)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

// MARK: - Název termínu a lhůta na jednom řádku

/// „Revize kotle · za 24 dní“: při nedostatku místa se zkracuje název, lhůta zůstane celá.
/// Písmo a barvu dědí z okolí (`.font`, `.foregroundStyle`).
struct TitleDeadlineText: View {
    let title: String
    let deadline: String

    var body: some View {
        HStack(spacing: 0) {
            Text("\(title) · ")
                .lineLimit(1)
                .truncationMode(.tail)
            Text(deadline)
                .lineLimit(1)
                .fixedSize()
                .layoutPriority(1)
        }
        .accessibilityElement(children: .combine)
    }
}
