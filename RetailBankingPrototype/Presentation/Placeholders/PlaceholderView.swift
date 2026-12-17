//
//  PlaceholderView.swift
//  RetailBankingPrototype
//
//  Created by Narayana Reddy on 17/12/26.
//

import SwiftUI

struct PaymentsView: View {
    var body: some View {
        ContentUnavailableView("Payments", systemImage: "arrow.left.arrow.right",
                               description: Text("Payments will appear here."))
            .navigationTitle("Payments")
    }
}

struct CardsView: View {
    var body: some View {
        ContentUnavailableView("Cards", systemImage: "creditcard",
                               description: Text("Your cards will appear here."))
            .navigationTitle("Cards")
    }
}
