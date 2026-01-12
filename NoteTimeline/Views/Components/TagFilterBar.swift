//
//  TagFilterBar.swift
//  NoteTimeline
//
//  Created by sam on 2026/1/12.
//

import SwiftUI
import SwiftData

struct TagFilterBar: View {
    @Query(sort: \Tag.name) private var allTags: [Tag]
    @Binding var selectedTag: Tag?

    var body: some View {
        if !allTags.isEmpty {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    // "全部" 按钮
                    FilterButton(
                        title: "全部",
                        isSelected: selectedTag == nil,
                        action: { selectedTag = nil }
                    )

                    // 标签按钮（按笔记数量排序）
                    ForEach(sortedTags) { tag in
                        FilterButton(
                            title: "#\(tag.name)",
                            isSelected: selectedTag?.id == tag.id,
                            action: {
                                if selectedTag?.id == tag.id {
                                    selectedTag = nil
                                } else {
                                    selectedTag = tag
                                }
                            }
                        )
                    }
                }
                .padding(.horizontal)
            }
            .padding(.vertical, 8)
        }
    }

    private var sortedTags: [Tag] {
        allTags.sorted { $0.notes.count > $1.notes.count }
    }
}

struct FilterButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundColor(isSelected ? .accentColor : .secondary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    isSelected
                        ? Color.accentColor.opacity(0.1)
                        : Color(.systemGray6)
                )
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    TagFilterBar(selectedTag: .constant(nil))
}
