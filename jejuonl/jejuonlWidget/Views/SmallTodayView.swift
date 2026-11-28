import SwiftUI
import AppIntents

struct SmallTodayView: View {
    let snapshot: DischargeSnapshot
    var frontItem: WasteItem? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                WidgetStatusMark(window: snapshot.window, compact: false)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                Spacer(minLength: 4)
                Text(snapshot.dischargeWeekday.shortKoreanName)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(snapshot.city.koreanName), \(WidgetCopy.statusAccessibility(snapshot))")
            .padding(.horizontal, 6)
            stage
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(8)
        .clipped()
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder
    private var stage: some View {
        let items = snapshot.restrictedItems
        switch items.count {
        case 0:
            Text("오늘은 제한 품목 없음")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case 1:
            SmallFittedBadge(item: items[0])
        default:
            SmallFittedFan(snapshot: snapshot, items: Array(items.prefix(3)), frontItem: frontItem)
        }
    }
}

private struct SmallFittedBadge: View {
    let item: WasteItem

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            WidgetItemWithNameBadge(item: item, side: side, corner: side * 0.25)
                .frame(width: geo.size.width, height: geo.size.height)
        }
    }
}

private struct SmallFittedFan: View {
    let snapshot: DischargeSnapshot
    let items: [WasteItem]
    let frontItem: WasteItem?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geo in
            let count = CGFloat(max(items.count, 1))
            let overlap: CGFloat = min(36, geo.size.width * 0.28)
            let side = min(geo.size.height, (geo.size.width + overlap * (count - 1)) / count)
            let front = frontItem.flatMap { items.firstIndex(of: $0) } ?? items.count - 1
            ZStack(alignment: .bottomTrailing) {
                HStack(spacing: -overlap) {
                    ForEach(Array(items.enumerated()), id: \.element) { index, item in
                        WidgetItemWithNameBadge(item: item, side: side, corner: side * 0.28)
                            .zIndex(-Double(abs(index - front)))
                    }
                }
                .accessibilityHidden(true)
                .id(front)
                .transition(.opacity)
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: front)

                // WidgetKit receives separate, nonoverlapping button regions.
                HStack(spacing: 0) {
                    ForEach(Array(items.enumerated()), id: \.element) { index, item in
                        if index == front {
                            Color.clear
                                .frame(width: side, height: side)
                                .allowsHitTesting(false)
                                .accessibilityLabel("\(item.koreanName), 맨 앞")
                                .accessibilityElement(children: .ignore)
                        } else {
                            Button(intent: RevealItemIntent(snapshot: snapshot, item: item)) {
                                Color.clear
                                    .frame(width: max(0, side - overlap), height: side)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("\(item.koreanName) 앞으로 보기")
                        }
                    }
                }
                if snapshot.restrictedItems.count > 2 {
                    Text("\(snapshot.restrictedItems.count)")
                        .font(.system(size: 10, weight: .heavy))
                        .foregroundStyle(.white)
                        .frame(minWidth: 18, minHeight: 18)
                        .padding(.horizontal, 4)
                        .background(WidgetPalette.hallabong, in: Capsule())
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }
}
