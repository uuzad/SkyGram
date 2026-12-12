import SwiftUI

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

private struct HomeView: View {
    @AppStorage("appleTokDesign") private var designName = AppDesign.tiktok.rawValue
    private var accent: Color { (AppDesign(rawValue: designName) ?? .tiktok).accent }

    var body: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: "play.rectangle.fill")
                .font(.system(size: 64))
                .foregroundStyle(accent)
            Text("AppleTok")
                .font(.largeTitle.bold())
            Text("Твоя лента начинается здесь")
                .font(.headline)
            Text("Видео и рекомендации появятся после подключения источника контента.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 32)
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .navigationTitle("Для вас")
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
    private var accent: Color { (AppDesign(rawValue: designName) ?? .tiktok).accent }

    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "plus.square.dashed")
                .font(.system(size: 58))
                .foregroundStyle(accent)
            Text("Создать публикацию")
                .font(.title2.bold())
            Text("Здесь появится выбор и загрузка видео.")
                .foregroundStyle(.secondary)
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .navigationTitle("Создать")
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
