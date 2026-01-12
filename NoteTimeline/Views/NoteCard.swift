//
//  NoteCard.swift
//  NoteTimeline
//
//  Created by sam on 2026/1/12.
//

import SwiftUI
import SwiftData

struct NoteCard: View {
    let note: Note
    let onTagTap: ((Tag) -> Void)?

    @AppStorage("fontSize") private var fontSize: Double = 16
    private let dateFormatter = RelativeDateFormatter()

    init(note: Note, onTagTap: ((Tag) -> Void)? = nil) {
        self.note = note
        self.onTagTap = onTagTap
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 时间
            Text(dateFormatter.string(from: note.createdAt))
                .font(.caption)
                .foregroundColor(.secondary)

            // 内容
            if !note.content.isEmpty {
                HighlightedTextView(text: note.content)
                    .font(.custom("PingFangSC-Regular", size: fontSize))
            }

            // 图片
            if !note.imageData.isEmpty {
                ImageGridView(imageData: note.imageData)
            }

            // 标签
            if !note.tags.isEmpty {
                tagList
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(.systemGray4), lineWidth: 0.5)
        )
    }

    private var tagList: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(note.tags) { tag in
                    TagChip(name: tag.name)
                        .onTapGesture { onTagTap?(tag) }
                }
            }
        }
    }
}

struct TagChip: View {
    let name: String
    var isSelected: Bool = false

    var body: some View {
        Text("#\(name)")
            .font(.caption)
            .fontWeight(.medium)
            .foregroundColor(isSelected ? .white : .accentColor)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                isSelected
                    ? Color.accentColor
                    : Color.accentColor.opacity(0.1)
            )
            .clipShape(Capsule())
    }
}

struct HighlightedTextView: View {
    let text: String
    private let parser = HashtagParser()

    var body: some View {
        Text(attributedString)
    }

    private var attributedString: AttributedString {
        var attributed = AttributedString(text)
        let ranges = parser.hashtagRanges(in: text)

        for range in ranges {
            if let attrRange = Range(range, in: attributed) {
                attributed[attrRange].foregroundColor = .accentColor
            }
        }

        return attributed
    }
}

#Preview {
    let note = Note(content: "今天读完了《原则》#读书 #灵感")
    return NoteCard(note: note)
        .padding()
}
