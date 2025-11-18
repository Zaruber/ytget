import Foundation

enum DownloadOption: String, CaseIterable, Identifiable {
    case auto = "Auto"
    case audio = "Audio"
    case mute = "Mute"
    
    var id: String { self.rawValue }
    
    var title: String {
        switch self {
        case .auto: return "Авто (Лучшее)"
        case .audio: return "Аудио (MP3)"
        case .mute: return "Видео (Без звука)"
        }
    }
    
    var icon: String {
        switch self {
        case .auto: return "sparkles"
        case .audio: return "music.note"
        case .mute: return "speaker.slash"
        }
    }
}

enum JobStatus: String, Codable {
    case waiting
    case preparing
    case downloading
    case processing
    case success
    case error
}

struct VideoFormat: Identifiable, Hashable {
    let id: String
    let ext: String
    let resolution: String
    let note: String
    let filesize: String?
}

struct DownloadJob: Identifiable, Equatable {
    let id: UUID
    let url: String
    var title: String?
    var thumbnailURL: URL?
    let option: DownloadOption
    var status: JobStatus
    var progress: Double // 0.0 to 1.0
    var speed: String?
    var eta: String?
    var logs: String
    var message: String?
    
    init(url: String, option: DownloadOption) {
        self.id = UUID()
        self.url = url
        self.option = option
        self.status = .waiting
        self.progress = 0.0
        self.logs = ""
        self.message = nil
    }
}

struct BrowserStatus: Identifiable {
    let id = UUID()
    let name: String
    let key: String
    let isInstalled: Bool
    let isAccessible: Bool
    let path: String?
}
