//
//  ClosureChanges.swift
//  DontGoMart
//
//  휴무일이 갑자기 바뀌면(명절 앞 · 지자체 고시) 앱 업데이트 없이 고치고 알린다.
//  목록은 docs/closures.json 을 고쳐 푸시하면 나간다. 앱은 열 때와 뒤에서(iOS 가 깨울 때) 받아 간다. 무료.
//    {"id": "2027-02-sunday", "mart": "normal_sunday", "from": "2027-02-14", "to": "2027-02-08"}
//    from 만 있으면 그날 문을 열고, to 만 있으면 그날 더 쉰다. mart 는 MartType.storageKey.
//

import BackgroundTasks
import Foundation
import UserNotifications

struct ClosureChange: Codable, Equatable, Identifiable {
    let id: String
    let mart: String
    var from: String?
    var to: String?

    /// "2027-02-08" → 그날 0시
    static func day(_ text: String?) -> Date? {
        let parts = (text ?? "").split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return Calendar.app.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
    }

    /// 알릴 한 문장. 이미 지난 일이면 없다.
    func message(now: Date = .now) -> String? {
        guard let type = MartType(storageKey: mart) else { return nil }
        let today = Calendar.app.startOfDay(for: now)
        let (old, new) = (Self.day(from), Self.day(to))
        guard let last = [old, new].compactMap({ $0 }).max(), last >= today else { return nil }
        func text(_ date: Date) -> String {
            date.formatted(Date.FormatStyle(locale: .app, calendar: .app).month().day().weekday())
        }
        let name = type.notificationStoreName
        switch (old, new) {
        case let (old?, new?): return String(localized: "\(name): \(text(old)) 휴무가 \(text(new))로 바뀌었어요.")
        case let (nil, new?): return String(localized: "\(name): \(text(new))에도 쉬어요.")
        case let (old?, nil): return String(localized: "\(name): \(text(old))에는 문을 열어요.")
        default: return nil
        }
    }
}

enum ClosureChanges {
    static let taskIdentifier = "com.leeo.DontGoMart.closures"
    private static let url = URL(string: "https://m1zz.github.io/DontGoMart/closures.json")!
    private static let key = "closureChanges"
    private static var defaults: UserDefaults? { UserDefaults(suiteName: Utillity.appGroupId) }

    private struct File: Decodable { let changes: [ClosureChange] }

    /// 마지막으로 받은 목록. 한 번도 못 받았으면 nil.
    static var saved: [ClosureChange]? {
        defaults?.data(forKey: key).flatMap { try? JSONDecoder().decode([ClosureChange].self, from: $0) }
    }

    /// 규칙으로 만든 휴무일 표에 바뀐 날을 얹는다.
    static func apply(_ changes: [ClosureChange], to tasks: [MetaMartsClosedDays]) -> [MetaMartsClosedDays] {
        var tasks = tasks
        for change in changes {
            guard let type = MartType(storageKey: change.mart) else { continue }
            if let old = ClosureChange.day(change.from) {
                tasks.removeAll { $0.type == type && Calendar.app.isDate($0.taskDate, inSameDayAs: old) }
            }
            if let new = ClosureChange.day(change.to),
               !tasks.contains(where: { $0.type == type && Calendar.app.isDate($0.taskDate, inSameDayAs: new) }) {
                tasks.append(MetaMartsClosedDays(type: type, task: [MartCloseData(title: type.displayName)], taskDate: new))
            }
        }
        return tasks
    }

    /// 새 목록을 받는다. 바뀐 게 있으면 달력 · 위젯 · 예약한 알림을 고치고, 내가 고른 마트의 새 변경만 알린다.
    @MainActor static func refresh() async {
        var request = URLRequest(url: url, cachePolicy: .reloadRevalidatingCacheData, timeoutInterval: 15)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        guard let (data, response) = try? await URLSession.shared.data(for: request),
              (response as? HTTPURLResponse)?.statusCode == 200,
              let changes = try? JSONDecoder().decode(File.self, from: data).changes else { return }
        let before = saved
        guard changes != before else { return }
        defaults?.set(try? JSONEncoder().encode(changes), forKey: key)

        tasks = []
        DontGoMartApp.initializeTasks()
        MartSelectionManager.shared.objectWillChange.send()      // 휴무일 화면이 새 표로 다시 그리게
        WidgetManager.shared.updateWidget()
        await NotificationManager.shared.setupSmartNotifications(for: tasks)

        // 처음 받은 목록은 조용히 얹기만 한다.
        guard let before, defaults?.bool(forKey: AppStorageKeys.notificationEnabled) == true else { return }
        let selected = MartSelectionManager.shared.selectedMartTypes
        for change in changes where !before.contains(change) && selected.contains(change.mart) {
            guard let message = change.message() else { continue }
            let content = UNMutableNotificationContent()
            content.title = String(localized: "마트 휴무일 안내", defaultValue: "Store Closure Notice")
            content.body = message
            content.sound = .default
            try? await UNUserNotificationCenter.current().add(
                UNNotificationRequest(identifier: "closure_change_\(change.id)", content: content, trigger: nil))
        }
    }

    /// 앱이 뒤로 갈 때: 반나절 뒤부터 iOS 가 편한 때 한 번 깨워 달라고 한다.
    static func schedule() {
        let request = BGAppRefreshTaskRequest(identifier: taskIdentifier)
        request.earliestBeginDate = .now.addingTimeInterval(12 * 60 * 60)
        try? BGTaskScheduler.shared.submit(request)
    }
}
