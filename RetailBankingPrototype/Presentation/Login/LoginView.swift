//
//  LoginView.swift
//  RetailBankingPrototype
//
//  Created by Narayana Reddy on 17/12/26.
//

import SwiftUI

struct LoginView: View {
    @Bindable var viewModel: LoginViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 12) {
                        Image(systemName: "building.classical.columns.fill")
                            .font(.largeTitle)
                            .foregroundStyle(.blue)
                            .accessibilityHidden(true)
                        Text("Banking").font(.largeTitle.bold())
                        Text("Welcome back. Sign in to see your accounts.")
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 36)

                    VStack(alignment: .leading, spacing: 16) {
                        TextField("Username", text: $viewModel.username)
                            .textContentType(.username)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .accessibilityLabel("Username")
                        Divider()
                        SecureField("Password", text: $viewModel.password)
                            .textContentType(.password)
                            .submitLabel(.go)
                            .onSubmit { Task { await viewModel.login() } }
                            .accessibilityLabel("Password")
                    }
                    .padding()
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))

                    if let error = viewModel.error {
                        Label { Text(error) } icon: { Image(systemName: "exclamationmark.circle") }
                            .foregroundStyle(.red)
                            .accessibilityElement(children: .combine)
                    }

                    Button {
                        Task { await viewModel.login() }
                    } label: {
                        HStack {
                            Spacer()
                            if viewModel.isLoading { ProgressView() } else { Text("Log in").bold() }
                            Spacer()
                        }
                        .padding(.vertical, 8)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(viewModel.isLoading)
                }
                .padding(24)
                .frame(maxWidth: 520)
                .frame(maxWidth: .infinity)
            }
            .navigationTitle("")
        }
    }
}

#if DEBUG
#Preview {
    LoginView(viewModel: PreviewDependencies.makeLoginViewModel())
}
#endif
