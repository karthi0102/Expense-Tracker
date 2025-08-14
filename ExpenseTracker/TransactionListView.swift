import SwiftUI
import SwiftData

struct TransactionListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Transaction.date, order: .reverse) private var allTransactions: [Transaction]
    
    // Query to fetch all the user-created categories from the database.
    @Query(sort: \Category.name) private var categories: [Category]
    
    @State private var isShowingAddSheet = false
    @State private var transactionToEdit: Transaction?
    
    @State private var selectedCategory: Category? = nil
    @State private var selectedMonth: Date? = Date.now.startOfMonth()

    private var filteredTransactions: [Transaction] {
        allTransactions.filter { transaction in
            let isCategoryMatch = (selectedCategory == nil || transaction.category == selectedCategory)
            let isMonthMatch = (selectedMonth == nil || transaction.date.startOfMonth() == selectedMonth)
            return isCategoryMatch && isMonthMatch
        }
    }
    
    private var groupedTransactions: [Date: [Transaction]] {
        Dictionary(grouping: filteredTransactions) { transaction in
            Calendar.current.startOfDay(for: transaction.date)
        }
    }
    
    private var sortedGroupedKeys: [Date] {
        groupedTransactions.keys.sorted(by: { $0 > $1 })
    }
    
    private var uniqueMonths: [Date] {
        let allMonths = Set(allTransactions.map { $0.date.startOfMonth() })
        return Array(allMonths).sorted(by: { $0 > $1 })
    }

    var body: some View {
        NavigationStack {
            listContent
                .navigationTitle("Transactions")
                .sheet(isPresented: $isShowingAddSheet) { AddTransactionView() }
                .sheet(item: $transactionToEdit) { transaction in
                    AddTransactionView(transactionToEdit: transaction)
                }
                .toolbar {
                    ToolbarItemGroup(placement: .navigationBarTrailing) {
                        categoryFilterMenu()
                        monthFilterMenu()
                        Button { isShowingAddSheet = true } label: { Image(systemName: "plus") }
                    }
                }
        }
    }
    
    private var listContent: some View {
        List {
            ForEach(sortedGroupedKeys, id: \.self) { date in
                Section {
                    ForEach(groupedTransactions[date]!) { transaction in
                        TransactionRow(transaction: transaction)
                            .swipeActions(edge: .leading, allowsFullSwipe: false) {
                                Button {
                                    transactionToEdit = transaction
                                } label: {
                                    Label("Edit", systemImage: "pencil")
                                }
                                .tint(.blue)
                            }
                    }
                    .onDelete { indexSet in
                        deleteTransaction(for: date, at: indexSet)
                    }
                } header: {
                    Text(date.formatted(date: .abbreviated, time: .omitted))
                }
            }
        }
        .listStyle(.insetGrouped)
        .overlay {
            if filteredTransactions.isEmpty {
                ContentUnavailableView("No Transactions Found", systemImage: "magnifyingglass")
            }
        }
    }
    
    @ViewBuilder
    private func categoryFilterMenu() -> some View {
        Menu {
            Button("All Categories") { selectedCategory = nil }
            
            ForEach(categories) { category in
                Button(category.name) {
                    selectedCategory = category
                }
            }
        } label: {
            Image(systemName: selectedCategory == nil ? "line.3.horizontal.decrease.circle" : "line.3.horizontal.decrease.circle.fill")
        }
    }
    
    @ViewBuilder
    private func monthFilterMenu() -> some View {
        Menu {
            Button("All Months") { selectedMonth = nil }
            ForEach(uniqueMonths, id: \.self) { month in
                Button(month.monthYearString()) { selectedMonth = month }
            }
        } label: {
            Image(systemName: selectedMonth == nil ? "calendar" : "calendar.badge.clock")
        }
    }

    private func deleteTransaction(for date: Date, at offsets: IndexSet) {
        if let transactionsForDate = groupedTransactions[date] {
            offsets.map { transactionsForDate[$0] }.forEach(modelContext.delete)
        }
    }
}

struct TransactionRow: View {
    let transaction: Transaction
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: transaction.category?.iconName ?? "questionmark.circle.fill")
                .font(.title3)
                .frame(width: 40, height: 40)
                .background(Color.gray.opacity(0.2))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.transactionDescription)
                    .fontWeight(.semibold)
                Text(transaction.category?.name ?? "Uncategorized")
                    .font(.nothingFont(size: 12))
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(transaction.amount, format: .currency(code: "INR"))
                    .foregroundStyle(transaction.flow.color)
                    .fontWeight(.medium)
                Text(transaction.method.rawValue)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
