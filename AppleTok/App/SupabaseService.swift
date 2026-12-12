import Foundation
import Supabase
import SwiftUI

enum AppleTokBackend {
    static let client = SupabaseClient(
        supabaseURL: URL(string: "https://iozvsdfwpfegkshbybzt.supabase.co")!,
        supabaseKey: "sb_publishable_w7TfWJs-_IE-vmK6oRYG6g_7cDYTjXt"
    )
}

@MainActor
final class AuthManager: ObservableObject {
    @Published private(set) var isAuthenticated = false
    @Published var message: String?
    @Published var isLoading = false

    func restoreSession() async {
        do {
            _ = try await AppleTokBackend.client.auth.session
            isAuthenticated = true
        } catch {
            isAuthenticated = false
        }
    }

    func signIn(email: String, password: String) async {
        isLoading = true
        message = nil
        defer { isLoading = false }
        do {
            try await AppleTokBackend.client.auth.signIn(email: email, password: password)
            isAuthenticated = true
        } catch {
            message = "Не удалось войти: \(error.localizedDescription)"
        }
    }

    func signUp(email: String, password: String) async {
        isLoading = true
        message = nil
        defer { isLoading = false }
        do {
            let response = try await AppleTokBackend.client.auth.signUp(email: email, password: password)
            if response.session != nil {
                isAuthenticated = true
                message = "Аккаунт создан."
            } else {
                message = "Аккаунт создан. Проверь почту и подтверди адрес, затем войди."
            }
        } catch {
            message = "Не удалось создать аккаунт: \(error.localizedDescription)"
        }
    }

    func signOut() async {
        do {
            try await AppleTokBackend.client.auth.signOut()
        } catch {
            message = "Ошибка выхода: \(error.localizedDescription)"
        }
        isAuthenticated = false
    }
}
