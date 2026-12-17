//
//  HomeView.swift
//  RetailBankingPrototype
//
//  Created by Narayana Reddy on 17/12/26.
//

import SwiftUI

struct HomeView: View {
    let viewModel: HomeViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                if let customer = viewModel.customer {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Welcome, \(customer.name)").font(.title2.bold())
                        Text("@\(customer.username)").font(.subheadline)
                        Text(customer.email).font(.subheadline)
                    }
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                if viewModel.isLoading && viewModel.customer == nil {
                    ProgressView("Loading your accounts")
                        .frame(maxWidth: .infinity)
                        .padding(.top, 48)
                } else if viewModel.hasError && viewModel.customer == nil {
                    errorContent
                } else {
                    if viewModel.hasError { errorContent }
                    Text("Your accounts").font(.headline)
                    ForEach(viewModel.accounts) { account in
                        NavigationLink {
                            AccountDetailView(account: account)
                        } label: {
                            AccountRow(account: account)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Home")
        .refreshable { await viewModel.refresh() }
    }

    private var errorContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("We couldn’t load your details. Please try again.", systemImage: "exclamationmark.triangle")
            Button("Retry") { Task { await viewModel.refresh() } }
                .buttonStyle(.bordered)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct AccountRow: View {
    let account: BankAccount

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: account.id == "credit" ? "creditcard.fill" : "building.classical.columns.fill")
                .foregroundStyle(.blue)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 6) {
                Text(account.name).font(.headline)
                Text(account.maskedNumber).font(.subheadline).foregroundStyle(.secondary)
                Text(account.balance, format: .currency(code: "GBP"))
                    .font(.title3.bold())
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").foregroundStyle(.secondary).accessibilityHidden(true)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .combine)
    }
}
