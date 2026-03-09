# ai_cockpit

ai_cockpit

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

---

## 项目目录结构

```
lib/
├── main.dart
├── app/
│   ├── app.dart
│   └── routes.dart
├── core/
│   ├── constants/
│   │   └── app_colors.dart
│   ├── theme/
│   │   └── app_theme.dart
│   └── utils/
│       └── logger.dart
├── features/
│   └── home/
│       ├── home_page.dart
│       └── widgets/
└── shared/
    └── widgets/
```

---

## 各文件说明

### `lib/main.dart`

项目入口文件，只负责调用 `runApp()` 启动应用，不包含任何业务逻辑。

---

### `lib/app/`

| 文件 | 作用 |
| :--- | :--- |
| `app.dart` | App 根 Widget，配置 `MaterialApp`，包括标题、主题、路由入口等全局设置 |
| `routes.dart` | 集中管理全部页面路由，统一定义路由名称常量和路由映射表 |

---

### `lib/core/`

存放与业务无关的基础通用代码。

| 文件 | 作用 |
| :--- | :--- |
| `constants/app_colors.dart` | 统一管理全局颜色常量，包括主色、背景色、文字色等，避免颜色值散落在各处 |
| `theme/app_theme.dart` | 定义亮色与暗色两套主题，集中配置 AppBar、字体、组件风格等样式 |
| `utils/logger.dart` | 日志工具类，封装调试日志输出，只在 Debug 模式下打印，统一 info / warning / error 三个级别 |

---

### `lib/features/`

按业务功能模块划分，每个功能独立成一个文件夹，便于维护和扩展。

| 文件 | 作用 |
| :--- | :--- |
| `home/home_page.dart` | 首页页面 Widget，当前展示「你好」欢迎文字 |
| `home/widgets/` | 存放仅属于首页的局部子组件，与全局组件区分 |

---

### `lib/shared/`

| 目录 | 作用 |
| :--- | :--- |
| `widgets/` | 存放全局通用 Widget，可在多个页面复用的组件统一放在此处 |

---

### `test/`

| 文件 | 作用 |
| :--- | :--- |
| `widget_test.dart` | 自动化 UI 测试文件，模拟用户操作并验证界面是否符合预期，无需手动启动模拟器 |