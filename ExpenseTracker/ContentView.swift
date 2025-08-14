//
//  ContentView 2.swift
//  ExpenseTracker
//
//  Created by Karthikeyan Rajendran on 14/08/25.
//


import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            // Tab 1: List of all transactions
            TransactionListView()
                .tabItem {
                    Label("Transactions", systemImage: "list.dash")
                }
            
            // Tab 2: Monthly chart view
            MonthlyChartView()
                .tabItem {
                    Label("Chart", systemImage: "chart.bar.xaxis")
                }
            
            // Tab 3: Export functionality
            ExportView()
                .tabItem {
                    Label("Export", systemImage: "square.and.arrow.up")
                }
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
        }
        // Using .preferredColorScheme(.dark) forces dark mode for demonstration.
        // Remove this line to allow the app to adapt to the system setting.
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
        // This is crucial for the preview to work with SwiftData
        .modelContainer(for: Transaction.self, inMemory: true)
}
