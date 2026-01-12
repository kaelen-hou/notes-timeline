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
    @AppStorage("themeColor") private var themeColor: String = ThemeColor.blue.rawValue

    @State private var selectedTag: Tag? = nil
    @State private var noteToDelete: Note? = nil
    @Binding var isShowingDetail: Bool

    private var tintColor: Color {
        ThemeColor(rawValue: themeColor)?.color ?? .blue
    }

    private var filteredNotes: [Note] {
        if let tag = selectedTag {
            return allNotes.filter { $0.tags.contains(where: { $0.id == tag.id }) }
        }
        return allNotes
    }

    var body: some View {
        NavigationStack {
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
            .navigationTitle("笔记")
            .navigationBarTitleDisplayMode(.inline)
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
        .overlay(alignment: .top) {
            LinearGradient(
                colors: [
                    tintColor.opacity(0.3),
                    tintColor.opacity(0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 120)
            .ignoresSafeArea(edges: .top)
            .allowsHitTesting(false)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "note.text")
                .font(.system(size: 60))
                .foregroundColor(.secondary.opacity(0.5))
            Text("还没有笔记")
                .font(.custom("PingFangSC-Medium", size: 20))
                .foregroundColor(.secondary)
            Text("点击下方按钮开始记录")
                .font(.custom("PingFangSC-Regular", size: 15))
                .foregroundColor(.secondary.opacity(0.8))
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var notesList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(filteredNotes) { note in
                    NavigationLink {
                        NoteDetailView(note: note)
                            .onAppear { isShowingDetail = true }
                            .onDisappear { isShowingDetail = false }
                    } label: {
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
    TimelineView(isShowingDetail: .constant(false))
        .modelContainer(for: [Note.self, Tag.self], inMemory: true)
}
