//
//  ClosedDayIntents.swift
//  DontGoMart
//
//  장 보러 나서기 전에 말로 묻는다.
//   - "돈꼬마트 다음 휴무일": 고른 마트의 다음 의무휴업일과 며칠 남았는지.
//   - "돈꼬마트 이번 주 일요일 쉬어?": 이번 주 일요일에 문을 닫는지.
//  위젯과 같은 목록(WidgetClosedDayStore)을 읽는다. 앱이 마트를 고를 때마다 채워 둔다.
//   - 단골 식당은 Spotlight 에 싣는다(iOS 18+). 누르면 그 식당의 휴무 정보가 열린다.
//

import AppIntents
import CoreSpotlight
import Foundation

/// Siri 가 읽어 주는 실패 이유
enum DontGoMartIntentError: Error, CustomLocalizedStringResourceConvertible {
    case noMart
    case noUpcoming

    var localizedStringResource: LocalizedStringResource {
        switch self {
        case .noMart: LocalizedStringResource("먼저 앱에서 마트를 골라 주세요.", comment: "Siri: no mart selected")
        case .noUpcoming: LocalizedStringResource("다가오는 휴무일이 없어요.", comment: "Siri: no upcoming closed day")
        }
    }
}

struct NextClosedDayIntent: AppIntent {
    static let title = LocalizedStringResource("다음 휴무일", comment: "Siri: the next mandatory closing day of the chosen marts")
    static let description = IntentDescription(
        LocalizedStringResource("고른 마트의 다음 휴무일을 알려 줍니다.", comment: "Siri: next closed day description")
    )

    func perform() async throws -> some IntentResult & ReturnsValue<Date> & ProvidesDialog {
        guard WidgetClosedDayStore.hasSelectedMart else { throw DontGoMartIntentError.noMart }
        guard let next = WidgetClosedDayStore.upcoming(onOrAfter: .now).first else { throw DontGoMartIntentError.noUpcoming }
        let calendar = Calendar.app
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: .now), to: calendar.startOfDay(for: next.date)).day ?? 0
        let date = next.date.formatted(.app.month().day().weekday())
        if days == 0 {
            return .result(value: next.date,
                           dialog: IntentDialog(LocalizedStringResource("오늘 \(next.martName) 쉬는 날이에요.", comment: "Siri: closed today. Argument is the mart name")))
        }
        return .result(value: next.date,
                       dialog: IntentDialog(LocalizedStringResource("\(next.martName)은 \(date)에 쉬어요. \(days)일 남았어요.", comment: "Siri: next closed day. Arguments: mart, date, days left")))
    }
}

struct SundayOpenIntent: AppIntent {
    static let title = LocalizedStringResource("이번 주 일요일 영업", comment: "Siri: is the mart open this Sunday")
    static let description = IntentDescription(
        LocalizedStringResource("이번 주 일요일에 고른 마트가 문을 여는지 알려 줍니다.", comment: "Siri: Sunday status description")
    )

    func perform() async throws -> some IntentResult & ReturnsValue<Bool> & ProvidesDialog {
        guard WidgetClosedDayStore.hasSelectedMart else { throw DontGoMartIntentError.noMart }
        let status = WidgetClosedDayStore.sundayStatus(onOrAfter: .now)
        return .result(value: !status.isClosed, dialog: status.isClosed
            ? IntentDialog(LocalizedStringResource("이번 주 일요일은 쉬어요. 토요일에 다녀오세요.", comment: "Siri: closed this Sunday"))
            : IntentDialog(LocalizedStringResource("이번 주 일요일은 문을 열어요.", comment: "Siri: open this Sunday")))
    }
}

// MARK: - 마트

/// 앱이 아는 마트 하나 — 지역별 대형마트 · 코스트코 지점 · 나만의 마트.
/// 휴무 규칙은 앱 화면과 같은 표(`tasks`)를 읽는다.
struct MartEntity: AppEntity {
    static let typeDisplayRepresentation = TypeDisplayRepresentation(
        name: LocalizedStringResource("마트", comment: "Siri: a store whose closing days the app tracks (supermarket group, Costco branch or custom store)")
    )
    static let defaultQuery = MartQuery()

    let id: String
    let name: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)", synonyms: MartCatalog.brandNames(for: type).map { "\($0)" })
    }

    var type: MartType? { MartType(storageKey: id) }

    init(_ type: MartType) {
        id = type.storageKey
        name = type.displayName
    }
}

enum MartCatalog {
    /// 고를 수 있는 마트 전부 — 앱의 마트 고르기 화면과 같은 목록 (공휴일은 마트가 아니라 뺀다)
    static func all() -> [MartType] {
        DontGoMartApp.initializeTasks()
        let builtIn: [MartType] = LargeMartBranch.allCases.map { .normal(type: $0) } + CostcoBranch.allCases.map { .costco(type: $0) }
        return builtIn + CustomMartManager.shared.customMarts.filter(\.isEnabled).map { .custom(id: $0.id.uuidString) }
    }

    static var selected: [MartType] {
        MartSelectionManager.shared.getSelectedMartTypes().filter { $0 != .holiday }
    }

    /// 매장 이름으로 마트를 찾는다. "이마트 성수점"처럼 앱에 없는 지점 이름은 브랜드로 묶음을 고르고,
    /// 지역 이름(제주 · 울산 · 일산 …)이 있으면 그 지점으로 좁힌다. 아니면 내가 고른 마트를 앞세운다.
    static func matching(_ text: String, in marts: [MartType], selected: [MartType]) -> [MartType] {
        let q = text.lowercased().filter { !$0.isWhitespace }
        guard !q.isEmpty else { return marts }
        let direct = marts.filter {
            let name = $0.displayName.lowercased().filter { !$0.isWhitespace }
            return name.contains(q) || q.contains(name)
        }
        if !direct.isEmpty { return direct }
        let costcoWords = ["코스트코", "costco", "コストコ", "好市多", "开市客"]
        let martWords = ["이마트", "홈플러스", "롯데마트", "대형마트", "마트", "emart", "e-mart", "homeplus", "lottemart", "lotte", "supermarket", "mart"]
        let group: [MartType]
        if costcoWords.contains(where: q.contains) {
            group = marts.filter { if case .costco = $0 { true } else { false } }
        } else if martWords.contains(where: q.contains) {
            group = marts.filter { if case .normal = $0 { true } else { false } }
        } else {
            return []
        }
        let narrowed = group.filter { regionWords($0).contains(where: q.contains) }
        if !narrowed.isEmpty { return narrowed }
        let mine = group.filter(selected.contains)
        return mine.isEmpty ? group : mine
    }

    /// Siri 가 알아듣는 다른 이름 — 사람들은 "대형마트 (일요일)" 대신 브랜드로 부른다
    static func brandNames(for type: MartType?) -> [String] {
        switch type {
        case .normal: ["이마트", "홈플러스", "롯데마트", "E-Mart", "Homeplus", "Lotte Mart"]
        case .costco: ["코스트코", "Costco"]
        default: []
        }
    }

    private static func regionWords(_ type: MartType) -> [String] {
        switch type {
        case .normal(.wednesday): ["경기", "청주", "gyeonggi", "cheongju"]
        case .normal(.mixed), .costco(.ulsan): ["울산", "ulsan"]
        case .normal(.jeju): ["제주", "jeju"]
        case .costco(.daegu): ["대구", "daegu"]
        case .costco(.ilsan): ["일산", "ilsan"]
        default: []
        }
    }

    /// Siri 가 말하는 날 — 사흘 안이면 "오늘 · 내일 · 모레", 그 뒤는 날짜
    static func spokenDay(_ day: Date, from now: Date = .now, calendar: Calendar = .app) -> String {
        let offset = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: day)).day ?? 0
        guard (0...2).contains(offset) else { return day.formatted(.app.month().day().weekday()) }
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = .app
        formatter.dateTimeStyle = .named
        formatter.formattingContext = .middleOfSentence
        return formatter.localizedString(from: DateComponents(day: offset))
    }

    /// 그날 이 마트가 쉬는지 — 마트 자체 휴무와 설날 · 추석 당일 휴무.
    static func isClosed(_ type: MartType, on date: Date, calendar: Calendar = .app) -> Bool {
        DontGoMartApp.initializeTasks()
        return tasks.contains { ($0.type == type || $0.type == .holiday) && calendar.isDate($0.taskDate, inSameDayAs: date) }
    }

    /// 그날 뒤로 처음 쉬는 날
    static func nextClosed(_ type: MartType, after date: Date, calendar: Calendar = .app) -> Date? {
        DontGoMartApp.initializeTasks()
        let day = calendar.startOfDay(for: date)
        return tasks.filter { $0.type == type && calendar.startOfDay(for: $0.taskDate) > day }.map(\.taskDate).min()
    }
}

struct MartQuery: EntityStringQuery {
    @MainActor
    func entities(for identifiers: [String]) async throws -> [MartEntity] {
        let wanted = Set(identifiers)
        return MartCatalog.all().filter { wanted.contains($0.storageKey) }.map(MartEntity.init)
    }

    @MainActor
    func entities(matching string: String) async throws -> [MartEntity] {
        MartCatalog.matching(string, in: MartCatalog.all(), selected: MartCatalog.selected).map(MartEntity.init)
    }

    /// 내가 고른 마트를 앞에
    @MainActor
    func suggestedEntities() async throws -> [MartEntity] {
        let selected = MartCatalog.selected
        let others = MartCatalog.all().filter { !selected.contains($0) }
        return (selected + others).map(MartEntity.init)
    }
}

/// 말로 고르는 날
enum MartDay: String, AppEnum {
    case today, tomorrow, dayAfterTomorrow

    static let typeDisplayRepresentation = TypeDisplayRepresentation(
        name: LocalizedStringResource("날", comment: "Siri: which day to check (today, tomorrow, the day after)")
    )
    static let caseDisplayRepresentations: [MartDay: DisplayRepresentation] = [
        .today: DisplayRepresentation(title: LocalizedStringResource("오늘", comment: "Siri: today")),
        .tomorrow: DisplayRepresentation(title: LocalizedStringResource("내일", comment: "Siri: tomorrow")),
        .dayAfterTomorrow: DisplayRepresentation(title: LocalizedStringResource("모레", comment: "Siri: the day after tomorrow")),
    ]

    func date(from now: Date = .now, calendar: Calendar = .app) -> Date {
        let offset = switch self { case .today: 0; case .tomorrow: 1; case .dayAfterTomorrow: 2 }
        return calendar.date(byAdding: .day, value: offset, to: calendar.startOfDay(for: now)) ?? now
    }
}

/// "돈꼬마트 이마트 내일 열어?" — 그 마트가 그날 문을 여는지. 문을 열면 true 를 돌려준다.
/// 마트를 말하지 않으면 내가 고른 마트를 모두 본다.
struct MartOpenIntent: AppIntent {
    static let title = LocalizedStringResource("마트 영업 확인", comment: "Siri: check whether a store is open on a day")
    static let description = IntentDescription(
        LocalizedStringResource("그날 마트가 문을 여는지 알려 줍니다. 마트를 고르지 않으면 내가 고른 마트를 모두 봅니다.", comment: "Siri: mart open check description")
    )

    @Parameter(title: LocalizedStringResource("마트", comment: "Siri: a store whose closing days the app tracks (supermarket group, Costco branch or custom store)"))
    var mart: MartEntity?

    @Parameter(title: LocalizedStringResource("날", comment: "Siri: which day to check (today, tomorrow, the day after)"), default: .today)
    var day: MartDay

    @Parameter(title: LocalizedStringResource("날짜", comment: "Siri: a specific date to check; overrides the day"),
               description: LocalizedStringResource("정한 날짜가 있으면 그날을 봅니다.", comment: "Siri: date parameter description"))
    var date: Date?

    static var parameterSummary: some ParameterSummary {
        Summary("\(\.$mart) \(\.$day) 영업 확인") {
            \.$date
        }
    }

    @MainActor
    func perform() async throws -> some IntentResult & ReturnsValue<Bool> & ProvidesDialog {
        let calendar = Calendar.app
        let target = calendar.startOfDay(for: date ?? day.date(calendar: calendar))
        let marts = mart?.type.map { [$0] } ?? MartCatalog.selected
        guard !marts.isEmpty else { throw DontGoMartIntentError.noMart }
        let when = MartCatalog.spokenDay(target, calendar: calendar)
        let closed = marts.filter { MartCatalog.isClosed($0, on: target, calendar: calendar) }
        if let only = marts.first, marts.count == 1 {
            let name = only.displayName
            if closed.isEmpty {
                if let next = MartCatalog.nextClosed(only, after: target, calendar: calendar) {
                    let nextText = next.formatted(.app.month().day().weekday())
                    return .result(value: true, dialog: IntentDialog(LocalizedStringResource("\(name)은 \(when) 문을 열어요. 다음 휴무일은 \(nextText)이에요.", comment: "Siri: store open. Arguments: store, day, next closed date")))
                }
                return .result(value: true, dialog: IntentDialog(LocalizedStringResource("\(name)은 \(when) 문을 열어요.", comment: "Siri: store open. Arguments: store, day")))
            }
            return .result(value: false, dialog: IntentDialog(LocalizedStringResource("\(name)은 \(when) 쉬어요.", comment: "Siri: store closed. Arguments: store, day")))
        }
        if closed.isEmpty {
            return .result(value: true, dialog: IntentDialog(LocalizedStringResource("\(when)은 고른 마트가 모두 문을 열어요.", comment: "Siri: all chosen stores open. Argument is the day")))
        }
        let names = closed.map(\.displayName).formatted(.list(type: .and))
        return .result(value: false, dialog: IntentDialog(LocalizedStringResource("\(when) \(names) 쉬어요.", comment: "Siri: some stores closed. Arguments: day, store names")))
    }
}

// MARK: - 단골 식당

/// Siri · Spotlight 가 연 식당. ClosedDaysView 가 시트로 열고 비운다.
@MainActor
final class DontGoMartRouter: ObservableObject {
    static let shared = DontGoMartRouter()
    @Published var restaurant: Restaurant?
}

struct RestaurantEntity: AppEntity {
    static let typeDisplayRepresentation = TypeDisplayRepresentation(
        name: LocalizedStringResource("단골 식당", comment: "Siri/Spotlight: a restaurant the user saved to track its regular closing days")
    )
    static let defaultQuery = RestaurantQuery()

    let id: UUID
    let name: String
    let address: String
    let closingDays: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)", subtitle: "\(closingDays)")
    }

    init(_ restaurant: Restaurant) {
        id = restaurant.id
        name = restaurant.name
        address = restaurant.address
        closingDays = restaurant.patternSummary
    }
}

@available(iOS 18.0, *)
extension RestaurantEntity: IndexedEntity {
    var attributeSet: CSSearchableItemAttributeSet {
        let set = defaultAttributeSet
        set.contentDescription = closingDays
        set.keywords = [address].filter { !$0.isEmpty }
        return set
    }
}

struct RestaurantQuery: EntityStringQuery {
    func entities(for identifiers: [UUID]) async throws -> [RestaurantEntity] {
        let wanted = Set(identifiers)
        return RestaurantStore.load().filter { wanted.contains($0.id) }.map(RestaurantEntity.init)
    }

    func entities(matching string: String) async throws -> [RestaurantEntity] {
        RestaurantStore.load()
            .filter { $0.name.localizedCaseInsensitiveContains(string) || $0.address.localizedCaseInsensitiveContains(string) }
            .map(RestaurantEntity.init)
    }

    func suggestedEntities() async throws -> [RestaurantEntity] {
        RestaurantStore.load().map(RestaurantEntity.init)
    }

    /// Spotlight 에 싣는 식당을 지금 목록에 맞춘다. 앱을 열 때와 뒤로 보낼 때 부른다.
    static func reindex() async {
        guard #available(iOS 18.0, *) else { return }
        let index = CSSearchableIndex.default()
        try? await index.deleteAppEntities(ofType: RestaurantEntity.self)
        try? await index.indexAppEntities(RestaurantStore.load().map(RestaurantEntity.init))
    }
}

/// 단골 식당의 휴무 정보를 연다. Spotlight · Siri 결과를 누르면 여기로 온다.
struct OpenRestaurantIntent: OpenIntent {
    static let title = LocalizedStringResource("단골 식당 열기", comment: "Siri/Spotlight: open a saved restaurant")
    static let description = IntentDescription(
        LocalizedStringResource("저장한 단골 식당의 휴무 정보를 엽니다.", comment: "Siri: open restaurant description")
    )

    @Parameter(title: LocalizedStringResource("식당", comment: "Siri: restaurant parameter"),
               description: LocalizedStringResource("휴무 정보를 열어 볼 단골 식당", comment: "Siri: restaurant parameter description"))
    var target: RestaurantEntity

    init() {}

    @MainActor
    func perform() async throws -> some IntentResult {
        DontGoMartRouter.shared.restaurant = RestaurantStore.load().first { $0.id == target.id }
        return .result()
    }
}

// MARK: - Siri 문구

struct DontGoMartShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: MartOpenIntent(),
            phrases: [
                "Is the mart open today in \(.applicationName)",
                "Is \(\.$mart) open in \(.applicationName)",
                "Is the mart open \(\.$day) in \(.applicationName)",
                "Check if the mart is open with \(.applicationName)"
            ],
            shortTitle: "Is It Open",
            systemImageName: "storefront"
        )
        AppShortcut(
            intent: NextClosedDayIntent(),
            phrases: ["What’s the next day the mart is closed in \(.applicationName)", "Next closed day in \(.applicationName)", "When is the mart closed with \(.applicationName)"],
            shortTitle: "Next Closed Day",
            systemImageName: "calendar.badge.exclamationmark"
        )
        AppShortcut(
            intent: SundayOpenIntent(),
            phrases: ["Will the mart be open on Sunday in \(.applicationName)", "Is the mart open this Sunday in \(.applicationName)", "\(.applicationName) this Sunday"],
            shortTitle: "This Sunday",
            systemImageName: "cart"
        )
    }
}
