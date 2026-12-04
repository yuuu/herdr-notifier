import AppKit
import UserNotifications

// Usage: HerdrNotifier <title> <subtitle> <body> [<action name> <action args JSON>]
// Clicking the notification brings Herdr to the front and, if an action was given,
// runs it with `herdr-app do <action name> <action args JSON>`.
let herdrBundleID = "dev.herdr.app"

final class Delegate: NSObject, NSApplicationDelegate, UNUserNotificationCenterDelegate {
    let center = UNUserNotificationCenter.current()

    func applicationDidFinishLaunching(_ note: Notification) {
        center.delegate = self
        let args = Array(CommandLine.arguments.dropFirst())
        guard !args.isEmpty else {
            // Launched by a click on a notification: wait for the response, then quit.
            DispatchQueue.main.asyncAfter(deadline: .now() + 5) { NSApp.terminate(nil) }
            return
        }
        center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
            guard granted else {
                FileHandle.standardError.write("Notifications are not allowed for HerdrNotifier\n".data(using: .utf8)!)
                exit(3)
            }
            let content = UNMutableNotificationContent()
            content.title = args[0]
            if args.count > 1 { content.subtitle = args[1] }
            if args.count > 2 { content.body = args[2] }
            if args.count > 3, !args[3].isEmpty {
                content.userInfo = ["action": args[3], "args": args.count > 4 ? args[4] : "{}"]
            }
            let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
            self.center.add(request) { _ in
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) { NSApp.terminate(nil) }
            }
        }
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
                                withCompletionHandler done: @escaping () -> Void) {
        if let herdr = NSWorkspace.shared.urlForApplication(withBundleIdentifier: herdrBundleID) {
            NSWorkspace.shared.openApplication(at: herdr, configuration: NSWorkspace.OpenConfiguration())
            let info = response.notification.request.content.userInfo
            if let action = info["action"] as? String {
                let task = Process()
                // herdr-app is the Herdr.app executable itself.
                task.executableURL = herdr.appendingPathComponent("Contents/MacOS/Herdr")
                task.arguments = ["do", action, (info["args"] as? String) ?? "{}"]
                try? task.run()
                task.waitUntilExit()
            }
        }
        done()
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { NSApp.terminate(nil) }
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler done: @escaping (UNNotificationPresentationOptions) -> Void) {
        done([.banner, .sound])
    }
}

let app = NSApplication.shared
let delegate = Delegate()
app.delegate = delegate
app.setActivationPolicy(.prohibited)
app.run()
