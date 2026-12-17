//
//  ContentView.swift
//  RetailBankingPrototype
//
//  Created by Narayana Reddy on 17/12/26.
//

import SwiftUI

struct ContentView: View {
    let appState: AppState

    var body: some View {
        Group {
            if let home = appState.homeViewModel, appState.session != nil {
                MainTabView(home: home, onLogout: appState.logout)
            } else {
                LoginScreen(appState: appState)
            }
        }
        .tint(.blue)
    }
}

private struct LoginScreen: View {
    @State private var viewModel: LoginViewModel

    init(appState: AppState) {
        _viewModel = State(initialValue: AppDependencies.makeLoginViewModel(state: appState))
    }

    var body: some View {
        LoginView(viewModel: viewModel)
    }
}
#if DEBUG
#Preview {
    ContentView(appState: PreviewDependencies.makeAppState())
}
#endif
