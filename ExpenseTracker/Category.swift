//
//  Category.swift
//  ExpenseTracker
//
//  Created by Karthikeyan Rajendran on 14/08/25.
//


import Foundation
import SwiftData

@Model
final class Category {
    @Attribute(.unique) var name: String
    var iconName: String
    
    // This tells SwiftData that a Category can have many transactions.
    // The .cascade option means if you delete a category, all its transactions will also be deleted.
    @Relationship(deleteRule: .cascade) var transactions: [Transaction]?
    
    init(name: String, iconName: String) {
        self.name = name
        self.iconName = iconName
    }
}