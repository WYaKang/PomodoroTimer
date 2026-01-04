import SwiftUI

/// 主计时器视图
/// 包含模式选择、圆形进度条和控制按钮
struct TimerView: View {
    @ObservedObject var viewModel: TimerViewModel
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 40) {
                // Mode Selector
                modePicker
                    .padding(.top, 20)
                
                // Category Selector
                if viewModel.timerMode == .work {
                    categoryPicker
                }
                
                // Timer Display
                timerDisplay(size: min(geometry.size.width * 0.8, 350))
                
                // Controls
                controls
                
                Spacer()
            }
            .frame(width: geometry.size.width)
        }
        .padding()
        .navigationTitle("Pomodoro Timer")
        .alert(isPresented: $viewModel.showError) {
            Alert(
                title: Text("错误"),
                message: Text(viewModel.errorMessage ?? "未知错误"),
                dismissButton: .default(Text("确定"))
            )
        }
    }
    
    // MARK: - Subviews
    
    private var modePicker: some View {
        Picker("Mode", selection: $viewModel.timerMode) {
            ForEach(TimerMode.allCases) { mode in
                Text(mode.displayTitle).tag(mode)
            }
        }
        .pickerStyle(SegmentedPickerStyle())
        .padding(.horizontal)
        .onChange(of: viewModel.timerMode) { _ in
            viewModel.resetTimer()
        }
    }
    
    private var categoryPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(viewModel.availableCategories, id: \.self) { category in
                    Button(action: {
                        withAnimation {
                            viewModel.selectedCategory = category
                        }
                    }) {
                        HStack {
                            Image(systemName: iconForCategory(category))
                            Text(category)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(viewModel.selectedCategory == category ? Color.green : Color.gray.opacity(0.2))
                        )
                        .foregroundColor(viewModel.selectedCategory == category ? .white : .primary)
                    }
                }
            }
            .padding(.horizontal)
        }
        .frame(height: 50)
    }
    
    private func iconForCategory(_ category: String) -> String {
        switch category {
        case "Work": return "briefcase.fill"
        case "Study": return "book.fill"
        case "Reading": return "eyeglasses"
        case "Exercise": return "figure.walk"
        case "Coding": return "keyboard"
        case "Meeting": return "person.2.fill"
        default: return "tag.fill"
        }
    }
    
    private func timerDisplay(size: CGFloat) -> some View {
        ZStack {
            CircularProgressView(
                progress: viewModel.progress,
                color: viewModel.timerMode == .work ? Color.green : Color.blue
            )
            
            Text(viewModel.timeString())
                .font(.system(size: size * 0.2, weight: .bold, design: .monospaced))
                .foregroundColor(primaryColor)
                .contentTransitionIfAvailable()
                .animation(.default, value: viewModel.currentTime)
        }
        .frame(width: size, height: size)
    }
    
    private var controls: some View {
        HStack(spacing: 30) {
            // Play/Pause Button
            Button(action: {
                if viewModel.isRunning {
                    viewModel.pauseTimer()
                } else {
                    viewModel.startTimer()
                }
            }) {
                Image(systemName: viewModel.isRunning ? "pause.circle.fill" : "play.circle.fill")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 80, height: 80)
                    .foregroundColor(viewModel.timerMode == .work ? .green : .blue)
                    .shadow(radius: 5)
            }
            
            // Reset Button
            Button(action: {
                viewModel.resetTimer()
            }) {
                Image(systemName: "arrow.counterclockwise.circle.fill")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 60, height: 60)
                    .foregroundColor(.gray)
            }
            
            // Skip Button
            Button(action: {
                viewModel.skipTimer()
            }) {
                Image(systemName: "forward.end.fill")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 40, height: 40)
                    .foregroundColor(.orange)
            }
        }
    }
    
    private var primaryColor: Color {
        colorScheme == .dark ? .white : .black
    }
}

// Preview
struct TimerView_Previews: PreviewProvider {
    static var previews: some View {
        // Mock ViewModel needs to be created for preview or use DependencyManager
        // Since DependencyManager creates Services with ModelContext, it's hard to mock here directly without a mock container.
        // For now, we skip detailed preview setup to avoid complex mocking code in this file.
        Text("TimerView Preview Placeholder")
    }
}

extension View {
    @ViewBuilder
    func contentTransitionIfAvailable() -> some View {
        if #available(iOS 16.0, *) {
            self.contentTransition(.numericText())
        } else {
            self
        }
    }
}
