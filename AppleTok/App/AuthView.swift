import SwiftUI

struct AuthView: View {
    @EnvironmentObject private var auth: AuthManager
    @State private var email = ""
    @State private var password = ""
    @State private var isCreatingAccount = false

    var body: some View {
        ZStack {
            Color(red: 0.035, green: 0.04, blue: 0.055).ignoresSafeArea()

            VStack(alignment: .leading, spacing: 22) {
                Spacer()

                VStack(alignment: .leading, spacing: 8) {
                    Text("AppleTok")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                    Text(isCreatingAccount ? "Создай аккаунт и публикуй свои видео." : "Войди, чтобы продолжить.")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.58))
                }

                VStack(spacing: 13) {
                    TextField("Электронная почта", text: $email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .padding(16)
                        .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
                        .foregroundStyle(.white)

                    SecureField("Пароль (не менее 6 символов)", text: $password)
                        .textContentType(isCreatingAccount ? .newPassword : .password)
                        .padding(16)
                        .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
                        .foregroundStyle(.white)
                }

                Button {
                    Task {
                        if isCreatingAccount {
                            await auth.signUp(email: email.trimmingCharacters(in: .whitespacesAndNewlines), password: password)
                        } else {
                            await auth.signIn(email: email.trimmingCharacters(in: .whitespacesAndNewlines), password: password)
                        }
                    }
                } label: {
                    HStack {
                        Spacer()
                        if auth.isLoading {
                            ProgressView().tint(.white)
                        } else {
                            Text(isCreatingAccount ? "Создать аккаунт" : "Войти")
                                .font(.headline)
                        }
                        Spacer()
                    }
                    .padding(16)
                    .background(Color(red: 0.96, green: 0.16, blue: 0.42), in: RoundedRectangle(cornerRadius: 14))
                    .foregroundStyle(.white)
                }
                .disabled(auth.isLoading || email.isEmpty || password.count < 6)

                Button {
                    isCreatingAccount.toggle()
                    auth.message = nil
                } label: {
                    HStack {
                        Spacer()
                        Text(isCreatingAccount ? "Уже есть аккаунт? Войти" : "Нет аккаунта? Зарегистрироваться")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white.opacity(0.82))
                        Spacer()
                    }
                }

                if let message = auth.message {
                    Text(message)
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.78))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 12))
                }

                Spacer()
                Text("Для регистрации может потребоваться подтверждение электронной почты.")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.42))
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
            }
            .padding(24)
            .foregroundStyle(.white)
        }
    }
}
