//
//  ContentView.swift
//  5x5-ios
//
//  Created by HK on 03/04/26.
//

import SwiftUI

struct ContentView: View {
    @State private var selectedTab: AppTab = .dashboard

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView {
                selectedTab = .workout
            }
            .tabItem {
                Label("Dashboard", systemImage: "house")
            }
            .tag(AppTab.dashboard)

            WorkoutView()
                .tabItem {
                    Label("Workout", systemImage: "dumbbell")
                }
                .tag(AppTab.workout)

            HistoryView()
                .tabItem {
                    Label("History", systemImage: "clock.arrow.circlepath")
                }
                .tag(AppTab.history)

            ProgressView()
                .tabItem {
                    Label("Progress", systemImage: "chart.bar")
                }
                .tag(AppTab.progress)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
                .tag(AppTab.settings)
        }
    }
}

private enum AppTab {
    case dashboard
    case workout
    case history
    case progress
    case settings
}

#Preview {
    ContentView()
}
