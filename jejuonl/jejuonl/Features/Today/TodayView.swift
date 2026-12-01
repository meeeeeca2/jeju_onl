import SwiftUI

struct TodayView: View {
    @Environment(AppModel.self) private var model
    @State private var selectedItem: ItemDetailSelection?
    @State private var showsWidgetGuide = false

    var body: some View {
        TimelineView(.periodic(from: .now, by: 15)) { context in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let city = model.settings.city {
                        HStack {
                            CitySegment(selection: city, onChange: model.selectCity)
                                .fixedSize()
                            Spacer()
                            if model.hasTodayWidget != false {
                                Button("위젯 사용법") { showsWidgetGuide = true }
                                    .font(.subheadline)
                                    .foregroundStyle(Palette.sea)
                                    .frame(minHeight: 44)
                            }
                        }
                    }
                    if model.settings.city == nil {
                        CityPickerCards(onSelect: model.selectCity)
                            .padding(.top, 12)
                    } else if let error = model.loadError {
                        loadErrorView(error)
                    } else if let engine = model.engine, let city = model.settings.city {
                        todayBody(engine: engine, city: city, now: context.date)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .scrollIndicators(.hidden)
            .background(AppBackground())
        }
        .sheet(isPresented: $showsWidgetGuide) {
            WidgetGuideSheet()
        }
        .sheet(item: $selectedItem) { selection in
            if let city = model.settings.city {
                ItemDetailSheet(item: selection.item, city: city)
            }
        }
    }

    @ViewBuilder
    private func todayBody(engine: ScheduleEngine, city: CityID, now: Date) -> some View {
        let snapshot = engine.snapshot(city: city, now: now)
        let stale = model.catalog.map { CatalogFreshness.isStale(verifiedAt: $0.verifiedAt, now: now) } ?? false

        ScreenDateLine(text: DischargeDayText.header(weekday: snapshot.dischargeWeekday, dischargeDayStart: snapshot.dischargeDayStart))

        if stale {
            staleBanner
        }

        statusCard(snapshot: snapshot, now: now)
            .padding(.bottom, 16)

        SectionLabel(text: "오늘만")
        ScrollView(.horizontal) {
            HStack(alignment: .top, spacing: 14) {
                ForEach(snapshot.restrictedItems, id: \.self) { item in
                    ItemTile(item: item, kind: .large, onSelect: { showItem(item) })
                }
            }
            .padding(.horizontal, 18)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .padding(.horizontal, -18)
        .padding(.bottom, 18)

        if model.hasTodayWidget == false {
            Button {
                showsWidgetGuide = true
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "plus.rectangle.on.rectangle")
                        .foregroundStyle(Palette.sea)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("홈 화면에서 오늘 품목 보기").font(.headline)
                        Text("위젯 추가 방법").font(.subheadline).foregroundStyle(Palette.sea)
                    }
                    Spacer()
                    Image(systemName: "chevron.right").font(.footnote)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .appGlass(in: RoundedRectangle(cornerRadius: 18))
                .fillsHitTarget()
            }
            .buttonStyle(.plain)
            .padding(.bottom, 18)
        }

        SectionLabel(text: "매일")
        WasteItemGrid(items: snapshot.alwaysOnItems, prominent: false, onSelect: showItem)
            .padding(.bottom, 10)

        notes(for: city)
    }

    private func statusCard(snapshot: DischargeSnapshot, now: Date) -> some View {
        let justClosed = isJustClosed(snapshot: snapshot, now: now)
        return HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                switch snapshot.window {
                case .open:
                    liveBadge
                    Text("새벽 \(SeoulClockText.hm(snapshot.windowClose)) 마감")
                        .font(.system(size: 12))
                        .foregroundStyle(Palette.inkDim)
                        .lineLimit(2)
                        .minimumScaleFactor(0.85)
                case .beforeOpen:
                    waitBadge
                    CountdownText(until: snapshot.nextWindowToggle, now: now)
                    if justClosed {
                        Text("방금 창구가 닫혔어요")
                            .font(.system(size: 12))
                            .foregroundStyle(Palette.inkDim)
                    }
                    Text("15:00 시작 · 음식물 종량기는 24시간")
                        .font(.system(size: 12))
                        .foregroundStyle(Palette.inkDim)
                }
            }
            .accessibilityElement(children: .combine)
            Spacer(minLength: 8)
            if snapshot.window == .beforeOpen {
                ItemTile(item: .food, kind: .daily, showsCaption: false, onSelect: { showItem(.food) })
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .appGlass(in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private var liveBadge: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(Palette.hallabong)
                .frame(width: 8, height: 8)
                .shadow(color: Palette.hallabongGlow, radius: 5)
            Text("지금 배출 가능")
                .font(.headline)
                .foregroundStyle(Palette.hallabongInk)
        }
        .accessibilityLabel("지금 배출 가능")
    }

    private var waitBadge: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(Palette.inkFaint)
                .frame(width: 8, height: 8)
            Text("저녁부터")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Palette.inkDim)
        }
        .accessibilityLabel("오늘 저녁부터")
    }

    private func showItem(_ item: WasteItem) {
        selectedItem = ItemDetailSelection(item: item)
    }

    private func notes(for city: CityID) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("도움센터는 요일 구분 없이 받을 수 있어요.")
            switch city {
            case .jejuSi:
                Text("투명페트병은 전용수거함에")
            case .seogwipo:
                Text("시설마다 배출 시간이 다를 수 있어요. 현장 안내를 확인하세요.")
                Text("투명페트는 전용함 또는 도움센터를 확인하세요.")
            }
        }
        .font(.system(size: 11))
        .foregroundStyle(Palette.sea)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var staleBanner: some View {
        Text("일정이 오래됐습니다")
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(Palette.hallabongInk)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .appGlass(in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .padding(.bottom, 12)
            .accessibilityLabel("일정이 오래됐습니다")
    }

    private func loadErrorView(_ error: ScheduleEngineError) -> some View {
        Text(errorCopy(error))
            .font(.system(size: 14))
            .foregroundStyle(Palette.ink)
            .padding(.top, 24)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func errorCopy(_ error: ScheduleEngineError) -> String {
        switch error {
        case .catalogSchemaTooNew:
            return "앱을 업데이트하세요"
        case .catalogMissing, .catalogItemUnknown, .missingTimeZone:
            return "앱을 다시 설치해 주세요"
        }
    }

    private func isJustClosed(snapshot: DischargeSnapshot, now: Date) -> Bool {
        guard snapshot.window == .beforeOpen else { return false }
        guard let calendar = try? SeoulCalendar.make() else { return false }
        var components = calendar.dateComponents([.year, .month, .day], from: snapshot.dischargeDayStart)
        components.hour = 4
        components.minute = 0
        components.second = 0
        guard let fourAM = calendar.date(from: components) else { return false }
        let minutes = now.timeIntervalSince(fourAM) / 60
        return minutes >= 0 && minutes < 30
    }
}

#Preview("오늘") {
    TodayView()
        .environment(AppModel(preview: true))
        .preferredColorScheme(.dark)
}
