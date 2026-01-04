import ActivityKit
import WidgetKit
import SwiftUI

struct PomodoroWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: PomodoroAttributes.self) { context in
            // Lock Screen/Banner UI
            VStack(alignment: .leading) {
                HStack {
                    Image(systemName: context.attributes.categoryIcon)
                        .foregroundColor(.blue)
                    Text(context.attributes.categoryName)
                        .font(.headline)
                    Spacer()
                    if context.state.isPaused {
                        Text("已暂停")
                            .foregroundColor(.yellow)
                    } else {
                        Text(timerInterval: Date()...context.state.targetTime, countsDown: true)
                            .monospacedDigit()
                            .font(.title2)
                    }
                }
                
                ProgressView(
                    value: Date().timeIntervalSince(context.state.startTime),
                    total: context.state.totalDuration
                )
                .tint(.blue)
            }
            .padding()
            .activityBackgroundTint(Color.black.opacity(0.8))
            .activitySystemActionForegroundColor(Color.white)
            
        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI
                DynamicIslandExpandedRegion(.leading) {
                    HStack {
                        Image(systemName: context.attributes.categoryIcon)
                        Text(context.attributes.timerMode)
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    if context.state.isPaused {
                        Text("Paused")
                            .foregroundColor(.yellow)
                    } else {
                        Text(timerInterval: Date()...context.state.targetTime, countsDown: true)
                            .monospacedDigit()
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    ProgressView(
                        value: Date().timeIntervalSince(context.state.startTime),
                        total: context.state.totalDuration
                    )
                    .tint(.blue)
                }
            } compactLeading: {
                Image(systemName: context.attributes.categoryIcon)
                    .foregroundColor(.blue)
            } compactTrailing: {
                if context.state.isPaused {
                    Image(systemName: "pause.circle.fill")
                        .foregroundColor(.yellow)
                } else {
                    Text(timerInterval: Date()...context.state.targetTime, countsDown: true)
                        .monospacedDigit()
                        .frame(width: 50)
                }
            } minimal: {
                Image(systemName: context.attributes.categoryIcon)
                    .foregroundColor(.blue)
            }
            .widgetURL(URL(string: "pomodoro://timer"))
            .keylineTint(Color.blue)
        }
    }
}
