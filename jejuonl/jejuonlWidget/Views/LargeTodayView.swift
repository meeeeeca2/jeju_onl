import SwiftUI

struct LargeTodayView: View {
    let snapshot: DischargeSnapshot

    var body: some View {
        let extra = Self.weekExtra(from: snapshot)
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                WidgetStatusMark(window: snapshot.window, compact: true)
                Spacer(minLength: 6)
                Text("\(snapshot.city.koreanName) · \(snapshot.dischargeWeekday.shortKoreanName)")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }

            hero
                .padding(.top, 8)

            if let extra {
                weekRow(extra.days)
                    .padding(.top, 8)
                Text(extra.nextDayLine)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .padding(.top, 6)
            }
        }
        .padding(12)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(largeAccessibility(extra: extra))
    }

    private var hero: some View {
        HStack(alignment: .center, spacing: 10) {
            heroIcons
            VStack(alignment: .leading, spacing: 2) {
                Text(heroNames)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                Text(heroTime)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.primary)
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)
                Text(heroMeta)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                alwaysOnIcons
                    .padding(.top, 4)
            }
            Spacer(minLength: 0)
        }
    }

    @ViewBuilder
    private var heroIcons: some View {
        let items = snapshot.restrictedItems
        switch items.count {
        case 0:
            EmptyView()
        case 1:
            WidgetItemImage(item: items[0], side: 72, corner: 20)
        default:
            HStack(spacing: -14) {
                ForEach(Array(items.prefix(3).enumerated()), id: \.element) { index, item in
                    WidgetItemImage(item: item, side: 56, corner: 16)
                        .zIndex(Double(index))
                }
            }
        }
    }

    private var alwaysOnIcons: some View {
        HStack(spacing: 4) {
            ForEach(snapshot.alwaysOnItems, id: \.self) { item in
                WidgetItemImage(item: item, side: 24, corner: 7)
            }
        }
    }

    private var heroNames: String {
        let names = snapshot.restrictedItems.map(\.koreanName)
        return names.isEmpty ? "오늘은 제한 품목 없음" : names.joined(separator: " · ")
    }

    private var heroTime: String {
        switch snapshot.window {
        case .open:
            return WidgetClockText.hm(snapshot.windowClose)
        case .beforeOpen:
            return WidgetClockText.hm(snapshot.windowOpen)
        }
    }

    private var heroMeta: String {
        switch snapshot.window {
        case .open:
            return "까지 · \(WidgetClockText.windowRange(open: snapshot.windowOpen, close: snapshot.windowClose))"
        case .beforeOpen:
            return "시작 · \(WidgetClockText.windowRange(open: snapshot.windowOpen, close: snapshot.windowClose))"
        }
    }

    private func weekRow(_ days: [DischargeSnapshot]) -> some View {
        HStack(spacing: 3) {
            ForEach(days, id: \.dischargeDayStart) { day in
                let isToday = day.dischargeDayStart == snapshot.dischargeDayStart
                VStack(spacing: 3) {
                    Text(day.dischargeWeekday.shortKoreanName)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(isToday ? WidgetPalette.hallabongInk : Color.secondary)
                    if let first = day.restrictedItems.first {
                        WidgetItemImage(item: first, side: 28, corner: 8)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 3)
                .background {
                    if isToday {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(WidgetPalette.hallabong.opacity(0.16))
                    }
                }
            }
        }
        .padding(.top, 8)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.primary.opacity(0.12))
                .frame(height: 1)
        }
    }

    private func largeAccessibility(extra: WeekExtra?) -> String {
        var parts = [WidgetCopy.statusAccessibility(snapshot), snapshot.city.koreanName, heroTime, heroMeta]
        if let extra {
            parts.append(extra.nextDayLine)
        }
        return parts.joined(separator: ", ")
    }

    private static func weekExtra(from snapshot: DischargeSnapshot) -> WeekExtra? {
        guard let catalog = try? ScheduleCatalog.load(),
              let engine = try? ScheduleEngine(catalog: catalog) else {
            return nil
        }
        let days = engine.week(city: snapshot.city, containing: snapshot.now)
        let next = engine.snapshot(city: snapshot.city, now: snapshot.nextRestrictedChange)
        let names = next.restrictedItems.map(\.koreanName).joined(separator: " · ")
        let weekday = next.dischargeWeekday.koreanName
        let nextDayLine = names.isEmpty ? weekday : "\(weekday) \(names)"
        return WeekExtra(days: days, nextDayLine: nextDayLine)
    }

    private struct WeekExtra {
        var days: [DischargeSnapshot]
        var nextDayLine: String
    }
}
