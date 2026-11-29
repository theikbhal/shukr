import SwiftUI
import UserNotifications

final class Store: ObservableObject {
    static let slots: [Int] = [8, 10, 12, 14, 16, 17, 18, 20]
    private let d = UserDefaults.standard

    @Published var onboarded: Bool { didSet { d.set(onboarded, forKey: "onboarded") } }
    @Published var streak: Int { didSet { d.set(streak, forKey: "streak") } }
    @Published var best: Int { didSet { d.set(best, forKey: "best") } }
    @Published var total: Int { didSet { d.set(total, forKey: "total") } }
    @Published var lastThanked: String { didSet { d.set(lastThanked, forKey: "last") } }
    @Published var hours: [Int] { didSet { d.set(hours, forKey: "hours") } }
    @Published var showHelp = false

    init() {
        onboarded = d.bool(forKey: "onboarded")
        streak = d.integer(forKey: "streak")
        best = d.integer(forKey: "best")
        total = d.integer(forKey: "total")
        lastThanked = d.string(forKey: "last") ?? ""
        let saved = (d.array(forKey: "hours") as? [Int]) ?? [8]
        hours = saved.isEmpty ? [8] : saved
    }

    static func key(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        return f.string(from: date)
    }

    private var todayKey: String { Store.key(Date()) }
    private var yesterdayKey: String {
        Store.key(Calendar.current.date(byAdding: .day, value: -1, to: Date())!)
    }

    var thankedToday: Bool { lastThanked == todayKey }
    var currentStreak: Int { (lastThanked == todayKey || lastThanked == yesterdayKey) ? streak : 0 }

    func thank() {
        guard !thankedToday else { return }
        streak = (lastThanked == yesterdayKey) ? streak + 1 : 1
        best = max(best, streak)
        total += 1
        lastThanked = todayKey
    }

    // MARK: Notifications (always at least one)
    private let messages = [
        "Pause and say Alhamdulillah for your health.",
        "Your eyes, heart, lungs, kidneys all working. Thank Allah.",
        "Good health is a blessing. Say Alhamdulillah.",
        "Take a breath. Thank Allah for the gift of afiyah.",
        "Tap to thank Allah and keep your streak alive."
    ]

    func requestAndSchedule() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in
            self.schedule()
        }
    }

    func schedule() {
        let c = UNUserNotificationCenter.current()
        c.removeAllPendingNotificationRequests()
        for h in hours {
            let content = UNMutableNotificationContent()
            content.title = "Alhamdulillah 🤲"
            content.body = messages[h % messages.count]
            content.sound = .default
            var dc = DateComponents()
            dc.hour = h
            dc.minute = 0
            let trigger = UNCalendarNotificationTrigger(dateMatching: dc, repeats: true)
            c.add(UNNotificationRequest(identifier: "shukr-\(h)", content: content, trigger: trigger))
        }
    }

    func toggle(_ h: Int) {
        if hours.contains(h) {
            if hours.count > 1 { hours.removeAll { $0 == h } }   // keep minimum one
        } else {
            hours.append(h)
            hours.sort()
        }
        schedule()
    }

    static func label(_ h: Int) -> String {
        let suffix = h >= 12 ? "PM" : "AM"
        let n = h % 12 == 0 ? 12 : h % 12
        return "\(n):00 \(suffix)"
    }
}
