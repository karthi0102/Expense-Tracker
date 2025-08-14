//
//  Date+Extension.swift
//  ExpenseTracker
//
//  Created by Karthikeyan Rajendran on 14/08/25.
//


import Foundation

// This extension is now accessible to the entire app.
extension Date {
    func startOfMonth() -> Date {
        let components = Calendar.current.dateComponents([.year, .month], from: self)
        return Calendar.current.date(from: components) ?? self
    }
    
    func monthYearString() -> String {
        self.formatted(.dateTime.month(.wide).year())
    }
}
