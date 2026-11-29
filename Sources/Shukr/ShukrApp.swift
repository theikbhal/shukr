import SwiftUI
import AppKit

@main
struct ShukrApp: App {
    @StateObject private var store = Store()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .frame(minWidth: 900, minHeight: 620)
                .onAppear { if store.onboarded { store.schedule() } }
        }
        .commands {
            CommandGroup(replacing: .help) {
                Button("Shukr Help") { store.showHelp = true }
                    .keyboardShortcut("?", modifiers: .command)
            }
        }
    }
}

struct RootView: View {
    @EnvironmentObject var store: Store
    var body: some View {
        if store.onboarded { MainView() } else { OnboardingView() }
    }
}

// MARK: - Helpers
func openYouTube(_ query: String) {
    var c = URLComponents(string: "https://www.youtube.com/results")!
    c.queryItems = [URLQueryItem(name: "search_query", value: query)]
    if let u = c.url { NSWorkspace.shared.open(u) }
}

func copyToClipboard(_ s: String) {
    NSPasteboard.general.clearContents()
    NSPasteboard.general.setString(s, forType: .string)
}

// MARK: - Main
enum Pane: String, CaseIterable, Identifiable {
    case today = "Today"
    case diseases = "Body and Diseases"
    case prompts = "AI Prompts"
    case reminders = "Reminders"
    case about = "GitHub and About"
    var id: String { rawValue }
    var icon: String {
        switch self {
        case .today: return "heart.fill"
        case .diseases: return "figure.stand"
        case .prompts: return "sparkles"
        case .reminders: return "bell.fill"
        case .about: return "info.circle"
        }
    }
}

struct MainView: View {
    @EnvironmentObject var store: Store
    @State private var sel: Pane? = .today

    var body: some View {
        NavigationSplitView {
            List(Pane.allCases, selection: $sel) { p in
                Label(p.rawValue, systemImage: p.icon).tag(p)
            }
            .navigationSplitViewColumnWidth(min: 190, ideal: 220)
            .safeAreaInset(edge: .bottom) {
                Button { store.showHelp = true } label: {
                    Label("Help", systemImage: "questionmark.circle")
                }
                .padding(10)
            }
        } detail: {
            switch sel ?? .today {
            case .today: TodayView()
            case .diseases: DiseasesView()
            case .prompts: PromptsView()
            case .reminders: RemindersView()
            case .about: AboutView()
            }
        }
        .sheet(isPresented: $store.showHelp) { HelpView() }
    }
}

// MARK: - Today
struct TodayView: View {
    @EnvironmentObject var store: Store

    var item: Disease {
        let day = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        return allDiseases[day % allDiseases.count]
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                Text(gratitudeDua).font(.system(size: 52))
                Text("Alhamdulillah for good health")
                    .font(.title2).foregroundStyle(.secondary)

                GroupBox {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Today: \(item.part)").font(.title2.bold())
                        Text("Thank Allah that your \(item.part.lowercased()) is healthy and free from \(item.name) (\(item.local)).")
                        Text(item.problem).foregroundStyle(.secondary)
                        Text(healthDua).font(.title3).padding(.top, 4)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(8)
                }

                HStack(spacing: 40) {
                    stat("🔥 Streak", store.currentStreak)
                    stat("🏆 Best", store.best)
                    stat("🤲 Total", store.total)
                }

                Button { store.thank() } label: {
                    Label(store.thankedToday ? "Thanked today ✓" : "I thank Allah for my health",
                          systemImage: store.thankedToday ? "checkmark.circle.fill" : "hands.sparkles.fill")
                        .font(.title3).padding(.horizontal, 12).padding(.vertical, 4)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(store.thankedToday)

                HStack {
                    Button("Watch video") { openYouTube("\(item.name) explained") }
                    Button("Watch short") { openYouTube("\(item.name) explained #shorts") }
                }
            }
            .padding(30)
        }
    }

    func stat(_ t: String, _ v: Int) -> some View {
        VStack { Text("\(v)").font(.system(size: 38, weight: .bold)); Text(t).foregroundStyle(.secondary) }
    }
}

// MARK: - Diseases
struct DiseasesView: View {
    @State private var search = ""
    @State private var part = "All"

    var filtered: [Disease] {
        allDiseases.filter { d in
            (part == "All" || d.part == part) &&
            (search.isEmpty ||
             d.name.localizedCaseInsensitiveContains(search) ||
             d.local.localizedCaseInsensitiveContains(search) ||
             d.problem.localizedCaseInsensitiveContains(search))
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                TextField("Search disease or Indian name", text: $search).textFieldStyle(.roundedBorder)
                Picker("Body part", selection: $part) {
                    Text("All").tag("All")
                    ForEach(allParts, id: \.self) { Text($0).tag($0) }
                }
                .frame(width: 220)
                Text("\(filtered.count) of \(allDiseases.count)").foregroundStyle(.secondary)
            }
            .padding()

            List(filtered) { d in
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(d.name).font(.headline)
                        Text(d.part).font(.caption).padding(.horizontal, 8).padding(.vertical, 2)
                            .background(.green.opacity(0.2), in: Capsule())
                    }
                    Text("Indian name: \(d.local)").foregroundStyle(.secondary)
                    Text("Problem: \(d.problem)")
                    Text("Alhamdulillah, thank Allah for a healthy \(d.part.lowercased()).")
                        .foregroundStyle(.green)
                    HStack {
                        Button("YouTube video") { openYouTube("\(d.name) symptoms causes treatment") }
                        Button("YouTube short") { openYouTube("\(d.name) in 1 minute #shorts") }
                    }
                }
                .padding(.vertical, 6)
            }
        }
    }
}

// MARK: - AI prompts
struct PromptsView: View {
    let prompts: [(String, String)] = [
        ("Explain a disease simply",
         "Explain [DISEASE] in simple words: which body part it affects, symptoms, causes, prevention, and when to see a doctor. Include its common Indian (Hindi/Telugu) name."),
        ("Gratitude reflection",
         "Write a short reflection helping me thank Allah for the health of my [BODY PART]. Mention what it does for me every day and one Islamic dua."),
        ("Healthy habit plan",
         "Create a simple 7 day healthy habit plan for a Muslim adult in India: food, walking, sleep, water, and prayer-time movement. Keep it practical and low cost."),
        ("Kids version",
         "Explain how the [BODY PART] works and how to keep it healthy to a 7 year old, ending with a short thank you to Allah."),
        ("Quiz me",
         "Quiz me with 5 multiple choice questions about common diseases of the [BODY PART], with answers and brief explanations."),
        ("Sunnah and health",
         "List health practices from the Quran and authentic hadith (with references) related to food, cleanliness, rest and exercise. Say clearly which are well-authenticated."),
        ("Prepare for doctor visit",
         "I have these symptoms: [SYMPTOMS]. Help me prepare questions and notes for my doctor visit. Do not diagnose.")
    ]

    var body: some View {
        List(prompts, id: \.0) { p in
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(p.0).font(.headline)
                    Spacer()
                    Button("Copy") { copyToClipboard(p.1) }
                }
                Text(p.1).foregroundStyle(.secondary).textSelection(.enabled)
            }
            .padding(.vertical, 6)
        }
        .navigationTitle("AI Prompts")
    }
}

// MARK: - Reminders
struct RemindersView: View {
    @EnvironmentObject var store: Store
    let cols = [GridItem(.adaptive(minimum: 130))]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Daily reminders").font(.largeTitle.bold())
            Text("Pick the times you want a push notification. At least one must stay on.")
                .foregroundStyle(.secondary)
            LazyVGrid(columns: cols, spacing: 12) {
                ForEach(Store.slots, id: \.self) { h in
                    let on = store.hours.contains(h)
                    Button { store.toggle(h) } label: {
                        Text(Store.label(h)).frame(maxWidth: .infinity).padding(.vertical, 8)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(on ? .green : .gray)
                }
            }
            Button("Allow notifications") { store.requestAndSchedule() }
            Spacer()
        }
        .padding(30)
    }
}

// MARK: - About
struct AboutView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Shukr").font(.largeTitle.bold())
            Text("Thank Allah for your health, every day.")
            Link("GitHub: github.com/theikbhal/shukr",
                 destination: URL(string: "https://github.com/theikbhal/shukr")!)
            Text("Source folder: ~/workspace/Shukr")
            Divider()
            Text("This app is for gratitude and general awareness only. It is not medical advice. If you have symptoms, please see a qualified doctor.")
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding(30)
    }
}

// MARK: - Help
struct HelpView: View {
    @Environment(\.dismiss) var dismiss
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Help").font(.largeTitle.bold())
            Group {
                Text("• Today: see one body part, thank Allah, and tap the button to grow your streak.")
                Text("• Body and Diseases: browse 100+ diseases by body part with Indian names, a short problem summary and YouTube video or short links.")
                Text("• AI Prompts: copy ready-made prompts into Claude or any AI assistant.")
                Text("• Reminders: choose 8 AM, 10 AM, 12 PM, 2 PM, 4 PM, 5 PM, 6 PM or 8 PM. At least one is always on.")
                Text("• Streak: thank Allah at least once per day. Missing a day resets it.")
                Text("• Notifications not showing? System Settings > Notifications > Shukr.")
            }
            Spacer()
            HStack { Spacer(); Button("Close") { dismiss() }.keyboardShortcut(.defaultAction) }
        }
        .padding(30)
        .frame(width: 560, height: 440)
    }
}

// MARK: - Onboarding
struct OnboardingView: View {
    @EnvironmentObject var store: Store
    @State private var page = 0

    let pages: [(String, String, String)] = [
        ("heart.fill", "Assalamu Alaikum", "Shukr helps you pause every day and thank Allah for the gift of good health."),
        ("figure.stand", "Know what you are spared from", "Browse 100+ diseases by body part, with Indian names and simple explanations. Each one is a reminder to say Alhamdulillah."),
        ("flame.fill", "Build a daily streak", "Tap once a day to thank Allah. Watch your streak grow."),
        ("bell.fill", "Gentle reminders", "Choose from 8 AM to 8 PM. At least one daily notification stays on.")
    ]

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: pages[page].0).font(.system(size: 72)).foregroundStyle(.green)
            Text(pages[page].1).font(.largeTitle.bold())
            Text(pages[page].2).font(.title3).multilineTextAlignment(.center)
                .frame(maxWidth: 520).foregroundStyle(.secondary)
            Text(gratitudeDua).font(.title)
            Spacer()
            HStack {
                ForEach(0..<pages.count, id: \.self) { i in
                    Circle().fill(i == page ? Color.green : Color.gray.opacity(0.4)).frame(width: 8, height: 8)
                }
            }
            Button(page == pages.count - 1 ? "Get started" : "Next") {
                if page == pages.count - 1 {
                    store.requestAndSchedule()
                    store.onboarded = true
                } else { page += 1 }
            }
            .buttonStyle(.borderedProminent).controlSize(.large)
            .keyboardShortcut(.defaultAction)
            .padding(.bottom, 30)
        }
        .padding()
    }
}
