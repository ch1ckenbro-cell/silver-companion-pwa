import Foundation

enum UserRole: String, CaseIterable, Identifiable, Codable, Hashable {
    case elder
    case family

    var id: String { rawValue }

    var title: String {
        switch self {
        case .elder:
            return "我是老人"
        case .family:
            return "我是家人"
        }
    }

    var subtitle: String {
        switch self {
        case .elder:
            return "看提醒、叫服务、联系家人"
        case .family:
            return "帮老人设提醒、写事项、留注意"
        }
    }

    var icon: String {
        switch self {
        case .elder:
            return "figure.and.child.holdinghands"
        case .family:
            return "person.2.badge.gearshape.fill"
        }
    }
}

enum ElderTab: String, CaseIterable, Identifiable, Codable {
    case home
    case health
    case services
    case family
    case me

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home:
            return "首页"
        case .health:
            return "吃药"
        case .services:
            return "服务"
        case .family:
            return "家人"
        case .me:
            return "我的"
        }
    }

    var icon: String {
        switch self {
        case .home:
            return "house.fill"
        case .health:
            return "pills.fill"
        case .services:
            return "square.grid.2x2.fill"
        case .family:
            return "person.2.fill"
        case .me:
            return "person.crop.circle.fill"
        }
    }
}

enum FamilyTab: String, CaseIterable, Identifiable, Codable {
    case dashboard
    case elder
    case tasks
    case me
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .dashboard:
            return "首页"
        case .elder:
            return "老人"
        case .tasks:
            return "事项"
        case .me:
            return "我的"
        case .settings:
            return "设定"
        }
    }

    var icon: String {
        switch self {
        case .dashboard:
            return "house.fill"
        case .elder:
            return "heart.text.square.fill"
        case .tasks:
            return "checklist"
        case .me:
            return "person.crop.circle.fill"
        case .settings:
            return "gearshape.fill"
        }
    }
}

struct ReminderTime: Codable, Hashable {
    var hour: Int
    var minute: Int
}

struct MedicationReminder: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var dosage: String
    var purpose: String
    var notes: String
    var time: ReminderTime
    var caregiverSync: Bool
    var lastTakenAt: Date?
}

struct HealthRecord: Identifiable, Codable, Hashable {
    var id = UUID()
    var title: String
    var hospital: String
    var doctor: String
    var summary: String
    var revisitDate: Date
}

enum ServiceKind: String, CaseIterable, Codable, Identifiable {
    case meal = "助餐"
    case medicine = "买药"
    case housework = "家政"
    case escort = "陪诊"
    case bill = "缴费"
    case travel = "出行"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .meal:
            return "fork.knife"
        case .medicine:
            return "cross.case.fill"
        case .housework:
            return "sparkles"
        case .escort:
            return "stethoscope"
        case .bill:
            return "doc.text.fill"
        case .travel:
            return "car.fill"
        }
    }

    var hint: String {
        switch self {
        case .meal:
            return "送饭到家"
        case .medicine:
            return "代买代送"
        case .housework:
            return "上门帮忙"
        case .escort:
            return "陪同看病"
        case .bill:
            return "常用缴费"
        case .travel:
            return "帮叫车"
        }
    }
}

enum RequestStatus: String, CaseIterable, Codable {
    case received = "已收到"
    case scheduled = "已安排"
    case onTheWay = "进行中"
    case finished = "已完成"

    var next: RequestStatus? {
        switch self {
        case .received:
            return .scheduled
        case .scheduled:
            return .onTheWay
        case .onTheWay:
            return .finished
        case .finished:
            return nil
        }
    }
}

struct ServiceRequest: Identifiable, Codable, Hashable {
    var id = UUID()
    var kind: ServiceKind
    var scheduledAt: Date
    var address: String
    var notes: String
    var status: RequestStatus
    var contactName: String
    var contactPhone: String
}

struct FamilyContact: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var relation: String
    var phone: String
    var supportScope: String
    var isPrimary: Bool
}

enum NoticeLevel: String, CaseIterable, Codable, Identifiable {
    case normal
    case important

    var id: String { rawValue }

    var title: String {
        switch self {
        case .normal:
            return "普通提醒"
        case .important:
            return "重点注意"
        }
    }
}

struct CareTask: Identifiable, Codable, Hashable {
    var id = UUID()
    var title: String
    var detail: String
    var dueDate: Date
    var createdBy: String
    var isDone: Bool
}

struct CareNotice: Identifiable, Codable, Hashable {
    var id = UUID()
    var title: String
    var detail: String
    var level: NoticeLevel
    var createdBy: String
    var createdAt: Date
}

enum ActivityKind: String, Codable {
    case health
    case services
    case family
    case safety
    case support
}

struct ActivityLogItem: Identifiable, Codable, Hashable {
    var id = UUID()
    var title: String
    var detail: String
    var happenedAt: Date
    var kind: ActivityKind
}

struct SupportLesson: Identifiable, Codable, Hashable {
    var id = UUID()
    var title: String
    var summary: String
    var steps: [String]
}

struct AppProfile: Codable, Hashable {
    var elderName: String
    var elderPhone: String
    var familyName: String
    var familyPhone: String
    var familyRelation: String
    var city: String
    var neighborhood: String
    var guidedModeEnabled: Bool
    var currentRole: UserRole?

    enum CodingKeys: String, CodingKey {
        case elderName
        case elderPhone
        case familyName
        case familyPhone
        case familyRelation
        case city
        case neighborhood
        case guidedModeEnabled
        case currentRole
    }

    init(
        elderName: String,
        elderPhone: String,
        familyName: String,
        familyPhone: String,
        familyRelation: String,
        city: String,
        neighborhood: String,
        guidedModeEnabled: Bool,
        currentRole: UserRole?
    ) {
        self.elderName = elderName
        self.elderPhone = elderPhone
        self.familyName = familyName
        self.familyPhone = familyPhone
        self.familyRelation = familyRelation
        self.city = city
        self.neighborhood = neighborhood
        self.guidedModeEnabled = guidedModeEnabled
        self.currentRole = currentRole
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        elderName = try container.decodeIfPresent(String.self, forKey: .elderName) ?? "张阿姨"
        elderPhone = try container.decodeIfPresent(String.self, forKey: .elderPhone) ?? "13600136000"
        familyName = try container.decodeIfPresent(String.self, forKey: .familyName) ?? "李婷"
        familyPhone = try container.decodeIfPresent(String.self, forKey: .familyPhone) ?? "13800138000"
        familyRelation = try container.decodeIfPresent(String.self, forKey: .familyRelation) ?? "女儿"
        city = try container.decodeIfPresent(String.self, forKey: .city) ?? "上海"
        neighborhood = try container.decodeIfPresent(String.self, forKey: .neighborhood) ?? "长宁区新华路街道"
        guidedModeEnabled = try container.decodeIfPresent(Bool.self, forKey: .guidedModeEnabled) ?? true
        currentRole = try container.decodeIfPresent(UserRole.self, forKey: .currentRole)
    }

    static var sample: AppProfile {
        AppProfile(
            elderName: "张阿姨",
            elderPhone: "13600136000",
            familyName: "李婷",
            familyPhone: "13800138000",
            familyRelation: "女儿",
            city: "上海",
            neighborhood: "长宁区新华路街道",
            guidedModeEnabled: true,
            currentRole: nil
        )
    }
}

struct BannerMessage: Identifiable, Equatable {
    enum Style {
        case success
        case warning
    }

    var id = UUID()
    var title: String
    var detail: String
    var style: Style
}

struct AppData: Codable {
    var profile: AppProfile
    var medicationReminders: [MedicationReminder]
    var healthRecords: [HealthRecord]
    var serviceRequests: [ServiceRequest]
    var familyContacts: [FamilyContact]
    var careTasks: [CareTask]
    var careNotices: [CareNotice]
    var activityLog: [ActivityLogItem]
    var supportLessons: [SupportLesson]

    enum CodingKeys: String, CodingKey {
        case profile
        case medicationReminders
        case healthRecords
        case serviceRequests
        case familyContacts
        case careTasks
        case careNotices
        case activityLog
        case supportLessons
    }

    init(
        profile: AppProfile,
        medicationReminders: [MedicationReminder],
        healthRecords: [HealthRecord],
        serviceRequests: [ServiceRequest],
        familyContacts: [FamilyContact],
        careTasks: [CareTask],
        careNotices: [CareNotice],
        activityLog: [ActivityLogItem],
        supportLessons: [SupportLesson]
    ) {
        self.profile = profile
        self.medicationReminders = medicationReminders
        self.healthRecords = healthRecords
        self.serviceRequests = serviceRequests
        self.familyContacts = familyContacts
        self.careTasks = careTasks
        self.careNotices = careNotices
        self.activityLog = activityLog
        self.supportLessons = supportLessons
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        profile = try container.decodeIfPresent(AppProfile.self, forKey: .profile) ?? .sample
        medicationReminders = try container.decodeIfPresent([MedicationReminder].self, forKey: .medicationReminders) ?? []
        healthRecords = try container.decodeIfPresent([HealthRecord].self, forKey: .healthRecords) ?? []
        serviceRequests = try container.decodeIfPresent([ServiceRequest].self, forKey: .serviceRequests) ?? []
        familyContacts = try container.decodeIfPresent([FamilyContact].self, forKey: .familyContacts) ?? []
        careTasks = try container.decodeIfPresent([CareTask].self, forKey: .careTasks) ?? []
        careNotices = try container.decodeIfPresent([CareNotice].self, forKey: .careNotices) ?? []
        activityLog = try container.decodeIfPresent([ActivityLogItem].self, forKey: .activityLog) ?? []
        supportLessons = try container.decodeIfPresent([SupportLesson].self, forKey: .supportLessons) ?? []
    }
}

extension AppData {
    static var sample: AppData {
        let calendar = Calendar.current
        let now = Date()

        return AppData(
            profile: .sample,
            medicationReminders: [
                MedicationReminder(
                    name: "缬沙坦",
                    dosage: "80mg 1片",
                    purpose: "早晨降压",
                    notes: "饭后吃",
                    time: ReminderTime(hour: 8, minute: 0),
                    caregiverSync: true,
                    lastTakenAt: nil
                ),
                MedicationReminder(
                    name: "二甲双胍",
                    dosage: "500mg 1片",
                    purpose: "晚饭后控糖",
                    notes: "饭后吃",
                    time: ReminderTime(hour: 19, minute: 30),
                    caregiverSync: true,
                    lastTakenAt: nil
                )
            ],
            healthRecords: [
                HealthRecord(
                    title: "高血压复诊",
                    hospital: "光华医院",
                    doctor: "王医生",
                    summary: "血压稳定，继续规律吃药。",
                    revisitDate: calendar.date(byAdding: .day, value: 6, to: now) ?? now
                )
            ],
            serviceRequests: [
                ServiceRequest(
                    kind: .meal,
                    scheduledAt: calendar.date(byAdding: .hour, value: 3, to: now) ?? now,
                    address: "新华路 188 弄 6 号",
                    notes: "少油少盐",
                    status: .scheduled,
                    contactName: "社区助餐站",
                    contactPhone: "021-5558-1200"
                ),
                ServiceRequest(
                    kind: .escort,
                    scheduledAt: calendar.date(byAdding: .day, value: 1, to: now) ?? now,
                    address: "新华路 188 弄 6 号",
                    notes: "上午陪诊",
                    status: .received,
                    contactName: "陪诊协调员",
                    contactPhone: "021-5558-2220"
                )
            ],
            familyContacts: [
                FamilyContact(
                    name: "李婷",
                    relation: "女儿",
                    phone: "13800138000",
                    supportScope: "挂号、缴费、提醒",
                    isPrimary: true
                ),
                FamilyContact(
                    name: "李峰",
                    relation: "儿子",
                    phone: "13900139000",
                    supportScope: "陪诊、出行、应急处理",
                    isPrimary: false
                ),
                FamilyContact(
                    name: "周社工",
                    relation: "社区",
                    phone: "021-5558-8899",
                    supportScope: "助餐、家政、政策咨询",
                    isPrimary: false
                )
            ],
            careTasks: [
                CareTask(
                    title: "周五复诊",
                    detail: "记得带医保卡和检查单。",
                    dueDate: calendar.date(byAdding: .day, value: 2, to: now) ?? now,
                    createdBy: "李婷",
                    isDone: false
                ),
                CareTask(
                    title: "量血压",
                    detail: "晚饭后测一次，写在记录本上。",
                    dueDate: calendar.date(byAdding: .hour, value: 8, to: now) ?? now,
                    createdBy: "李婷",
                    isDone: false
                )
            ],
            careNotices: [
                CareNotice(
                    title: "晚上别忘了喝水",
                    detail: "服药后半小时补一杯温水。",
                    level: .normal,
                    createdBy: "李婷",
                    createdAt: now
                ),
                CareNotice(
                    title: "陌生电话不要转账",
                    detail: "接到要求转钱的电话先联系家人。",
                    level: .important,
                    createdBy: "李婷",
                    createdAt: now
                )
            ],
            activityLog: [
                ActivityLogItem(
                    title: "李婷新增了提醒",
                    detail: "已添加“周五复诊”。",
                    happenedAt: now,
                    kind: .family
                ),
                ActivityLogItem(
                    title: "明日陪诊",
                    detail: "陪诊申请已提交。",
                    happenedAt: now,
                    kind: .services
                )
            ],
            supportLessons: [
                SupportLesson(
                    title: "不会操作怎么办",
                    summary: "先找家人，再找客服。",
                    steps: [
                        "先点底部求助",
                        "选家人或客服",
                        "等电话回呼"
                    ]
                )
            ]
        )
    }
}
