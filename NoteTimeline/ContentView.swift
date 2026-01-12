//
//  ContentView.swift
//  NoteTimeline
//
//  Created by sam on 2026/1/12.
//

import SwiftUI
import SwiftData

enum Tab {
    case timeline
    case settings
}

struct ContentView: View {
    @AppStorage("appearanceMode") private var appearanceMode: String = AppearanceMode.system.rawValue
    @AppStorage("themeColor") private var themeColor: String = ThemeColor.blue.rawValue

    @State private var selectedTab: Tab = .timeline
    @State private var showComposeSheet = false
    @State private var isShowingDetail = false

    private var colorScheme: ColorScheme? {
        AppearanceMode(rawValue: appearanceMode)?.colorScheme
    }

    private var tintColor: Color {
        ThemeColor(rawValue: themeColor)?.color ?? .blue
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            // 内容区域
            Group {
                switch selectedTab {
                case .timeline:
                    TimelineView(isShowingDetail: $isShowingDetail)
                case .settings:
                    SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.bottom, isShowingDetail ? 0 : 60)

            // 自定义 TabBar
            if !isShowingDetail {
                customTabBar
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.25), value: isShowingDetail)
        .tint(tintColor)
        .preferredColorScheme(colorScheme)
        .sheet(isPresented: $showComposeSheet) {
            ComposeSheet()
        }
    }

    private var customTabBar: some View {
        ZStack(alignment: .top) {
            // 底层：Tab 按钮和背景
            HStack {
                tabButton(tab: .timeline, icon: "clock", selectedIcon: "clock.fill", title: "时间线")
                Spacer()
                Spacer().frame(width: 56)
                Spacer()
                tabButton(tab: .settings, icon: "gearshape", selectedIcon: "gearshape.fill", title: "设置")
            }
            .padding(.horizontal, 32)
            .padding(.top, 12)
            .padding(.bottom, 8)
            .background(
                Color(.systemBackground)
                    .ignoresSafeArea(edges: .bottom)
            )
            .overlay(alignment: .top) {
                Divider()
            }

            // 顶层：添加按钮（盖住分隔线）
            addButton
        }
    }

    private func tabButton(tab: Tab, icon: String, selectedIcon: String, title: String) -> some View {
        let isSelected = selectedTab == tab
        return Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedTab = tab
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: isSelected ? selectedIcon : icon)
                    .font(.system(size: 24))
                Text(title)
                    .font(.custom("PingFangSC-Regular", size: 10))
            }
            .foregroundColor(isSelected ? tintColor : .secondary)
            .frame(width: 60)
        }
        .buttonStyle(.plain)
    }

    private var addButton: some View {
        Button {
            showComposeSheet = true
        } label: {
            Image(systemName: "plus")
                .font(.system(size: 24, weight: .medium))
                .foregroundColor(.white)
                .frame(width: 56, height: 56)
                .background(tintColor)
                .clipShape(Circle())
                .shadow(color: tintColor.opacity(0.3), radius: 8, x: 0, y: 4)
        }
        .offset(y: -28)
        .buttonStyle(.plain)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Note.self, Tag.self], inMemory: true)
}
