//
//  MainTabView.swift
//  RetailBankingPrototype
//
//  Created by Narayana Reddy on 17/12/26.
//

import SwiftUI

import SwiftUI

struct MainTabView: View {
    let home: HomeViewModel
    let onLogout: () -> Void

    var body: some View {
        TabView {
            Tab("Home", systemImage: "house") {
                NavigationStack { HomeView(viewModel: home) }
            }
            Tab("Payments", systemImage: "arrow.left.arrow.right") {
                NavigationStack { PaymentsView() }
            }
            Tab("Cards", systemImage: "creditcard") {
                NavigationStack { CardsView() }
            }
            Tab("Profile", systemImage: "person.crop.circle") {
                NavigationStack { ProfileView(viewModel: home, onLogout: onLogout) }
            }
        }
        .task { await home.loadIfNeeded() }
    }
}


#if DEBUG
#Preview {
    MainTabView(home: PreviewDependencies.makeHomeViewModel(), onLogout: {})
}
#endif
