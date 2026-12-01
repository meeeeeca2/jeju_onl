import SwiftUI

struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @State private var showsCityPicker = false
    @State private var showsNotifications = false
    @AppStorage("settings.widgetGuideExpanded") private var widgetGuideExpanded = true

    var body: some View {
        NavigationStack {
            settingsHome
                .navigationDestination(isPresented: $showsNotifications) {
                    NotificationSettingsView()
                }
                .toolbar(showsNotifications ? .automatic : .hidden, for: .navigationBar)
        }
    }

    private var notificationSummary: String {
        guard model.settings.notifications.isEnabled else { return "꺼짐" }
        return SeoulClockText.clock(model.settings.notifications.preOpenTime)
    }

    private var settingsHome: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ScreenDateLine(text: "설정")

                VStack(spacing: 0) {
                    Button {
                        showsCityPicker = true
                    } label: {
                        settingsRow(
                            title: "도시",
                            value: model.settings.city?.koreanName ?? "고르기"
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint("도시를 바꿉니다")

                    Divider()
                        .background(Color.white.opacity(0.08))

                    Button {
                        showsNotifications = true
                    } label: {
                        settingsRow(
                            title: "알림",
                            value: notificationSummary
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("알림 \(notificationSummary)")
                    .accessibilityHint("알림 설정을 엽니다")
                }
                .appGlass(in: RoundedRectangle(cornerRadius: 20, style: .continuous))

                NavigationLink {
                    PrivacyPolicyView()
                } label: {
                    settingsRow(title: "개인정보 처리방침", value: "")
                }
                .buttonStyle(.plain)
                .padding(.top, 8)

                versionBlock
                    .padding(.top, 12)

                widgetGuideSection
                    .padding(.top, 16)
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .scrollIndicators(.hidden)
        .background(AppBackground())
        .sheet(isPresented: $showsCityPicker) {
            cityPickerSheet
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
                .preferredColorScheme(.dark)
        }
    }

    private var widgetGuideSection: some View {
        DisclosureGroup(isExpanded: $widgetGuideExpanded) {
            if widgetGuideExpanded {
                VStack(alignment: .leading, spacing: 12) {
                    WidgetSetupGuide()
                    Text("새 위젯은 앱에서 선택한 도시를 보여 줍니다. 위젯을 길게 눌러 ‘위젯 편집’에서 다른 도시로 고정할 수 있어요.")
                        .font(.footnote)
                        .foregroundStyle(Palette.inkDim)
                }
                .padding(.bottom, 14)
            }
        } label: {
            Label("위젯 추가 방법", systemImage: "plus.rectangle.on.rectangle")
                .font(.headline)
                .foregroundStyle(Palette.ink)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .tint(Palette.sea)
        .padding(.horizontal, 14)
        .appGlass(in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func settingsRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Palette.ink)
            Spacer()
            Text("\(value)  ›")
                .font(.system(size: 12))
                .foregroundStyle(Palette.inkDim)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
        .frame(maxWidth: .infinity, alignment: .leading)
        .fillsHitTarget()
        .accessibilityElement(children: .combine)
    }

    private var versionBlock: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let catalog = model.catalog {
                Text("\(catalog.catalogVersion) · \(SeoulClockText.dayStamp(catalog.verifiedAt))")
            }
            Text("기본 배출 시간 15:00–04:00 · 시설별 안내 우선")
            if let city = model.settings.city,
               let url = URL(string: city == .jejuSi
                             ? "https://www.jejusi.go.kr/field/eco/weekwaste.do"
                             : "https://www.seogwipo.go.kr/recycle/index.htm") {
                Link("\(city.koreanName) 공식 배출 안내", destination: url)
                    .font(.footnote)
                    .foregroundStyle(Palette.sea)
                    .frame(minHeight: 44)
            }
        }
        .font(.system(size: 11))
        .foregroundStyle(Palette.inkFaint)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var cityPickerSheet: some View {
        ZStack {
            AppBackground()
            VStack(alignment: .leading, spacing: 16) {
                Text("도시")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                    .padding(.top, 8)
                CityPickerCards(selected: model.settings.city) { city in
                    model.selectCity(city)
                    showsCityPicker = false
                }
                Spacer()
            }
            .padding(20)
        }
    }
}

private struct PrivacyPolicyView: View {
    var body: some View {
        ScrollView {
            if let url = Bundle.main.url(forResource: "privacy-policy", withExtension: "txt"),
               let policy = try? String(contentsOf: url, encoding: .utf8) {
                Text(verbatim: policy)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
            }
        }
        .background(AppBackground())
        .navigationTitle("개인정보 처리방침")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }
}

#Preview("설정") {
    SettingsView()
        .environment(AppModel(preview: true))
        .preferredColorScheme(.dark)
}
