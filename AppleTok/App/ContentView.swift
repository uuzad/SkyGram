import SwiftUI
import AVKit
import PhotosUI
import UniformTypeIdentifiers

private struct PickedVideoFile: Transferable {
    let url: URL

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(importedContentType: .movie) { received in
            let manager = FileManager.default
            let documents = manager.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let folder = documents.appendingPathComponent("AppleTokVideos", isDirectory: true)
            try manager.createDirectory(at: folder, withIntermediateDirectories: true)
            let destination = folder.appendingPathComponent(UUID().uuidString + ".mov")
            try manager.copyItem(at: received.file, to: destination)
            return PickedVideoFile(url: destination)
        }
    }
}

private enum AppTab: Hashable {
    case home, search, create, inbox, profile
}

private enum AppDesign: String, CaseIterable, Identifiable {
    case tiktok = "TikTok"
    case apple = "Apple"
    case midnight = "Midnight"
    case ocean = "Ocean"
    case violet = "Violet"
    case sunset = "Sunset"
    case forest = "Forest"
    case rose = "Rose"

    var id: String { rawValue }

    var accent: Color {
        switch self {
        case .tiktok: return Color(red: 0.96, green: 0.16, blue: 0.42)
        case .apple: return Color(red: 0.20, green: 0.48, blue: 0.95)
        case .midnight: return Color(red: 0.48, green: 0.43, blue: 0.98)
        case .ocean: return Color(red: 0.00, green: 0.62, blue: 0.78)
        case .violet: return Color(red: 0.62, green: 0.32, blue: 0.90)
        case .sunset: return Color(red: 1.00, green: 0.42, blue: 0.20)
        case .forest: return Color(red: 0.12, green: 0.62, blue: 0.39)
        case .rose: return Color(red: 0.88, green: 0.32, blue: 0.55)
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .midnight: return .dark
        default: return nil
        }
    }

    var subtitle: String {
        switch self {
        case .tiktok: return "Яркий розово-бирюзовый стиль"
        case .apple: return "Минималистичный стиль Apple"
        case .midnight: return "Тёмный интерфейс с фиолетовым"
        case .ocean: return "Спокойные морские оттенки"
        case .violet: return "Насыщенный фиолетовый"
        case .sunset: return "Тёплые оттенки заката"
        case .forest: return "Природный зелёный"
        case .rose: return "Мягкий розовый"
        }
    }
}

struct ContentView: View {
    @AppStorage("appleTokDesign") private var designName = AppDesign.tiktok.rawValue
    @State private var selectedTab: AppTab = .home

    private var design: AppDesign {
        AppDesign(rawValue: designName) ?? .tiktok
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack { HomeView() }
                .tabItem { Label("Главная", systemImage: "house.fill") }
                .tag(AppTab.home)

            NavigationStack { SearchView() }
                .tabItem { Label("Поиск", systemImage: "magnifyingglass") }
                .tag(AppTab.search)

            NavigationStack { CreateView() }
                .tabItem { Label("Создать", systemImage: "plus.app") }
                .tag(AppTab.create)

            NavigationStack { InboxView() }
                .tabItem { Label("Входящие", systemImage: "tray") }
                .tag(AppTab.inbox)

            NavigationStack { ProfileView() }
                .tabItem { Label("Профиль", systemImage: "person.crop.circle") }
                .tag(AppTab.profile)
        }
        .tint(design.accent)
        .preferredColorScheme(design.colorScheme)
    }
}

private struct DemoVideo: Identifiable {
    let id: Int
    let author: String
    let caption: String
    let music: String
    let likes: String
    let videoURL: URL

    static let samples: [DemoVideo] = [
        DemoVideo(
            id: 1,
            author: "@appletok",
            caption: "Добро пожаловать в AppleTok! Это демонстрационная лента. ✨",
            music: "Оригинальный звук — AppleTok",
            likes: "1 204",
            videoURL: URL(string: "https://storage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4")!
        ),
        DemoVideo(
            id: 2,
            author: "@demo_creator",
            caption: "Здесь будут появляться новые короткие видео.",
            music: "Оригинальный звук — demo_creator",
            likes: "856",
            videoURL: URL(string: "https://storage.googleapis.com/gtv-videos-bucket/sample/ForBiggerFun.mp4")!
        ),
        DemoVideo(
            id: 3,
            author: "@apple_tok",
            caption: "Следующий шаг — загрузка собственных роликов.",
            music: "Оригинальный звук — AppleTok",
            likes: "2 031",
            videoURL: URL(string: "https://storage.googleapis.com/gtv-videos-bucket/sample/ForBiggerJoyrides.mp4")!
        )
    ]
}

private struct HomeView: View {
    @AppStorage("appleTokDesign") private var designName = AppDesign.tiktok.rawValue
    @State private var selectedFeed = "Для вас"
    private var accent: Color { (AppDesign(rawValue: designName) ?? .tiktok).accent }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                Color.black.ignoresSafeArea()

                ScrollView(.vertical) {
                    LazyVStack(spacing: 0) {
                        ForEach(DemoVideo.samples) { video in
                            VideoFeedCard(video: video)
                                .frame(height: geometry.size.height)
                        }
                    }
                }
                .scrollIndicators(.hidden)

                HStack(spacing: 22) {
                    Text("Подписки")
                        .foregroundStyle(selectedFeed == "Подписки" ? .white : .white.opacity(0.65))
                        .onTapGesture { selectedFeed = "Подписки" }
                    Text("Для вас")
                        .fontWeight(.bold)
                        .foregroundStyle(selectedFeed == "Для вас" ? .white : .white.opacity(0.65))
                        .onTapGesture { selectedFeed = "Для вас" }
                }
                .font(.headline)
                .padding(.top, 12)
                .shadow(color: .black.opacity(0.6), radius: 5)
            }
            .ignoresSafeArea(edges: .top)
        }
        .background(Color.black)
        .toolbar(.hidden, for: .navigationBar)
    }
}

private struct VideoFeedCard: View {
    let video: DemoVideo
    @AppStorage("appleTokAutoplay") private var autoplayEnabled = true
    @State private var player: AVPlayer?
    @State private var isLiked = false
    @State private var isFollowing = false

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .bottom) {
                Color.black

                if let player {
                    VideoPlayer(player: player)
                        .frame(width: proxy.size.width, height: proxy.size.height)
                        .clipped()
                } else {
                    VStack(spacing: 12) {
                        Image(systemName: "play.rectangle.fill")
                            .font(.system(size: 54))
                        Text("Загрузка видео…")
                            .font(.subheadline)
                    }
                    .foregroundStyle(.white.opacity(0.8))
                }

                LinearGradient(
                    colors: [.clear, .black.opacity(0.08), .black.opacity(0.72)],
                    startPoint: .center,
                    endPoint: .bottom
                )
                .allowsHitTesting(false)

                HStack(alignment: .bottom, spacing: 12) {
                    VStack(alignment: .leading, spacing: 9) {
                        HStack(spacing: 8) {
                            Text(video.author).font(.headline)
                            Button(isFollowing ? "Вы подписаны" : "Подписаться") {
                                isFollowing.toggle()
                            }
                            .font(.caption.bold())
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.white.opacity(0.22))
                            .clipShape(Capsule())
                        }
                        Text(video.caption)
                            .font(.subheadline)
                            .lineLimit(3)
                        Label(video.music, systemImage: "music.note")
                            .font(.caption)
                            .lineLimit(1)
                    }
                    .foregroundStyle(.white)

                    Spacer(minLength: 0)

                    VStack(spacing: 22) {
                        feedAction("heart.fill", title: isLiked ? "Нравится" : video.likes, color: isLiked ? .pink : .white) {
                            isLiked.toggle()
                        }
                        feedAction("bubble.right.fill", title: "Коммент.", color: .white) {}
                        feedAction("bookmark.fill", title: "Избранное", color: .white) {}
                        feedAction("arrowshape.turn.up.right.fill", title: "Поделиться", color: .white) {}
                    }
                    .padding(.bottom, 8)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 28)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
            .onAppear {
                let newPlayer = AVPlayer(url: video.videoURL)
                player = newPlayer
                if autoplayEnabled { newPlayer.play() }
            }
            .onDisappear {
                player?.pause()
            }
        }
        .background(Color.black)
    }

    private func feedAction(
        _ symbol: String,
        title: String,
        color: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 5) {
                Image(systemName: symbol)
                    .font(.system(size: 27, weight: .semibold))
                    .foregroundStyle(color)
                Text(title)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.white)
            }
        }
        .buttonStyle(.plain)
    }
}

private struct SearchView: View {
    @AppStorage("appleTokDesign") private var designName = AppDesign.tiktok.rawValue
    @State private var query = ""
    private var accent: Color { (AppDesign(rawValue: designName) ?? .tiktok).accent }

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 44))
                .foregroundStyle(accent)
            Text("Поиск AppleTok")
                .font(.title2.bold())
            TextField("Видео и пользователи", text: $query)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal)
            Text("Поиск станет доступен после подключения каталога контента.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
            Spacer()
        }
        .padding(.top, 36)
        .navigationTitle("Поиск")
    }
}

private struct CreateView: View {
    @AppStorage("appleTokDesign") private var designName = AppDesign.tiktok.rawValue
    @State private var selectedItem: PhotosPickerItem?
    @State private var videoURL: URL?
    @State private var caption = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var savedMessage = false

    private var accent: Color { (AppDesign(rawValue: designName) ?? .tiktok).accent }

    var body: some View {
        VStack(spacing: 18) {
            if let videoURL {
                VideoPlayer(player: AVPlayer(url: videoURL))
                    .frame(maxWidth: .infinity)
                    .frame(height: 360)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal)
            } else {
                Image(systemName: "video.badge.plus")
                    .font(.system(size: 64))
                    .foregroundStyle(accent)
                    .frame(height: 180)
            }

            Text("Создать публикацию")
                .font(.title2.bold())

            PhotosPicker(selection: $selectedItem, matching: .videos, photoLibrary: .shared()) {
                Label(videoURL == nil ? "Выбрать видео из галереи" : "Выбрать другое видео",
                      systemImage: "photo.on.rectangle.angled")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(accent)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .padding(.horizontal)

            if isLoading {
                ProgressView("Импортируем видео…")
            }

            if videoURL != nil {
                TextField("Описание видео", text: $caption, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(2...4)
                    .padding(.horizontal)

                Label("Видео скопировано в папку AppleTokVideos на устройстве.",
                      systemImage: "checkmark.circle.fill")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)

                if savedMessage {
                    Text("Видео подготовлено в AppleTok. Публикация в интернете пока не подключена.")
                        .font(.footnote)
                        .foregroundStyle(.green)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                Button {
                    savedMessage = true
                } label: {
                    Text("Сохранить")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(accent)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal)
            }

            if let errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .padding(.horizontal)
            }

            Spacer()
        }
        .padding(.top, 24)
        .navigationTitle("Создать")
        .task(id: selectedItem) {
            guard let selectedItem else { return }
            isLoading = true
            errorMessage = nil
            savedMessage = false
            defer { isLoading = false }
            do {
                if let imported = try await selectedItem.loadTransferable(type: PickedVideoFile.self) {
                    videoURL = imported.url
                } else {
                    errorMessage = "Не удалось получить видео из галереи."
                }
            } catch {
                errorMessage = "Ошибка импорта видео: \\(error.localizedDescription)"
            }
        }
    }
}

private struct InboxView: View {
    var body: some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: "tray")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("Пока нет уведомлений")
                .font(.title3.bold())
            Text("Новые уведомления будут отображаться здесь.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .navigationTitle("Входящие")
    }
}

private struct ProfileView: View {
    @AppStorage("appleTokDesign") private var designName = AppDesign.tiktok.rawValue
    private var accent: Color { (AppDesign(rawValue: designName) ?? .tiktok).accent }

    var body: some View {
        List {
            Section {
                HStack(spacing: 14) {
                    Image(systemName: "person.crop.circle.fill")
                        .font(.system(size: 58))
                        .foregroundStyle(accent)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Мой профиль").font(.title3.bold())
                        Text("@username").foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 8)
            }

            Section("Профиль") {
                Label("Публикации", systemImage: "square.grid.3x3")
                Label("Подписчики", systemImage: "person.2")
                Label("Понравившиеся", systemImage: "heart")
            }

            Section("Приложение") {
                NavigationLink {
                    AppleTokSettingsView()
                } label: {
                    Label("Настройки AppleTok", systemImage: "slider.horizontal.3")
                }

                NavigationLink {
                    TikTokSettingsView()
                } label: {
                    Label("Настройки TikTok", systemImage: "music.note")
                }
            }
        }
        .navigationTitle("Профиль")
    }
}

private struct AppleTokSettingsView: View {
    @AppStorage("appleTokDesign") private var designName = AppDesign.tiktok.rawValue
    @AppStorage("appleTokNotifications") private var notificationsEnabled = true
    @AppStorage("appleTokAutoplay") private var autoplayEnabled = true
    @AppStorage("appleTokHaptics") private var hapticsEnabled = true

    private var selectedDesign: AppDesign {
        AppDesign(rawValue: designName) ?? .tiktok
    }

    var body: some View {
        Form {
            Section {
                ForEach(AppDesign.allCases) { design in
                    Button {
                        designName = design.rawValue
                    } label: {
                        HStack(spacing: 12) {
                            RoundedRectangle(cornerRadius: 9)
                                .fill(design.accent.gradient)
                                .frame(width: 42, height: 42)
                                .overlay {
                                    Image(systemName: "paintpalette.fill")
                                        .foregroundStyle(.white)
                                }

                            VStack(alignment: .leading, spacing: 3) {
                                Text(design.rawValue)
                                    .font(.body.weight(.semibold))
                                    .foregroundStyle(.primary)
                                Text(design.subtitle)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            if selectedDesign == design {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.title3)
                                    .foregroundStyle(design.accent)
                            }
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            } header: {
                Text("Дизайн AppleTok")
            } footer: {
                Text("Выбранный дизайн применяется ко всему интерфейсу AppleTok и сохраняется автоматически.")
            }

            Section("Поведение") {
                Toggle("Уведомления AppleTok", isOn: $notificationsEnabled)
                Toggle("Автовоспроизведение", isOn: $autoplayEnabled)
                Toggle("Тактильный отклик", isOn: $hapticsEnabled)
            }

            Section("О приложении") {
                LabeledContent("Название", value: "AppleTok")
                LabeledContent("Версия", value: "0.1.0")
                LabeledContent("Дизайнов", value: "\(AppDesign.allCases.count)")
            }

            Section {
                Text("Эти параметры относятся только к AppleTok и не изменяют настройки TikTok.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("AppleTok")
        .navigationBarTitleDisplayMode(.inline)
        .tint(selectedDesign.accent)
    }
}

private struct TikTokSettingsView: View {
    var body: some View {
        List {
            Section {
                Label("Параметры TikTok будут размещаться отдельно от AppleTok.", systemImage: "info.circle")
                    .foregroundStyle(.secondary)
            }

            Section("Интеграция") {
                LabeledContent("Подключение", value: "Не настроено")
                Text("AppleTok пока не подключён к сервисам TikTok. Этот раздел подготовлен отдельно; доступные параметры появятся после реализации интеграции.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("TikTok")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    ContentView()
}
