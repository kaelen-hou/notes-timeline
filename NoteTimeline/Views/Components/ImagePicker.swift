//
//  ImagePicker.swift
//  NoteTimeline
//
//  Created by sam on 2026/1/12.
//

import SwiftUI
import PhotosUI
import UIKit

struct ImagePicker: View {
    @Binding var selectedImages: [Data]
    @State private var selectedItems: [PhotosPickerItem] = []

    let maxImages: Int

    init(selectedImages: Binding<[Data]>, maxImages: Int = 9) {
        self._selectedImages = selectedImages
        self.maxImages = maxImages
    }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                // 已选图片预览
                ForEach(Array(selectedImages.enumerated()), id: \.offset) { index, data in
                    imagePreview(data: data, index: index)
                }

                // 添加按钮
                if selectedImages.count < maxImages {
                    addButton
                }
            }
        }
    }

    private func imagePreview(data: Data, index: Int) -> some View {
        ZStack(alignment: .topTrailing) {
            if let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 80, height: 80)
                    .clipped()
                    .cornerRadius(8)
            }

            Button {
                selectedImages.remove(at: index)
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.white)
                    .background(Circle().fill(Color.black.opacity(0.5)))
            }
            .offset(x: 4, y: -4)
        }
    }

    private var addButton: some View {
        PhotosPicker(
            selection: $selectedItems,
            maxSelectionCount: maxImages - selectedImages.count,
            matching: .images
        ) {
            VStack {
                Image(systemName: "plus")
                    .font(.title2)
                    .foregroundColor(.secondary)
            }
            .frame(width: 80, height: 80)
            .background(Color(.systemGray6))
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color(.systemGray3), lineWidth: 1)
            )
        }
        .onChange(of: selectedItems) { _, newItems in
            Task {
                for item in newItems {
                    if let data = try? await item.loadTransferable(type: Data.self) {
                        // 压缩图片
                        if let compressed = compressImage(data: data) {
                            await MainActor.run {
                                selectedImages.append(compressed)
                            }
                        }
                    }
                }
                selectedItems = []
            }
        }
    }

    private func compressImage(data: Data, maxSizeKB: Int = 500) -> Data? {
        guard let uiImage = UIImage(data: data) else { return nil }

        var compression: CGFloat = 1.0
        var compressedData = uiImage.jpegData(compressionQuality: compression)

        while let data = compressedData,
              data.count > maxSizeKB * 1024,
              compression > 0.1 {
            compression -= 0.1
            compressedData = uiImage.jpegData(compressionQuality: compression)
        }

        return compressedData
    }
}

#Preview {
    ImagePicker(selectedImages: .constant([]))
        .padding()
}
