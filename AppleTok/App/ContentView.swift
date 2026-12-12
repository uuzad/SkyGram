import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Image(systemName: "play.rectangle.fill")
                    .font(.system(size: 54))
                    .foregroundStyle(.pink)

                Text("AppleTok")
                    .font(.largeTitle.bold())

                Text("Основа приложения создана.")
                    .font(.headline)

                Text("Это стартовый интерфейс. Интеграция с TikTok и дополнительные функции ещё не реализованы.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)

                Spacer()
            }
            .padding(.top, 56)
            .navigationTitle("AppleTok")
        }
    }
}

#Preview {
    ContentView()
}
