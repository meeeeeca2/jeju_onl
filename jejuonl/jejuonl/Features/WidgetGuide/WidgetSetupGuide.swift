import SwiftUI

struct WidgetGuideSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                WidgetSetupGuide()
                    .padding(20)
            }
            .background(AppBackground())
            .navigationTitle("홈 화면에 위젯 추가")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("닫기") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .preferredColorScheme(.dark)
    }
}

private enum GuideStep: Int, CaseIterable {
    case hold, edit, gallery, done

    var title: String {
        switch self {
        case .hold: "홈 화면을 길게 누르세요"
        case .edit: "‘편집’에서 ‘위젯 추가’를 누르세요"
        case .gallery: "‘오늘 뭐 버려?’를 검색하세요"
        case .done: "원하는 자리에 놓고 ‘완료’를 누르세요"
        }
    }

    var detail: String {
        switch self {
        case .hold: "홈 화면의 빈 곳에 손가락을 대고, 앱 아이콘이 흔들릴 때까지 기다려요."
        case .edit: "왼쪽 위의 ‘편집’을 누르면 ‘위젯 추가’가 보여요."
        case .gallery: "검색 결과에서 앱을 누르고 크기를 골라 ‘위젯 추가’를 눌러요."
        case .done: "이제 홈 화면에서 오늘 버릴 품목을 확인할 수 있어요."
        }
    }
}

struct WidgetSetupGuide: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @Environment(\.scenePhase) private var scenePhase
    @State private var step = GuideStep.hold
    @State private var playing = true

    private var autoAdvances: Bool {
        playing && !reduceMotion && !voiceOver && scenePhase == .active
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            GuideIllustration(step: step, animate: autoAdvances)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 6) {
                Text("\(step.rawValue + 1) / \(GuideStep.allCases.count)")
                    .font(.caption.monospacedDigit().bold())
                    .foregroundStyle(Palette.sea)
                Text(step.title).font(.title3.bold())
                Text(step.detail).font(.body).foregroundStyle(Palette.inkDim)
            }
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("widgetGuideCaption")

            HStack {
                Button("이전") { move(to: step.rawValue - 1) }
                    .disabled(step == .hold)
                Spacer()
                if !reduceMotion && !voiceOver {
                    Button {
                        if step == .done { step = .hold }
                        playing.toggle()
                    } label: {
                        Image(systemName: autoAdvances ? "pause.fill" : "play.fill")
                            .frame(minWidth: 44, minHeight: 44)
                    }
                    .accessibilityLabel(autoAdvances ? "자동 재생 일시 정지" : "자동 재생")
                }
                Spacer()
                Button(step == .done ? "처음부터" : "다음 장면") {
                    move(to: step == .done ? 0 : step.rawValue + 1)
                }
            }
            .buttonStyle(.bordered)
            .tint(Palette.sea)
            .controlSize(.large)
        }
        .animation(reduceMotion || voiceOver ? nil : .easeInOut(duration: 0.35), value: step)
        .task(id: autoAdvances) {
            guard autoAdvances else { return }
            while step != .done {
                do { try await Task.sleep(for: .seconds(4)) } catch { return }
                guard !Task.isCancelled, let next = GuideStep(rawValue: step.rawValue + 1) else { return }
                step = next
            }
            playing = false
        }
    }

    private func move(to index: Int) {
        guard let next = GuideStep(rawValue: index) else { return }
        playing = false
        step = next
    }
}

// A simplified Home Screen keeps each gesture and its target visible together.
private struct GuideIllustration: View {
    let step: GuideStep
    let animate: Bool
    private let shape = RoundedRectangle(cornerRadius: 24, style: .continuous)

    var body: some View {
        ZStack {
            LinearGradient(colors: [Palette.teal1, Palette.basalt], startPoint: .topLeading, endPoint: .bottomTrailing)
            RadialGradient(colors: [Palette.sea.opacity(0.22), .clear], center: .bottomTrailing,
                           startRadius: 4, endRadius: 160)
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    if step == .edit { pill("편집") }
                    Spacer()
                    if step == .done {
                        pill("완료")
                    } else {
                        Image(systemName: "wifi")
                        Image(systemName: "battery.100percent")
                    }
                }
                .font(.system(size: 12, weight: .bold))
                .frame(height: 26)
                HStack(alignment: .top, spacing: 16) {
                    if step == .done { sampleWidget.transition(.scale.combined(with: .opacity)) }
                    Grid(horizontalSpacing: 12, verticalSpacing: 12) {
                        ForEach(0..<2) { row in
                            GridRow {
                                ForEach(0..<3) { column in
                                    let icon = Self.icons[row * 3 + column]
                                    Image(systemName: icon.symbol)
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundStyle(.white)
                                        .frame(width: 31, height: 31)
                                        .background(icon.color.gradient, in: RoundedRectangle(cornerRadius: 8))
                                }
                            }
                        }
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            switch step {
            case .hold:
                ZStack {
                    Circle()
                        .strokeBorder(Palette.sea.opacity(0.7), lineWidth: 2)
                        .frame(width: 34, height: 34)
                        .background(Palette.sea.opacity(0.18), in: Circle())
                    Image(systemName: "hand.point.up.left.fill")
                        .font(.system(size: 32))
                        .foregroundStyle(.white)
                        .shadow(radius: 3)
                        .offset(x: 13, y: 17)
                }
                .symbolEffect(.pulse, options: .repeating, isActive: animate)
                .offset(x: 44, y: 22)
            case .edit:
                Label("위젯 추가", systemImage: "plus")
                    .font(.system(size: 16, weight: .semibold))
                    .padding(12)
                    .background(Palette.basalt, in: RoundedRectangle(cornerRadius: 12))
                    .overlay { RoundedRectangle(cornerRadius: 12).stroke(Palette.sea, lineWidth: 1) }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(.leading, 18).padding(.top, 52)
            case .gallery:
                VStack(spacing: 6) {
                    Label(AppIdentity.displayName, systemImage: "magnifyingglass")
                        .font(.system(size: 14, weight: .semibold))
                        .padding(.vertical, 5)
                        .frame(maxWidth: 190)
                        .background(.white.opacity(0.12), in: Capsule())
                    sampleWidget
                    pill("위젯 추가")
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Palette.basalt)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            case .done:
                EmptyView()
            }
        }
        .foregroundStyle(Palette.ink)
        .frame(height: 180)
        .clipShape(shape)
        .overlay { shape.stroke(Palette.sea.opacity(0.3)) }
    }

    private static let icons: [(symbol: String, color: Color)] = [
        ("bubble.left.fill", .green), ("cloud.sun.fill", .blue), ("camera.fill", .gray),
        ("music.note", .pink), ("envelope.fill", .indigo), ("map.fill", .teal)
    ]

    private var sampleWidget: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("오늘 저녁부터").font(.system(size: 10, weight: .semibold))
            HStack(spacing: -12) {
                ForEach([WasteItem.paper, .incombustible], id: \.self) { item in
                    Image(item.assetName)
                        .resizable().scaledToFill()
                        .frame(width: 46, height: 46)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(alignment: .bottom) {
                            Text(item.koreanName)
                                .font(.system(size: 8, weight: .bold))
                                .padding(.horizontal, 3)
                                .background(.black.opacity(0.7), in: Capsule())
                        }
                }
            }
        }
        .padding(8)
        .background(Palette.teal1, in: RoundedRectangle(cornerRadius: 14))
    }

    private func pill(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 14, weight: .bold))
            .padding(.horizontal, 14).padding(.vertical, 5)
            .background(Palette.sea, in: Capsule())
            .foregroundStyle(Palette.basalt)
    }
}
