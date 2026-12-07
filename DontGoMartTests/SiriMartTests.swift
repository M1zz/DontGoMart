//
//  SiriMartTests.swift
//  DontGoMartTests
//
//  Siri 가 말한 매장 이름을 앱의 마트로 옮기는 규칙, 대답에 쓰는 날 표현.
//

import Foundation
import Testing

@testable import DontGoMart

struct SiriMartTests {

    private let all: [MartType] = LargeMartBranch.allCases.map { .normal(type: $0) } + CostcoBranch.allCases.map { .costco(type: $0) }

    /// 앱에 없는 지점 이름("이마트 성수점")은 브랜드로 묶고, 내가 고른 대형마트를 고른다.
    @Test func brandPicksMySelectedMartGroup() {
        let picked = MartCatalog.matching("이마트 성수점", in: all, selected: [.normal(type: .wednesday)])
        #expect(picked == [.normal(type: .wednesday)])
    }

    /// 지역 이름이 있으면 그 지점으로 좁힌다.
    @Test func regionNarrowsTheBranch() {
        #expect(MartCatalog.matching("이마트 제주점", in: all, selected: []) == [.normal(type: .jeju)])
        #expect(MartCatalog.matching("코스트코 일산", in: all, selected: []) == [.costco(type: .ilsan)])
        #expect(MartCatalog.matching("Costco Daegu", in: all, selected: []) == [.costco(type: .daegu)])
    }

    /// 고른 대형마트가 없으면 대형마트 전부를 내민다 (Siri 가 되묻는다). 모르는 말은 비운다.
    @Test func unknownWordsMatchNothing() {
        #expect(MartCatalog.matching("홈플러스", in: all, selected: []).count == LargeMartBranch.allCases.count)
        #expect(MartCatalog.matching("약국", in: all, selected: []).isEmpty)
    }

    /// 사흘 안은 "오늘 · 내일 · 모레" 같은 말로, 그 뒤는 날짜로.
    @Test func spokenDayUsesWordsForTheNearDays() {
        let calendar = Calendar.app
        let now = calendar.date(from: DateComponents(year: 2026, month: 12, day: 8, hour: 21))!
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: now)!
        let nextWeek = calendar.date(byAdding: .day, value: 7, to: now)!
        #expect(MartCatalog.spokenDay(tomorrow, from: now, calendar: calendar) != MartCatalog.spokenDay(now, from: now, calendar: calendar))
        #expect(MartCatalog.spokenDay(tomorrow, from: now, calendar: calendar).allSatisfy { !$0.isNumber })
        #expect(MartCatalog.spokenDay(nextWeek, from: now, calendar: calendar).contains { $0.isNumber })
    }
}
