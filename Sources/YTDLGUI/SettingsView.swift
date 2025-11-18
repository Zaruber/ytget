import SwiftUI

struct SettingsView: View {
    @ObservedObject var downloadManager: DownloadManager
    @Binding var isPresented: Bool
    
    var body: some View {
        PremiumCard(padding: 0) {
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("Настройки")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(AppTheme.textPrimary)
                    Spacer()
                    Button(action: { withAnimation { isPresented = false } }) {
                        Image(systemName: "xmark")
                            .foregroundColor(AppTheme.textSecondary)
                    }
                    .buttonStyle(.plain)
                }
                .padding(20)
                .background(AppTheme.surfaceHighlight.opacity(0.5))
                
                ScrollView {
                    VStack(spacing: 24) {
                        
                        // Section: Download Location
                        SettingsSection(title: "СОХРАНЕНИЕ") {
                            HStack {
                                Image(systemName: "folder.fill")
                                    .foregroundColor(AppTheme.accentPrimary)
                                Text(downloadManager.downloadDirectory.path)
                                    .font(.system(size: 13, design: .monospaced))
                                    .lineLimit(1)
                                    .truncationMode(.middle)
                                    .foregroundColor(AppTheme.textSecondary)
                                Spacer()
                                Button("Изменить") { selectFolder() }
                                    .buttonStyle(SmallButtonStyle())
                            }
                            .padding(12)
                            .background(AppTheme.background)
                            .cornerRadius(8)
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.white.opacity(0.05), lineWidth: 1))
                        }
                        
                        // Section: Cookies
                        SettingsSection(title: "АВТОРИЗАЦИЯ") {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Используйте это при ошибках блокировки (бот).")
                                    .font(.caption)
                                    .foregroundColor(AppTheme.textSecondary)
                                
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Ручной импорт Cookies")
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundColor(AppTheme.textPrimary)
                                    
                                    Text("1. Установите расширение 'Get cookies.txt LOCALLY'.")
                                        .font(.caption)
                                        .foregroundColor(AppTheme.textSecondary)
                                    Text("2. Экспортируйте cookies с YouTube.")
                                        .font(.caption)
                                        .foregroundColor(AppTheme.textSecondary)
                                    Text("3. Вставьте содержимое ниже:")
                                        .font(.caption)
                                        .foregroundColor(AppTheme.textSecondary)
                                }
                                .padding(12)
                                .background(AppTheme.accentPrimary.opacity(0.1))
                                .cornerRadius(8)
                                
                                TextEditor(text: $downloadManager.cookiesContent)
                                    .font(.system(size: 12, design: .monospaced))
                                    .frame(height: 100)
                                    .scrollContentBackground(.hidden)
                                    .background(AppTheme.background)
                                    .cornerRadius(8)
                                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.white.opacity(0.05), lineWidth: 1))
                            }
                        }
                        
                        // Section: Advanced
                        SettingsSection(title: "ДОПОЛНИТЕЛЬНО") {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Аргументы yt-dlp")
                                    .font(.caption)
                                    .foregroundColor(AppTheme.textSecondary)
                                TextField("--proxy ...", text: $downloadManager.customArgs)
                                    .textFieldStyle(.plain)
                                    .padding(10)
                                    .background(AppTheme.background)
                                    .cornerRadius(8)
                                    .font(.system(size: 13, design: .monospaced))
                                    .foregroundColor(AppTheme.textPrimary)
                                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.white.opacity(0.05), lineWidth: 1))
                            }
                        }
                    }
                    .padding(24)
                }
            }
        }
        .shadow(radius: 30)
    }
    
    private func selectFolder() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.begin { response in
            if response == .OK, let url = panel.url {
                downloadManager.downloadDirectory = url
            }
        }
    }
}

struct SettingsSection<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 10, weight: .bold))
                .tracking(1.5)
                .foregroundColor(AppTheme.accentPrimary)
            
            content
        }
    }
}

struct SmallButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 11, weight: .medium))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(AppTheme.surfaceHighlight.opacity(configuration.isPressed ? 0.8 : 1.0))
            .cornerRadius(6)
            .foregroundColor(AppTheme.textPrimary)
    }
}
