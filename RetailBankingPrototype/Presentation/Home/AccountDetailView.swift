//
//  AccountDetailView.swift
//  RetailBankingPrototype
//
//  Created by Narayana Reddy on 17/12/26.
//

import SwiftUI

struct AccountDetailView: View {
    let account: BankAccount

    var body: some View {
        List {
            Section("Account summary") {
                LabeledContent("Account", value: account.name)
                LabeledContent("Number", value: account.maskedNumber)
                LabeledContent("Balance") {
                    Text(account.balance, format: .currency(code: "GBP"))
                }
            }
        }
        .navigationTitle(account.name)
    }
}
