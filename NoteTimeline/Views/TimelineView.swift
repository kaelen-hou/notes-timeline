//
//  TimelineView.swift
//  NoteTimeline
//
//  Created by sam on 2026/1/12.
//

import SwiftUI
import SwiftData

struct TimelineView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Note.createdAt, order: .reverse) private var allNotes: [Note]

    @State private var selectedTag: Tag? = nil
    @State private var showComposeSheet = false
    @State private var noteToDelete: Note? = nil

    private var filteredNotes: [Note] {
        if let tag = selectedTag {
            return allNotes.filter { $0.tags.contains(where: { $0.id == tag.id }) }
        }
        return allNotes
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                VStack(spacing: 0) {
                    // 标签筛选栏
                    TagFilterBar(selectedTag: $selectedTag)

                    // 时间线列表
                    if filteredNotes.isEmpty {
                        emptyState
                    } else {
                        notesList
                    }
                }

                // 浮动添加按钮
                floatingAddButton
            }
            .navigationTitle("笔记")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showComposeSheet) {
                ComposeSheet()
            }
            .alert("删除笔记", isPresented: .init(
                get: { noteToDelete != nil },
                set: { if !$0 { noteToDelete = nil } }
            )) {
                Button("取消", role: .cancel) { noteToDelete = nil }
                Button("删除", role: .destructive) {
                    if let note = noteToDelete {
                        deleteNote(note)
                    }
                }
            } message: {
                Text("确定要删除这条笔记吗？")
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "note.text")
                .font(.system(size: 60))
                .foregroundColor(.secondary.opacity(0.5))
            Text("还没有笔记")
                .font(.title3)
                .foregroundColor(.secondary)
            Text("点击右下角按钮开始记录")
                .font(.subheadline)
                .foregroundColor(.secondary.opacity(0.8))
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var notesList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(filteredNotes) { note in
                    NavigationLink(destination: NoteDetailView(note: note)) {
                        NoteCard(note: note) { tag in
                            selectedTag = tag
                        }
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button(role: .destructive) {
                            noteToDelete = note
                        } label: {
                            Label("删除", systemImage: "trash")
                        }
                    }
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
    }

    private var floatingAddButton: some View {
        Button {
            showComposeSheet = true
        } label: {
            Image(systemName: "plus")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .frame(width: 56, height: 56)
                .background(Color.accentColor)
                .clipShape(Circle())
                .shadow(color: .accentColor.opacity(0.3), radius: 8, x: 0, y: 4)
        }
        .padding(.trailing, 20)
        .padding(.bottom, 20)
    }

    private func deleteNote(_ note: Note) {
        for tag in note.tags {
            if tag.notes.count <= 1 {
                modelContext.delete(tag)
            }
        }
        modelContext.delete(note)
        noteToDelete = nil
    }
}

#Preview {
    TimelineView()
        .modelContainer(for: [Note.self, Tag.self], inMemory: true)
}
