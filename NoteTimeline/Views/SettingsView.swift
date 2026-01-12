//
//  SettingsView.swift
//  NoteTimeline
//
//  Created by sam on 2026/1/12.
//

import SwiftUI
import SwiftData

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

struct SettingsView: View {
    @AppStorage("appearanceMode") private var appearanceMode: String = AppearanceMode.system.rawValue
    @AppStorage("fontSize") private var fontSize: Double = 16
    @AppStorage("themeColor") private var themeColor: String = ThemeColor.blue.rawValue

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

                    VStack(alignment: .leading, spacing: 12) {
                        Text("主题色")
                        HStack(spacing: 12) {
                            ForEach(ThemeColor.allCases, id: \.rawValue) { theme in
                                Circle()
                                    .fill(theme.color)
                                    .frame(width: 36, height: 36)
                                    .overlay(
                                        Circle()
                                            .stroke(Color.primary, lineWidth: themeColor == theme.rawValue ? 2 : 0)
                                            .padding(2)
                                    )
                                    .overlay(
                                        Image(systemName: "checkmark")
                                            .foregroundColor(.white)
                                            .font(.custom("PingFangSC-Semibold", size: 12))
                                            .opacity(themeColor == theme.rawValue ? 1 : 0)
                                    )
                                    .onTapGesture {
                                        themeColor = theme.rawValue
                                    }
                            }
                        }
                    }
                    .padding(.vertical, 4)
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
}

#Preview {
    SettingsView()
        .modelContainer(for: [Note.self, Tag.self], inMemory: true)
}
