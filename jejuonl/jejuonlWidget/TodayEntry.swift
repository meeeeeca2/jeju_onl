import Foundation
import WidgetKit

enum TodayLoad: Equatable, Sendable {
    case cityMissing
    case ready(DischargeSnapshot, catalogStale: Bool)
    case parseFailed
    case schemaTooNew
}

struct TodayEntry: TimelineEntry {
    var date: Date
    var load: TodayLoad
    var frontItem: WasteItem?

    init(date: Date, load: TodayLoad) {
        self.date = date
        self.load = load
        if case let .ready(snapshot, _) = load {
            frontItem = WidgetCardSelection.frontItem(for: snapshot)
        }
    }
}

enum WidgetCardSelection {
    private static func key(_ city: CityID) -> String { "widget.frontCard." + city.rawValue }

    static func save(_ item: WasteItem, for snapshot: DischargeSnapshot, defaults: UserDefaults = .standard) {
        defaults.set(["day": snapshot.dischargeDayStart, "item": item.rawValue], forKey: key(snapshot.city))
    }

    static func frontItem(for snapshot: DischargeSnapshot, defaults: UserDefaults = .standard) -> WasteItem? {
        guard let record = defaults.dictionary(forKey: key(snapshot.city)),
              record["day"] as? Date == snapshot.dischargeDayStart,
              let id = record["item"] as? String, let item = WasteItem(rawValue: id),
              snapshot.restrictedItems.contains(item) else { return nil }
        return item
    }
}

enum TodayLoader {
    static func load(city: CityID?, at date: Date) -> TodayLoad {
        guard let city else { return .cityMissing }
        do {
            let catalog = try ScheduleCatalog.load()
            let engine = try ScheduleEngine(catalog: catalog)
            let snapshot = engine.snapshot(city: city, now: date)
            return .ready(snapshot, catalogStale: isCatalogStale(verifiedAt: catalog.verifiedAt, now: date))
        } catch let error as ScheduleEngineError {
            switch error {
            case .catalogSchemaTooNew:
                return .schemaTooNew
            case .catalogMissing, .catalogItemUnknown, .missingTimeZone:
                return .parseFailed
            }
        } catch {
            return .parseFailed
        }
    }

    static func placeholder() -> TodayEntry {
        let now = Date()
        let city = CityID.seogwipo
        return TodayEntry(date: now, load: load(city: city, at: now))
    }

    private static func isCatalogStale(verifiedAt: Date, now: Date) -> Bool {
        guard let calendar = try? SeoulCalendar.make(),
              let cutoff = calendar.date(byAdding: .day, value: 180, to: verifiedAt) else {
            return false
        }
        return now > cutoff
    }
}
