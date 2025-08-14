import Foundation
import SwiftUI
import SwiftData

// Defines the new, more detailed structure of a single transaction.
@Model
final class Transaction {
    @Attribute(.unique) var id: UUID
    var transactionDescription: String
    var amount: Double
    var date: Date
    var flow: TransactionFlow // Replaces the old 'type' for Income/Expense
    var method: PaymentMethod
    var category: Category?
    
    init(description: String, amount: Double, date: Date, flow: TransactionFlow, method: PaymentMethod, category: Category?) {
        self.id = UUID()
        self.transactionDescription = description
        self.amount = amount
        self.date = date
        self.flow = flow
        self.method = method
        self.category = category
    }
}

enum TransactionFlow: String, Codable, CaseIterable {
    case income = "Income"
    case expense = "Expense"
    case savings = "Savings"
    
    var color: Color {
        switch self {
        case .income:
            return .green
        case .expense:
            return .red
        case .savings:
            return .blue
        }
    }
}

// Enum for the payment method.
enum PaymentMethod: String, Codable, CaseIterable {
    case creditCard = "Credit Card"
    case creditUPI = "Credit UPI"
    case debitUPI = "Debit UPI"
    case debitCard = "Debit Card"
    case cash = "Cash"
}
