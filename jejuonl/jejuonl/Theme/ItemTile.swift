import SwiftUI

struct ItemTile: View {
    enum SizeKind {
        case large
        case regular
        case daily
        case week

        var side: CGFloat {
            switch self {
            case .large: return 188
            case .regular: return 132
            case .daily: return 76
            case .week: return 58
            }
        }

        var corner: CGFloat {
            switch self {
            case .large: return 40
            case .regular: return 28
            case .daily: return 20
            case .week: return 16
            }
        }

        var captionSize: CGFloat {
            switch self {
            case .large: return 16
            case .regular: return 15
            case .daily: return 13
            case .week: return 13
            }
        }
    }

    let item: WasteItem
    var kind: SizeKind = .regular
    var showsCaption: Bool = true
    var useShortName: Bool = false
    var onSelect: (() -> Void)? = nil

    private var caption: String {
        useShortName ? item.shortKoreanName : item.koreanName
    }

    var body: some View {
        if let onSelect {
            Button(action: onSelect) {
                tileStack
            }
            .buttonStyle(.plain)
            .fillsHitTarget()
            .accessibilityLabel(item.koreanName)
            .accessibilityHint("자세히 보기")
        } else {
            tileStack
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(item.koreanName)
        }
    }

    private var tileStack: some View {
        VStack(spacing: kind == .daily ? 6 : 8) {
            Image(item.assetName)
                .resizable()
                .scaledToFill()
                .frame(width: kind.side, height: kind.side)
                .clipShape(RoundedRectangle(cornerRadius: kind.corner, style: .continuous))
                .shadow(color: .black.opacity(kind == .daily || kind == .week ? 0.18 : 0.22), radius: kind == .large ? 10 : 6, y: 4)
            if showsCaption {
                Text(caption)
                    .font(kind == .large ? .callout.weight(.medium) : .system(size: kind.captionSize, weight: .medium))
                    .foregroundStyle(kind == .daily ? Palette.inkDim : Palette.ink)
                    .lineLimit(kind == .large ? nil : 1)
                    .fixedSize(horizontal: kind != .large, vertical: kind == .large)
                    .frame(maxWidth: kind == .large ? kind.side : nil)
            }
        }
        .frame(minWidth: kind.side)
    }
}

struct WasteItemGrid: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let items: [WasteItem]
    let prominent: Bool
    let onSelect: (WasteItem) -> Void

    var body: some View {
        let column = typeSize.isAccessibilitySize
            ? GridItem(.flexible(), alignment: .leading)
            : GridItem(.adaptive(minimum: prominent ? 90 : 60), spacing: 8, alignment: .topLeading)
        LazyVGrid(columns: [column], alignment: .leading, spacing: 12) {
            ForEach(items, id: \.self) { item in
                Button {
                    onSelect(item)
                } label: {
                    let layout = typeSize.isAccessibilitySize
                        ? AnyLayout(HStackLayout(spacing: 12))
                        : AnyLayout(VStackLayout(alignment: .leading, spacing: 5))
                    layout {
                        Image(item.assetName)
                            .resizable()
                            .aspectRatio(1, contentMode: .fit)
                            .frame(maxWidth: typeSize.isAccessibilitySize ? 44 : prominent ? 144 : 76)
                            .clipShape(RoundedRectangle(cornerRadius: prominent ? 18 : 12))
                        Text(item.koreanName)
                            .font(prominent ? .headline : .subheadline)
                            .foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(item.koreanName)
                .accessibilityHint("배출 방법 보기")
            }
        }
    }
}
