# PeriodTracker

纯本地、无网络、无第三方依赖的 iOS 17+ SwiftUI 经期记录 App 源码骨架。

## 使用方式

1. 在 macOS 上用 Xcode 15+ 新建 iOS App 项目，Interface 选择 SwiftUI，Storage 可选择 SwiftData。
2. 将 `PeriodTracker/` 目录下的 Swift 文件加入 App target。
3. 确认 Deployment Target 为 iOS 17.0 或更高。
4. 运行 Preview 或真机编译验证。

## 已实现

- SwiftData 本地模型：`PeriodRecord`、`DailyLog`
- 首页状态预测和“今天姨妈来了/走了”快速开关
- `UICalendarView` 日历桥接与经期区间记录
- 白带颜色、疼痛部位、心情 Emoji 记录
- 本地知识库与白带颜色联动弹窗
- 历史经期柱状统计与单次记录分析
- 冷启动 28 天周期、5 天经期；第 4 条记录起动态修正平均值

所有数据保存在本机，不包含任何网络请求代码。
