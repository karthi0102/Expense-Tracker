//
//  AddEditCategoryView.swift
//  ExpenseTracker
//
//  Created by Karthikeyan Rajendran on 14/08/25.
//


import SwiftUI
import SwiftData

struct AddEditCategoryView: View {
    @Environment(\.dismiss) private var dismiss
    
    // This property will hold the category if we are editing.
    // If we are adding, it will be nil.
    var categoryToEdit: Category?
    
    @State private var name: String = ""
    @State private var selectedIcon: String = "questionmark.circle.fill"
    
    // Set up a grid with flexible columns for the icons.
    private let columns: [GridItem] = Array(repeating: .init(.flexible()), count: 5)
    
    var body: some View {
        NavigationStack {
            VStack {
                Form {
                    Section("Category Name") {
                        TextField("e.g., Shopping", text: $name)
                    }
                    
                    Section("Select Icon") {
                        ScrollView {
                            LazyVGrid(columns: columns) {
                                ForEach(availableIcons, id: \.self) { iconName in
                                    Button {
                                        selectedIcon = iconName
                                    } label: {
                                        Image(systemName: iconName)
                                            .font(.title)
                                            .frame(width: 50, height: 50)
                                            .background(selectedIcon == iconName ? Color.blue.opacity(0.4) : Color.gray.opacity(0.2))
                                            .clipShape(RoundedRectangle(cornerRadius: 10))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .frame(maxHeight: 300)
                    }
                }
            }
            .navigationTitle(categoryToEdit == nil ? "New Category" : "Edit Category")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: saveCategory)
                }
            }
            .onAppear(perform: loadCategoryData)
        }
    }
    
    private func loadCategoryData() {
        if let category = categoryToEdit {
            name = category.name
            selectedIcon = category.iconName
        }
    }
    
    private func saveCategory() {
        // This function would be where you save to SwiftData.
        // It requires passing the modelContext in.
        // For now, we'll implement this in the next step.
        dismiss()
    }
}