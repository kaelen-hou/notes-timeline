//
//  RelativeDateFormatterTests.swift
//  NoteTimelineTests
//
//  Created by sam on 2026/1/12.
//

import Testing
import Foundation
@testable import NoteTimeline

@Suite("RelativeDateFormatter Tests")
struct RelativeDateFormatterTests {

    @Test("1分钟内显示 刚刚")
    func testJustNow() {
        let formatter = RelativeDateFormatter()
        let date = Date().addingTimeInterval(-30) // 30秒前

        let result = formatter.string(from: date)

        #expect(result == "刚刚")
    }

    @Test("1小时内显示 x分钟前")
    func testMinutesAgo() {
        let formatter = RelativeDateFormatter()
        let date = Date().addingTimeInterval(-30 * 60) // 30分钟前

        let result = formatter.string(from: date)

        #expect(result == "30分钟前")
    }

    @Test("今天但超过1小时显示 今天 HH:mm")
    func testTodayFormat() {
        let formatter = RelativeDateFormatter()
        let calendar = Calendar.current

        // 创建今天凌晨2点的时间（确保超过1小时前）
        var components = calendar.dateComponents([.year, .month, .day], from: Date())
        components.hour = 2
        components.minute = 30
        let date = calendar.date(from: components)!

        // 只有当这个时间是超过1小时前才测试
        if Date().timeIntervalSince(date) > 3600 {
            let result = formatter.string(from: date)
            #expect(result == "今天 02:30")
        }
    }

    @Test("今年内非今天显示 MM月DD日")
    func testThisYearFormat() {
        let formatter = RelativeDateFormatter()
        let calendar = Calendar.current

        // 创建今年1月1日的日期
        var components = calendar.dateComponents([.year], from: Date())
        components.month = 1
        components.day = 1
        let date = calendar.date(from: components)!

        // 只有当日期不是今天才测试
        if !calendar.isDateInToday(date) {
            let result = formatter.string(from: date)
            #expect(result == "1月1日")
        }
    }

    @Test("去年显示 YYYY年MM月DD日")
    func testLastYearFormat() {
        let formatter = RelativeDateFormatter()
        let calendar = Calendar.current

        var components = calendar.dateComponents([.year], from: Date())
        components.year! -= 1
        components.month = 6
        components.day = 20
        let date = calendar.date(from: components)!

        let result = formatter.string(from: date)
        let expectedYear = components.year!
        #expect(result == "\(expectedYear)年6月20日")
    }
}
