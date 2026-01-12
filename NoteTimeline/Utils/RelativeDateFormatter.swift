//
//  RelativeDateFormatter.swift
//  NoteTimeline
//
//  Created by sam on 2026/1/12.
//

import Foundation

struct RelativeDateFormatter {
    private let calendar = Calendar.current

    func string(from date: Date) -> String {
        let now = Date()
        let interval = now.timeIntervalSince(date)

        // 1分钟内
        if interval < 60 {
            return "刚刚"
        }

        // 1小时内
        if interval < 3600 {
            let minutes = Int(interval / 60)
            return "\(minutes)分钟前"
        }

        // 今天
        if calendar.isDateInToday(date) {
            let formatter = DateFormatter()
            formatter.dateFormat = "HH:mm"
            return "今天 \(formatter.string(from: date))"
        }

        // 今年
        let currentYear = calendar.component(.year, from: now)
        let dateYear = calendar.component(.year, from: date)

        if currentYear == dateYear {
            let month = calendar.component(.month, from: date)
            let day = calendar.component(.day, from: date)
            return "\(month)月\(day)日"
        }

        // 更早
        let month = calendar.component(.month, from: date)
        let day = calendar.component(.day, from: date)
        return "\(dateYear)年\(month)月\(day)日"
    }
}
