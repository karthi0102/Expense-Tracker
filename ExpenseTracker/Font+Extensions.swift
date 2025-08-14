//
//  Font+Extensions.swift
//  ExpenseTracker
//
//  Created by Karthikeyan Rajendran on 14/08/25.
//


import SwiftUI

// This makes using your custom font easy and safe.
extension Font {
    static func nothingFont(size: CGFloat) -> Font {
        // Use the PostScript name of the font here
        return .custom("Regular", size: size)
    }
}
