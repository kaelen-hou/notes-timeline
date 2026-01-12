//
//  SettingsView.swift
//  NoteTimeline
//
//  Created by sam on 2026/1/12.
//

import SwiftUI
import SwiftData
import UIKit

enum AppearanceMode: String, CaseIterable {
    case system = "system"
    case light = "light"
    case dark = "dark"

    var displayName: String {
        switch self {
        case .system: return "跟随系统"
        case .light: return "浅色"
        case .dark: return "深色"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

enum ThemeColor: String, CaseIterable {
    case blue = "blue"
    case purple = "purple"
    case pink = "pink"
    case orange = "orange"
    case green = "green"
    case teal = "teal"

    var displayName: String {
        switch self {
        case .blue: return "蓝色"
        case .purple: return "紫色"
        case .pink: return "粉色"
        case .orange: return "橙色"
        case .green: return "绿色"
        case .teal: return "青色"
        }
    }

    var color: Color {
        switch self {
        case .blue: return .blue
        case .purple: return .purple
        case .pink: return .pink
        case .orange: return .orange
        case .green: return .green
        case .teal: return .teal
        }
    }
}

enum AppIconStyle: String, CaseIterable {
    case `default` = "Default"
    case purple = "Purple"
    case pink = "Pink"
    case orange = "Orange"
    case green = "Green"
    case teal = "Teal"

    var displayName: String {
        switch self {
        case .default: return "默认"
        case .purple: return "紫色"
        case .pink: return "粉色"
        case .orange: return "橙色"
        case .green: return "绿色"
        case .teal: return "青色"
        }
    }

    var iconName: String? {
        switch self {
        case .default: return nil
        case .purple: return "Purple"
        case .pink: return "Pink"
        case .orange: return "Orange"
        case .green: return "Green"
        case .teal: return "Teal"
        }
    }

    var previewColors: (Color, Color) {
        switch self {
        case .default: return (.blue, .purple)
        case .purple: return (.purple, .pink)
        case .pink: return (.pink, .orange)
        case .orange: return (.orange, .yellow)
        case .green: return (.green, .teal)
        case .teal: return (.teal, .blue)
        }
    }

    var themeColor: ThemeColor {
        switch self {
        case .default: return .blue
        case .purple: return .purple
        case .pink: return .pink
        case .orange: return .orange
        case .green: return .green
        case .teal: return .teal
        }
    }
}

struct SettingsView: View {
    @AppStorage("appearanceMode") private var appearanceMode: String = AppearanceMode.system.rawValue
    @AppStorage("fontSize") private var fontSize: Double = 16
    @AppStorage("themeColor") private var themeColor: String = ThemeColor.blue.rawValue
    @AppStorage("appIcon") private var selectedIcon: String = AppIconStyle.default.rawValue

    @Environment(\.modelContext) private var modelContext
    @State private var storageSize: String = "计算中..."

    private var tintColor: Color {
        ThemeColor(rawValue: themeColor)?.color ?? .blue
    }

    var body: some View {
        NavigationStack {
            List {
                // 外观设置
                Section("外观") {
                    Picker("暗色模式", selection: $appearanceMode) {
                        ForEach(AppearanceMode.allCases, id: \.rawValue) { mode in
                            Text(mode.displayName).tag(mode.rawValue)
                        }
                    }
                }

                // 主题（应用图标 + 主题色）
                Section("主题") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            ForEach(AppIconStyle.allCases, id: \.rawValue) { style in
                                AppIconPreview(
                                    style: style,
                                    isSelected: selectedIcon == style.rawValue
                                ) {
                                    changeAppIcon(to: style)
                                }
                            }
                        }
                        .padding(.vertical, 8)
                    }
                }

                // 字体设置
                Section("字体") {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("字体大小")
                            Spacer()
                            Text("\(Int(fontSize))")
                                .foregroundStyle(.secondary)
                        }
                        Slider(value: $fontSize, in: 12...24, step: 1)
                    }

                    Text("预览文字")
                        .font(.custom("PingFangSC-Regular", size: fontSize))
                }

                // 存储空间
                Section("存储") {
                    HStack {
                        Text("应用数据")
                        Spacer()
                        Text(storageSize)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                calculateStorageSize()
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

    private func calculateStorageSize() {
        Task {
            let size = await getAppDataSize()
            await MainActor.run {
                storageSize = formatBytes(size)
            }
        }
    }

    private func getAppDataSize() async -> Int64 {
        let fileManager = FileManager.default
        var totalSize: Int64 = 0

        // 计算多个目录的大小
        let directories: [FileManager.SearchPathDirectory] = [
            .documentDirectory,
            .applicationSupportDirectory,
            .cachesDirectory
        ]

        for directory in directories {
            if let url = fileManager.urls(for: directory, in: .userDomainMask).first {
                totalSize += getDirectorySize(at: url)
            }
        }

        return totalSize
    }

    private func getDirectorySize(at url: URL) -> Int64 {
        let fileManager = FileManager.default
        var totalSize: Int64 = 0

        if let enumerator = fileManager.enumerator(at: url, includingPropertiesForKeys: [.fileSizeKey], options: [.skipsHiddenFiles], errorHandler: nil) {
            for case let fileURL as URL in enumerator {
                if let fileSize = try? fileURL.resourceValues(forKeys: [.fileSizeKey]).fileSize {
                    totalSize += Int64(fileSize)
                }
            }
        }

        return totalSize
    }

    private func formatBytes(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes)
    }

    private func changeAppIcon(to style: AppIconStyle) {
        guard UIApplication.shared.supportsAlternateIcons else { return }
        guard selectedIcon != style.rawValue else { return }

        UIApplication.shared.setAlternateIconName(style.iconName) { error in
            DispatchQueue.main.async {
                if error == nil {
                    selectedIcon = style.rawValue
                    themeColor = style.themeColor.rawValue
                }
            }
        }
    }
}

// 应用图标预览组件
struct AppIconPreview: View {
    let style: AppIconStyle
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                // 渐变圆角矩形预览
                RoundedRectangle(cornerRadius: 14)
                    .fill(
                        LinearGradient(
                            colors: [style.previewColors.0, style.previewColors.1],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 60, height: 60)
                    .overlay(
                        // 简化的图标内容
                        VStack(spacing: 2) {
                            Circle()
                                .stroke(Color.white, lineWidth: 2)
                                .frame(width: 24, height: 24)
                            RoundedRectangle(cornerRadius: 1)
                                .fill(Color.white)
                                .frame(width: 20, height: 3)
                        }
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(Color.primary, lineWidth: isSelected ? 2 : 0)
                            .padding(-2)
                    )
                    .overlay(
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.white)
                            .font(.system(size: 16))
                            .background(Circle().fill(Color.accentColor).padding(-2))
                            .offset(x: 20, y: -20)
                            .opacity(isSelected ? 1 : 0)
                    )
                    .clipped()

                Text(style.displayName)
                    .font(.caption)
                    .foregroundColor(isSelected ? .primary : .secondary)
            }
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    SettingsView()
        .modelContainer(for: [Note.self, Tag.self], inMemory: true)
}
