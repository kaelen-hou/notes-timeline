//
//  HashtagParser.swift
//  NoteTimeline
//
//  Created by sam on 2026/1/12.
//

import Foundation

struct HashtagParser {
    private let pattern = "#[\\p{L}\\p{N}_]+"

    func parse(_ text: String) -> [String] {
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return []
        }

        let range = NSRange(text.startIndex..., in: text)
        let matches = regex.matches(in: text, range: range)

        var tags: [String] = []
        var seen: Set<String> = []

        for match in matches {
            if let tagRange = Range(match.range, in: text) {
                let tag = String(text[tagRange].dropFirst()) // 去掉 #
                if !seen.contains(tag) {
                    seen.insert(tag)
                    tags.append(tag)
                }
            }
        }

        return tags
    }

    func hashtagRanges(in text: String) -> [Range<String.Index>] {
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return []
        }

        let range = NSRange(text.startIndex..., in: text)
        let matches = regex.matches(in: text, range: range)

        return matches.compactMap { match in
            Range(match.range, in: text)
        }
    }
}
