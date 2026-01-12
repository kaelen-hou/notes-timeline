//
//  NoteTests.swift
//  NoteTimelineTests
//
//  Created by sam on 2026/1/12.
//

import Testing
import SwiftData
import Foundation
@testable import NoteTimeline

@Suite("Note Model Tests")
struct NoteTests {

    @Test("Note 初始化时应设置正确的属性")
    func testNoteInitialization() {
        let note = Note(content: "测试内容")

        #expect(note.content == "测试内容")
        #expect(note.id != UUID())
        #expect(note.imageData.isEmpty)
        #expect(note.tags.isEmpty)
        #expect(note.createdAt <= Date())
    }

    @Test("Note 可以包含图片数据")
    func testNoteWithImages() {
        let imageData = Data([0x89, 0x50, 0x4E, 0x47]) // PNG header
        let note = Note(content: "带图片", imageData: [imageData])

        #expect(note.imageData.count == 1)
        #expect(note.imageData[0] == imageData)
    }

    @Test("Note 可以关联多个标签")
    func testNoteWithTags() {
        let tag1 = Tag(name: "读书")
        let tag2 = Tag(name: "灵感")
        let note = Note(content: "测试", tags: [tag1, tag2])

        #expect(note.tags.count == 2)
    }
}
