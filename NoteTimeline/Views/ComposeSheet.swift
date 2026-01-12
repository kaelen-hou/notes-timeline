//
//  ComposeSheet.swift
//  NoteTimeline
//
//  Created by sam on 2026/1/12.
//

import SwiftUI
import SwiftData

struct ComposeSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @AppStorage("themeColor") private var themeColor: String = ThemeColor.blue.rawValue

    @Query(sort: \Tag.name) private var existingTags: [Tag]

    @State private var content: String = ""
    @State private var selectedImages: [Data] = []
    @State private var selectedTags: Set<String> = []
    @State private var showTagPicker = false
    @State private var newTagName: String = ""

    private let hashtagParser = HashtagParser()

    private var tintColor: Color {
        ThemeColor(rawValue: themeColor)?.color ?? .blue
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // 文本输入
                    textEditor

                    // 图片选择
                    imageSection

                    // 标签选择
                    tagSection
                }
                .padding()
            }
            .navigationTitle("记录想法")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("发布") { publishNote() }
                        .disabled(!canPublish)
                        .fontWeight(.semibold)
                }
            }
            .sheet(isPresented: $showTagPicker) {
                tagPickerSheet
            }
        }
    }

    private var textEditor: some View {
        ZStack(alignment: .topLeading) {
            if content.isEmpty {
                Text("记录此刻的想法...")
                    .foregroundColor(.secondary)
                    .padding(.top, 8)
                    .padding(.leading, 4)
            }

            TextEditor(text: $content)
                .frame(minHeight: 120)
                .scrollContentBackground(.hidden)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }

    private var imageSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("图片")
                .font(.headline)

            ImagePicker(selectedImages: $selectedImages)
        }
    }

    private var tagSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("标签")
                .font(.headline)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(allTags), id: \.self) { tagName in
                        TagChip(name: tagName, isSelected: true)
                            .onTapGesture {
                                selectedTags.remove(tagName)
                            }
                    }

                    Button {
                        showTagPicker = true
                    } label: {
                        Image(systemName: "plus.circle")
                            .font(.title3)
                            .foregroundColor(tintColor)
                    }
                }
            }
        }
    }

    private var tagPickerSheet: some View {
        NavigationStack {
            List {
                Section("新建标签") {
                    HStack {
                        TextField("输入标签名", text: $newTagName)
                        Button("添加") {
                            if !newTagName.isEmpty {
                                selectedTags.insert(newTagName)
                                newTagName = ""
                            }
                        }
                        .disabled(newTagName.isEmpty)
                    }
                }

                if !existingTags.isEmpty {
                    Section("已有标签") {
                        ForEach(existingTags) { tag in
                            Button {
                                if selectedTags.contains(tag.name) {
                                    selectedTags.remove(tag.name)
                                } else {
                                    selectedTags.insert(tag.name)
                                }
                            } label: {
                                HStack {
                                    Text("#\(tag.name)")
                                    Spacer()
                                    if selectedTags.contains(tag.name) {
                                        Image(systemName: "checkmark")
                                            .foregroundColor(.accentColor)
                                    }
                                }
                            }
                            .foregroundColor(.primary)
                        }
                    }
                }
            }
            .navigationTitle("选择标签")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { showTagPicker = false }
                }
            }
        }
        .presentationDetents([.medium])
    }

    // 合并解析出的标签和手动选择的标签
    private var allTags: Set<String> {
        let parsedTags = Set(hashtagParser.parse(content))
        return parsedTags.union(selectedTags)
    }

    private var canPublish: Bool {
        !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || !selectedImages.isEmpty
    }

    private func publishNote() {
        // 获取或创建标签
        var tags: [Tag] = []
        for tagName in allTags {
            if let existing = existingTags.first(where: { $0.name == tagName }) {
                tags.append(existing)
            } else {
                let newTag = Tag(name: tagName)
                modelContext.insert(newTag)
                tags.append(newTag)
            }
        }

        // 创建笔记
        let note = Note(
            content: content.trimmingCharacters(in: .whitespacesAndNewlines),
            imageData: selectedImages,
            tags: tags
        )
        modelContext.insert(note)

        dismiss()
    }
}

#Preview {
    ComposeSheet()
        .modelContainer(for: [Note.self, Tag.self], inMemory: true)
}
