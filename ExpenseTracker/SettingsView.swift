import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var categories: [Category]
    
    var body: some View {
        NavigationStack {
            List {
                NavigationLink("Manage Categories") {
                    CategoryManagementView()
                }
            }
            .navigationTitle("Settings")
            // This will run the check when the Settings tab first appears.
            .onAppear(perform: addDefaultCategories)
        
        }
    }
    
    // This function adds a default set of categories ONLY if none exist yet.
    private func addDefaultCategories() {
        if categories.isEmpty {
            let defaultCategories = [
                Category(name: "Subscription", iconName: "repeat.circle.fill"),
                Category(name: "Home Spends", iconName: "house.fill"),
                Category(name: "LifeStyle", iconName: "tshirt.fill"),
                Category(name: "Entertainment", iconName: "film.fill"),
                Category(name: "Transport", iconName: "tram.fill"),
                Category(name: "Study", iconName: "book.fill"),
                Category(name: "Food", iconName: "fork.knife"),
                Category(name: "Snacks", iconName: "cup.and.saucer.fill"),
                Category(name: "Travel", iconName: "airplane"),
                Category(name: "Other", iconName: "questionmark.circle.fill")
            ]
            
            for category in defaultCategories {
                modelContext.insert(category)
            }
        }
    }
}
