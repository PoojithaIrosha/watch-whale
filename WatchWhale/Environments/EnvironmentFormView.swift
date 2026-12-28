//
//  EnvironmentFormView.swift
//  WatchWhale
//
//  Created by Poojitha Irosha on 2026-12-27.
//

import DockerKit
import SwiftUI
import UniformTypeIdentifiers

struct EnvironmentFormView: View {
    let store: EnvironmentStore
    let existing: SavedEnvironment?
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var address = ""
    @State private var token = ""
    @State private var errorMessage: String?
    @State private var certificate: Data?
    @State private var isImporting = false
    
    @State private var isTesting = false
    @State private var containerCount: Int?
    @State private var savedToken = ""
    
    init(store: EnvironmentStore, existing: SavedEnvironment? = nil) {
        self.store = store
        self.existing = existing
        
        _name = State(initialValue: existing?.name ?? "")
        _address = State(initialValue: existing?.url.absoluteString ?? "")
        _certificate = State(initialValue: existing?.certificate)
        
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name", text: $name)
                    TextField("Address", text: $address)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                } footer: {
                    Text(addressHint)
                }

                Section {
                    SecureField("Token", text: $token)
                }
                
                if kind == .local {
                    Section {
                        Button(certificate == nil ? "Import Certificate" : "Replace Certificate") {
                            isImporting = true
                        }
                        
                        if certificate != nil {
                            Label("Certificate added", systemImage: "checkmark.seal.fill")
                                .foregroundStyle(.green)
                        }
                    } footer: {
                        Text("Choose the local-ca file from your Mac's gateway.")
                    }
                }
                
                Section {
                    Button { Task { await test() } } label: {
                        HStack {
                            Text("Test Connection")
                            Spacer()
                            if isTesting { ProgressView() }
                        }
                    }
                    .disabled(!canTest)

                    if let containerCount {
                        Label("Connected, \(containerCount) containers", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                    }
                }

                if let errorMessage {
                    Text(errorMessage).foregroundStyle(.red)
                }
            }
            .disabled(isTesting)
            .task {
                loadToken()
            }
            .navigationTitle(existing == nil ? "New Environment" : "Edit Environment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(!canSave)
                }
            }
            .onChange(of: address) { containerCount = nil }
            .onChange(of: token) { containerCount = nil }
            .onChange(of: certificate) { containerCount = nil }
            .fileImporter(
                isPresented: $isImporting,
                allowedContentTypes: [.x509Certificate, .data]
            ) { result in
                importCertificate(result)
            }
        }
    }

    private var addressHint: String {
        if address.isEmpty {
            return "For example, my-mac.local or example.com"
        }

        do {
            let url = try EnvironmentAddress.url(from: address)
            switch EnvironmentKind(url: url) {
            case .local:
                return "Local: a Mac on your network"
            case .remote:
                return "Remote: a server on the internet"
            }
        } catch {
            return error.localizedDescription
        }
    }

    private var kind: EnvironmentKind? {
        guard let url = try? EnvironmentAddress.url(from: address) else {
            return nil
        }
        return EnvironmentKind(url: url)

    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var trimmedToken: String {
        token.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var canTest: Bool {
        !trimmedToken.isEmpty
            && kind != nil
            && (kind != .local || certificate != nil)
    }

    private var canSave: Bool {
        !trimmedName.isEmpty && (containerCount != nil || connectionUnchanged)
    }
    
    private var connectionUnchanged: Bool {
        guard let existing else { return false }
        return (try? EnvironmentAddress.url(from: address)) == existing.url
            && certificate == existing.certificate
            && trimmedToken == savedToken
            && !savedToken.isEmpty
    }
    
    private func importCertificate(_ result: Result<URL, Error>) {
        do {
            let file = try result.get()
            let hasAccess = file.startAccessingSecurityScopedResource()
            defer {
                if hasAccess { file.stopAccessingSecurityScopedResource() }
            }
            certificate = try CertificateFile.der(from: Data(contentsOf: file))
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    private func makeEnvironment() throws -> SavedEnvironment {
        SavedEnvironment(
            id: existing?.id ?? UUID(),
            name: trimmedName,
            url: try EnvironmentAddress.url(from: address),
            certificate: kind == .local ? certificate : nil
        )
    }
    
    private func test() async {
        isTesting = true
        errorMessage = nil
        containerCount = nil
        defer { isTesting = false }

        do {
            let connection = try makeEnvironment().connection(token: trimmedToken)
            let client = DockerClient(environment: connection)
            containerCount = try await client.containers().count
        } catch {
            errorMessage = ConnectionMessage.text(for: error)
        }
    }

    private func save() {
        do {
            let environment = try makeEnvironment()
            try store.save(environment, token: trimmedToken)
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    private func loadToken() {
        guard let existing else { return }
        do {
            savedToken = try store.token(for: existing) ?? ""
            token = savedToken
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
