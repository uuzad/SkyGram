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

    private var design: AppDesign { AppDesign(rawValue: designName) ?? .tiktok }

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch selectedTab {
                case .home: HomeView()
                case .search: SearchView()
                case .create: CreateView()
                case .inbox: InboxView()
                case .profile: NavigationStack { ProfileView() }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            HStack(spacing: 0) {
                tabButton(.home, title: "Главная", symbol: "house.fill")
                tabButton(.search, title: "Поиск", symbol: "magnifyingglass")
                Button { selectedTab = .create } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 21, weight: .bold))
                        .foregroundStyle(.black)
                        .frame(width: 46, height: 34)
                        .background(LinearGradient(colors: [Color.white, Color.white.opacity(0.82)], startPoint: .top, endPoint: .bottom))
                        .clipShape(RoundedRectangle(cornerRadius: 11))
                        .frame(maxWidth: .infinity)
                }
                tabButton(.inbox, title: "Входящие", symbol: "paperplane")
                tabButton(.profile, title: "Профиль", symbol: "person.crop.circle")
            }
            .padding(.top, 10)
            .padding(.bottom, 5)
            .background(.ultraThinMaterial)
            .overlay(alignment: .top) { Rectangle().fill(Color.white.opacity(0.10)).frame(height: 0.5) }
            .preferredColorScheme(.dark)
        }
        .background(Color(red: 0.035, green: 0.04, blue: 0.055).ignoresSafeArea())
        .tint(design.accent)
        .preferredColorScheme(design.colorScheme ?? .dark)
    }

    private func tabButton(_ tab: AppTab, title: String, symbol: String) -> some View {
        Button { selectedTab = tab } label: {
            VStack(spacing: 4) {
                Image(systemName: symbol).font(.system(size: 19, weight: selectedTab == tab ? .semibold : .regular))
                Text(title).font(.system(size: 9, weight: selectedTab == tab ? .semibold : .medium))
            }
            .foregroundStyle(selectedTab == tab ? Color.white : Color.white.opacity(0.48))
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

private struct HomeView: View {
    @State private var videos: [AppleTokVideo] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                Color.black.ignoresSafeArea()

                if videos.isEmpty {
                    VStack(spacing: 14) {
                        if isLoading {
                            ProgressView().tint(.white)
                            Text("Загружаем публикации…")
                        } else {
                            Image(systemName: "video.slash")
                                .font(.system(size: 48))
                            Text("Пока нет видео")
                                .font(.title2.bold())
                            Text("Опубликуй первый ролик — он появится здесь и будет доступен другим пользователям AppleTok.")
                                .font(.subheadline)
                                .multilineTextAlignment(.center)
                                .foregroundStyle(.white.opacity(0.65))
                                .padding(.horizontal, 30)
                            Button("Обновить ленту") {
                                Task { await loadVideos() }
                            }
                            .padding(.top, 6)
                        }

                        if let errorMessage {
                            Text(errorMessage)
                                .font(.caption)
                                .foregroundStyle(.red)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 24)
                        }
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView(.vertical) {
                        LazyVStack(spacing: 0) {
                            ForEach(videos) { video in
                                VideoFeedCard(video: video)
                                    .frame(height: geometry.size.height)
                            }
                        }
                    }
                    .scrollIndicators(.hidden)
                }

                HStack(spacing: 22) {
                    Text("Подписки").foregroundStyle(.white.opacity(0.65))
                    Text("Для вас").fontWeight(.bold).foregroundStyle(.white)
                }
                .font(.headline)
                .padding(.top, 12)
                .shadow(color: .black.opacity(0.6), radius: 5)
            }
            .ignoresSafeArea(edges: .top)
        }
        .background(Color.black)
        .toolbar(.hidden, for: .navigationBar)
        .task { await loadVideos() }
    }

    @MainActor
    private func loadVideos() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            videos = try await AppleTokVideoService.fetchPublished()
        } catch {
            errorMessage = "Не удалось загрузить ленту: \\(error.localizedDescription)"
        }
    }
}

private struct VideoFeedCard: View {
    let video: AppleTokVideo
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
                    ProgressView("Загрузка видео…").tint(.white).foregroundStyle(.white)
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
                        if !video.caption.isEmpty {
                            Text(video.caption).font(.subheadline).lineLimit(3)
                        }
                        Label("Оригинальный звук", systemImage: "music.note")
                            .font(.caption)
                    }
                    .foregroundStyle(.white)

                    Spacer(minLength: 0)

                    VStack(spacing: 22) {
                        feedAction("heart.fill", title: isLiked ? "Нравится" : "Нравится", color: isLiked ? .pink : .white) {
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
            .onDisappear { player?.pause() }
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
        VStack(alignment: .leading, spacing: 22) {
            HStack {
                Text("Обзор").font(.system(size: 32, weight: .bold, design: .rounded))
                Spacer()
                Image(systemName: "slider.horizontal.3")
                    .font(.title3).padding(11)
                    .background(Color.white.opacity(0.08), in: Circle())
            }
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass").foregroundStyle(.white.opacity(0.55))
                TextField("Поиск видео и авторов", text: $query)
                    .tint(accent).foregroundStyle(.white)
            }
            .padding(15)
            .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 16))
            Text("Популярное сейчас").font(.title3.bold())
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                discoveryTile("Тренды", symbol: "flame.fill", color: .orange)
                discoveryTile("Музыка", symbol: "music.note", color: .pink)
                discoveryTile("Игры", symbol: "gamecontroller.fill", color: .purple)
                discoveryTile("Технологии", symbol: "sparkles", color: .cyan)
            }
            VStack(alignment: .leading, spacing: 8) {
                Text("Скоро в AppleTok").font(.headline)
                Text("Поиск по авторам, хештегам и видео появится после подключения каталога публикаций.")
                    .font(.subheadline).foregroundStyle(.white.opacity(0.55))
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 18))
            Spacer()
        }
        .padding(.horizontal, 18).padding(.top, 18)
        .foregroundStyle(.white)
        .background(Color(red: 0.035, green: 0.04, blue: 0.055).ignoresSafeArea())
    }

    private func discoveryTile(_ title: String, symbol: String, color: Color) -> some View {
        HStack(spacing: 10) {
            Image(systemName: symbol).font(.title2).foregroundStyle(color)
            Text(title).font(.subheadline.bold())
            Spacer(minLength: 0)
        }
        .padding(15).frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16))
    }
}

private struct CreateView: View {
    @AppStorage("appleTokDesign") private var designName = AppDesign.tiktok.rawValue
    @State private var selectedItem: PhotosPickerItem?
    @State private var videoURL: URL?
    @State private var caption = ""
    @State private var isLoading = false
    @State private var isPublishing = false
    @State private var errorMessage: String?
    @State private var publishedMessage: String?
    private var accent: Color { (AppDesign(rawValue: designName) ?? .tiktok).accent }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Новая публикация")
                    .font(.system(size: 31, weight: .bold, design: .rounded))
                Text("Выбери видео и опубликуй его в общей ленте AppleTok.")
                    .foregroundStyle(.white.opacity(0.55))

                Group {
                    if let videoURL {
                        VideoPlayer(player: AVPlayer(url: videoURL))
                            .frame(height: 390)
                            .clipShape(RoundedRectangle(cornerRadius: 22))
                    } else {
                        VStack(spacing: 14) {
                            Image(systemName: "video.badge.plus")
                                .font(.system(size: 48, weight: .light))
                            Text("Выбери видео из галереи").font(.headline)
                            Text("Пока принимаются ролики до 50 МБ")
                                .font(.caption).foregroundStyle(.white.opacity(0.48))
                        }
                        .foregroundStyle(.white.opacity(0.85))
                        .frame(maxWidth: .infinity).frame(height: 260)
                        .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 22))
                        .overlay(RoundedRectangle(cornerRadius: 22).stroke(Color.white.opacity(0.10), style: StrokeStyle(lineWidth: 1, dash: [6])))
                    }
                }

                PhotosPicker(selection: $selectedItem, matching: .videos, photoLibrary: .shared()) {
                    Label(videoURL == nil ? "Выбрать видео" : "Заменить видео", systemImage: "photo.on.rectangle.angled")
                        .font(.headline).frame(maxWidth: .infinity).padding(16)
                        .background(accent, in: RoundedRectangle(cornerRadius: 15))
                        .foregroundStyle(.white)
                }

                if isLoading { ProgressView("Импортируем видео…").tint(accent) }

                if videoURL != nil {
                    VStack(alignment: .leading, spacing: 9) {
                        Text("Описание").font(.headline)
                        TextField("Добавь подпись к видео…", text: $caption, axis: .vertical)
                            .lineLimit(3...5).padding(14)
                            .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 14))
                            .foregroundStyle(.white)
                    }

                    Button {
                        Task { await publishVideo() }
                    } label: {
                        HStack {
                            if isPublishing { ProgressView().tint(.black) }
                            Text(isPublishing ? "Публикуем…" : "Опубликовать")
                        }
                        .font(.headline).frame(maxWidth: .infinity).padding(16)
                        .background(Color.white, in: RoundedRectangle(cornerRadius: 15))
                        .foregroundStyle(.black)
                    }
                    .disabled(isPublishing || isLoading)

                    if let publishedMessage {
                        Text(publishedMessage).font(.footnote).foregroundStyle(.green)
                    }
                }

                if let errorMessage {
                    Text(errorMessage).font(.footnote).foregroundStyle(.red)
                }
            }
            .padding(18)
        }
        .foregroundStyle(.white)
        .background(Color(red: 0.035, green: 0.04, blue: 0.055).ignoresSafeArea())
        .task(id: selectedItem) {
            guard let selectedItem else { return }
            isLoading = true
            errorMessage = nil
            publishedMessage = nil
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

    @MainActor
    private func publishVideo() async {
        guard let videoURL else { return }
        isPublishing = true
        errorMessage = nil
        publishedMessage = nil
        defer { isPublishing = false }
        do {
            try await AppleTokVideoService.publish(fileURL: videoURL, caption: caption)
            publishedMessage = "Опубликовано! Видео сохранено в облаке и появится в общей ленте."
        } catch {
            errorMessage = "Не удалось опубликовать видео: \\(error.localizedDescription)"
        }
    }
}

private struct InboxView: View {
    var body: some View {
        VStack(spacing: 15) {
            Spacer()
            Image(systemName: "paperplane.circle.fill")
                .font(.system(size: 66, weight: .ultraLight)).foregroundStyle(.white.opacity(0.85))
            Text("Всё спокойно").font(.system(size: 26, weight: .bold, design: .rounded))
            Text("Когда появятся новые сообщения и уведомления, они будут здесь.")
                .font(.subheadline).foregroundStyle(.white.opacity(0.5))
                .multilineTextAlignment(.center).padding(.horizontal, 36)
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .foregroundStyle(.white)
        .background(Color(red: 0.035, green: 0.04, blue: 0.055).ignoresSafeArea())
    }
}

private struct ProfileView: View {
    @AppStorage("appleTokDesign") private var designName = AppDesign.tiktok.rawValue
    private var accent: Color { (AppDesign(rawValue: designName) ?? .tiktok).accent }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                HStack {
                    Text("Профиль").font(.system(size: 30, weight: .bold, design: .rounded))
                    Spacer()
                    NavigationLink { AppleTokSettingsView() } label: {
                        Image(systemName: "gearshape.fill").font(.title3)
                            .foregroundStyle(.white).padding(12)
                            .background(Color.white.opacity(0.08), in: Circle())
                    }
                }
                HStack(spacing: 15) {
                    ZStack {
                        Circle().fill(LinearGradient(colors: [accent, accent.opacity(0.35)], startPoint: .topLeading, endPoint: .bottomTrailing))
                        Image(systemName: "person.fill").font(.system(size: 35)).foregroundStyle(.white)
                    }
                    .frame(width: 76, height: 76)
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Мой профиль").font(.title3.bold())
                        Text("@username").font(.subheadline).foregroundStyle(.white.opacity(0.5))
                        Text("Редактировать профиль").font(.caption.bold()).foregroundStyle(accent)
                    }
                    Spacer()
                }
                HStack {
                    profileStat("0", label: "Публикации")
                    profileStat("0", label: "Подписчики")
                    profileStat("0", label: "Подписки")
                }
                .padding(.vertical, 16)
                .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 18))
                HStack(spacing: 0) {
                    Label("Видео", systemImage: "square.grid.2x2.fill")
                        .foregroundStyle(.white)
                    Spacer()
                    Image(systemName: "lock.fill").foregroundStyle(.white.opacity(0.4))
                }
                .font(.subheadline.bold()).padding(.vertical, 8)
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 3) {
                    ForEach(0..<6) { _ in
                        Rectangle().fill(Color.white.opacity(0.055))
                            .aspectRatio(0.72, contentMode: .fit)
                            .overlay(Image(systemName: "play.rectangle").foregroundStyle(.white.opacity(0.18)))
                    }
                }
                VStack(spacing: 0) {
                    NavigationLink { AppleTokSettingsView() } label: {
                        settingsRow("Настройки AppleTok", symbol: "slider.horizontal.3")
                    }
                    Divider().overlay(Color.white.opacity(0.08))
                    NavigationLink { TikTokSettingsView() } label: {
                        settingsRow("Настройки TikTok", symbol: "music.note")
                    }
                }
                .padding(.horizontal, 14)
                .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 16))
            }
            .padding(18)
        }
        .foregroundStyle(.white)
        .background(Color(red: 0.035, green: 0.04, blue: 0.055).ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    private func profileStat(_ value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value).font(.title3.bold())
            Text(label).font(.caption).foregroundStyle(.white.opacity(0.5))
        }.frame(maxWidth: .infinity)
    }

    private func settingsRow(_ title: String, symbol: String) -> some View {
        HStack {
            Label(title, systemImage: symbol).foregroundStyle(.white)
            Spacer()
            Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(.white.opacity(0.35))
        }.padding(.vertical, 15).contentShape(Rectangle())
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
