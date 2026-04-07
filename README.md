# 银龄全景助手

这次版本重点做了两件事：

- 把页面改成更适合老人阅读的样子：大标题、少文字、短句表达、主按钮更突出。
- 新增了一套 `iOS SwiftUI` 工程，可以直接在 `Xcode` 里打开并运行到 iPhone 模拟器或真机。

## 这版的优化点

- 首页只保留最重要的信息：下次吃药、服务进度、主要联系人、最近复诊。
- 一级入口收成 4 个：`首页`、`吃药`、`服务`、`家人`。
- 每张卡片尽量压成：`大标题 + 一行说明 + 一个主操作`。
- 固定保留底部大按钮：`家人`、`一键求助`。
- 减少长段说明，把“帮助”放到单独弹层里。

## iOS 工程

直接打开这个工程：

- [SilverCompanionIOS.xcodeproj](/Users/el1x1rs/Desktop/第一个项目/SilverCompanionIOS.xcodeproj)

App 入口文件：

- [SilverCompanionIOSApp.swift](/Users/el1x1rs/Desktop/第一个项目/SilverCompanionIOS/App/SilverCompanionIOSApp.swift)

共享页面和逻辑：

- [Views.swift](/Users/el1x1rs/Desktop/第一个项目/Sources/SilverCompanion/Views.swift)
- [AppStore.swift](/Users/el1x1rs/Desktop/第一个项目/Sources/SilverCompanion/AppStore.swift)
- [Models.swift](/Users/el1x1rs/Desktop/第一个项目/Sources/SilverCompanion/Models.swift)

## 运行方式

如果你的 Mac 已安装完整 `Xcode`：

1. 打开 [SilverCompanionIOS.xcodeproj](/Users/el1x1rs/Desktop/第一个项目/SilverCompanionIOS.xcodeproj)
2. 左上角选择 `SilverCompanionIOS`
3. 选择一个 `iPhone Simulator`
4. 点运行按钮

也可以双击：

- [打开iOS工程.command](/Users/el1x1rs/Desktop/第一个项目/打开iOS工程.command)

## 当前机器的限制

我已经完成了以下验证：

- `swift build` 通过，说明共享 SwiftUI 代码可编译
- `plutil -lint SilverCompanionIOS.xcodeproj/project.pbxproj` 通过
- `plutil -lint SilverCompanionIOS/App/Info.plist` 通过

但这台机器当前只有 `Command Line Tools`，没有完整 `Xcode` 和 `iphonesimulator` SDK，所以我这里没法直接把 iOS 模拟器启动起来做最后一步运行验证。

## 旧的桌面版

原来的 macOS 版本入口还保留着：

- [启动银龄全景助手.command](/Users/el1x1rs/Desktop/第一个项目/启动银龄全景助手.command)
