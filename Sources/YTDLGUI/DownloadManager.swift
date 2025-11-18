import Foundation
import Combine
import AppKit

enum DependencyStatus {
    case checking
    case missing(String)
    case installing(String)
    case ready
    case error(String)
}

class DownloadManager: ObservableObject {
    @Published var queue: [DownloadJob] = []
    @Published var isDownloading: Bool = false
    @Published var dependencyStatus: DependencyStatus = .checking
    
    // Settings
    @Published var cookiesContent: String = ""
    @Published var useBrowserCookies: Bool = true
    @Published var selectedBrowsers: Set<String> = ["chrome", "firefox", "safari"]
    @Published var customArgs: String = ""
    @Published var downloadDirectory: URL
    @Published var detectedBrowsers: [BrowserStatus] = []
    
    private var cancellables = Set<AnyCancellable>()
    private var activeProcesses: [UUID: Process] = [:]
    
    init() {
        // Default to Downloads folder
        if let downloads = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask).first {
            self.downloadDirectory = downloads
        } else {
            self.downloadDirectory = FileManager.default.homeDirectoryForCurrentUser
        }
        
        checkDependencies()
        scanBrowsers()
    }
    
    func scanBrowsers() {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        
        // Common cookie paths (simplified check)
        let browsers: [(name: String, key: String, paths: [String])] = [
            ("Chrome", "chrome", ["\(home)/Library/Application Support/Google/Chrome/Default/Cookies"]),
            ("Firefox", "firefox", ["\(home)/Library/Application Support/Firefox/Profiles"]),
            ("Safari", "safari", ["\(home)/Library/Containers/com.apple.Safari/Data/Library/Cookies/Cookies.binarycookies"]),
            ("Edge", "edge", ["\(home)/Library/Application Support/Microsoft Edge/Default/Cookies"]),
            ("Opera", "opera", ["\(home)/Library/Application Support/com.operasoftware.Opera/Cookies"])
        ]
        
        var statuses: [BrowserStatus] = []
        
        for b in browsers {
            var isInstalled = false
            var isAccessible = false
            var foundPath: String? = nil
            
            for path in b.paths {
                if b.key == "firefox" {
                    if let profiles = try? FileManager.default.contentsOfDirectory(atPath: path) {
                         if !profiles.isEmpty {
                             isInstalled = true
                             let cookiePath = "\(path)/\(profiles[0])/cookies.sqlite"
                             if FileManager.default.isReadableFile(atPath: cookiePath) {
                                 isAccessible = true
                                 foundPath = cookiePath
                             } else if FileManager.default.fileExists(atPath: cookiePath) {
                                 foundPath = cookiePath
                             }
                         }
                    }
                } else {
                    if FileManager.default.fileExists(atPath: path) {
                        isInstalled = true
                        foundPath = path
                        if FileManager.default.isReadableFile(atPath: path) {
                            isAccessible = true
                        }
                    }
                }
            }
            
            if isInstalled {
                statuses.append(BrowserStatus(name: b.name, key: b.key, isInstalled: true, isAccessible: isAccessible, path: foundPath))
            }
        }
        
        DispatchQueue.main.async {
            self.detectedBrowsers = statuses
        }
    }
    
    func checkDependencies() {
        dependencyStatus = .checking
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            if self.findExecutable(name: "brew") == nil {
                DispatchQueue.main.async {
                    self.dependencyStatus = .error("Homebrew не найден. Пожалуйста, установите его: https://brew.sh")
                }
                return
            }
            
            let missingTools = ["yt-dlp", "ffmpeg"].filter { self.findExecutable(name: $0) == nil }
            
            if missingTools.isEmpty {
                DispatchQueue.main.async {
                    self.dependencyStatus = .ready
                }
            } else {
                DispatchQueue.main.async {
                    self.dependencyStatus = .missing(missingTools.joined(separator: ", "))
                    self.installDependencies(tools: missingTools)
                }
            }
        }
    }
    
    func installDependencies(tools: [String]) {
        dependencyStatus = .installing(tools.joined(separator: ", "))
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            guard let brewPath = self.findExecutable(name: "brew") else { return }
            
            let process = Process()
            process.executableURL = URL(fileURLWithPath: brewPath)
            process.arguments = ["install"] + tools
            
            let pipe = Pipe()
            process.standardOutput = pipe
            process.standardError = pipe
            
            do {
                try process.run()
                process.waitUntilExit()
                
                if process.terminationStatus == 0 {
                    DispatchQueue.main.async {
                        self.dependencyStatus = .ready
                    }
                } else {
                    let data = pipe.fileHandleForReading.readDataToEndOfFile()
                    let output = String(data: data, encoding: .utf8) ?? "Unknown error"
                    DispatchQueue.main.async {
                        self.dependencyStatus = .error("Ошибка установки: \(output)")
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.dependencyStatus = .error("Ошибка запуска brew: \(error.localizedDescription)")
                }
            }
        }
    }
    
    func addJob(url: String, option: DownloadOption) {
        let job = DownloadJob(url: url, option: option)
        queue.append(job)
        
        // Fetch metadata immediately
        fetchMetadata(for: job.id)
        
        processQueue()
    }
    
    func fetchMetadata(for jobId: UUID) {
        guard let index = queue.firstIndex(where: { $0.id == jobId }) else { return }
        let url = queue[index].url
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            guard let executablePath = self.findExecutable(name: "yt-dlp") else { return }
            
            let process = Process()
            process.executableURL = URL(fileURLWithPath: executablePath)
            // Print title and thumbnail URL
            process.arguments = ["--print", "%(title)s", "--print", "%(thumbnail)s", "--skip-download", "--no-warnings", url]
            
            // Add cookie args if needed (reuse logic or simplify)
            // For metadata, we might need cookies too if it's age-gated
            var cookieArgs: [String] = []
            if !self.cookiesContent.isEmpty {
                 let tempDir = FileManager.default.temporaryDirectory
                 let fileURL = tempDir.appendingPathComponent("cookies-meta-\(UUID().uuidString).txt")
                 try? self.cookiesContent.write(to: fileURL, atomically: true, encoding: .utf8)
                 cookieArgs = ["--cookies", fileURL.path]
                 // Note: we're not cleaning up this temp file immediately here for simplicity, but OS handles temp
            } else if self.useBrowserCookies && !self.selectedBrowsers.isEmpty {
                 for browser in self.selectedBrowsers {
                     cookieArgs.append(contentsOf: ["--cookies-from-browser", browser])
                 }
            }
            process.arguments?.append(contentsOf: cookieArgs)
            
            let pipe = Pipe()
            process.standardOutput = pipe
            
            try? process.run()
            process.waitUntilExit()
            
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            if let output = String(data: data, encoding: .utf8) {
                let lines = output.components(separatedBy: .newlines).filter { !$0.isEmpty }
                if lines.count >= 2 {
                    let title = lines[0]
                    let thumbUrlString = lines[1]
                    
                    DispatchQueue.main.async {
                        if let idx = self.queue.firstIndex(where: { $0.id == jobId }) {
                            self.queue[idx].title = title
                            self.queue[idx].thumbnailURL = URL(string: thumbUrlString)
                        }
                    }
                }
            }
        }
    }
    
    func removeJob(id: UUID) {
        // Terminate process if running
        if let process = activeProcesses[id] {
            process.terminate()
            activeProcesses.removeValue(forKey: id)
        }
        
        queue.removeAll { $0.id == id }
        
        if !isDownloading {
            processQueue()
        } else {
            // If we removed the currently downloading job, we need to reset state and continue
            // But since we terminated the process, the completion handler of runYtDlp will trigger
            // and handle the queue processing.
        }
    }
    
    func clearQueue() {
        // Only remove non-active jobs
        queue.removeAll { $0.status != .downloading && $0.status != .preparing }
    }
    
    private func processQueue() {
        guard !isDownloading else { return }
        guard let index = queue.firstIndex(where: { $0.status == .waiting }) else { return }
        startDownload(at: index)
    }
    
    private func startDownload(at index: Int) {
        isDownloading = true
        queue[index].status = .preparing
        
        let job = queue[index]
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            self.runYtDlp(index: index, job: job)
        }
    }
    
    private func findExecutable(name: String) -> String? {
        let paths = [
            "/opt/homebrew/bin/\(name)",
            "/usr/local/bin/\(name)",
            "/usr/bin/\(name)",
            "/bin/\(name)",
            "\(FileManager.default.homeDirectoryForCurrentUser.path)/.local/bin/\(name)"
        ]
        
        for path in paths {
            if FileManager.default.fileExists(atPath: path) {
                return path
            }
        }
        
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/which")
        process.arguments = [name]
        let pipe = Pipe()
        process.standardOutput = pipe
        
        do {
            try process.run()
            process.waitUntilExit()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            if let output = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines), !output.isEmpty {
                return output
            }
        } catch {
            print("Error running which: \(error)")
        }
        
        return nil
    }
    
    private func runYtDlp(index: Int, job: DownloadJob) {
        guard let executablePath = findExecutable(name: "yt-dlp") else {
            DispatchQueue.main.async {
                self.queue[index].status = .error
                self.queue[index].message = "yt-dlp не найден"
                self.isDownloading = false
                self.processQueue()
            }
            return
        }
        
        let process = Process()
        process.executableURL = URL(fileURLWithPath: executablePath)
        
        // Store process for cancellation
        DispatchQueue.main.async {
            self.activeProcesses[job.id] = process
        }
        
        var env = ProcessInfo.processInfo.environment
        let pathVar = env["PATH"] ?? ""
        env["PATH"] = "/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:" + pathVar
        process.environment = env
        
        var arguments: [String] = []
        
        // Output template
        let outputTemplate = downloadDirectory.appendingPathComponent("%(title)s.%(ext)s").path
        arguments.append(contentsOf: ["-o", outputTemplate])
        
        // Common args
        arguments.append(contentsOf: [
            "--no-check-certificate",
            "--newline",
            "--progress",
            "--progress-template", "%(progress.downloaded_bytes)s/%(progress.total_bytes)s|%(progress.speed)s|%(progress.eta)s|%(progress._percent_str)s"
        ])
        
        // Cookies
        var tempCookieFile: URL?
        
        // Priority: 1. Manual Text Cookies, 2. Browser Cookies
        if !cookiesContent.isEmpty {
            let tempDir = FileManager.default.temporaryDirectory
            let fileURL = tempDir.appendingPathComponent("cookies-\(UUID().uuidString).txt")
            do {
                try cookiesContent.write(to: fileURL, atomically: true, encoding: .utf8)
                tempCookieFile = fileURL
                arguments.append(contentsOf: ["--cookies", fileURL.path])
            } catch {
                self.appendLog(index: index, text: "Ошибка создания файла cookies: \(error)")
            }
        } else if useBrowserCookies && !selectedBrowsers.isEmpty {
            for browser in selectedBrowsers {
                arguments.append(contentsOf: ["--cookies-from-browser", browser])
            }
        }
        
        // Option specific args
        switch job.option {
        case .audio:
            arguments.append(contentsOf: ["-x", "--audio-format", "mp3", "--audio-quality", "0"])
        case .mute:
            arguments.append(contentsOf: ["-f", "bestvideo"])
        case .auto:
            arguments.append(contentsOf: ["-f", "bestvideo+bestaudio/best", "--merge-output-format", "mp4"])
        }
        
        if !customArgs.isEmpty {
            let customArgsList = customArgs.components(separatedBy: " ").filter { !$0.isEmpty }
            arguments.append(contentsOf: customArgsList)
        }
        
        arguments.append(job.url)
        process.arguments = arguments
        
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = pipe
        
        let outHandle = pipe.fileHandleForReading
        
        outHandle.readabilityHandler = { [weak self] pipe in
            guard let self = self else { return }
            let data = pipe.availableData
            if data.isEmpty { return }
            if let output = String(data: data, encoding: .utf8) {
                DispatchQueue.main.async {
                    self.handleOutput(index: index, output: output)
                }
            }
        }
        
        do {
            try process.run()
            DispatchQueue.main.async {
                self.queue[index].status = .downloading
            }
            process.waitUntilExit()
            
            // Cleanup
            outHandle.readabilityHandler = nil
            if let tempCookieFile = tempCookieFile {
                try? FileManager.default.removeItem(at: tempCookieFile)
            }
            
            DispatchQueue.main.async {
                // Remove from active processes
                self.activeProcesses.removeValue(forKey: job.id)
                
                // Check if job still exists (might have been removed)
                if index < self.queue.count && self.queue[index].id == job.id {
                    if process.terminationStatus == 0 {
                        self.queue[index].status = .success
                        self.queue[index].progress = 1.0
                        self.queue[index].message = "Загрузка завершена"
                    } else {
                        // 15 is SIGTERM (often used for cancellation)
                        if process.terminationStatus == 15 {
                             self.queue[index].status = .error
                             self.queue[index].message = "Отменено пользователем"
                        } else {
                            self.queue[index].status = .error
                            if self.queue[index].message == nil {
                                self.queue[index].message = "Ошибка (код \(process.terminationStatus))"
                            }
                        }
                    }
                }
                
                self.isDownloading = false
                self.processQueue()
            }
        } catch {
            DispatchQueue.main.async {
                self.activeProcesses.removeValue(forKey: job.id)
                if index < self.queue.count && self.queue[index].id == job.id {
                    self.queue[index].status = .error
                    self.queue[index].message = error.localizedDescription
                }
                self.isDownloading = false
                self.processQueue()
            }
        }
    }
    
    private func appendLog(index: Int, text: String) {
        if index < queue.count {
            queue[index].logs += text + "\n"
        }
    }
    
    private func handleOutput(index: Int, output: String) {
        // Ensure index is valid and points to the correct job
        guard index < queue.count else { return }
        
        queue[index].logs += output
        
        let lines = output.components(separatedBy: .newlines)
        for line in lines {
            if line.contains("|") && line.contains("%") {
                let parts = line.components(separatedBy: "|")
                if parts.count >= 4 {
                    queue[index].speed = parts[1]
                    queue[index].eta = parts[2]
                    let percentStr = parts[3].replacingOccurrences(of: "%", with: "").trimmingCharacters(in: .whitespaces)
                    if let percent = Double(percentStr) {
                        queue[index].progress = percent / 100.0
                    }
                }
            } else if line.contains("[download]") {
                 if line.contains("Destination:") {
                     queue[index].status = .downloading
                 }
            } else if line.contains("Sign in to confirm you’re not a bot") {
                queue[index].message = "Ошибка: YouTube требует подтверждения (бот). Используйте ручной экспорт cookies в настройках."
                queue[index].status = .error
            } else if line.contains("Operation not permitted") {
                queue[index].message = "Ошибка доступа к cookies. Дайте приложению Full Disk Access или используйте ручной ввод."
                queue[index].status = .error
            } else if line.contains("ERROR:") {
                 let errorMsg = line.replacingOccurrences(of: "ERROR:", with: "").trimmingCharacters(in: .whitespaces)
                 if queue[index].message == nil {
                     queue[index].message = errorMsg
                 }
            }
        }
    }
}
