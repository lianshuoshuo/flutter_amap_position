# 地图与定位一起使用

在宿主安装本插件和 `flutter_amap_map: 0.0.1`，按各自的接入说明配置权限。在用户同意隐私政策后，用同一平台 Key 分别初始化定位和地图。

- Android 的 Flutter Gradle 加载器识别到 `:flutter_amap_map` 后，定位插件直接使用它已包含的高德合包。共装的宿主只需要一份合包。独立定位时使用同版本的定位 JAR。
- iOS 保留两个 SDK 的 `:podspec` 行，并核对 Podfile.lock 只有一份 `AMapFoundation 1.9.1`。两个插件共享 `AMapServices`，当前源码遇到不同的 Key 会报错，保留先前配置。
- HarmonyOS NEXT 的两个包共用 `common/location 11.2.1`。在宿主 `ohos/oh-package.json5` 合并[示例中的 overrides](../example/ohos/oh-package.json5)，构建后核对 entry 锁文件。地图仍使用 `map3d 11.1.104`。只在 HarmonyOS 专属 Dart 入口调用地图插件的 `registerAMapHarmonyView()`，并按地图插件说明配置 ArkUI 宿主的纹理视图。定位沿用通用 Dart API。

以下示例在取得隐私同意和系统定位权限后执行。宿主提供有效的 PNG 字节 `markerPngBytes`，以及已知的 GCJ-02 地图中心 `initialCenter`。

```dart
import 'package:flutter_amap_position/flutter_amap_position.dart';
import 'package:flutter_amap_map/flutter_amap_map.dart';

// 仅在 userConsent 为 true 时执行。撤回时请使用下方的 withdrawConsent。
await AMapLocation.initialize(apiKey: platformKey, privacyAgreed: userConsent);
await AMapSdk.initialize(apiKey: platformKey, privacyAgreed: userConsent);

final fix = await AMapLocation.getCurrentPosition();
final canMark = fix.coordinateSystem == AMapCoordinateSystem.gcj02;
final map = AMapView(
  latitude: canMark ? fix.latitude : initialCenter.latitude,
  longitude: canMark ? fix.longitude : initialCenter.longitude,
  zoom: 17,
  markers: [
    if (canMark)
      AMapMarker(
        id: 'phone-location',
        latitude: fix.latitude,
        longitude: fix.longitude,
        pngBytes: markerPngBytes,
      ),
  ],
);
// 把 map 挂到页面上。
```

当坐标系为 `wgs84` 或 `unknown` 时，保留已有地图，暂时隐藏手机标记。iOS 通过[高德区域判断](https://a.amap.com/lbs/static/unzip/iOS_Location_Doc/_a_map_location_common_obj_8h.html)识别可直接使用的点，原始坐标无需重复转换。

## 撤回同意

以下示例适用于两个插件都包含本次改动的源码版本。宿主先清除自己保存的位置和标记，再同时通知两个插件。两个调用都要执行，分别处理预期的拒绝错误，其他异常继续交给宿主。

```dart
import 'package:flutter/services.dart';
import 'package:flutter_amap_map/flutter_amap_map.dart';
import 'package:flutter_amap_position/flutter_amap_position.dart';

Future<void> withdrawConsent() async {
  await Future.wait<void>([
    () async {
      try {
        await AMapSdk.initialize(apiKey: '', privacyAgreed: false);
      } on PlatformException catch (e) {
        if (e.code != 'privacy_not_agreed') rethrow;
      }
    }(),
    () async {
      try {
        await AMapLocation.initialize(apiKey: '', privacyAgreed: false);
      } on AMapLocationException catch (e) {
        if (e.code != AMapLocationErrorCode.privacyNotAgreed) rethrow;
      }
    }(),
  ]);
}
```

重新取得同意后，两个插件分别用原 Key 初始化。地图重新创建时更新控制器引用，持续定位由宿主重新订阅。
