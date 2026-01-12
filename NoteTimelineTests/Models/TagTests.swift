//
//  TagTests.swift
//  NoteTimelineTests
//
//  Created by sam on 2026/1/12.
//

import Testing
import SwiftData
import Foundation
@testable import NoteTimeline

@Suite("Tag Model Tests")
struct TagTests {

    @Test("Tag 初始化时应设置正确的属性")
    func testTagInitialization() {
        let tag = Tag(name: "读书")

        #expect(tag.name == "读书")
        #expect(tag.id != UUID())
        #expect(tag.notes.isEmpty)
    }

    @Test("Tag 名称应可修改")
    func testTagNameCanBeModified() {
        let tag = Tag(name: "原始名称")
        tag.name = "新名称"

        #expect(tag.name == "新名称")
    }
}
