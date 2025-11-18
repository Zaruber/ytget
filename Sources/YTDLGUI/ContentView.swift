import SwiftUI

// MARK: - Design System

struct AppTheme {
    static let fontDesign: Font.Design = .default // Classic, clean
    
    // Premium Dark Palette
    static let background = Color(red: 0.08, green: 0.08, blue: 0.08) // Almost Black
    static let surface = Color(red: 0.12, green: 0.12, blue: 0.12) // Dark Gray
    static let surfaceHighlight = Color(red: 0.16, green: 0.16, blue: 0.16) // Lighter Gray
    
    // Accents (Sophisticated)
    static let accentPrimary = Color(red: 0.2, green: 0.6, blue: 1.0) // Professional Blue
    static let accentSecondary = Color(red: 0.8, green: 0.7, blue: 0.5) // Muted Gold/Bronze
    static let textPrimary = Color(red: 0.95, green: 0.95, blue: 0.95)
    static let textSecondary = Color(red: 0.6, green: 0.6, blue: 0.6)
    
    static let cornerRadius: CGFloat = 12
}

// MARK: - Components

struct PremiumCard<Content: View>: View {
    let content: Content
    var padding: CGFloat = 20
    
    init(padding: CGFloat = 20, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(padding)
            .background(AppTheme.surface)
            .cornerRadius(AppTheme.cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                    .stroke(Color.white.opacity(0.05), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 4)
    }
}

struct PremiumButton: View {
    let title: String
    let icon: String
    var isPrimary: Bool = true
    let action: () -> Void
    var disabled: Bool = false
    
    @State private var isHovered = false
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .medium))
                Text(title)
                    .font(.system(size: 13, weight: .medium))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                isPrimary ? 
                (disabled ? AppTheme.surfaceHighlight : AppTheme.accentPrimary.opacity(isHovered ? 0.9 : 1.0)) :
                (isHovered ? AppTheme.surfaceHighlight : Color.clear)
            )
            .foregroundColor(isPrimary ? .white : (isHovered ? .white : AppTheme.textSecondary))
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isPrimary ? Color.clear : Color.white.opacity(0.1), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .disabled(disabled)
        .onHover { isHovered = $0 }
    }
}

struct SupportedPlatformsBadge: View {
    @Binding var showPopup: Bool
    
    var body: some View {
        Button(action: { withAnimation { showPopup.toggle() } }) {
            HStack(spacing: 6) {
                Image(systemName: "globe")
                    .font(.system(size: 12))
                Text("Поддерживаемые платформы")
                    .font(.system(size: 11, weight: .medium))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(showPopup ? AppTheme.accentPrimary.opacity(0.2) : AppTheme.surfaceHighlight.opacity(0.5))
            .foregroundColor(showPopup ? AppTheme.accentPrimary : AppTheme.textSecondary)
            .cornerRadius(6)
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(showPopup ? AppTheme.accentPrimary.opacity(0.3) : Color.clear, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

struct PlatformsPopup: View {
    @Binding var isPresented: Bool
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            // Left Icon (Animated style)
            Image(systemName: "info.circle.fill")
                .font(.system(size: 24))
                .foregroundColor(AppTheme.accentPrimary)
                .padding(.top, 2)
            
            // Content
            VStack(alignment: .leading, spacing: 8) {
                Text("Поддерживаемые платформы")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(AppTheme.textPrimary)
                
                VStack(alignment: .leading, spacing: 6) {
                    Group {
                        PlatformRow(name: "YouTube", icon: "play.rectangle.fill", color: .red)
                        PlatformRow(name: "Twitch", icon: "message.fill", color: .purple)
                        PlatformRow(name: "TikTok", icon: "music.note", color: .pink)
                        PlatformRow(name: "VK Video", icon: "play.circle.fill", color: .blue)
                    }
                    
                    Text("И еще 1000+ сайтов...")
                        .font(.system(size: 11))
                        .foregroundColor(AppTheme.textSecondary)
                        .padding(.top, 2)
                }
                
                Link("Посмотреть полный список", destination: URL(string: "https://github.com/yt-dlp/yt-dlp/blob/master/supportedsites.md")!)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(AppTheme.accentPrimary)
            }
            
            Spacer()
            
            // Close Button
            Button(action: { withAnimation { isPresented = false } }) {
                Image(systemName: "xmark")
                    .font(.system(size: 14))
                    .foregroundColor(AppTheme.textSecondary)
            }
            .buttonStyle(.plain)
            .padding(.top, 2)
        }
        .padding(16)
        .background(AppTheme.surface)
        .cornerRadius(8)
        // Left Border Accent
        .overlay(
            HStack {
                UnevenRoundedRectangle(topLeadingRadius: 4, bottomLeadingRadius: 4)
                    .fill(AppTheme.accentPrimary)
                    .frame(width: 4)
                Spacer()
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.4), radius: 15, x: 0, y: 8)
        .frame(width: 320) // Wider for alert style
    }
}

struct PlatformRow: View {
    let name: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 12))
                .foregroundColor(color)
                .frame(width: 16)
            Text(name)
                .font(.system(size: 12))
                .foregroundColor(AppTheme.textSecondary)
        }
    }
}

// MARK: - Main View

struct ContentView: View {
    @StateObject private var downloadManager = DownloadManager()
    @State private var urlInput: String = ""
    @State private var selectedOption: DownloadOption = .auto
    @State private var showSettings: Bool = false
    @State private var showPlatformsPopup: Bool = false
    
    var body: some View {
        ZStack(alignment: .top) {
            AppTheme.background.edgesIgnoringSafeArea(.all)
                .onTapGesture {
                    if showPlatformsPopup { withAnimation(.easeOut(duration: 0.15)) { showPlatformsPopup = false } }
                }
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    HStack(spacing: 12) {
                        Image(systemName: "arrow.down.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(AppTheme.accentPrimary)
                        Text("Загрузчик")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(AppTheme.textPrimary)
                    }
                    
                    Spacer()
                    
                    HStack(spacing: 12) {
                        SupportedPlatformsBadge(showPopup: $showPlatformsPopup)
                        
                        HStack(spacing: 4) {
                            PremiumButton(title: "Настройки", icon: "gearshape", isPrimary: false, action: { withAnimation { showSettings.toggle() } })
                            PremiumButton(title: "Очистить", icon: "trash", isPrimary: false, action: { downloadManager.clearQueue() })
                        }
                    }
                }
                .padding(20)
                .background(AppTheme.surface.opacity(0.5))
                .zIndex(2) // Ensure header is above content
                
                Divider().background(Color.white.opacity(0.05))
                
                // Main Content
                VStack(spacing: 24) {
                    // Input Section
                    PremiumCard(padding: 24) {
                        VStack(spacing: 20) {
                            HStack(spacing: 16) {
                                Image(systemName: "link")
                                    .font(.system(size: 18))
                                    .foregroundColor(AppTheme.textSecondary)
                                
                                TextField("Вставьте ссылку...", text: $urlInput)
                                    .textFieldStyle(.plain)
                                    .font(.system(size: 15))
                                    .foregroundColor(AppTheme.textPrimary)
                                    .onSubmit { addJob() }
                            }
                            .padding(14)
                            .background(AppTheme.background)
                            .cornerRadius(8)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
                            )
                            
                            HStack {
                                // Options Segmented Control
                                HStack(spacing: 2) {
                                    ForEach(DownloadOption.allCases) { option in
                                        OptionButton(option: option, selected: selectedOption == option) {
                                            selectedOption = option
                                        }
                                    }
                                }
                                .padding(3)
                                .background(AppTheme.background)
                                .cornerRadius(8)
                                
                                Spacer()
                                
                                PremiumButton(title: "Скачать", icon: "arrow.down", isPrimary: true, action: addJob, disabled: urlInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                            }
                        }
                    }
                    
                    // Queue Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("ОЧЕРЕДЬ")
                            .font(.system(size: 11, weight: .bold))
                            .tracking(1)
                            .foregroundColor(AppTheme.textSecondary)
                            .padding(.leading, 4)
                        
                        ScrollView {
                            if downloadManager.queue.isEmpty {
                                VStack(spacing: 12) {
                                    Image(systemName: "tray")
                                        .font(.system(size: 32))
                                        .foregroundColor(AppTheme.surfaceHighlight)
                                    Text("Список пуст")
                                        .font(.system(size: 14))
                                        .foregroundColor(AppTheme.textSecondary)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.top, 40)
                            } else {
                                LazyVStack(spacing: 12) {
                                    ForEach(downloadManager.queue.reversed()) { job in
                                        QueueItemView(job: job, onDelete: {
                                            downloadManager.removeJob(id: job.id)
                                        })
                                    }
                                }
                                .padding(.bottom, 20)
                            }
                        }
                    }
                }
                .padding(24)
                .zIndex(1)
            }
            
            // Platforms Popup Overlay (Bottom Left)
            if showPlatformsPopup {
                VStack {
                    Spacer()
                    HStack {
                        PlatformsPopup(isPresented: $showPlatformsPopup)
                            .transition(.asymmetric(
                                insertion: .opacity.combined(with: .move(edge: .bottom)).animation(.spring(response: 0.4, dampingFraction: 0.7)),
                                removal: .opacity.animation(.easeOut(duration: 0.15))
                            ))
                        Spacer()
                    }
                }
                .padding(20) // Padding from window edges
                .zIndex(100)
                .allowsHitTesting(showPlatformsPopup) // Ensure clicks pass through if hidden (though if is false it's not here)
            }
            
            // Settings Overlay
            if showSettings {
                Color.black.opacity(0.5)
                    .edgesIgnoringSafeArea(.all)
                    .onTapGesture { withAnimation { showSettings = false } }
                    .zIndex(30)
                
                SettingsView(downloadManager: downloadManager, isPresented: $showSettings)
                    .frame(maxWidth: 600, maxHeight: 650)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(31)
            }
            
            if !isDependencyReady {
                DependencyOverlay(status: downloadManager.dependencyStatus, retry: downloadManager.checkDependencies)
                    .zIndex(100)
            }
        }
        .frame(minWidth: 800, minHeight: 600)
        .preferredColorScheme(.dark)
    }
    
    private var isDependencyReady: Bool {
        if case .ready = downloadManager.dependencyStatus { return true }
        return false
    }
    
    private func addJob() {
        let trimmed = urlInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        downloadManager.addJob(url: trimmed, option: selectedOption)
        urlInput = ""
    }
}

// MARK: - Subviews

struct OptionButton: View {
    let option: DownloadOption
    let selected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: option.icon)
                    .font(.system(size: 12))
                Text(option.title)
                    .font(.system(size: 12))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(selected ? AppTheme.surfaceHighlight : Color.clear)
            .foregroundColor(selected ? AppTheme.textPrimary : AppTheme.textSecondary)
            .cornerRadius(6)
        }
        .buttonStyle(.plain)
    }
}

struct QueueItemView: View {
    let job: DownloadJob
    let onDelete: () -> Void
    @State private var showLogs: Bool = false
    @State private var isHovered = false
    
    var body: some View {
        PremiumCard(padding: 12) {
            HStack(spacing: 16) {
                // Thumbnail
                ZStack {
                    if let thumbURL = job.thumbnailURL {
                        AsyncImage(url: thumbURL) { image in
                            image.resizable().aspectRatio(contentMode: .fill)
                        } placeholder: {
                            AppTheme.surfaceHighlight
                        }
                    } else {
                        AppTheme.surfaceHighlight
                        Image(systemName: "play.rectangle.fill")
                            .font(.title2)
                            .foregroundColor(AppTheme.textSecondary.opacity(0.5))
                    }
                }
                .frame(width: 80, height: 45)
                .cornerRadius(4)
                .clipped()
                
                // Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(job.title ?? job.url)
                        .font(.system(size: 14, weight: .medium))
                        .lineLimit(1)
                        .foregroundColor(AppTheme.textPrimary)
                    
                    HStack(spacing: 12) {
                        StatusBadge(status: job.status)
                        
                        if job.status == .downloading {
                            Text(job.speed ?? "")
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundColor(AppTheme.textSecondary)
                        }
                    }
                }
                
                Spacer()
                
                // Actions
                HStack(spacing: 8) {
                    // Logs button always visible
                    Button(action: { showLogs.toggle() }) {
                        Image(systemName: "doc.text")
                            .foregroundColor(AppTheme.textSecondary)
                            .padding(6)
                            .background(Color.white.opacity(0.05))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .popover(isPresented: $showLogs) {
                        LogViewer(logs: job.logs)
                    }
                    
                    Button(action: onDelete) {
                        Image(systemName: "xmark")
                            .foregroundColor(AppTheme.textSecondary)
                            .padding(6)
                            .background(Color.white.opacity(0.05))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
            }
            
            // Progress Bar (Bottom)
            if job.status == .downloading || job.status == .processing {
                VStack(spacing: 4) {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Rectangle()
                                .fill(AppTheme.surfaceHighlight)
                            
                            Rectangle()
                                .fill(AppTheme.accentPrimary)
                                .frame(width: geo.size.width * job.progress)
                        }
                    }
                    .frame(height: 2)
                    
                    HStack {
                        Spacer()
                        Text("\(Int(job.progress * 100))%")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundColor(AppTheme.textSecondary)
                    }
                }
                .padding(.top, 8)
            }
            
            if let message = job.message, job.status == .error {
                Text(message)
                    .font(.system(size: 11))
                    .foregroundColor(.red)
                    .padding(.top, 4)
            }
        }
        .onHover { isHovered = $0 }
    }
}

struct StatusBadge: View {
    let status: JobStatus
    
    var color: Color {
        switch status {
        case .waiting: return AppTheme.textSecondary
        case .preparing: return .orange
        case .downloading: return AppTheme.accentPrimary
        case .processing: return AppTheme.accentSecondary
        case .success: return .green
        case .error: return .red
        }
    }
    
    var text: String {
        switch status {
        case .waiting: return "ОЖИДАНИЕ"
        case .preparing: return "ПОДГОТОВКА"
        case .downloading: return "ЗАГРУЗКА"
        case .processing: return "ОБРАБОТКА"
        case .success: return "ГОТОВО"
        case .error: return "ОШИБКА"
        }
    }
    
    var body: some View {
        Text(text)
            .font(.system(size: 9, weight: .bold))
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(color.opacity(0.1))
            .foregroundColor(color)
            .cornerRadius(4)
    }
}

struct LogViewer: View {
    let logs: String
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("Логи процесса")
                .font(.headline)
                .padding()
            ScrollView {
                Text(logs)
                    .font(.system(size: 11, design: .monospaced))
                    .padding()
                    .textSelection(.enabled)
            }
        }
        .frame(width: 500, height: 400)
        .background(AppTheme.background)
    }
}

struct DependencyOverlay: View {
    let status: DependencyStatus
    let retry: () -> Void
    
    var body: some View {
        ZStack {
            AppTheme.background.opacity(0.95).edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 24) {
                ProgressView()
                    .scaleEffect(1.2)
                    .colorScheme(.dark)
                
                VStack(spacing: 8) {
                    switch status {
                    case .checking:
                        Text("Проверка системы...")
                    case .missing(let tools):
                        Text("Отсутствуют компоненты: \(tools)")
                    case .installing(let tools):
                        Text("Установка: \(tools)")
                        Text("Пожалуйста, подождите.")
                            .font(.caption)
                            .foregroundColor(AppTheme.textSecondary)
                    case .error(let error):
                        Text("Ошибка инициализации")
                            .foregroundColor(.red)
                        Text(error)
                            .font(.caption)
                            .multilineTextAlignment(.center)
                        Button("Повторить", action: retry)
                            .padding(.top)
                    case .ready:
                        EmptyView()
                    }
                }
                .font(.system(.body))
                .foregroundColor(AppTheme.textPrimary)
            }
        }
        .zIndex(100)
    }
}
