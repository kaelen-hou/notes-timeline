//
//  Tag.swift
//  NoteTimeline
//
//  Created by sam on 2026/1/12.
//

import Foundation
import SwiftData

@Model
final class Tag {
    var id: UUID
    var name: String
    var notes: [Note]

    init(name: String) {
        self.id = UUID()
        self.name = name
        self.notes = []
    }
}
