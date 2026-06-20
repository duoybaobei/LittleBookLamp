# 小书灯 LittleBookLamp

小书灯是一个 iOS 本地儿童学习陪伴 App。第一版聚焦幼儿园陪读：家长设置、今日故事、跟读练习和本地成长记录。

产品原则：

- AI 藏在学习流程里，不做开放式聊天机器人。
- 默认本地保存孩子数据，不上传声音或文本。
- 儿童模式无广告、无第三方统计、无网页跳转。
- 家长模式负责设置、报告和后续模型下载管理。

## 技术栈

- Swift 6
- SwiftUI + Observation
- SwiftData
- AVSpeechSynthesizer
- SFSpeechRecognizer on-device recognition
- XcodeGen

## 本地开发

```bash
xcodegen generate
xcodebuild build -scheme LittleBookLamp -destination 'platform=iOS Simulator,name=iPhone 17'
```

如果本机没有 `iPhone 17` 模拟器，请用 `xcrun simctl list devices available` 选择一个可用设备。
