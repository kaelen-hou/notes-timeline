//
//  ContentView.swift
//  NoteTimeline
//
//  Created by sam on 2026/1/12.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        TimelineView()
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Note.self, Tag.self], inMemory: true)
}
