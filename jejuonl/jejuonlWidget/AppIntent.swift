import AppIntents
import WidgetKit

struct RevealItemIntent: AppIntent {
    static var title: LocalizedStringResource = "품목 카드 앞으로 가져오기"
    static var isDiscoverable: Bool { false }

    @Parameter(title: "도시") var cityID: String
    @Parameter(title: "배출일") var dayStart: Date
    @Parameter(title: "품목") var itemID: String

    init() {}

    init(snapshot: DischargeSnapshot, item: WasteItem) {
        cityID = snapshot.city.rawValue
        dayStart = snapshot.dischargeDayStart
        itemID = item.rawValue
    }

    func perform() async throws -> some IntentResult {
        guard let city = CityID(rawValue: cityID),
              let item = WasteItem(rawValue: itemID),
              case let .ready(snapshot, _) = TodayLoader.load(city: city, at: .now),
              snapshot.dischargeDayStart == dayStart,
              snapshot.restrictedItems.contains(item) else { return .result() }
        WidgetCardSelection.save(item, for: snapshot)
        return .result()
    }
}

struct TodayWidgetConfigIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "도시"
    static var description = IntentDescription("이 위젯에 보여줄 시")

    @Parameter(title: "도시", default: .followApp)
    var city: CityAppEnum
}

enum CityAppEnum: String, AppEnum {
    case followApp
    case jejuSi
    case seogwipo

    static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "도시")

    static var caseDisplayRepresentations: [CityAppEnum: DisplayRepresentation] = [
        .followApp: "앱에서 선택한 도시",
        .jejuSi: "제주시",
        .seogwipo: "서귀포시",
    ]

    func resolvedCity(appCity: @autoclosure () -> CityID?) -> CityID? {
        switch self {
        case .followApp: return appCity()
        case .jejuSi: return .jejuSi
        case .seogwipo: return .seogwipo
        }
    }
}
