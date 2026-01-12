//
//  Note.swift
//  NoteTimeline
//
//  Created by sam on 2026/1/12.
//

import Foundation
import SwiftData

@Model
final class Note {
    var id: UUID
    var content: String
    var createdAt: Date
    var imageData: [Data]

    @Relationship(inverse: \Tag.notes)
    var tags: [Tag]

    init(content: String, imageData: [Data] = [], tags: [Tag] = []) {
        self.id = UUID()
        self.content = content
        self.createdAt = Date()
        self.imageData = imageData
        self.tags = tags
    }
}
