import SwiftUI

// MARK: - Color Palette
extension Color {
    static let warmCream = Color(red: 247/255, green: 244/255, blue: 238/255)
    static let warmCharcoal = Color(red: 44/255, green: 40/255, blue: 37/255)
    static let mutedTaupe = Color(red: 140/255, green: 130/255, blue: 122/255)
    static let accentGold = Color(red: 197/255, green: 160/255, blue: 89/255)
    
    // Mood Tints
    static let sadTint = Color(red: 232/255, green: 241/255, blue: 245/255)
    static let angryTint = Color(red: 251/255, green: 235/255, blue: 232/255)
    static let worriedTint = Color(red: 240/255, green: 236/255, blue: 244/255)
    static let tiredTint = Color(red: 250/255, green: 244/255, blue: 232/255)
    static let lostTint = Color(red: 239/255, green: 239/255, blue: 239/255)
    static let peacefulTint = Color(red: 234/255, green: 243/255, blue: 236/255)
    static let gratefulTint = Color(red: 250/255, green: 243/255, blue: 225/255)
    static let focusTint = Color(red: 230/255, green: 242/255, blue: 240/255)
}

struct MoodItem: Identifiable {
    let id = UUID()
    let titleEn: String
    let titleHi: String
    let iconName: String
    let tint: Color
}

// MARK: - Screen 1: Mood Picker View
struct MoodPickerView: View {
    @State private var selectedMood: MoodItem?
    @State private var showVerse = false

    let moods: [MoodItem] = [
        MoodItem(titleEn: "Sad", titleHi: "उदासीन", iconName: "drop.fill", tint: .sadTint),
        MoodItem(titleEn: "Angry", titleHi: "गुस्सा", iconName: "flame.fill", tint: .angryTint),
        MoodItem(titleEn: "Worried", titleHi: "चिंतित", iconName: "cloud.fill", tint: .worriedTint),
        MoodItem(titleEn: "Tired", titleHi: "थका", iconName: "moon.zzz.fill", tint: .tiredTint),
        MoodItem(titleEn: "Lost", titleHi: "खोया", iconName: "compass.drawing", tint: .lostTint),
        MoodItem(titleEn: "Peaceful", titleHi: "शांत", iconName: "leaf.fill", tint: .peacefulTint),
        MoodItem(titleEn: "Grateful", titleHi: "कृतज्ञ", iconName: "sun.max.fill", tint: .gratefulTint),
        MoodItem(titleEn: "Focus", titleHi: "एकाग्र", iconName: "line.horizontal.3.decrease", tint: .focusTint)
    ]
    
    // STRICT 4-COLUMN GRID FIX
    let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 4)
    
    var body: some View {
        ZStack {
            Color.warmCream.ignoresSafeArea()
            
            VStack(spacing: 20) {
                // Header
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Krishna Path Daily")
                            .font(.custom("Georgia", size: 22))
                            .bold()
                            .foregroundColor(.warmCharcoal)
                        Text("— A CALMER YOU —")
                            .font(.system(size: 9, weight: .semibold))
                            .tracking(1.5)
                            .foregroundColor(.mutedTaupe)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("One").font(.system(size: 11)).foregroundColor(.mutedTaupe)
                        Text("Step").font(.system(size: 11)).foregroundColor(.mutedTaupe)
                        Text("Closer").font(.system(size: 11)).foregroundColor(.mutedTaupe)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                
                // Question Heading
                VStack(spacing: 6) {
                    Text("How are you feeling today?")
                        .font(.custom("Georgia", size: 24))
                        .foregroundColor(.warmCharcoal)
                    Text("Choose a mood, and let Krishna guide you.")
                        .font(.system(size: 13))
                        .foregroundColor(.mutedTaupe)
                }
                .padding(.top, 10)
                
                // 4x2 Fixed Grid
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(moods) { mood in
                        Button(action: {
                            selectedMood = mood
                            showVerse = true
                        }) {
                            VStack(spacing: 8) {
                                Image(systemName: mood.iconName)
                                    .font(.system(size: 20))
                                    .foregroundColor(.warmCharcoal.opacity(0.8))
                                    .frame(width: 36, height: 36)
                                
                                VStack(spacing: 2) {
                                    Text(mood.titleEn)
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(.warmCharcoal)
                                    Text(mood.titleHi)
                                        .font(.system(size: 10))
                                        .foregroundColor(.mutedTaupe)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 95)
                            .background(mood.tint)
                            .cornerRadius(16)
                            .shadow(color: Color.black.opacity(0.03), radius: 4, x: 0, y: 2)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
                
                Spacer()
                
                // Bottom Quote Section
                VStack(spacing: 8) {
                    Rectangle()
                        .fill(Color.accentGold.opacity(0.3))
                        .frame(height: 1)
                    
                    Text("A BETTER YOU BEGINS WITH A SMALL HONEST STEP")
                        .font(.system(size: 10, weight: .medium))
                        .tracking(1.2)
                        .foregroundColor(.mutedTaupe)
                        .multilineTextAlignment(.center)
                        .padding(.vertical, 4)
                    
                    Rectangle()
                        .fill(Color.accentGold.opacity(0.3))
                        .frame(height: 1)
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 20)
            }
        }
        .preferredColorScheme(.light)
        .sheet(isPresented: $showVerse) {
            if let mood = selectedMood {
                VerseView(mood: mood)
            }
        }
    }
}
