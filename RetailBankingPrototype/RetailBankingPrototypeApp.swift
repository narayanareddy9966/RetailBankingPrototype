//
//  RetailBankingPrototypeApp.swift
//  RetailBankingPrototype
//
//  Created by Narayana Reddy on 17/12/26.
//

import SwiftUI

@main
struct RetailBankingPrototypeApp: App {
    @State private var appState = AppDependencies.makeState()

    var body: some Scene {
        WindowGroup {
            ContentView(appState: appState)
        }
    }
}
