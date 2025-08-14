import SwiftUI
import SwiftData

struct AddTransactionView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    // NEW: This query fetches all the categories you've created.
    @Query(sort: \Category.name) private var categories: [Category]
    
    var transactionToEdit: Transaction?
    
    @State private var description: String = ""
    @State private var amount: String = ""
    @State private var flow: TransactionFlow = .expense
    @State private var method: PaymentMethod = .debitCard
    
    // MODIFIED: The category state is now an optional Category.
    @State private var category: Category? = nil
    
    @State private var date: Date = .now
    
    private var viewTitle: String {
        transactionToEdit == nil ? "New Transaction" : "Edit Transaction"
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Details") {
                    TextField("Description", text: $description)
                    TextField("Amount", text: $amount).keyboardType(.decimalPad)
                    DatePicker("Date", selection: $date, in: ...Date.now, displayedComponents: .date)                }
                
                Section("Categorization") {
                    Picker("Type", selection: $flow) { ForEach(TransactionFlow.allCases, id: \.self) { Text($0.rawValue).tag($0) } }
                    Picker("Payment Method", selection: $method) { ForEach(PaymentMethod.allCases, id: \.self) { Text($0.rawValue).tag($0) } }
                    
                    // MODIFIED: The Picker now uses the fetched categories.
                    Picker("Category", selection: $category) {
                        Text("None").tag(nil as Category?) // Option for no category
                        ForEach(categories) { cat in
                            Text(cat.name).tag(cat as Category?)
                        }
                    }
                }
            }
            .navigationTitle(viewTitle)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save", action: saveTransaction).disabled(isSaveDisabled) }
            }
        }
        .onAppear(perform: loadTransactionData)
    }
    
    private func loadTransactionData() {
        if let transaction = transactionToEdit {
            description = transaction.transactionDescription
            amount = String(transaction.amount)
            flow = transaction.flow
            method = transaction.method
            category = transaction.category // This now works correctly
            date = transaction.date
        }
    }
    
    private func saveTransaction() {
        guard let amountValue = Double(amount) else { return }
        
        if let transaction = transactionToEdit {
            transaction.transactionDescription = description
            transaction.amount = amountValue
            transaction.date = date
            transaction.flow = flow
            transaction.method = method
            transaction.category = category // This now works correctly
        } else {
            let newTransaction = Transaction(description: description, amount: amountValue, date: date, flow: flow, method: method, category: category)
            modelContext.insert(newTransaction)
        }
        
        dismiss()
    }
    
    private var isSaveDisabled: Bool {
        return description.isEmpty || Double(amount) == nil
    }
}
