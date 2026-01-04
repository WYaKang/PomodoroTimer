import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: SettingsViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        Form {
            Section(header: Text("Timer Duration")) {
                VStack(alignment: .leading) {
                    Text("Work: \(Int(viewModel.workDuration)) min")
                    Slider(value: $viewModel.workDuration, in: 1...60, step: 1)
                }
                
                VStack(alignment: .leading) {
                    Text("Short Break: \(Int(viewModel.breakDuration)) min")
                    Slider(value: $viewModel.breakDuration, in: 1...30, step: 1)
                }
                
                VStack(alignment: .leading) {
                    Text("Long Break: \(Int(viewModel.longBreakDuration)) min")
                    Slider(value: $viewModel.longBreakDuration, in: 1...60, step: 1)
                }
                
                Stepper("Long Break after: \(viewModel.sessionsBeforeLongBreak) sessions", value: $viewModel.sessionsBeforeLongBreak, in: 1...10)
            }
            
            Section(header: Text("Sound & Haptics")) {
                Toggle("Sound Enabled", isOn: $viewModel.soundEnabled)
                if viewModel.soundEnabled {
                    Picker("Sound Type", selection: $viewModel.soundType) {
                        ForEach(SoundType.allCases) { type in
                            Text(type.rawValue.capitalized).tag(type)
                        }
                    }
                }
                Toggle("Haptic Feedback", isOn: $viewModel.hapticEnabled)
            }
            
            Section(header: Text("Appearance")) {
                Toggle("Dark Mode", isOn: $viewModel.isDarkMode)
            }
            
            Section(header: Text("Data Management")) {
                Button(action: {
                    viewModel.exportData()
                }) {
                    HStack {
                        Text("Export Data to CSV")
                        Spacer()
                        if viewModel.isExporting {
                            ProgressView()
                        } else {
                            Image(systemName: "square.and.arrow.up")
                        }
                    }
                }
                .disabled(viewModel.isExporting)
            }
        }
        .navigationTitle("Settings")
        .sheet(isPresented: $viewModel.showShareSheet) {
            if let url = viewModel.exportURL {
                ShareSheet(activityItems: [url])
            }
        }
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") {
                    viewModel.saveSettings()
                    dismiss()
                }
            }
        }
        .onDisappear {
            viewModel.saveSettings()
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    var activityItems: [Any]
    var applicationActivities: [UIActivity]? = nil
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: activityItems, applicationActivities: applicationActivities)
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
