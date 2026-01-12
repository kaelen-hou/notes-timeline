//
//  ImageGridView.swift
//  NoteTimeline
//
//  Created by sam on 2026/1/12.
//

import SwiftUI
import UIKit

struct ImageGridView: View {
    let imageData: [Data]
    let onTap: ((Int) -> Void)?

    init(imageData: [Data], onTap: ((Int) -> Void)? = nil) {
        self.imageData = imageData
        self.onTap = onTap
    }

    var body: some View {
        if imageData.isEmpty {
            EmptyView()
        } else if imageData.count == 1 {
            singleImage
        } else {
            multipleImages
        }
    }

    @ViewBuilder
    private var singleImage: some View {
        if let uiImage = UIImage(data: imageData[0]) {
            let imageView = Image(uiImage: uiImage)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(height: 160)
                .frame(maxWidth: .infinity)
                .clipped()
                .cornerRadius(8)

            if let onTap {
                imageView.onTapGesture { onTap(0) }
            } else {
                imageView
            }
        }
    }

    @ViewBuilder
    private var multipleImages: some View {
        HStack(spacing: 4) {
            ForEach(0..<min(3, imageData.count), id: \.self) { index in
                imageCell(at: index)
            }
        }
        .frame(height: 120)
        .clipped()
    }

    @ViewBuilder
    private func imageCell(at index: Int) -> some View {
        if let uiImage = UIImage(data: imageData[index]) {
            let cellView = GeometryReader { geo in
                ZStack(alignment: .bottomTrailing) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()

                    if index == 2 && imageData.count > 3 {
                        Text("+\(imageData.count - 3)")
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.black.opacity(0.6))
                            .cornerRadius(4)
                            .padding(4)
                    }
                }
            }
            .cornerRadius(6)
            .clipped()

            if let onTap {
                cellView.onTapGesture { onTap(index) }
            } else {
                cellView
            }
        }
    }
}

#Preview {
    VStack {
        Text("ImageGridView Preview")
    }
}
