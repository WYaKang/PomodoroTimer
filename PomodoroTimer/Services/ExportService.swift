import Foundation

struct ExportService {
    
    static func generateCSV(from sessions: [PomodoroSession]) -> String {
        var csvString = "Start Time,End Time,Duration (min),Category,Mode\n"
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .medium
        
        for session in sessions {
            let startTime = dateFormatter.string(from: session.startTime)
            let endTime = dateFormatter.string(from: session.endTime)
            let durationMin = String(format: "%.1f", session.duration / 60.0)
            let category = session.category ?? "Uncategorized"
            let mode = session.mode
            
            // 处理可能包含逗号的字段，虽然目前我们的字段应该没有逗号
            let line = "\"\(startTime)\",\"\(endTime)\",\(durationMin),\"\(category)\",\"\(mode)\"\n"
            csvString.append(line)
        }
        
        return csvString
    }
    
    static func createCSVFile(from sessions: [PomodoroSession]) -> URL? {
        let csvString = generateCSV(from: sessions)
        let fileName = "PomodoroHistory_\(Int(Date().timeIntervalSince1970)).csv"
        
        if let tempDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
            let fileURL = tempDir.appendingPathComponent(fileName)
            
            do {
                try csvString.write(to: fileURL, atomically: true, encoding: .utf8)
                return fileURL
            } catch {
                AppLogger.core.error("Failed to write CSV file: \(error.localizedDescription)")
                return nil
            }
        }
        return nil
    }
}
