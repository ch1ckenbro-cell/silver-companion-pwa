import SwiftUI

struct RootView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        ZStack(alignment: .top) {
            AppTheme.background
                .ignoresSafeArea()

            switch store.currentRole {
            case .elder:
                ElderTabRoot()
            case .family:
                FamilyTabRoot()
            case .none:
                RoleSelectionView()
            }

            if let banner = store.banner {
                BannerView(message: banner)
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .sheet(isPresented: $store.showHelpSheet) {
            HelpSheetView()
                .environmentObject(store)
        }
    }
}

private struct RoleSelectionView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("银龄全景助手")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(AppTheme.softInk)

                    Text("请选择身份")
                        .font(.system(size: 38, weight: .bold))
                        .foregroundStyle(AppTheme.ink)

                    Text("先分清是老人端还是家人端，再进入对应功能。")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(AppTheme.softInk)
                }
                .appCard()

                RoleCard(role: .elder) {
                    store.chooseRole(.elder)
                }

                RoleCard(role: .family) {
                    store.chooseRole(.family)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("这版新加了什么")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(AppTheme.ink)

                    SelectionBullet(text: "老人端新增“我的”页面")
                    SelectionBullet(text: "家人端新增“我的”和“设定”")
                    SelectionBullet(text: "家人可给老人添加事项和注意")
                    SelectionBullet(text: "联系人详情现在可正常返回")
                }
                .appCard()
            }
            .padding(16)
        }
    }
}

private struct ElderTabRoot: View {
    @EnvironmentObject private var store: AppStore
    @State private var showEmergencyConfirmation = false

    var body: some View {
        TabView(selection: $store.selectedElderTab) {
            NavigationStack {
                ElderHomeView()
            }
            .tag(ElderTab.home)
            .tabItem {
                Label(ElderTab.home.title, systemImage: ElderTab.home.icon)
            }

            NavigationStack {
                ElderHealthView()
            }
            .tag(ElderTab.health)
            .tabItem {
                Label(ElderTab.health.title, systemImage: ElderTab.health.icon)
            }

            NavigationStack {
                ElderServicesView()
            }
            .tag(ElderTab.services)
            .tabItem {
                Label(ElderTab.services.title, systemImage: ElderTab.services.icon)
            }

            NavigationStack {
                ElderFamilyView()
            }
            .tag(ElderTab.family)
            .tabItem {
                Label(ElderTab.family.title, systemImage: ElderTab.family.icon)
            }

            NavigationStack {
                ElderMeView()
            }
            .tag(ElderTab.me)
            .tabItem {
                Label(ElderTab.me.title, systemImage: ElderTab.me.icon)
            }
        }
        .tint(AppTheme.accent)
        .safeAreaInset(edge: .bottom) {
            ElderQuickBar(showEmergencyConfirmation: $showEmergencyConfirmation)
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 8)
                .background(.ultraThinMaterial)
        }
        .alert("现在需要帮助吗？", isPresented: $showEmergencyConfirmation) {
            Button("立即求助", role: .destructive) {
                store.triggerEmergencyHelp()
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("系统会先联系家人，再联系人工客服。")
        }
    }
}

private struct FamilyTabRoot: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        TabView(selection: $store.selectedFamilyTab) {
            NavigationStack {
                FamilyDashboardView()
            }
            .tag(FamilyTab.dashboard)
            .tabItem {
                Label(FamilyTab.dashboard.title, systemImage: FamilyTab.dashboard.icon)
            }

            NavigationStack {
                FamilyElderView()
            }
            .tag(FamilyTab.elder)
            .tabItem {
                Label(FamilyTab.elder.title, systemImage: FamilyTab.elder.icon)
            }

            NavigationStack {
                FamilyTasksView()
            }
            .tag(FamilyTab.tasks)
            .tabItem {
                Label(FamilyTab.tasks.title, systemImage: FamilyTab.tasks.icon)
            }

            NavigationStack {
                FamilyMeView()
            }
            .tag(FamilyTab.me)
            .tabItem {
                Label(FamilyTab.me.title, systemImage: FamilyTab.me.icon)
            }

            NavigationStack {
                FamilySettingsView()
            }
            .tag(FamilyTab.settings)
            .tabItem {
                Label(FamilyTab.settings.title, systemImage: FamilyTab.settings.icon)
            }
        }
        .tint(AppTheme.accent)
    }
}

private struct ElderHomeView: View {
    @EnvironmentObject private var store: AppStore
    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                PageHeader(title: "首页", subtitle: "先看今天最重要的事")

                HeroPanel(
                    title: "\(store.todayGreeting)，\(store.elderName)",
                    detail: store.nextReminder.map { "下一次吃药 \($0.time.displayText)" } ?? "今天暂无吃药提醒"
                )

                LazyVGrid(columns: columns, spacing: 12) {
                    MetricCard(title: "\(store.pendingReminderCount)", subtitle: "待吃药")
                    MetricCard(title: "\(store.openTaskCount)", subtitle: "家人事项")
                    MetricCard(title: "\(store.activeServiceCount)", subtitle: "服务处理中")
                    MetricCard(title: store.nextRevisit?.revisitDate.appDayText ?? "暂无", subtitle: "最近复诊")
                }

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "家人安排", subtitle: "家人给你设的事项")

                    if store.visibleTasks.isEmpty {
                        EmptyCard(text: "现在没有新的家人事项")
                    } else {
                        ForEach(Array(store.visibleTasks.prefix(3))) { task in
                            TaskCard(task: task, showsToggle: false)
                        }
                    }
                }
                .appCard()

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "注意提醒", subtitle: "家人特别留意的事")

                    if store.visibleNotices.isEmpty {
                        EmptyCard(text: "现在没有新的注意提醒")
                    } else {
                        ForEach(Array(store.visibleNotices.prefix(2))) { notice in
                            NoticeCard(notice: notice)
                        }
                    }
                }
                .appCard()
            }
            .padding(16)
        }
    }
}

private struct ElderHealthView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showingAddReminder = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                PageHeader(title: "吃药", subtitle: "点一下就能记录")

                HStack(spacing: 12) {
                    MiniPill(text: "待吃 \(store.pendingReminderCount)", background: AppTheme.goldSoft, foreground: AppTheme.ink)
                    MiniPill(text: "已吃 \(store.completedReminderCount)", background: AppTheme.accentSoft, foreground: AppTheme.accent)
                }

                ForEach(store.data.medicationReminders) { reminder in
                    ReminderCard(reminder: reminder)
                }

                if let revisit = store.nextRevisit {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader(title: "最近复诊", subtitle: revisit.hospital)

                        Text(revisit.title)
                            .font(.system(size: 22, weight: .bold))
                            .foregroundStyle(AppTheme.ink)

                        Text(revisit.revisitDate.appFullDayText)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(AppTheme.softInk)

                        Text(revisit.summary)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(AppTheme.softInk)
                    }
                    .appCard()
                }

                WideActionButton(title: "新增提醒", systemImage: "plus.circle.fill", background: AppTheme.accent) {
                    showingAddReminder = true
                }
            }
            .padding(16)
        }
        .sheet(isPresented: $showingAddReminder) {
            AddReminderSheet()
                .environmentObject(store)
        }
    }
}

private struct ElderServicesView: View {
    @EnvironmentObject private var store: AppStore
    @State private var selectedService: ServiceKind?
    private let columns = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                PageHeader(title: "服务", subtitle: "常用服务放在一起")

                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(ServiceKind.allCases) { kind in
                        ServiceShortcutCard(kind: kind) {
                            selectedService = kind
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "最近服务", subtitle: "可查看进度")

                    if store.data.serviceRequests.isEmpty {
                        EmptyCard(text: "还没有服务记录")
                    } else {
                        ForEach(store.data.serviceRequests) { request in
                            ServiceCard(request: request)
                        }
                    }
                }
                .appCard()
            }
            .padding(16)
        }
        .sheet(item: $selectedService) { kind in
            ServiceOrderSheet(kind: kind)
                .environmentObject(store)
        }
    }
}

private struct ElderFamilyView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                PageHeader(title: "家人", subtitle: "点开联系人可查看详情，再返回")

                if let primary = store.primaryFamilyContact {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("主要联系人")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(AppTheme.softInk)

                        Text(primary.name)
                            .font(.system(size: 32, weight: .bold))
                            .foregroundStyle(AppTheme.ink)

                        Text("\(primary.relation) · \(primary.phone)")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(AppTheme.softInk)
                    }
                    .appCard()
                }

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "联系人", subtitle: "点开后顶部可返回")

                    ForEach(store.data.familyContacts) { contact in
                        NavigationLink {
                            FamilyContactDetailView(contact: contact)
                        } label: {
                            ContactRow(contact: contact)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .appCard()
            }
            .padding(16)
        }
    }
}

private struct FamilyContactDetailView: View {
    @EnvironmentObject private var store: AppStore
    let contact: FamilyContact

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(contact.name)
                        .font(.system(size: 36, weight: .bold))
                        .foregroundStyle(AppTheme.ink)

                    Text("\(contact.relation) · \(contact.phone)")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(AppTheme.softInk)

                    Text(contact.supportScope)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(AppTheme.softInk)
                }
                .appCard()

                WideActionButton(title: "给\(contact.name)打电话", systemImage: "phone.fill", background: AppTheme.accent) {
                    store.call(contact: contact)
                }

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "可帮忙的事", subtitle: "这里可以放心交给家人")

                    CompactInfoRow(title: "代挂号", value: "可帮忙处理")
                    CompactInfoRow(title: "缴费确认", value: "可帮忙处理")
                    CompactInfoRow(title: "异常提醒", value: "会同步给家人")
                }
                .appCard()
            }
            .padding(16)
        }
        .navigationTitle(contact.name)
#if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
#endif
    }
}

private struct ElderMeView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                PageHeader(title: "我的", subtitle: "个人信息和设定")

                VStack(alignment: .leading, spacing: 8) {
                    Text(store.elderName)
                        .font(.system(size: 34, weight: .bold))
                        .foregroundStyle(AppTheme.ink)

                    Text(store.elderPhone)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(AppTheme.softInk)

                    Text("\(store.data.profile.city) · \(store.data.profile.neighborhood)")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(AppTheme.softInk)
                }
                .appCard()

                NavigationLink {
                    ElderSettingsDetailView()
                } label: {
                    SettingsEntry(title: "设定", subtitle: "陪伴模式、重新选身份、联系客服")
                }
                .buttonStyle(.plain)

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "家人注意", subtitle: "家人特别写给你的")

                    ForEach(Array(store.visibleNotices.prefix(2))) { notice in
                        NoticeCard(notice: notice)
                    }
                }
                .appCard()
            }
            .padding(16)
        }
    }
}

private struct ElderSettingsDetailView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(title: "设定", subtitle: "让页面更适合自己")

                Toggle(isOn: Binding(
                    get: { store.guidedModeEnabled },
                    set: { store.setGuidedMode($0) }
                )) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("陪伴模式")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(AppTheme.ink)

                        Text("标题更大，提示更多")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(AppTheme.softInk)
                    }
                }
                .toggleStyle(.switch)
                .appCard()

                WideActionButton(
                    title: "切换到家人端",
                    systemImage: "arrow.triangle.2.circlepath",
                    background: AppTheme.goldSoft,
                    foreground: AppTheme.ink
                ) {
                    store.chooseRole(.family)
                }

                WideActionButton(title: "联系客服", systemImage: "headphones", background: AppTheme.accent) {
                    store.callSupportHotline()
                }

                WideActionButton(
                    title: "重新选择身份",
                    systemImage: "person.crop.circle.badge.questionmark",
                    background: AppTheme.alarmSoft,
                    foreground: AppTheme.ink
                ) {
                    store.resetRoleSelection()
                }
            }
            .padding(16)
        }
        .navigationTitle("设定")
#if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
#endif
    }
}

private struct FamilyDashboardView: View {
    @EnvironmentObject private var store: AppStore
    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                PageHeader(title: "首页", subtitle: "家人端总览")

                HeroPanel(
                    title: "已绑定 \(store.elderName)",
                    detail: "你现在是 \(store.familyRelation) 端，可以给老人新增事项和注意。"
                )

                LazyVGrid(columns: columns, spacing: 12) {
                    MetricCard(title: "\(store.pendingReminderCount)", subtitle: "老人待吃药")
                    MetricCard(title: "\(store.openTaskCount)", subtitle: "待办事项")
                    MetricCard(title: "\(store.importantNoticeCount)", subtitle: "重点注意")
                    MetricCard(title: store.nextRevisit?.revisitDate.appDayText ?? "暂无", subtitle: "最近复诊")
                }

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "快速操作", subtitle: "先设事项，再留注意")

                    NavigationLink {
                        FamilyTasksView()
                    } label: {
                        SettingsEntry(title: "去管理事项", subtitle: "给老人新增事项、注意、勾选完成")
                    }
                    .buttonStyle(.plain)

                    WideActionButton(title: "给老人打电话", systemImage: "phone.fill", background: AppTheme.accent) {
                        store.callElder()
                    }
                }
                .appCard()
            }
            .padding(16)
        }
    }
}

private struct FamilyElderView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                PageHeader(title: "老人", subtitle: "查看已绑定老人信息")

                VStack(alignment: .leading, spacing: 10) {
                    Text(store.elderName)
                        .font(.system(size: 34, weight: .bold))
                        .foregroundStyle(AppTheme.ink)

                    Text(store.elderPhone)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(AppTheme.softInk)

                    Text("\(store.data.profile.city) · \(store.data.profile.neighborhood)")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(AppTheme.softInk)
                }
                .appCard()

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "今日状态", subtitle: "方便家人快速确认")

                    CompactInfoRow(title: "待吃药", value: "\(store.pendingReminderCount) 项")
                    CompactInfoRow(title: "服务进度", value: "\(store.activeServiceCount) 单")
                    CompactInfoRow(title: "待办事项", value: "\(store.openTaskCount) 项")
                }
                .appCard()

                if let primary = store.primaryFamilyContact {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "主要协同人", subtitle: "谁在主要跟进")
                        ContactRow(contact: primary)
                    }
                    .appCard()
                }
            }
            .padding(16)
        }
    }
}

private struct FamilyTasksView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showTaskSheet = false
    @State private var showNoticeSheet = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                PageHeader(title: "事项", subtitle: "给老人设事项和注意")

                HStack(spacing: 12) {
                    WideActionButton(title: "新增事项", systemImage: "plus.circle.fill", background: AppTheme.accent) {
                        showTaskSheet = true
                    }

                    WideActionButton(
                        title: "新增注意",
                        systemImage: "exclamationmark.bubble.fill",
                        background: AppTheme.goldSoft,
                        foreground: AppTheme.ink
                    ) {
                        showNoticeSheet = true
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "家人事项", subtitle: "做完可以勾选")

                    if store.visibleTasks.isEmpty {
                        EmptyCard(text: "还没有新的事项")
                    } else {
                        ForEach(store.visibleTasks) { task in
                            TaskCard(task: task, showsToggle: true)
                        }
                    }
                }
                .appCard()

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "重点注意", subtitle: "老人端首页会同步显示")

                    if store.visibleNotices.isEmpty {
                        EmptyCard(text: "还没有新的注意")
                    } else {
                        ForEach(store.visibleNotices) { notice in
                            NoticeCard(notice: notice)
                        }
                    }
                }
                .appCard()
            }
            .padding(16)
        }
        .sheet(isPresented: $showTaskSheet) {
            AddCareTaskSheet()
                .environmentObject(store)
        }
        .sheet(isPresented: $showNoticeSheet) {
            AddCareNoticeSheet()
                .environmentObject(store)
        }
    }
}

private struct FamilyMeView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                PageHeader(title: "我的", subtitle: "家人端身份信息")

                VStack(alignment: .leading, spacing: 8) {
                    Text(store.familyName)
                        .font(.system(size: 34, weight: .bold))
                        .foregroundStyle(AppTheme.ink)

                    Text("\(store.familyRelation) · \(store.familyPhone)")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(AppTheme.softInk)

                    Text("已绑定：\(store.elderName)")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(AppTheme.softInk)
                }
                .appCard()

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "当前职责", subtitle: "你现在可以做的事")

                    CompactInfoRow(title: "设事项", value: "已开启")
                    CompactInfoRow(title: "留注意", value: "已开启")
                    CompactInfoRow(title: "帮提醒", value: "已开启")
                }
                .appCard()
            }
            .padding(16)
        }
    }
}

private struct FamilySettingsView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                PageHeader(title: "设定", subtitle: "角色和界面设定")

                Toggle(isOn: Binding(
                    get: { store.guidedModeEnabled },
                    set: { store.setGuidedMode($0) }
                )) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("陪伴模式")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(AppTheme.ink)

                        Text("打开后文字和提示会更明显")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(AppTheme.softInk)
                    }
                }
                .toggleStyle(.switch)
                .appCard()

                WideActionButton(
                    title: "切换到老人端",
                    systemImage: "arrow.triangle.2.circlepath",
                    background: AppTheme.goldSoft,
                    foreground: AppTheme.ink
                ) {
                    store.chooseRole(.elder)
                }

                WideActionButton(
                    title: "重新选择身份",
                    systemImage: "person.crop.circle.badge.questionmark",
                    background: AppTheme.alarmSoft,
                    foreground: AppTheme.ink
                ) {
                    store.resetRoleSelection()
                }
            }
            .padding(16)
        }
    }
}

private struct HelpSheetView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("帮助")
                            .font(.system(size: 34, weight: .bold))
                            .foregroundStyle(AppTheme.ink)

                        Text("这一版新增了角色切换、事项、注意和可返回的联系人详情。")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundStyle(AppTheme.softInk)
                    }
                    .appCard()

                    WideActionButton(title: "朗读本页", systemImage: "speaker.wave.2.fill", background: AppTheme.accent) {
                        store.speakCurrentPage()
                    }

                    ForEach(store.data.supportLessons) { lesson in
                        VStack(alignment: .leading, spacing: 10) {
                            Text(lesson.title)
                                .font(.system(size: 24, weight: .bold))
                                .foregroundStyle(AppTheme.ink)

                            Text(lesson.summary)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundStyle(AppTheme.softInk)

                            ForEach(Array(lesson.steps.enumerated()), id: \.offset) { index, step in
                                HStack(alignment: .top, spacing: 10) {
                                    Text("\(index + 1)")
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundStyle(AppTheme.accent)
                                        .frame(width: 28, height: 28)
                                        .background(Circle().fill(AppTheme.accentSoft))

                                    Text(step)
                                        .font(.system(size: 18, weight: .medium))
                                        .foregroundStyle(AppTheme.ink)
                                }
                            }
                        }
                        .appCard()
                    }
                }
                .padding(16)
            }
            .background(AppTheme.background)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") {
                        store.closeHelp()
                        dismiss()
                    }
                }
            }
        }
    }
}

private struct AddReminderSheet: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var dosage = ""
    @State private var purpose = ""
    @State private var notes = ""
    @State private var caregiverSync = true
    @State private var time = Calendar.current.date(from: DateComponents(hour: 8, minute: 0)) ?? Date()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    SimpleField(title: "药名", text: $name, placeholder: "如 阿司匹林")
                    SimpleField(title: "剂量", text: $dosage, placeholder: "如 100mg 1片")
                    SimpleField(title: "用途", text: $purpose, placeholder: "如 饭后吃")

                    VStack(alignment: .leading, spacing: 8) {
                        Text("时间")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(AppTheme.ink)

                        DatePicker("", selection: $time, displayedComponents: .hourAndMinute)
                            .labelsHidden()
                    }
                    .appCard()

                    SimpleField(title: "备注", text: $notes, placeholder: "可不填")

                    Toggle("同步给家人", isOn: $caregiverSync)
                        .font(.system(size: 18, weight: .bold))
                        .padding(.horizontal, 6)
                }
                .padding(16)
            }
            .background(AppTheme.background)
            .navigationTitle("新增提醒")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
                        let trimmedDosage = dosage.trimmingCharacters(in: .whitespacesAndNewlines)
                        let trimmedPurpose = purpose.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmedName.isEmpty, !trimmedDosage.isEmpty, !trimmedPurpose.isEmpty else { return }
                        store.addReminder(
                            name: trimmedName,
                            dosage: trimmedDosage,
                            purpose: trimmedPurpose,
                            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
                            time: time,
                            caregiverSync: caregiverSync
                        )
                        dismiss()
                    }
                }
            }
        }
    }
}

private struct AddCareTaskSheet: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var detail = ""
    @State private var dueDate = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    SimpleField(title: "事项标题", text: $title, placeholder: "如 周五复诊")
                    SimpleField(title: "事项说明", text: $detail, placeholder: "如 记得带医保卡")

                    VStack(alignment: .leading, spacing: 8) {
                        Text("完成时间")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(AppTheme.ink)

                        DatePicker("", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                            .labelsHidden()
                    }
                    .appCard()
                }
                .padding(16)
            }
            .background(AppTheme.background)
            .navigationTitle("新增事项")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
                        let trimmedDetail = detail.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmedTitle.isEmpty, !trimmedDetail.isEmpty else { return }
                        store.addCareTask(title: trimmedTitle, detail: trimmedDetail, dueDate: dueDate)
                        dismiss()
                    }
                }
            }
        }
    }
}

private struct AddCareNoticeSheet: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var detail = ""
    @State private var level: NoticeLevel = .important

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    SimpleField(title: "注意标题", text: $title, placeholder: "如 陌生电话不要转账")
                    SimpleField(title: "注意说明", text: $detail, placeholder: "如 先联系家人确认")

                    VStack(alignment: .leading, spacing: 10) {
                        Text("提醒等级")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(AppTheme.ink)

                        Picker("提醒等级", selection: $level) {
                            ForEach(NoticeLevel.allCases) { item in
                                Text(item.title).tag(item)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    .appCard()
                }
                .padding(16)
            }
            .background(AppTheme.background)
            .navigationTitle("新增注意")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
                        let trimmedDetail = detail.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmedTitle.isEmpty, !trimmedDetail.isEmpty else { return }
                        store.addCareNotice(title: trimmedTitle, detail: trimmedDetail, level: level)
                        dismiss()
                    }
                }
            }
        }
    }
}

private struct ServiceOrderSheet: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    let kind: ServiceKind

    @State private var schedule = Calendar.current.date(byAdding: .hour, value: 3, to: Date()) ?? Date()
    @State private var address = "新华路 188 弄 6 号"
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(kind.rawValue)
                            .font(.system(size: 34, weight: .bold))
                            .foregroundStyle(AppTheme.ink)

                        Text(kind.hint)
                            .font(.system(size: 18, weight: .medium))
                            .foregroundStyle(AppTheme.softInk)
                    }
                    .appCard()

                    SimpleField(title: "地址", text: $address, placeholder: "请输入地址")

                    VStack(alignment: .leading, spacing: 8) {
                        Text("时间")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(AppTheme.ink)

                        DatePicker("", selection: $schedule)
                            .labelsHidden()
                    }
                    .appCard()

                    SimpleField(title: "备注", text: $notes, placeholder: "可不填")
                }
                .padding(16)
            }
            .background(AppTheme.background)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("提交") {
                        let trimmedAddress = address.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmedAddress.isEmpty else { return }
                        store.addServiceRequest(
                            kind: kind,
                            scheduledAt: schedule,
                            address: trimmedAddress,
                            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines)
                        )
                        dismiss()
                    }
                }
            }
        }
    }
}

private struct RoleCard: View {
    let role: UserRole
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 14) {
                Image(systemName: role.icon)
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(AppTheme.accent)

                Text(role.title)
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(AppTheme.ink)

                Text(role.subtitle)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(AppTheme.softInk)

                HStack {
                    Spacer()
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(AppTheme.accent)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(22)
            .background(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(AppTheme.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .stroke(AppTheme.divider, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

private struct PageHeader: View {
    @EnvironmentObject private var store: AppStore
    let title: String
    let subtitle: String

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(size: 38, weight: .bold))
                    .foregroundStyle(AppTheme.ink)

                Text(subtitle)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(AppTheme.softInk)
            }

            Spacer()

            Button {
                store.openHelp()
            } label: {
                Image(systemName: "questionmark.circle.fill")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(AppTheme.accent)
            }
            .buttonStyle(.plain)
        }
    }
}

private struct HeroPanel: View {
    let title: String
    let detail: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(Color.white)

            Text(detail)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(Color.white.opacity(0.88))
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [AppTheme.accent, Color(red: 0.11, green: 0.31, blue: 0.24)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
    }
}

private struct SectionHeader: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(AppTheme.ink)

            Text(subtitle)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(AppTheme.softInk)
        }
    }
}

private struct BannerView: View {
    let message: BannerMessage

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: message.style == .success ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(message.style == .success ? AppTheme.accent : AppTheme.alarm)

            VStack(alignment: .leading, spacing: 2) {
                Text(message.title)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(AppTheme.ink)

                Text(message.detail)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(AppTheme.softInk)
            }

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(message.style == .success ? AppTheme.accentSoft : AppTheme.alarmSoft)
        )
    }
}

private struct ElderQuickBar: View {
    @EnvironmentObject private var store: AppStore
    @Binding var showEmergencyConfirmation: Bool

    var body: some View {
        HStack(spacing: 10) {
            Button {
                store.callPrimaryFamilyContact()
            } label: {
                Label("家人", systemImage: "phone.fill")
                    .font(.system(size: 20, weight: .bold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(AppTheme.card)
                    )
                    .foregroundStyle(AppTheme.ink)
            }
            .buttonStyle(.plain)

            Button {
                showEmergencyConfirmation = true
            } label: {
                Label("一键求助", systemImage: "cross.case.fill")
                    .font(.system(size: 20, weight: .bold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(AppTheme.alarm)
                    )
                    .foregroundStyle(Color.white)
            }
            .buttonStyle(.plain)
        }
    }
}

private struct MetricCard: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(AppTheme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(subtitle)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(AppTheme.softInk)
        }
        .frame(maxWidth: .infinity, minHeight: 104, alignment: .topLeading)
        .appCard()
    }
}

private struct TaskCard: View {
    @EnvironmentObject private var store: AppStore
    let task: CareTask
    let showsToggle: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(task.title)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(AppTheme.ink)

                    Text(task.detail)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(AppTheme.softInk)

                    Text("截止 \(task.dueDate.appDayTimeText)")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(AppTheme.softInk)
                }

                Spacer()

                MiniPill(
                    text: task.isDone ? "已完成" : "待完成",
                    background: task.isDone ? AppTheme.accentSoft : AppTheme.goldSoft,
                    foreground: task.isDone ? AppTheme.accent : AppTheme.ink
                )
            }

            if showsToggle {
                Button(task.isDone ? "重新打开" : "标记完成") {
                    store.toggleTaskDone(task)
                }
                .buttonStyle(.borderedProminent)
                .tint(task.isDone ? AppTheme.gold : AppTheme.accent)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.black.opacity(0.035))
        )
    }
}

private struct NoticeCard: View {
    let notice: CareNotice

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(notice.title)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(AppTheme.ink)

                Spacer()

                MiniPill(
                    text: notice.level == .important ? "重点" : "提醒",
                    background: notice.level == .important ? AppTheme.alarmSoft : AppTheme.accentSoft,
                    foreground: notice.level == .important ? AppTheme.alarm : AppTheme.accent
                )
            }

            Text(notice.detail)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(AppTheme.softInk)

            Text("来自 \(notice.createdBy)")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(AppTheme.softInk)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.black.opacity(0.035))
        )
    }
}

private struct ReminderCard: View {
    @EnvironmentObject private var store: AppStore
    let reminder: MedicationReminder

    var body: some View {
        HStack(spacing: 16) {
            VStack(spacing: 6) {
                Text(reminder.time.displayText)
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(AppTheme.accent)

                Text(reminder.takenToday ? "已吃" : "待吃")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(reminder.takenToday ? AppTheme.accent : AppTheme.ink)
            }
            .frame(width: 88)

            VStack(alignment: .leading, spacing: 8) {
                Text(reminder.name)
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(AppTheme.ink)

                Text("\(reminder.dosage) · \(reminder.purpose)")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(AppTheme.softInk)

                if !reminder.notes.isEmpty {
                    Text(reminder.notes)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(AppTheme.softInk)
                }
            }

            Spacer()

            if reminder.takenToday {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(AppTheme.accent)
            } else {
                Button("已吃") {
                    store.markReminderTaken(reminder)
                }
                .font(.system(size: 18, weight: .bold))
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.accent)
            }
        }
        .appCard()
    }
}

private struct ServiceShortcutCard: View {
    let kind: ServiceKind
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                Image(systemName: kind.icon)
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(AppTheme.accent)

                Text(kind.rawValue)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(AppTheme.ink)

                Text(kind.hint)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(AppTheme.softInk)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity, minHeight: 126)
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(AppTheme.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(AppTheme.divider, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

private struct ServiceCard: View {
    @EnvironmentObject private var store: AppStore
    let request: ServiceRequest

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(request.kind.rawValue)
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(AppTheme.ink)

                Spacer()

                StatusPill(status: request.status)
            }

            Text(request.scheduledAt.appDayTimeText)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(AppTheme.softInk)

            Text(request.address)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(AppTheme.softInk)

            if !request.notes.isEmpty {
                Text(request.notes)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(AppTheme.softInk)
            }

            HStack {
                Text(request.contactName)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(AppTheme.ink)

                Spacer()

                if request.status != .finished {
                    Button("下一步") {
                        store.advanceService(request)
                    }
                    .buttonStyle(.bordered)
                    .tint(AppTheme.accent)
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.black.opacity(0.035))
        )
    }
}

private struct ContactRow: View {
    let contact: FamilyContact

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Text(contact.name)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(AppTheme.ink)

                    if contact.isPrimary {
                        MiniPill(text: "主要", background: AppTheme.accentSoft, foreground: AppTheme.accent)
                    }
                }

                Text("\(contact.relation) · \(contact.phone)")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(AppTheme.softInk)

                Text(contact.supportScope)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(AppTheme.softInk)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(AppTheme.softInk)
        }
        .padding(.vertical, 4)
    }
}

private struct SettingsEntry: View {
    let title: String
    let subtitle: String

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(AppTheme.ink)

                Text(subtitle)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(AppTheme.softInk)
            }

            Spacer()

            Image(systemName: "chevron.right.circle.fill")
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(AppTheme.accent)
        }
        .appCard()
    }
}

private struct CompactInfoRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(AppTheme.ink)

            Spacer()

            Text(value)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(AppTheme.softInk)
        }
        .padding(.vertical, 4)
    }
}

private struct EmptyCard: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 17, weight: .medium))
            .foregroundStyle(AppTheme.softInk)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color.black.opacity(0.035))
            )
    }
}

private struct SelectionBullet: View {
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Circle()
                .fill(AppTheme.accent)
                .frame(width: 8, height: 8)
                .padding(.top, 8)

            Text(text)
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(AppTheme.ink)
        }
    }
}

private struct WideActionButton: View {
    let title: String
    let systemImage: String
    let background: Color
    var foreground: Color = .white
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.system(size: 20, weight: .bold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(background)
                )
                .foregroundStyle(foreground)
        }
        .buttonStyle(.plain)
    }
}

private struct SimpleField: View {
    let title: String
    @Binding var text: String
    let placeholder: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(AppTheme.ink)

            TextField(placeholder, text: $text)
                .textFieldStyle(.roundedBorder)
                .font(.system(size: 18, weight: .medium))
        }
        .appCard()
    }
}

private struct MiniPill: View {
    let text: String
    let background: Color
    let foreground: Color

    var body: some View {
        Text(text)
            .font(.system(size: 16, weight: .bold))
            .foregroundStyle(foreground)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Capsule().fill(background))
    }
}

private struct StatusPill: View {
    let status: RequestStatus

    var body: some View {
        Text(status.rawValue)
            .font(.system(size: 15, weight: .bold))
            .foregroundStyle(status.tint)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Capsule().fill(status.background))
    }
}
