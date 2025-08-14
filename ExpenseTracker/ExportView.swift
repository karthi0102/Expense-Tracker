import SwiftUI
import SwiftData

struct ExportView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Transaction.date) private var transactions: [Transaction]

    @State private var isShowingPinAlert = false
    @State private var pinInput: String = ""
    @State private var isShowingWrongPinAlert = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "doc.text.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(.gray)
                
                Text("Export or delete all your transaction data.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                
                if !transactions.isEmpty {
                    ShareLink(
                        item: generateCSVData(),
                        preview: SharePreview("TransactionExport.csv", icon: Image(systemName: "doc.text"))
                    ) {
                        Label("Export as CSV", systemImage: "square.and.arrow.up")
                    }
                    .buttonStyle(.borderedProminent)
                    .padding(.top)
                }
                
                Spacer()
                
                if !transactions.isEmpty {
                    Button("Delete All Transactions", role: .destructive) {
                        pinInput = ""
                        isShowingPinAlert = true
                    }
                    .buttonStyle(.bordered)
                }
            }
            .padding()
            .navigationTitle("Data Management")
            .alert("Enter PIN to Delete", isPresented: $isShowingPinAlert) {
                SecureField("PIN", text: $pinInput)
                    .keyboardType(.numberPad)
                
                Button("Cancel", role: .cancel) { pinInput = "" }
                
                Button("Export & Delete") {
                    if pinInput == "1203" {
                        exportThenDelete()
                    } else {
                        isShowingWrongPinAlert = true
                    }
                    pinInput = ""
                }
            }
            .alert("Incorrect PIN", isPresented: $isShowingWrongPinAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Leo is coming to get you")
            }
        }
    }
    
    private func exportThenDelete() {
        let csvData = generateCSVData()
        let temporaryDirectory = FileManager.default.temporaryDirectory
        let fileName = "Transaction-Backup-\(Date().timeIntervalSince1970).csv"
        let fileURL = temporaryDirectory.appendingPathComponent(fileName)
        
        do {
            try csvData.write(to: fileURL)
        } catch {
            print("Failed to save temporary CSV file: \(error)")
            return
        }

        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = windowScene.windows.first?.rootViewController else {
            return
        }

        let activityViewController = UIActivityViewController(activityItems: [fileURL], applicationActivities: nil)
        
        activityViewController.completionWithItemsHandler = { _, _, _, _ in
            deleteAllTransactions()
        }
        
        rootViewController.present(activityViewController, animated: true)
    }
    
    private func deleteAllTransactions() {
        do {
            try modelContext.delete(model: Transaction.self)
        } catch {
            print("Failed to delete all transactions: \(error.localizedDescription)")
        }
    }
    
    private func generateCSVData() -> Data {
        var csvString = "Date,Description,Amount,Type,Payment Method,Category\n"
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        for transaction in transactions {
            let dateString = dateFormatter.string(from: transaction.date)
            let descriptionString = "\"\(transaction.transactionDescription.replacingOccurrences(of: "\"", with: "\"\""))\""
            let amountString = String(transaction.amount)
            let typeString = transaction.flow.rawValue
            let methodString = transaction.method.rawValue
            let categoryString = transaction.category?.name ?? "Uncategorized"
            let row = [dateString, descriptionString, amountString, typeString, methodString, categoryString].joined(separator: ",")
            csvString.append(row + "\n")
        }
        
        return Data(csvString.utf8)
    }
}
