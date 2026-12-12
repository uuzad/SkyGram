import SwiftUI

private enum AppTab: Hashable {
    case home, search, create, inbox, profile
}

struct ContentView: View {
    @AppStorage("appleTokTheme") private var appTheme = "Системная"
    @AppStorage("appleTokNotifications") private var notificationsEnabled = true
    @AppStorage("appleTokAutoplay") private var autoplayEnabled = true

    @State private var selectedTab: AppTab = .home
    @State private var showingCreate = false

    private var preferredScheme: ColorScheme? {
        switch appTheme {
        case "Светлая": return .light
        case "Тёмная": return .dark
        default: return nil
        }
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                HomeView()
            }
            .tabItem { Label("Главная", systemImage: "house.fill") }
            .tag(AppTab.home)

            NavigationStack {
                SearchView()
            }
            .tabItem { Label("Поиск", systemImage: "magnifyingglass") }
            .tag(AppTab.search)

            NavigationStack {
                CreateView()
            }
            .tabItem { Label("Создать", systemImage: "plus.app") }
            .tag(AppTab.create)

            NavigationStack {
                InboxView()
            }
            .tabItem { Label("Входящие", systemImage: "tray") }
            .tag(AppTab.inbox)

            NavigationStack {
                ProfileView()
            }
            .tabItem { Label("Профиль", systemImage: "person.crop.circle") }
            .tag(AppTab.profile)
        }
        .tint(.pink)
        .preferredColorScheme(preferredScheme)
    }
}

private struct HomeView: View {
    var body: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: "play.rectangle.fill")
                .font(.system(size: 64))
                .foregroundStyle(.pink)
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
    @State private var query = ""

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 44))
                .foregroundStyle(.pink)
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
    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "plus.square.dashed")
                .font(.system(size: 58))
                .foregroundStyle(.pink)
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
        ContentUnavailableView(
            "Пока нет уведомлений",
            systemImage: "tray",
            description: Text("Новые уведомления будут отображаться здесь.")
        )
        .navigationTitle("Входящие")
    }
}

private struct ProfileView: View {
    var body: some View {
        List {
            Section {
                HStack(spacing: 14) {
                    Image(systemName: "person.crop.circle.fill")
                        .font(.system(size: 58))
                        .foregroundStyle(.pink)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Мой профиль")
                            .font(.title3.bold())
                        Text("@username")
                            .foregroundStyle(.secondary)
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
    @AppStorage("appleTokTheme") private var appTheme = "Системная"
    @AppStorage("appleTokNotifications") private var notificationsEnabled = true
    @AppStorage("appleTokAutoplay") private var autoplayEnabled = true
    @AppStorage("appleTokHaptics") private var hapticsEnabled = true

    var body: some View {
        Form {
            Section {
                Picker("Тема приложения", selection: $appTheme) {
                    Text("Системная").tag("Системная")
                    Text("Светлая").tag("Светлая")
                    Text("Тёмная").tag("Тёмная")
                }
            } header: {
                Text("Внешний вид")
            }

            Section("Поведение") {
                Toggle("Уведомления AppleTok", isOn: $notificationsEnabled)
                Toggle("Автовоспроизведение", isOn: $autoplayEnabled)
                Toggle("Тактильный отклик", isOn: $hapticsEnabled)
            }

            Section("О приложении") {
                LabeledContent("Название", value: "AppleTok")
                LabeledContent("Версия", value: "0.1.0")
                LabeledContent("Сборка", value: "Ранняя версия")
            }

            Section {
                Text("Эти параметры относятся только к AppleTok и не изменяют настройки TikTok.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("AppleTok")
        .navigationBarTitleDisplayMode(.inline)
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
