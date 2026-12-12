import Foundation
import Supabase
import SwiftUI

enum AppleTokBackend {
    static let client = SupabaseClient(
        supabaseURL: URL(string: "https://iozvsdfwpfegkshbybzt.supabase.co")!,
        supabaseKey: "sb_publishable_w7TfWJs-_IE-vmK6oRYG6g_7cDYTjXt"
    )
}

struct AppleTokVideo: Identifiable {
    let id: UUID
    let userID: UUID
    let caption: String
    let videoURL: URL

    var author: String { "@\(userID.uuidString.prefix(8).lowercased())" }
}

private struct VideoRow: Decodable {
    let id: UUID
    let userID: UUID
    let storagePath: String
    let caption: String

    enum CodingKeys: String, CodingKey {
        case id, caption
        case userID = "user_id"
        case storagePath = "storage_path"
    }
}

private struct NewVideoRow: Encodable {
    let userID: UUID
    let storagePath: String
    let caption: String
    let status: String

    enum CodingKeys: String, CodingKey {
        case caption, status
        case userID = "user_id"
        case storagePath = "storage_path"
    }
}

enum AppleTokVideoService {
    static let bucket = "appletok-videos"
    static let maximumFileSize: Int64 = 50 * 1024 * 1024

    static func publish(fileURL: URL, caption: String) async throws {
        let session = try await AppleTokBackend.client.auth.session
        let values = try fileURL.resourceValues(forKeys: [.fileSizeKey])
        let fileSize = Int64(values.fileSize ?? 0)
        guard fileSize > 0 else {
            throw AppleTokVideoError.emptyFile
        }
        guard fileSize <= maximumFileSize else {
            throw AppleTokVideoError.fileTooLarge
        }

        let fileName = UUID().uuidString + ".mov"
        let path = "\(session.user.id.uuidString.lowercased())/\(fileName)"
        let fileData = try Data(contentsOf: fileURL)

        _ = try await AppleTokBackend.client.storage
            .from(bucket)
            .upload(
                path: path,
                file: fileData,
                options: FileOptions(contentType: "video/quicktime", upsert: false)
            )

        do {
            try await AppleTokBackend.client
                .from("videos")
                .insert(NewVideoRow(
                    userID: session.user.id,
                    storagePath: path,
                    caption: caption,
                    status: "published"
                ))
                .execute()
        } catch {
            // If the database insert fails, remove the uploaded object to avoid an orphaned file.
            try? await AppleTokBackend.client.storage.from(bucket).remove(paths: [path])
            throw error
        }
    }

    static func fetchPublished() async throws -> [AppleTokVideo] {
        let rows: [VideoRow] = try await AppleTokBackend.client
            .from("videos")
            .select("id,user_id,storage_path,caption")
            .eq("status", value: "published")
            .order("created_at", ascending: false)
            .execute()
            .value

        var videos: [AppleTokVideo] = []
        for row in rows {
            let signedURL = try await AppleTokBackend.client.storage
                .from(bucket)
                .createSignedURL(path: row.storagePath, expiresIn: 3600)
            videos.append(AppleTokVideo(
                id: row.id,
                userID: row.userID,
                caption: row.caption,
                videoURL: signedURL
            ))
        }
        return videos
    }
}

enum AppleTokVideoError: LocalizedError {
    case emptyFile
    case fileTooLarge

    var errorDescription: String? {
        switch self {
        case .emptyFile:
            return "Не удалось определить размер видео. Выбери другой файл."
        case .fileTooLarge:
            return "Видео больше 50 МБ. Пока Supabase разрешает загружать файлы только до 50 МБ."
        }
    }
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
