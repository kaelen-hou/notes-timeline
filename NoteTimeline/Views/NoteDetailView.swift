//
//  NoteDetailView.swift
//  NoteTimeline
//
//  Created by sam on 2026/1/12.
//

import SwiftUI
import SwiftData
import UIKit

struct NoteDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @AppStorage("fontSize") private var fontSize: Double = 16

    let note: Note

    @State private var showDeleteAlert = false
    @State private var selectedImageIndex: ImageIndex? = nil

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // 日期
                Text(fullDateString)
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                // 内容
                if !note.content.isEmpty {
                    HighlightedTextView(text: note.content)
                        .font(.custom("PingFangSC-Regular", size: fontSize))
                }

                // 图片浏览
                if !note.imageData.isEmpty {
                    imageGallery
                }

                // 标签
                if !note.tags.isEmpty {
                    tagList
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .destructiveAction) {
                Button {
                    showDeleteAlert = true
                } label: {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
            }
        }
        .alert("删除笔记", isPresented: $showDeleteAlert) {
            Button("取消", role: .cancel) { }
            Button("删除", role: .destructive) { deleteNote() }
        } message: {
            Text("确定要删除这条笔记吗？此操作无法撤销。")
        }
        .fullScreenCover(item: $selectedImageIndex) { index in
            ImageViewer(
                images: note.imageData,
                selectedIndex: index.value,
                onDismiss: { selectedImageIndex = nil }
            )
        }
    }

    private var fullDateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年M月d日 HH:mm"
        return formatter.string(from: note.createdAt)
    }

    private var imageGallery: some View {
        TabView {
            ForEach(Array(note.imageData.enumerated()), id: \.offset) { index, data in
                if let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .onTapGesture {
                            selectedImageIndex = ImageIndex(value: index)
                        }
                }
            }
        }
        .tabViewStyle(.page)
        .frame(height: 300)
        .cornerRadius(12)
    }

    private var tagList: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("标签")
                .font(.headline)

            FlowLayout(spacing: 8) {
                ForEach(note.tags) { tag in
                    TagChip(name: tag.name)
                }
            }
        }
    }

    private func deleteNote() {
        // 清理无关联的标签
        for tag in note.tags {
            if tag.notes.count <= 1 {
                modelContext.delete(tag)
            }
        }

        modelContext.delete(note)
        dismiss()
    }
}

// 用于 fullScreenCover 的包装类型
struct ImageIndex: Identifiable {
    let id = UUID()
    let value: Int
}

// 简单的流式布局
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(in: proposal.width ?? 0, subviews: subviews, spacing: spacing)
        return CGSize(width: proposal.width ?? 0, height: result.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(in: bounds.width, subviews: subviews, spacing: spacing)
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x,
                                      y: bounds.minY + result.positions[index].y),
                         proposal: .unspecified)
        }
    }

    struct FlowResult {
        var positions: [CGPoint] = []
        var height: CGFloat = 0

        init(in width: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var rowHeight: CGFloat = 0

            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)

                if x + size.width > width && x > 0 {
                    x = 0
                    y += rowHeight + spacing
                    rowHeight = 0
                }

                positions.append(CGPoint(x: x, y: y))
                rowHeight = max(rowHeight, size.height)
                x += size.width + spacing
            }

            height = y + rowHeight
        }
    }
}

// 全屏图片查看器
struct ImageViewer: View {
    let images: [Data]
    let selectedIndex: Int
    let onDismiss: () -> Void

    @State private var currentIndex: Int
    @State private var scale: CGFloat = 1.0

    init(images: [Data], selectedIndex: Int, onDismiss: @escaping () -> Void) {
        self.images = images
        self.selectedIndex = selectedIndex
        self.onDismiss = onDismiss
        self._currentIndex = State(initialValue: selectedIndex)
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            TabView(selection: $currentIndex) {
                ForEach(Array(images.enumerated()), id: \.offset) { index, data in
                    if let uiImage = UIImage(data: data) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .scaleEffect(scale)
                            .gesture(
                                MagnificationGesture()
                                    .onChanged { value in
                                        scale = value
                                    }
                                    .onEnded { _ in
                                        withAnimation {
                                            scale = 1.0
                                        }
                                    }
                            )
                            .tag(index)
                    }
                }
            }
            .tabViewStyle(.page)

            VStack {
                HStack {
                    Spacer()
                    Button {
                        onDismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundColor(.white)
                            .padding()
                    }
                }
                Spacer()
            }
        }
        .onTapGesture {
            onDismiss()
        }
    }
}

#Preview {
    NavigationStack {
        NoteDetailView(note: Note(content: "测试笔记 #标签"))
    }
    .modelContainer(for: [Note.self, Tag.self], inMemory: true)
}
