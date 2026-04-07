const STORAGE_KEY = "silver-companion-pwa-v1";

const elderTabs = [
  { id: "home", icon: "⌂", label: "首页" },
  { id: "health", icon: "药", label: "吃药" },
  { id: "services", icon: "服", label: "服务" },
  { id: "family", icon: "亲", label: "家人" },
  { id: "me", icon: "我", label: "我的" },
];

const familyTabs = [
  { id: "dashboard", icon: "🏠", label: "首页" },
  { id: "elder", icon: "👵", label: "老人" },
  { id: "tasks", icon: "📝", label: "事项" },
  { id: "me", icon: "👤", label: "我的" },
  { id: "settings", icon: "⚙️", label: "设定" },
];

const state = loadState();
const app = document.querySelector("#app");

render();
registerServiceWorker();

function sampleState() {
  const now = new Date();
  const twoDays = new Date(now.getTime() + 1000 * 60 * 60 * 24 * 2);
  const tomorrow = new Date(now.getTime() + 1000 * 60 * 60 * 24);
  const tonight = new Date(now.getTime() + 1000 * 60 * 60 * 8);

  return {
    profile: {
      elderName: "张阿姨",
      elderPhone: "13600136000",
      familyName: "李婷",
      familyPhone: "13800138000",
      familyRelation: "女儿",
      city: "上海",
      neighborhood: "长宁区新华路街道",
      guidedMode: true,
      switchPin: "2580",
      role: null,
    },
    reminders: [
      {
        id: uid(),
        name: "缬沙坦",
        dosage: "80mg 1片",
        purpose: "早饭后降压",
        notes: "饭后吃",
        time: "08:00",
        takenToday: false,
      },
      {
        id: uid(),
        name: "二甲双胍",
        dosage: "500mg 1片",
        purpose: "晚饭后控糖",
        notes: "饭后吃",
        time: "19:30",
        takenToday: false,
      },
    ],
    services: [
      {
        id: uid(),
        kind: "助餐",
        time: formatDateTime(new Date(now.getTime() + 1000 * 60 * 60 * 3)),
        address: "新华路 188 弄 6 号",
        notes: "少油少盐",
        status: "已安排",
        contactName: "社区助餐站",
      },
      {
        id: uid(),
        kind: "陪诊",
        time: formatDateTime(tomorrow),
        address: "新华路 188 弄 6 号",
        notes: "上午陪诊",
        status: "已收到",
        contactName: "陪诊协调员",
      },
    ],
    contacts: [
      {
        id: uid(),
        name: "李婷",
        relation: "女儿",
        phone: "13800138000",
        supportScope: "挂号、缴费、提醒、事项管理",
        primary: true,
      },
      {
        id: uid(),
        name: "李峰",
        relation: "儿子",
        phone: "13900139000",
        supportScope: "陪诊、出行、应急处理",
        primary: false,
      },
      {
        id: uid(),
        name: "周社工",
        relation: "社区",
        phone: "021-5558-8899",
        supportScope: "助餐、家政、政策咨询",
        primary: false,
      },
    ],
    tasks: [
      {
        id: uid(),
        title: "周五复诊",
        detail: "记得带医保卡和检查单。",
        dueDate: formatDateTime(twoDays),
        createdBy: "李婷",
        createdAt: now.toISOString(),
        done: false,
        unread: true,
      },
      {
        id: uid(),
        title: "量血压",
        detail: "晚饭后测一次，写在记录本上。",
        dueDate: formatDateTime(tonight),
        createdBy: "李婷",
        createdAt: now.toISOString(),
        done: false,
        unread: true,
      },
    ],
    notices: [
      {
        id: uid(),
        title: "晚上别忘了喝水",
        detail: "服药后半小时补一杯温水。",
        level: "normal",
        createdBy: "李婷",
        createdAt: now.toISOString(),
        unread: true,
      },
      {
        id: uid(),
        title: "陌生电话不要转账",
        detail: "接到要求转钱的电话先联系家人。",
        level: "important",
        createdBy: "李婷",
        createdAt: now.toISOString(),
        unread: true,
      },
    ],
    health: {
      revisitTitle: "高血压复诊",
      revisitHospital: "光华医院",
      revisitDate: formatDate(twoDays),
      revisitSummary: "血压稳定，继续规律吃药。",
    },
    ui: {
      elderTab: "home",
      familyTab: "dashboard",
      elderDetailContactId: null,
      showBanner: null,
    },
  };
}

function loadState() {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (!raw) return sampleState();
    const parsed = JSON.parse(raw);
    return mergeState(sampleState(), parsed);
  } catch {
    return sampleState();
  }
}

function mergeState(base, parsed) {
  return {
    ...base,
    ...parsed,
    profile: { ...base.profile, ...(parsed.profile || {}) },
    ui: { ...base.ui, ...(parsed.ui || {}) },
    health: { ...base.health, ...(parsed.health || {}) },
    reminders: parsed.reminders || base.reminders,
    services: parsed.services || base.services,
    contacts: parsed.contacts || base.contacts,
    tasks: parsed.tasks || base.tasks,
    notices: parsed.notices || base.notices,
  };
}

normalizeState();

function saveState() {
  localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
}

function showBanner(title, detail, type = "success") {
  state.ui.showBanner = { title, detail, type };
  saveState();
  render();
  window.clearTimeout(showBanner.timer);
  showBanner.timer = window.setTimeout(() => {
    state.ui.showBanner = null;
    saveState();
    render();
  }, 2800);
}

function render() {
  const banner = state.ui.showBanner ? renderBanner(state.ui.showBanner) : "";
  const screen = state.profile.role ? renderRoleApp() : renderRoleSelection();
  app.innerHTML = `${banner}${screen}`;
  bindEvents();
}

function renderBanner(item) {
  const icon = item.type === "warning" ? "!" : "✓";
  return `
    <div class="banner ${item.type}">
      <div class="banner-mark">${icon}</div>
      <div>
        <div class="banner-title">${escapeHtml(item.title)}</div>
        <div class="banner-detail">${escapeHtml(item.detail)}</div>
      </div>
    </div>
  `;
}

function renderRoleSelection() {
  return `
    <div class="shell">
      <section class="hero">
        <div class="hero-kicker">银龄全景助手 PWA</div>
        <h1 class="hero-title">请选择身份</h1>
        <p class="hero-text">先分清是老人端还是家人端，再进入对应功能。这个版本可以直接放到网址里分享给朋友。</p>
      </section>

      <section class="section stack">
        ${roleCard("elder", "我是老人", "看提醒、叫服务、联系家人", "👵")}
        ${roleCard("family", "我是家人", "帮老人设提醒、写事项、留注意", "👨‍👩‍👧")}
      </section>

      <section class="section card stack">
        <div>
          <h2 class="section-title">这版适合怎么分享</h2>
          <p class="section-subtitle">朋友用 Safari 打开网址后，可以直接“添加到主屏幕”。</p>
        </div>
        <div class="install-tip">iPhone 上打开后，点 Safari 分享按钮，再点“添加到主屏幕”，看起来会更像 App。</div>
      </section>
    </div>
  `;
}

function roleCard(role, title, subtitle, icon) {
  return `
    <button class="role-card" data-role="${role}">
      <div class="role-icon">${icon}</div>
      <div class="role-title">${title}</div>
      <p class="role-subtitle">${subtitle}</p>
      <div class="role-arrow">→</div>
    </button>
  `;
}

function renderRoleApp() {
  return state.profile.role === "elder" ? renderElderApp() : renderFamilyApp();
}

function renderElderApp() {
  if (state.ui.elderDetailContactId) {
    return renderContactDetail();
  }

  const tab = state.ui.elderTab;
  const main = {
    home: renderElderHome,
    health: renderElderHealth,
    services: renderElderServices,
    family: renderElderFamily,
    me: renderElderMe,
  }[tab]();

  return `
    <div class="shell">
      ${main}
      <div class="quick-bar">
        <button class="button-secondary" data-action="call-primary">联系家人</button>
        <button class="button-danger" data-action="emergency">一键求助</button>
      </div>
    </div>
    ${renderBottomNav("elder", state.ui.elderTab)}
  `;
}

function renderFamilyApp() {
  const tab = state.ui.familyTab;
  const main = {
    dashboard: renderFamilyDashboard,
    elder: renderFamilyElder,
    tasks: renderFamilyTasks,
    me: renderFamilyMe,
    settings: renderFamilySettings,
  }[tab]();

  return `
    <div class="shell">
      ${main}
    </div>
    ${renderBottomNav("family", state.ui.familyTab)}
  `;
}

function renderBottomNav(role, activeTab) {
  const tabs = role === "elder" ? elderTabs : familyTabs;
  return `
    <nav class="nav">
      <div class="nav-grid ${role === "family" ? "" : ""}">
        ${tabs.map((tab) => `
          <button class="nav-button ${tab.id === activeTab ? "active" : ""}" data-nav-role="${role}" data-nav-tab="${tab.id}">
            <div class="nav-icon">${tab.icon}</div>
            <div class="nav-label">${tab.label}</div>
          </button>
        `).join("")}
      </div>
    </nav>
  `;
}

function renderElderHome() {
  const nextReminder = sortedReminders().find((item) => !item.takenToday);
  const unreadCount = unreadAlerts().length;
  return `
    ${pageHeader("首页", "先看今天最重要的事")}
    ${heroPanel(`${greeting()}，${state.profile.elderName}`, nextReminder ? `下一次吃药 ${nextReminder.time}` : "今天暂无吃药提醒")}

    ${unreadCount > 0 ? `
      <section class="section card unread-card">
        <div class="row-top">
          <div>
            <div class="hero-kicker" style="color: var(--warn);">家人新提醒</div>
            <div class="section-title" style="font-size: 32px; margin-top: 6px;">未读提醒 · ${unreadCount}</div>
            <div class="section-subtitle">家人刚发来了新的事项或注意，请尽快查看。</div>
          </div>
          ${chip("未读", "warn")}
        </div>
        <div class="stack" style="margin-top: 14px;">
          ${unreadAlerts().slice(0, 2).map(unreadPreviewCard).join("")}
        </div>
        <div style="margin-top: 14px;">
          <button class="button-inline" data-action="mark-unread-read">我知道了</button>
        </div>
      </section>
    ` : ""}

    <section class="section metric-grid">
      ${metricCard(pendingReminders().length, "待吃药")}
      ${metricCard(openTasks().length, "家人事项")}
      ${metricCard(state.services.filter((item) => item.status !== "已完成").length, "服务处理中")}
      ${metricCard(state.health.revisitDate, "最近复诊")}
    </section>

    <section class="section card stack">
      ${sectionHeader("家人安排", "家人给你设的事项")}
      ${openTasks().slice(0, 3).map((task) => taskCard(task, false)).join("") || emptyCard("现在没有新的家人事项")}
    </section>

    <section class="section card stack">
      ${sectionHeader("注意提醒", "家人特别留意的事")}
      ${sortedNotices().slice(0, 2).map(noticeCard).join("") || emptyCard("现在没有新的注意提醒")}
    </section>
  `;
}

function renderElderHealth() {
  return `
    ${pageHeader("吃药", "点一下就能记录")}
    <section class="section pill-row">
      ${chip(`待吃 ${pendingReminders().length}`, "gold")}
      ${chip(`已吃 ${takenReminders().length}`, "green")}
    </section>

    <section class="section stack">
      ${sortedReminders().map(reminderCard).join("")}
    </section>

    <section class="section card stack">
      ${sectionHeader("最近复诊", state.health.revisitHospital)}
      <div class="row-title">${escapeHtml(state.health.revisitTitle)}</div>
      <div class="row-meta">${escapeHtml(state.health.revisitDate)}</div>
      <div class="row-detail">${escapeHtml(state.health.revisitSummary)}</div>
    </section>

    <section class="section card form-card">
      ${sectionHeader("新增提醒", "老人端自己加，也可家人代加")}
      ${textField("new-reminder-name", "药名", "如 阿司匹林")}
      <div class="split">
        ${textField("new-reminder-dosage", "剂量", "如 100mg 1片")}
        ${textField("new-reminder-time", "时间", "如 08:00", "time")}
      </div>
      ${textField("new-reminder-purpose", "用途", "如 饭后吃")}
      ${textAreaField("new-reminder-notes", "备注", "可不填")}
      <button class="button-primary" data-action="add-reminder">保存提醒</button>
    </section>
  `;
}

function renderElderServices() {
  const serviceKinds = [
    ["meal", "助餐", "送饭到家", "餐"],
    ["medicine", "买药", "代买代送", "药"],
    ["housework", "家政", "上门帮忙", "洁"],
    ["escort", "陪诊", "陪同看病", "医"],
    ["bill", "缴费", "常用缴费", "费"],
    ["travel", "出行", "帮叫车", "车"],
  ];

  return `
    ${pageHeader("服务", "常用服务放在一起")}

    <section class="section action-grid">
      ${serviceKinds.map(([value, title, caption, icon]) => actionCard(value, title, caption, icon, "service-kind")).join("")}
    </section>

    <section class="section card form-card">
      ${sectionHeader("提交服务", "选类型后填写地址和时间")}
      <div class="split">
        ${selectField("service-select", "服务类型", serviceKinds.map(([value, title]) => ({ value, label: title })))}
        ${textField("service-time", "时间", "", "datetime-local")}
      </div>
      ${textField("service-address", "地址", "请输入地址")}
      ${textAreaField("service-notes", "备注", "如 少油少盐 / 上午陪诊")}
      <button class="button-primary" data-action="add-service">提交服务</button>
    </section>

    <section class="section card stack">
      ${sectionHeader("最近服务", "可查看进度")}
      ${state.services.map(serviceCard).join("") || emptyCard("还没有服务记录")}
    </section>
  `;
}

function renderElderFamily() {
  const primary = state.contacts.find((item) => item.primary);

  return `
    ${pageHeader("家人", "点开联系人可查看详情，再返回")}
    ${primary ? `
      <section class="section card stack">
        <div class="hero-kicker muted">主要联系人</div>
        <div class="hero-title" style="color: var(--ink); font-size: 34px;">${escapeHtml(primary.name)}</div>
        <div class="hero-text" style="color: var(--soft);">${escapeHtml(primary.relation)} · ${escapeHtml(primary.phone)}</div>
      </section>
    ` : ""}

    <section class="section card stack">
      ${sectionHeader("联系人", "点开后顶部可返回")}
      ${state.contacts.map((contact) => `
        <button class="row-card" data-open-contact="${contact.id}">
          <div class="row-top">
            <div>
              <div class="row-title">${escapeHtml(contact.name)}</div>
              <div class="row-meta">${escapeHtml(contact.relation)} · ${escapeHtml(contact.phone)}</div>
              <div class="row-detail">${escapeHtml(contact.supportScope)}</div>
            </div>
            <div class="action-arrow" style="margin-top: 0;">›</div>
          </div>
        </button>
      `).join("")}
    </section>
  `;
}

function renderContactDetail() {
  const contact = state.contacts.find((item) => item.id === state.ui.elderDetailContactId);
  if (!contact) {
    state.ui.elderDetailContactId = null;
    saveState();
    return renderElderApp();
  }

  return `
    <div class="detail-screen">
      <div class="topbar">
        <button class="back-button" data-action="back-contact">‹</button>
        <div class="topbar-title">${escapeHtml(contact.name)}</div>
      </div>

      <section class="card stack">
        <div class="row-title">${escapeHtml(contact.name)}</div>
        <div class="row-meta">${escapeHtml(contact.relation)} · ${escapeHtml(contact.phone)}</div>
        <div class="row-detail">${escapeHtml(contact.supportScope)}</div>
      </section>

      <section class="section stack">
        <button class="button-primary" data-call-contact="${contact.phone}">给${escapeHtml(contact.name)}打电话</button>
        <button class="button-secondary" data-action="back-contact">返回上一页</button>
      </section>

      <section class="section card stack">
        ${sectionHeader("可帮忙的事", "这里可以放心交给家人")}
        ${compactInfo("代挂号", "可帮忙处理")}
        ${compactInfo("缴费确认", "可帮忙处理")}
        ${compactInfo("异常提醒", "会同步给家人")}
      </section>
    </div>
  `;
}

function renderElderMe() {
  return `
    ${pageHeader("我的", "个人信息和设定")}
    <section class="section card stack">
      <div class="row-title">${escapeHtml(state.profile.elderName)}</div>
      <div class="row-meta">${escapeHtml(state.profile.elderPhone)}</div>
      <div class="row-detail">${escapeHtml(state.profile.city)} · ${escapeHtml(state.profile.neighborhood)}</div>
    </section>

    <section class="section card stack">
      ${sectionHeader("设定", "陪伴模式、密码切换、联系客服")}
      ${toggleRow("陪伴模式", "标题更大，提示更多", state.profile.guidedMode, "toggle-guided")}
      <div class="row-card">
        <div class="row-title">切换到家人端</div>
        <div class="row-detail">需要输入家人端密码，防止误切换。</div>
        <div class="split" style="margin-top: 12px;">
          ${textField("switch-pin-input", "切换密码", "请输入4位密码", "password")}
          <div style="display:flex; align-items:end;">
            <button class="button-inline" style="width:100%;" data-action="switch-role-locked">验证切换</button>
          </div>
        </div>
      </div>
      <button class="button-primary" data-action="call-support">联系客服</button>
      <button class="button-secondary" data-action="reset-role">重新选择身份</button>
    </section>
  `;
}

function renderFamilyDashboard() {
  return `
    ${pageHeader("首页", "家人端总览")}
    ${heroPanel(`已绑定 ${state.profile.elderName}`, `你现在是${state.profile.familyRelation}端，可以给老人新增事项和注意。`)}

    <section class="section metric-grid">
      ${metricCard(pendingReminders().length, "老人待吃药")}
      ${metricCard(openTasks().length, "待办事项")}
      ${metricCard(importantNotices().length, "重点注意")}
      ${metricCard(state.health.revisitDate, "最近复诊")}
    </section>

    <section class="section card stack">
      ${sectionHeader("快速操作", "先设事项，再留注意")}
      <button class="button-primary" data-nav-role="family" data-nav-tab="tasks">去管理事项</button>
      <button class="button-secondary" data-action="call-elder">给老人打电话</button>
    </section>
  `;
}

function renderFamilyElder() {
  return `
    ${pageHeader("老人", "查看已绑定老人信息")}
    <section class="section card stack">
      <div class="row-title">${escapeHtml(state.profile.elderName)}</div>
      <div class="row-meta">${escapeHtml(state.profile.elderPhone)}</div>
      <div class="row-detail">${escapeHtml(state.profile.city)} · ${escapeHtml(state.profile.neighborhood)}</div>
    </section>

    <section class="section card stack">
      ${sectionHeader("今日状态", "方便家人快速确认")}
      ${compactInfo("待吃药", `${pendingReminders().length} 项`)}
      ${compactInfo("服务进度", `${state.services.filter((item) => item.status !== "已完成").length} 单`)}
      ${compactInfo("待办事项", `${openTasks().length} 项`)}
    </section>
  `;
}

function renderFamilyTasks() {
  return `
    ${pageHeader("事项", "给老人设事项和注意")}

    <section class="section card form-card">
      ${sectionHeader("新增事项", "老人端首页会同步显示")}
      ${textField("task-title", "事项标题", "如 周五复诊")}
      ${textAreaField("task-detail", "事项说明", "如 记得带医保卡")}
      ${textField("task-date", "完成时间", "", "datetime-local")}
      <button class="button-primary" data-action="add-task">保存事项</button>
    </section>

    <section class="section card form-card">
      ${sectionHeader("新增注意", "适合留重点注意")}
      ${textField("notice-title", "注意标题", "如 陌生电话不要转账")}
      ${textAreaField("notice-detail", "注意说明", "如 先联系家人确认")}
      ${selectField("notice-level", "提醒等级", [
        { value: "important", label: "重点注意" },
        { value: "normal", label: "普通提醒" },
      ])}
      <button class="button-secondary" data-action="add-notice">保存注意</button>
    </section>

    <section class="section card stack">
      ${sectionHeader("家人事项", "做完可以勾选")}
      ${sortedTasks().map((task) => taskCard(task, true)).join("") || emptyCard("还没有新的事项")}
    </section>

    <section class="section card stack">
      ${sectionHeader("重点注意", "老人端首页会同步显示")}
      ${sortedNotices().map(noticeCard).join("") || emptyCard("还没有新的注意")}
    </section>
  `;
}

function renderFamilyMe() {
  return `
    ${pageHeader("我的", "家人端身份信息")}
    <section class="section card stack">
      <div class="row-title">${escapeHtml(state.profile.familyName)}</div>
      <div class="row-meta">${escapeHtml(state.profile.familyRelation)} · ${escapeHtml(state.profile.familyPhone)}</div>
      <div class="row-detail">已绑定：${escapeHtml(state.profile.elderName)}</div>
    </section>

    <section class="section card stack">
      ${sectionHeader("当前职责", "你现在可以做的事")}
      ${compactInfo("设事项", "已开启")}
      ${compactInfo("留注意", "已开启")}
      ${compactInfo("帮提醒", "已开启")}
    </section>
  `;
}

function renderFamilySettings() {
  return `
    ${pageHeader("设定", "角色和界面设定")}
    <section class="section card stack">
      ${toggleRow("陪伴模式", "打开后文字和提示会更明显", state.profile.guidedMode, "toggle-guided")}
      <button class="button-secondary" data-action="switch-role">切换到老人端</button>
      <button class="button-secondary" data-action="reset-role">重新选择身份</button>
    </section>

    <section class="section card form-card">
      ${sectionHeader("家人锁", "老人端切回家人端需要密码")}
      ${textField("family-pin-input", "切换密码", "默认 2580", "password")}
      <button class="button-primary" data-action="save-switch-pin">保存密码</button>
      <div class="row-detail">当前密码：${escapeHtml(maskPin(state.profile.switchPin || "2580"))}</div>
    </section>

    <section class="section card stack">
      ${sectionHeader("分享给朋友", "无需原生安装包")}
      <div class="row-detail">把部署后的网址发给朋友，对方用 Safari 打开后添加到主屏幕即可。</div>
    </section>
  `;
}

function pageHeader(title, subtitle) {
  return `
    <section class="section">
      <h1 class="section-title">${escapeHtml(title)}</h1>
      <p class="section-subtitle">${escapeHtml(subtitle)}</p>
    </section>
  `;
}

function heroPanel(title, detail) {
  return `
    <section class="section hero">
      <div class="hero-title">${escapeHtml(title)}</div>
      <p class="hero-text">${escapeHtml(detail)}</p>
    </section>
  `;
}

function sectionHeader(title, subtitle) {
  return `
    <div>
      <div class="section-title" style="font-size: 28px;">${escapeHtml(title)}</div>
      <div class="section-subtitle">${escapeHtml(subtitle)}</div>
    </div>
  `;
}

function metricCard(value, label) {
  return `
    <section class="card metric-card">
      <div class="metric-value">${escapeHtml(String(value))}</div>
      <div class="metric-label">${escapeHtml(label)}</div>
    </section>
  `;
}

function actionCard(value, title, caption, icon, group) {
  return `
    <button class="action-card" data-${group}="${value}">
      <div class="action-icon">${icon}</div>
      <div class="action-title">${escapeHtml(title)}</div>
      <div class="action-caption">${escapeHtml(caption)}</div>
      <div class="action-arrow">→</div>
    </button>
  `;
}

function reminderCard(reminder) {
  return `
    <section class="card">
      <div class="row-top">
        <div>
          <div class="row-title">${escapeHtml(reminder.name)}</div>
          <div class="row-meta">${escapeHtml(reminder.time)} · ${escapeHtml(reminder.dosage)}</div>
          <div class="row-detail">${escapeHtml(reminder.purpose)}${reminder.notes ? ` · ${escapeHtml(reminder.notes)}` : ""}</div>
        </div>
        ${chip(reminder.takenToday ? "已吃" : "待吃", reminder.takenToday ? "green" : "gold")}
      </div>
      ${!reminder.takenToday ? `<div style="margin-top: 12px;"><button class="button-inline" data-take-reminder="${reminder.id}">标记已吃</button></div>` : ""}
    </section>
  `;
}

function serviceCard(service) {
  const color = service.status === "已完成" ? "muted" : service.status === "进行中" ? "warn" : service.status === "已安排" ? "green" : "gold";
  return `
    <section class="row-card">
      <div class="row-top">
        <div>
          <div class="row-title">${escapeHtml(service.kind)}</div>
          <div class="row-meta">${escapeHtml(service.time)}</div>
          <div class="row-detail">${escapeHtml(service.address)}</div>
          ${service.notes ? `<div class="row-detail">${escapeHtml(service.notes)}</div>` : ""}
        </div>
        ${chip(service.status, color)}
      </div>
      <div class="row-foot">联系人：${escapeHtml(service.contactName)}</div>
    </section>
  `;
}

function taskCard(task, withToggle) {
  return `
    <section class="row-card">
      <div class="row-top">
        <div>
          <div class="row-title">${escapeHtml(task.title)}</div>
          <div class="row-detail">${escapeHtml(task.detail)}</div>
          <div class="row-meta">截止 ${escapeHtml(task.dueDate)}</div>
        </div>
        ${chip(task.unread ? "未读" : (task.done ? "已完成" : "待完成"), task.unread ? "warn" : (task.done ? "green" : "gold"))}
      </div>
      <div class="row-foot">来自 ${escapeHtml(task.createdBy)}</div>
      ${withToggle ? `<div style="margin-top: 12px;"><button class="button-inline ${task.done ? "secondary" : ""}" data-toggle-task="${task.id}">${task.done ? "重新打开" : "标记完成"}</button></div>` : ""}
    </section>
  `;
}

function noticeCard(item) {
  return `
    <section class="row-card">
      <div class="row-top">
        <div>
          <div class="row-title">${escapeHtml(item.title)}</div>
          <div class="row-detail">${escapeHtml(item.detail)}</div>
        </div>
        ${chip(item.unread ? "未读" : (item.level === "important" ? "重点" : "提醒"), item.unread ? "warn" : (item.level === "important" ? "warn" : "green"))}
      </div>
      <div class="row-foot">来自 ${escapeHtml(item.createdBy)}</div>
    </section>
  `;
}

function unreadPreviewCard(item) {
  return `
    <div class="row-card">
      <div class="row-title">${escapeHtml(item.title)}</div>
      <div class="row-detail">${escapeHtml(item.detail)}</div>
    </div>
  `;
}

function chip(text, variant) {
  return `<span class="chip chip-${variant}">${escapeHtml(text)}</span>`;
}

function compactInfo(title, value) {
  return `
    <div class="toggle-row">
      <div class="toggle-title" style="font-size: 19px;">${escapeHtml(title)}</div>
      <div class="toggle-subtitle">${escapeHtml(value)}</div>
    </div>
  `;
}

function emptyCard(text) {
  return `<div class="row-card muted">${escapeHtml(text)}</div>`;
}

function textField(id, label, placeholder, type = "text") {
  return `
    <label class="field">
      <span class="field-label">${escapeHtml(label)}</span>
      <input id="${id}" type="${type}" placeholder="${escapeHtml(placeholder)}">
    </label>
  `;
}

function textAreaField(id, label, placeholder) {
  return `
    <label class="field">
      <span class="field-label">${escapeHtml(label)}</span>
      <textarea id="${id}" placeholder="${escapeHtml(placeholder)}"></textarea>
    </label>
  `;
}

function selectField(id, label, options) {
  return `
    <label class="field">
      <span class="field-label">${escapeHtml(label)}</span>
      <select id="${id}">
        ${options.map((option) => `<option value="${escapeHtml(option.value)}">${escapeHtml(option.label)}</option>`).join("")}
      </select>
    </label>
  `;
}

function toggleRow(title, subtitle, isActive, action) {
  return `
    <div class="toggle-row">
      <div class="toggle-copy">
        <div class="toggle-title">${escapeHtml(title)}</div>
        <div class="toggle-subtitle">${escapeHtml(subtitle)}</div>
      </div>
      <button class="switch ${isActive ? "active" : ""}" data-action="${action}">
        <span class="switch-thumb"></span>
      </button>
    </div>
  `;
}

function bindEvents() {
  app.querySelectorAll("[data-role]").forEach((button) => {
    button.addEventListener("click", () => {
      state.profile.role = button.dataset.role;
      saveState();
      showBanner(
        state.profile.role === "elder" ? "已进入老人端" : "已进入家人端",
        state.profile.role === "elder" ? "可查看吃药、服务和家人提醒。" : "可给老人设置事项和注意。",
      );
    });
  });

  app.querySelectorAll("[data-nav-role]").forEach((button) => {
    button.addEventListener("click", () => {
      const { navRole, navTab } = button.dataset;
      if (navRole === "elder") state.ui.elderTab = navTab;
      if (navRole === "family") state.ui.familyTab = navTab;
      saveState();
      render();
    });
  });

  app.querySelectorAll("[data-open-contact]").forEach((button) => {
    button.addEventListener("click", () => {
      state.ui.elderDetailContactId = button.dataset.openContact;
      saveState();
      render();
    });
  });

  app.querySelectorAll("[data-action='back-contact']").forEach((button) => {
    button.addEventListener("click", () => {
      state.ui.elderDetailContactId = null;
      saveState();
      render();
    });
  });

  app.querySelectorAll("[data-action='switch-role']").forEach((button) => {
    button.addEventListener("click", () => {
      state.profile.role = state.profile.role === "elder" ? "family" : "elder";
      state.ui.elderDetailContactId = null;
      saveState();
      render();
    });
  });

  app.querySelectorAll("[data-action='switch-role-locked']").forEach((button) => {
    button.addEventListener("click", () => {
      const input = valueOf("switch-pin-input");
      const pin = state.profile.switchPin || "2580";
      if (!input) {
        showBanner("请输入密码", "请输入家人端密码后再切换。", "warning");
        return;
      }
      if (input !== pin) {
        showBanner("密码不对", "请输入正确的家人端密码。", "warning");
        return;
      }
      state.profile.role = "family";
      state.ui.elderDetailContactId = null;
      saveState();
      showBanner("已进入家人端", "密码验证通过。");
    });
  });

  app.querySelectorAll("[data-action='reset-role']").forEach((button) => {
    button.addEventListener("click", () => {
      state.profile.role = null;
      state.ui.elderDetailContactId = null;
      saveState();
      render();
    });
  });

  app.querySelectorAll("[data-action='toggle-guided']").forEach((button) => {
    button.addEventListener("click", () => {
      state.profile.guidedMode = !state.profile.guidedMode;
      saveState();
      showBanner(state.profile.guidedMode ? "陪伴模式开启" : "简洁模式开启", state.profile.guidedMode ? "提示会更多。" : "页面更紧凑。");
    });
  });

  app.querySelectorAll("[data-action='call-primary']").forEach((button) => {
    button.addEventListener("click", () => {
      const primary = state.contacts.find((item) => item.primary);
      callPhone(primary?.phone || state.profile.familyPhone);
    });
  });

  app.querySelectorAll("[data-action='call-support']").forEach((button) => {
    button.addEventListener("click", () => callPhone("400-820-8899"));
  });

  app.querySelectorAll("[data-action='call-elder']").forEach((button) => {
    button.addEventListener("click", () => callPhone(state.profile.elderPhone));
  });

  app.querySelectorAll("[data-action='emergency']").forEach((button) => {
    button.addEventListener("click", () => {
      callPhone(state.profile.familyPhone);
      showBanner("求助已发出", "请保持电话畅通。", "warning");
    });
  });

  app.querySelectorAll("[data-call-contact]").forEach((button) => {
    button.addEventListener("click", () => callPhone(button.dataset.callContact));
  });

  app.querySelectorAll("[data-take-reminder]").forEach((button) => {
    button.addEventListener("click", () => {
      const reminder = state.reminders.find((item) => item.id === button.dataset.takeReminder);
      if (!reminder) return;
      reminder.takenToday = true;
      saveState();
      showBanner("已记录", `${reminder.name} 已标记为吃过。`);
    });
  });

  app.querySelectorAll("[data-toggle-task]").forEach((button) => {
    button.addEventListener("click", () => {
      const task = state.tasks.find((item) => item.id === button.dataset.toggleTask);
      if (!task) return;
      task.done = !task.done;
      saveState();
      showBanner(task.done ? "事项已完成" : "事项重新打开", task.title);
    });
  });

  app.querySelectorAll("[data-action='mark-unread-read']").forEach((button) => {
    button.addEventListener("click", () => {
      state.tasks.forEach((item) => {
        item.unread = false;
      });
      state.notices.forEach((item) => {
        item.unread = false;
      });
      saveState();
      showBanner("提醒已读", "新的家人提醒已标记为已读。");
    });
  });

  const addReminder = app.querySelector("[data-action='add-reminder']");
  if (addReminder) {
    addReminder.addEventListener("click", () => {
      const name = valueOf("new-reminder-name");
      const dosage = valueOf("new-reminder-dosage");
      const purpose = valueOf("new-reminder-purpose");
      const time = valueOf("new-reminder-time");
      const notes = valueOf("new-reminder-notes");
      if (!name || !dosage || !purpose || !time) {
        showBanner("信息不完整", "请先把药名、剂量、用途和时间填完整。", "warning");
        return;
      }
      state.reminders.push({ id: uid(), name, dosage, purpose, time, notes, takenToday: false });
      sortReminderList();
      saveState();
      showBanner("提醒已保存", "新的吃药提醒已经加入。");
    });
  }

  const addService = app.querySelector("[data-action='add-service']");
  if (addService) {
    addService.addEventListener("click", () => {
      const kind = selectedValue("service-select");
      const time = valueOf("service-time");
      const address = valueOf("service-address");
      const notes = valueOf("service-notes");
      if (!kind || !time || !address) {
        showBanner("信息不完整", "请先把服务类型、时间和地址填完整。", "warning");
        return;
      }
      state.services.unshift({
        id: uid(),
        kind: serviceTitle(kind),
        time: formatDateTimeValue(time),
        address,
        notes,
        status: "已收到",
        contactName: "平台客服",
      });
      saveState();
      showBanner("服务已提交", "我们已经收到你的申请。");
    });
  }

  const addTask = app.querySelector("[data-action='add-task']");
  if (addTask) {
    addTask.addEventListener("click", () => {
      const title = valueOf("task-title");
      const detail = valueOf("task-detail");
      const dueDate = valueOf("task-date");
      if (!title || !detail || !dueDate) {
        showBanner("信息不完整", "请先把事项标题、说明和时间填完整。", "warning");
        return;
      }
      state.tasks.unshift({
        id: uid(),
        title,
        detail,
        dueDate: formatDateTimeValue(dueDate),
        createdBy: state.profile.familyName,
        createdAt: new Date().toISOString(),
        done: false,
        unread: true,
      });
      saveState();
      showBanner("事项已添加", "老人端首页会同步显示。");
    });
  }

  const addNotice = app.querySelector("[data-action='add-notice']");
  if (addNotice) {
    addNotice.addEventListener("click", () => {
      const title = valueOf("notice-title");
      const detail = valueOf("notice-detail");
      const level = selectedValue("notice-level");
      if (!title || !detail) {
        showBanner("信息不完整", "请先把注意标题和说明填完整。", "warning");
        return;
      }
      state.notices.unshift({
        id: uid(),
        title,
        detail,
        level,
        createdBy: state.profile.familyName,
        createdAt: new Date().toISOString(),
        unread: true,
      });
      saveState();
      showBanner("注意已添加", "老人端首页会同步显示。");
    });
  }

  const savePin = app.querySelector("[data-action='save-switch-pin']");
  if (savePin) {
    savePin.addEventListener("click", () => {
      const pin = valueOf("family-pin-input");
      if (!pin) {
        showBanner("请输入密码", "先输入一个新的切换密码。", "warning");
        return;
      }
      if (pin.length < 4) {
        showBanner("密码太短", "建议至少 4 位。", "warning");
        return;
      }
      state.profile.switchPin = pin;
      saveState();
      showBanner("密码已保存", "老人端切回家人端时将需要这个密码。");
      render();
    });
  }
}

function pendingReminders() {
  return sortedReminders().filter((item) => !item.takenToday);
}

function takenReminders() {
  return sortedReminders().filter((item) => item.takenToday);
}

function sortedReminders() {
  return [...state.reminders].sort((a, b) => a.time.localeCompare(b.time));
}

function sortedTasks() {
  return [...state.tasks].sort((a, b) => {
    if (a.unread !== b.unread) return Number(b.unread) - Number(a.unread);
    if (a.done !== b.done) return Number(a.done) - Number(b.done);
    return a.dueDate.localeCompare(b.dueDate);
  });
}

function openTasks() {
  return sortedTasks().filter((item) => !item.done);
}

function sortedNotices() {
  return [...state.notices].sort((a, b) => {
    if (a.unread !== b.unread) return Number(b.unread) - Number(a.unread);
    if (a.level !== b.level) return a.level === "important" ? -1 : 1;
    return b.createdAt.localeCompare(a.createdAt);
  });
}

function importantNotices() {
  return state.notices.filter((item) => item.level === "important");
}

function unreadAlerts() {
  const taskAlerts = state.tasks.filter((item) => item.unread).map((item) => ({
    title: item.title,
    detail: item.detail,
  }));
  const noticeAlerts = state.notices.filter((item) => item.unread).map((item) => ({
    title: item.title,
    detail: item.detail,
  }));
  return [...taskAlerts, ...noticeAlerts];
}

function callPhone(phone) {
  if (!phone) return;
  window.location.href = `tel:${phone}`;
}

function valueOf(id) {
  const node = document.getElementById(id);
  return node ? node.value.trim() : "";
}

function selectedValue(id) {
  const node = document.getElementById(id);
  return node ? node.value : "";
}

function serviceTitle(kind) {
  const map = {
    meal: "助餐",
    medicine: "买药",
    housework: "家政",
    escort: "陪诊",
    bill: "缴费",
    travel: "出行",
  };
  return map[kind] || kind;
}

function sortReminderList() {
  state.reminders.sort((a, b) => a.time.localeCompare(b.time));
}

function formatDate(date) {
  return `${date.getMonth() + 1}月${date.getDate()}日`;
}

function formatDateTime(date) {
  const hh = String(date.getHours()).padStart(2, "0");
  const mm = String(date.getMinutes()).padStart(2, "0");
  return `${date.getMonth() + 1}月${date.getDate()}日 ${hh}:${mm}`;
}

function formatDateTimeValue(raw) {
  const date = new Date(raw);
  if (Number.isNaN(date.getTime())) return raw;
  return formatDateTime(date);
}

function greeting() {
  const hour = new Date().getHours();
  if (hour < 12) return "早上好";
  if (hour < 18) return "下午好";
  return "晚上好";
}

function maskPin(pin) {
  if (!pin) return "****";
  return "•".repeat(pin.length);
}

function normalizeState() {
  state.profile.switchPin = state.profile.switchPin || "2580";
  state.tasks = state.tasks.map((item) => ({
    createdAt: item.createdAt || new Date().toISOString(),
    unread: item.unread === true,
    ...item,
  }));
  state.notices = state.notices.map((item) => ({
    unread: item.unread === true,
    ...item,
  }));
}

function uid() {
  return Math.random().toString(36).slice(2, 10);
}

function escapeHtml(value) {
  return String(value)
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;");
}

function registerServiceWorker() {
  if ("serviceWorker" in navigator) {
    window.addEventListener("load", () => {
      navigator.serviceWorker.register("./sw.js").catch(() => {});
    });
  }
}
