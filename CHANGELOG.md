## 未发布

- 会话结束时丢弃缓冲位置，撤回同意后拦截旧的单次结果并通知原生 SDK。
- iOS 根据高德定位 SDK 的区域判断标注 GCJ-02，无法判断时保留 unknown。
- iOS 检查共享 Key。使用穷举 switch 的宿主需处理新增的 `AMapLocationErrorCode.initializationConflict`。
- 鸿蒙示例锁定 common、location 为 11.2.1。

## 0.0.2

- 将 pub.dev 包页面的仓库链接直接指向 `lianshuoshuo/flutter_amap_position`。

## 0.0.1

- pub.dev 安装名为 `flutter_amap_position`。
- 接入 Android、iOS 和 HarmonyOS NEXT 的高德定位 SDK。
- 支持宿主传入 Key 和隐私选择、带超时的单次定位，以及可停止和取消订阅的前台定位流。
- 返回经纬度、水平精度、定位时间和坐标系，提供统一错误及原生错误码。
- 增加独立示例、中文接入文档和与 `flutter_amap_map 0.0.1` 共装的说明。
