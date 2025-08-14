import SwiftUI
import SwiftData

struct CategoryManagementView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Category.name) private var categories: [Category]
    
    // State to control the presentation of the Add/Edit sheet.
    @State private var isShowingAddEditSheet = false
    @State private var categoryToEdit: Category? = nil
    
    var body: some View {
        List {
            ForEach(categories) { category in
                HStack {
                    Image(systemName: category.iconName)
                        .font(.title3)
                        .frame(width: 40)
                    Text(category.name)
                }
                // Tap a row to edit the category.
                .onTapGesture {
                    categoryToEdit = category
                    isShowingAddEditSheet = true
                }
            }
            .onDelete(perform: deleteCategory)
        }
        .navigationTitle("Categories")
        .toolbar {
            // Tap the '+' button to add a new category.
            Button {
                categoryToEdit = nil // Make sure we are in "add" mode
                isShowingAddEditSheet = true
            } label: {
                Image(systemName: "plus")
            }
        }
        // This one sheet handles both adding and editing.
        .sheet(isPresented: $isShowingAddEditSheet) {
            AddEditCategoryViewSheet(categoryToEdit: categoryToEdit)
        }
    }
    
    private func deleteCategory(at offsets: IndexSet) {
        for offset in offsets {
            let category = categories[offset]
            modelContext.delete(category)
        }
    }
}


// We create a helper view to handle the saving logic.
// This is a cleaner way to manage SwiftData contexts in sheets.
struct AddEditCategoryViewSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    var categoryToEdit: Category?
    
    @State private var name: String = ""
    @State private var selectedIcon: String = "questionmark.circle.fill"
    
    private let columns: [GridItem] = Array(repeating: .init(.flexible()), count: 5)
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Category Name") {
                    TextField("e.g., Shopping", text: $name)
                }
                
                Section("Select Icon") {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 15) {
                            ForEach(availableIcons, id: \.self) { iconName in
                                Button {
                                    selectedIcon = iconName
                                } label: {
                                    Image(systemName: iconName)
                                        .font(.title2)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 50)
                                        .background(selectedIcon == iconName ? Color.blue.opacity(0.4) : Color.gray.opacity(0.2))
                                        .clipShape(RoundedRectangle(cornerRadius: 10))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.top)
                    }
                    .frame(maxHeight: .infinity)
                }
            }
            .navigationTitle(categoryToEdit == nil ? "New Category" : "Edit Category")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: saveCategory).disabled(name.isEmpty)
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
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        guard !trimmedName.isEmpty else { return }
        
        if let category = categoryToEdit {
            // Edit existing category
            category.name = trimmedName
            category.iconName = selectedIcon
        } else {
            // Create new category
            let newCategory = Category(name: trimmedName, iconName: selectedIcon)
            modelContext.insert(newCategory)
        }
        
        dismiss()
    }
}
