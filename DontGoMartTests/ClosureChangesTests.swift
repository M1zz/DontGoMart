//
//  ClosureChangesTests.swift
//  DontGoMartTests
//
//  갑자기 바뀐 휴무일 얹기 · 알릴 문장 (→ ClosureChanges.swift).
//

import Foundation
import Testing

@testable import DontGoMart

struct ClosureChangesTests {
    private let sunday = MartType.normal(type: .sunday)
    private func day(_ text: String) -> Date { ClosureChange.day(text)! }
    private func table(_ days: [String]) -> [MetaMartsClosedDays] {
        days.map { MetaMartsClosedDays(type: sunday, task: [MartCloseData(title: "")], taskDate: day($0)) }
    }

    @Test func movesAddsAndOpensDays() {
        let changes = [ClosureChange(id: "a", mart: "normal_sunday", from: "2027-02-14", to: "2027-02-08"),
                       ClosureChange(id: "b", mart: "normal_sunday", to: "2027-02-07"),
                       ClosureChange(id: "c", mart: "normal_sunday", from: "2027-02-28"),
                       ClosureChange(id: "d", mart: "costco_daegu", from: "2027-02-14"),
                       ClosureChange(id: "e", mart: "모르는 마트", to: "2027-02-01")]
        let result = ClosureChanges.apply(changes, to: table(["2027-02-14", "2027-02-28"]))
        #expect(result.map(\.taskDate).sorted() == [day("2027-02-07"), day("2027-02-08")])
    }

    /// 이미 표에 있는 날을 또 더하지 않는다.
    @Test func addingAClosedDayTwiceKeepsOne() {
        let result = ClosureChanges.apply([ClosureChange(id: "a", mart: "normal_sunday", to: "2027-02-14")], to: table(["2027-02-14"]))
        #expect(result.count == 1)
    }

    @Test func pastChangesAreNotAnnounced() {
        let change = ClosureChange(id: "a", mart: "normal_sunday", from: "2027-02-14", to: "2027-02-08")
        #expect(change.message(now: day("2027-02-01"))?.contains(sunday.notificationStoreName) == true)
        #expect(change.message(now: day("2027-03-01")) == nil)
        #expect(ClosureChange(id: "x", mart: "normal_sunday").message(now: day("2027-02-01")) == nil)
    }
}
