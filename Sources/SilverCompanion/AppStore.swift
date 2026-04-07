import Foundation
import SwiftUI
import UserNotifications
#if os(iOS)
import AVFoundation
import UIKit
#elseif os(macOS)
import AppKit
#endif

@MainActor
final class AppStore: ObservableObject {
    @Published private(set) var data: AppData
    @Published var selectedElderTab: ElderTab = .home
    @Published var selectedFamilyTab: FamilyTab = .dashboard
    @Published var banner: BannerMessage?
    @Published var showHelpSheet = false

    private let storageURL: URL
    private let supportPhone = "400-820-8899"
    private let speechManager = SpeechManager()

    init() {
        storageURL = Self.makeStorageURL()
        data = Self.load(from: storageURL)
        NotificationManager.shared.requestPermission()
        NotificationManager.shared.schedule(reminders: data.medicationReminders)
    }

    var currentRole: UserRole? {
        data.profile.currentRole
    }

    var elderName: String {
        data.profile.elderName
    }

    var elderPhone: String {
        data.profile.elderPhone
    }

    var familyName: String {
        data.profile.familyName
    }

    var familyPhone: String {
        data.profile.familyPhone
    }

    var familyRelation: String {
        data.profile.familyRelation
    }

    var guidedModeEnabled: Bool {
        data.profile.guidedModeEnabled
    }

    var primaryFamilyContact: FamilyContact? {
        data.familyContacts.first(where: \.isPrimary)
    }

    var pendingReminderCount: Int {
        data.medicationReminders.filter { !$0.takenToday }.count
    }

    var completedReminderCount: Int {
        data.medicationReminders.filter(\.takenToday).count
    }

    var activeServiceCount: Int {
        data.serviceRequests.filter { $0.status != .finished }.count
    }

    var openTaskCount: Int {
        data.careTasks.filter { !$0.isDone }.count
    }

    var importantNoticeCount: Int {
        data.careNotices.filter { $0.level == .important }.count
    }

    var nextReminder: MedicationReminder? {
        data.medicationReminders.sorted { $0.time.sortValue < $1.time.sortValue }.first(where: { !$0.takenToday })
    }

    var nextRevisit: HealthRecord? {
        data.healthRecords.sorted { $0.revisitDate < $1.revisitDate }.first
    }

    var visibleTasks: [CareTask] {
        data.careTasks.sorted { lhs, rhs in
            if lhs.isDone != rhs.isDone {
                return !lhs.isDone && rhs.isDone
            }
            return lhs.dueDate < rhs.dueDate
        }
    }

    var visibleNotices: [CareNotice] {
        data.careNotices.sorted { lhs, rhs in
            if lhs.level != rhs.level {
                return lhs.level == .important && rhs.level == .normal
            }
            return lhs.createdAt > rhs.createdAt
        }
    }

    var todayGreeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 6..<12:
            return "早上好"
        case 12..<18:
            return "下午好"
        default:
            return "晚上好"
        }
    }

    var narrationText: String {
        switch currentRole {
        case .elder:
            switch selectedElderTab {
            case .home:
                return "\(elderName)，今天还有 \(pendingReminderCount) 个吃药提醒，\(openTaskCount) 个家人事项。"
            case .health:
                return "吃药页面。今天已完成 \(completedReminderCount) 项，还有 \(pendingReminderCount) 项待完成。"
            case .services:
                return "服务页面。当前有 \(activeServiceCount) 个服务处理中。"
            case .family:
                return "家人页面。可以点开联系人查看详情，并能返回上一页。"
            case .me:
                return "我的页面。这里可以看到个人信息和设定入口。"
            }
        case .family:
            switch selectedFamilyTab {
            case .dashboard:
                return "家人端首页。当前有 \(openTaskCount) 个待办，\(importantNoticeCount) 个重点注意。"
            case .elder:
                return "老人页面。这里可以看老人资料、提醒和常用联系人。"
            case .tasks:
                return "事项页面。可以给老人新增事项和重点注意。"
            case .me:
                return "我的页面。这里可以看到绑定信息和个人身份。"
            case .settings:
                return "设定页面。这里可以切换身份和调整陪伴模式。"
            }
        case .none:
            return "请选择当前身份。"
        }
    }

    func chooseRole(_ role: UserRole) {
        data.profile.currentRole = role
        if role == .elder {
            selectedElderTab = .home
        } else {
            selectedFamilyTab = .dashboard
        }
        save()
        showBanner(
            title: role == .elder ? "已进入老人端" : "已进入家人端",
            detail: role == .elder ? "可查看吃药、服务和家人提醒。" : "可给老人设置事项和注意。",
            style: .success
        )
    }

    func switchRole() {
        switch currentRole {
        case .elder:
            chooseRole(.family)
        case .family:
            chooseRole(.elder)
        case .none:
            break
        }
    }

    func resetRoleSelection() {
        data.profile.currentRole = nil
        save()
        showBanner(title: "请重新选择身份", detail: "已回到身份选择页。", style: .success)
    }

    func switchElderTab(_ tab: ElderTab) {
        selectedElderTab = tab
    }

    func switchFamilyTab(_ tab: FamilyTab) {
        selectedFamilyTab = tab
    }

    func openHelp() {
        showHelpSheet = true
    }

    func closeHelp() {
        showHelpSheet = false
    }

    func speakCurrentPage() {
        speechManager.speak(narrationText)
        showBanner(title: "已开始朗读", detail: "系统正在读出本页重点。", style: .success)
    }

    func setGuidedMode(_ enabled: Bool) {
        data.profile.guidedModeEnabled = enabled
        logActivity(
            title: enabled ? "陪伴模式已开启" : "简洁模式已开启",
            detail: enabled ? "标题和返回路径更明显。" : "页面更精简。",
            kind: .support
        )
        save()
    }

    func toggleGuidedMode() {
        setGuidedMode(!guidedModeEnabled)
        showBanner(
            title: guidedModeEnabled ? "陪伴模式开启" : "简洁模式开启",
            detail: guidedModeEnabled ? "界面说明会更多。" : "界面会更紧凑。",
            style: .success
        )
    }

    func markReminderTaken(_ reminder: MedicationReminder) {
        guard let index = data.medicationReminders.firstIndex(where: { $0.id == reminder.id }) else { return }
        data.medicationReminders[index].lastTakenAt = Date()
        logActivity(title: "已记录服药", detail: reminder.name, kind: .health)
        save()
        showBanner(title: "已记录", detail: "\(reminder.name) 已标记为吃过。", style: .success)
    }

    func addReminder(name: String, dosage: String, purpose: String, notes: String, time: Date, caregiverSync: Bool) {
        let components = Calendar.current.dateComponents([.hour, .minute], from: time)
        let reminder = MedicationReminder(
            name: name,
            dosage: dosage,
            purpose: purpose,
            notes: notes,
            time: ReminderTime(hour: components.hour ?? 8, minute: components.minute ?? 0),
            caregiverSync: caregiverSync,
            lastTakenAt: nil
        )
        data.medicationReminders.append(reminder)
        data.medicationReminders.sort { $0.time.sortValue < $1.time.sortValue }
        logActivity(title: "新增吃药提醒", detail: "\(name) \(reminder.time.displayText)", kind: .health)
        save()
        NotificationManager.shared.schedule(reminders: data.medicationReminders)
        showBanner(title: "已保存", detail: "新的吃药提醒已经加入。", style: .success)
    }

    func addServiceRequest(kind: ServiceKind, scheduledAt: Date, address: String, notes: String) {
        let request = ServiceRequest(
            kind: kind,
            scheduledAt: scheduledAt,
            address: address,
            notes: notes,
            status: .received,
            contactName: "平台客服",
            contactPhone: supportPhone
        )
        data.serviceRequests.insert(request, at: 0)
        logActivity(title: "已提交\(kind.rawValue)", detail: scheduledAt.appDayTimeText, kind: .services)
        save()
        showBanner(title: "已提交", detail: "\(kind.rawValue)申请已收到。", style: .success)
    }

    func advanceService(_ request: ServiceRequest) {
        guard let index = data.serviceRequests.firstIndex(where: { $0.id == request.id }),
              let next = data.serviceRequests[index].status.next else { return }
        data.serviceRequests[index].status = next
        logActivity(title: "\(request.kind.rawValue)更新", detail: next.rawValue, kind: .services)
        save()
        showBanner(title: "状态已更新", detail: "\(request.kind.rawValue) \(next.rawValue)。", style: .success)
    }

    func addCareTask(title: String, detail: String, dueDate: Date) {
        let task = CareTask(
            title: title,
            detail: detail,
            dueDate: dueDate,
            createdBy: familyName,
            isDone: false
        )
        data.careTasks.insert(task, at: 0)
        logActivity(title: "新增家人事项", detail: title, kind: .family)
        save()
        showBanner(title: "事项已添加", detail: "老人端会看到这条事项。", style: .success)
    }

    func toggleTaskDone(_ task: CareTask) {
        guard let index = data.careTasks.firstIndex(where: { $0.id == task.id }) else { return }
        data.careTasks[index].isDone.toggle()
        logActivity(
            title: data.careTasks[index].isDone ? "事项已完成" : "事项重新打开",
            detail: task.title,
            kind: .family
        )
        save()
    }

    func addCareNotice(title: String, detail: String, level: NoticeLevel) {
        let notice = CareNotice(
            title: title,
            detail: detail,
            level: level,
            createdBy: familyName,
            createdAt: Date()
        )
        data.careNotices.insert(notice, at: 0)
        logActivity(title: "新增注意事项", detail: title, kind: .family)
        save()
        showBanner(title: "注意已添加", detail: "老人端首页会同步显示。", style: .success)
    }

    func callPrimaryFamilyContact() {
        guard let primaryFamilyContact else {
            showBanner(title: "暂无主要联系人", detail: "可先联系客服。", style: .warning)
            return
        }
        call(contact: primaryFamilyContact)
    }

    func call(contact: FamilyContact) {
        openPhoneNumber(contact.phone)
        showBanner(title: "正在联系", detail: contact.name, style: .success)
    }

    func callElder() {
        openPhoneNumber(elderPhone)
        showBanner(title: "正在联系老人", detail: elderName, style: .success)
    }

    func callSupportHotline() {
        openPhoneNumber(supportPhone)
        showBanner(title: "正在联系客服", detail: "如未接通会安排回呼。", style: .success)
    }

    func requestFamilyAssistance(topic: String) {
        let target = primaryFamilyContact?.name ?? familyName
        logActivity(title: "已通知家人", detail: topic, kind: .family)
        save()
        showBanner(title: "已发出请求", detail: "已通知 \(target)。", style: .success)
    }

    func runSafetyCheckDemo() {
        logActivity(title: "已触发二次确认", detail: "高风险操作已暂停。", kind: .safety)
        save()
        showBanner(title: "已暂停操作", detail: "请先联系家人确认。", style: .warning)
    }

    func triggerEmergencyHelp() {
        logActivity(title: "已发起求助", detail: "平台会优先联系家人。", kind: .safety)
        save()
        showBanner(title: "求助已发出", detail: "请保持电话畅通。", style: .warning)
        if let primaryFamilyContact {
            openPhoneNumber(primaryFamilyContact.phone)
        } else {
            callSupportHotline()
        }
    }

    func openPhoneNumber(_ phone: String) {
        let cleaned = phone.replacingOccurrences(of: " ", with: "")
        let candidates = [
            "tel://\(cleaned)",
            "facetime-audio://\(cleaned)"
        ]

        for raw in candidates {
            guard let url = URL(string: raw) else { continue }
            #if os(iOS)
            if UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
                return
            }
            #elseif os(macOS)
            if NSWorkspace.shared.open(url) {
                return
            }
            #endif
        }

        #if os(iOS)
        UIPasteboard.general.string = phone
        #elseif os(macOS)
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(phone, forType: .string)
        #endif
    }

    private func showBanner(title: String, detail: String, style: BannerMessage.Style) {
        let message = BannerMessage(title: title, detail: detail, style: style)
        banner = message
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(3))
            if banner?.id == message.id {
                banner = nil
            }
        }
    }

    private func logActivity(title: String, detail: String, kind: ActivityKind) {
        data.activityLog.insert(
            ActivityLogItem(title: title, detail: detail, happenedAt: Date(), kind: kind),
            at: 0
        )
        data.activityLog = Array(data.activityLog.prefix(40))
    }

    private func save() {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        do {
            let encoded = try encoder.encode(data)
            try encoded.write(to: storageURL, options: .atomic)
        } catch {
            showBanner(title: "保存失败", detail: "本地数据暂未写入。", style: .warning)
        }
    }

    private static func makeStorageURL() -> URL {
        let fileManager = FileManager.default
        let baseDirectory = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        let folder = baseDirectory.appendingPathComponent("SilverCompanion", isDirectory: true)
        try? fileManager.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.appendingPathComponent("app-data.json")
    }

    private static func load(from url: URL) -> AppData {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let data = try? Data(contentsOf: url),
              let stored = try? decoder.decode(AppData.self, from: data) else {
            return .sample
        }
        return stored
    }
}

#if os(iOS)
@MainActor
private final class SpeechManager {
    private let synthesizer = AVSpeechSynthesizer()

    func speak(_ text: String) {
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "zh-CN")
        utterance.rate = 0.46
        synthesizer.stopSpeaking(at: .immediate)
        synthesizer.speak(utterance)
    }
}
#elseif os(macOS)
@MainActor
private final class SpeechManager {
    private let synthesizer = NSSpeechSynthesizer()

    func speak(_ text: String) {
        synthesizer.stopSpeaking()
        synthesizer.startSpeaking(text)
    }
}
#endif

@MainActor
private final class NotificationManager {
    static let shared = NotificationManager()
    private let center = UNUserNotificationCenter.current()

    private init() {}

    func requestPermission() {
        center.requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    func schedule(reminders: [MedicationReminder]) {
        let identifiers = reminders.map { "med-\($0.id.uuidString)" }
        center.removePendingNotificationRequests(withIdentifiers: identifiers)

        for reminder in reminders {
            let content = UNMutableNotificationContent()
            content.title = "吃药提醒"
            content.body = "\(reminder.name) \(reminder.dosage)"
            content.sound = .default

            var components = DateComponents()
            components.hour = reminder.time.hour
            components.minute = reminder.time.minute

            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            let request = UNNotificationRequest(
                identifier: "med-\(reminder.id.uuidString)",
                content: content,
                trigger: trigger
            )
            center.add(request)
        }
    }
}
