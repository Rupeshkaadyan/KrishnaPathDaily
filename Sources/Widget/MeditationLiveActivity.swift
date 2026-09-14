#if canImport(ActivityKit)
import ActivityKit
import WidgetKit
import SwiftUI

// MARK: - Meditation Live Activity UI (Lock Screen + Dynamic Island)

struct MeditationLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: MeditationActivityAttributes.self) { context in
            // Lock Screen card
            LockScreenMeditationView(context: context)
                .activityBackgroundTint(Color(red: 12/255, green: 18/255, blue: 32/255).opacity(0.85))
                .activitySystemActionForegroundColor(Color(red: 224/255, green: 184/255, blue: 110/255))
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image("IconLotus").resizable().scaledToFit()
                        .frame(width: 26, height: 25)
                        .foregroundColor(Color(red: 224/255, green: 184/255, blue: 110/255))
                        .padding(.leading, 6)
                }
                DynamicIslandExpandedRegion(.center) {
                    VStack(spacing: 2) {
                        Text(context.state.isPaused ? "Paused" : context.state.phase)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)
                        Text("\(context.attributes.totalMinutes) min · Krishna Breathing")
                            .font(.system(size: 10))
                            .foregroundColor(.white.opacity(0.65))
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(context.state.endDate, style: .timer)
                        .font(.system(size: 15, weight: .semibold).monospacedDigit())
                        .foregroundColor(Color(red: 224/255, green: 184/255, blue: 110/255))
                        .frame(maxWidth: 52)
                }
            } compactLeading: {
                Image("IconLotus").resizable().scaledToFit()
                    .frame(width: 16, height: 15)
                    .foregroundColor(Color(red: 224/255, green: 184/255, blue: 110/255))
            } compactTrailing: {
                Text(context.state.endDate, style: .timer)
                    .font(.system(size: 12, weight: .semibold).monospacedDigit())
                    .foregroundColor(.white)
                    .frame(maxWidth: 44)
            } minimal: {
                Image("IconLotus").resizable().scaledToFit()
                    .frame(width: 14, height: 13)
                    .foregroundColor(Color(red: 224/255, green: 184/255, blue: 110/255))
            }
            .widgetURL(URL(string: "kpd://meditate"))
        }
    }
}

struct LockScreenMeditationView: View {
    let context: ActivityViewContext<MeditationActivityAttributes>

    var body: some View {
        HStack(spacing: 14) {
            Image("IconLotus").resizable().scaledToFit()
                .frame(width: 34, height: 33)
                .foregroundColor(Color(red: 224/255, green: 184/255, blue: 110/255))

            VStack(alignment: .leading, spacing: 3) {
                Text(context.state.isPaused ? "Paused" : context.state.phase)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                Text("\(context.attributes.totalMinutes) min · \(context.attributes.soundName)")
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.65))
            }
            Spacer()
            Text(context.state.endDate, style: .timer)
                .font(.system(size: 22, weight: .light, design: .serif).monospacedDigit())
                .foregroundColor(Color(red: 224/255, green: 184/255, blue: 110/255))
                .frame(maxWidth: 74)
        }
        .padding(16)
    }
}
#endif
