//
//  HashtagParserTests.swift
//  NoteTimelineTests
//
//  Created by sam on 2026/1/12.
//

import Testing
import Foundation
@testable import NoteTimeline

@Suite("HashtagParser Tests")
struct HashtagParserTests {

    @Test("解析单个标签")
    func testParseSingleHashtag() {
        let parser = HashtagParser()
        let text = "今天读完了一本书 #读书"

        let tags = parser.parse(text)

        #expect(tags == ["读书"])
    }

    @Test("解析多个标签")
    func testParseMultipleHashtags() {
        let parser = HashtagParser()
        let text = "#读书 很有收获 #灵感 #工作"

        let tags = parser.parse(text)

        #expect(tags.count == 3)
        #expect(tags.contains("读书"))
        #expect(tags.contains("灵感"))
        #expect(tags.contains("工作"))
    }

    @Test("去重重复标签")
    func testDeduplicateHashtags() {
        let parser = HashtagParser()
        let text = "#读书 #读书 #读书"

        let tags = parser.parse(text)

        #expect(tags == ["读书"])
    }

    @Test("无标签返回空数组")
    func testNoHashtags() {
        let parser = HashtagParser()
        let text = "这是一段没有标签的文字"

        let tags = parser.parse(text)

        #expect(tags.isEmpty)
    }

    @Test("标签支持中英文混合")
    func testMixedLanguageHashtags() {
        let parser = HashtagParser()
        let text = "#Swift学习 #iOS开发 #2024Goals"

        let tags = parser.parse(text)

        #expect(tags.count == 3)
        #expect(tags.contains("Swift学习"))
        #expect(tags.contains("iOS开发"))
        #expect(tags.contains("2024Goals"))
    }

    @Test("获取标签范围用于高亮")
    func testGetHashtagRanges() {
        let parser = HashtagParser()
        let text = "测试 #标签1 文字 #标签2"

        let ranges = parser.hashtagRanges(in: text)

        #expect(ranges.count == 2)
    }
}
