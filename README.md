# 水稻病虫害识别系统 - HarmonyOS版

基于HarmonyOS NEXT开发的智能农业应用，集成本地AI推理和云端检测，实现水稻病虫害的智能识别与社区交流。

## 项目简介

本项目是一款面向农业领域的HarmonyOS原生应用，主要功能包括：

- 🌾 **病虫害识别**：支持本地NCNN推理和云端检测双模式
- 📸 **智能拍照**：集成相机功能，实时拍摄识别
- 🗺️ **地图定位**：基于高德地图的病虫害地理分布
- 💬 **社区交流**：用户可发布动态、分享经验
- 📊 **数据统计**：病虫害发生趋势分析
- 👤 **用户系统**：完整的登录注册和个人中心

## 技术栈

- **开发工具**：DevEco Studio 5.0+
- **开发语言**：ArkTS
- **API版本**：HarmonyOS NEXT API 18
- **AI框架**：NCNN (本地推理)
- **网络请求**：@ohos/axios
- **地图服务**：高德地图SDK
- **UI框架**：ArkUI

## 项目结构

```
sdjcHarmonyOS/
├── entry/                          # 主模块
│   ├── src/main/
│   │   ├── ets/                   # ArkTS源码
│   │   │   ├── entryability/     # 应用入口
│   │   │   ├── pages/            # 页面
│   │   │   │   ├── Index.ets     # 首页
│   │   │   │   ├── community/    # 社区模块
│   │   │   │   ├── detection/    # 识别模块
│   │   │   │   ├── map/          # 地图模块
│   │   │   │   └── profile/      # 个人中心
│   │   │   ├── services/         # 业务服务
│   │   │   │   ├── ApiService.ets          # API服务
│   │   │   │   ├── LocalInferenceService.ets # 本地推理
│   │   │   │   └── LocationService.ets     # 定位服务
│   │   │   └── utils/            # 工具类
│   │   ├── cpp/                  # C++代码（NCNN集成）
│   │   └── resources/            # 资源文件
│   │       └── rawfile/models/   # AI模型文件
│   └── build-profile.json5       # 构建配置
├── AppScope/                      # 应用全局配置
└── oh-package.json5              # 依赖配置
```

## 核心功能

### 1. 病虫害识别

- **本地推理**：基于NCNN框架的YOLOv8模型，支持离线识别
- **云端检测**：连接后端Python服务，使用深度学习模型
- **智能降级**：本地推理失败自动切换到云端检测

### 2. 社区功能

- 发布动态（支持图片、定位）
- 评论互动
- 点赞收藏
- 地区筛选

### 3. 地图功能

- 病虫害地理分布可视化
- 实时定位
- 区域统计

### 4. 用户系统

- 手机号登录/注册
- 个人信息管理
- 历史记录查询

## 环境要求

- **操作系统**：Windows 10/11 64位 或 macOS
- **内存**：16GB及以上
- **硬盘**：100GB及以上可用空间
- **DevEco Studio**：5.0.3.900 或更高版本
- **HarmonyOS SDK**：API 18 或更高

## 快速开始

### 1. 克隆项目

```bash
git clone https://github.com/ajajnb187/sd-HarmonyOS.git
cd sd-HarmonyOS
```

### 2. 安装依赖

使用DevEco Studio打开项目，IDE会自动安装依赖。

或手动安装：

```bash
ohpm install
```

### 3. 配置签名

在 `build-profile.json5` 中配置你的签名信息：

```json5
{
  "signingConfigs": [
    {
      "name": "default",
      "type": "HarmonyOS",
      "material": {
        "storeFile": "./key/your.p12",
        "profile": "./key/your.p7b",
        "certpath": "./key/your.cer"
      }
    }
  ]
}
```

### 4. 配置后端地址

修改 `entry/src/main/ets/services/ApiService.ets` 中的API地址：

```typescript
private baseUrl: string = 'http://your-backend-url:5000';
```

### 5. 运行项目

- **模拟器运行**：Tools → Device Manager → 启动模拟器
- **真机运行**：连接华为手机，开启开发者模式
- 点击运行按钮或按 `Shift+F10`

## 配置说明

### NCNN模型配置

模型文件位于 `entry/src/main/resources/rawfile/models/`：

- `yolov8.param` - NCNN模型参数
- `yolov8.bin` - NCNN模型权重
- `model_info.json` - 模型配置信息

### 高德地图配置

在 `entry/src/main/ets/pages/map/Map.ets` 中配置你的高德地图API Key：

```typescript
private mapApiKey: string = 'your-amap-api-key';
```

## 开发指南

### 添加新页面

1. 在 `entry/src/main/ets/pages/` 创建新页面
2. 在 `entry/src/main/resources/base/profile/main_pages.json` 注册路由
3. 使用 `router.pushUrl()` 进行页面跳转

### 调用API

```typescript
import ApiService from '../services/ApiService';

// 获取实例
const apiService = ApiService.getInstance();

// 调用接口
const result = await apiService.someMethod();
```

### 本地推理

```typescript
import LocalInferenceService from '../services/LocalInferenceService';

// 初始化
await LocalInferenceService.getInstance().initializeModel();

// 推理
const result = await LocalInferenceService.getInstance().detect(pixelMap);
```

## 常见问题

### 1. 编译错误

- 确保DevEco Studio版本 ≥ 5.0.3.900
- 检查SDK是否完整安装
- 清理缓存：Build → Clean Project

### 2. 模拟器无法启动

- 检查BIOS中是否开启虚拟化（VT-x/AMD-V）
- 关闭Hyper-V（如果冲突）
- 使用HVD远程模拟器：Tools → HVD Manager

### 3. 网络请求失败

- 检查后端服务是否启动
- 检查网络权限配置
- 查看日志排查问题

## 项目特色

- ✅ **纯血鸿蒙**：基于HarmonyOS NEXT原生开发
- ✅ **AI集成**：本地NCNN推理 + 云端检测
- ✅ **完整功能**：识别、社区、地图、用户系统
- ✅ **代码规范**：严格遵循ArkTS编码规范
- ✅ **解耦设计**：模型配置可动态替换

## 后续计划

- [ ] 支持更多病虫害类型识别
- [ ] 优化本地推理性能
- [ ] 增加数据统计分析功能
- [ ] 支持多语言
- [ ] 增加专家咨询功能

## 贡献指南

欢迎提交Issue和Pull Request！

1. Fork本项目
2. 创建特性分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 提交Pull Request

## 开源协议

本项目采用 MIT 协议开源。

## 联系方式

- 项目地址：https://github.com/ajajnb187/sd-HarmonyOS
- 问题反馈：https://github.com/ajajnb187/sd-HarmonyOS/issues

## 致谢

感谢以下开源项目：

- [NCNN](https://github.com/Tencent/ncnn) - 高性能神经网络推理框架
- [YOLOv8](https://github.com/ultralytics/ultralytics) - 目标检测模型
- [高德地图](https://lbs.amap.com/) - 地图服务

---

**注意**：本项目仅供学习交流使用，请勿用于商业用途。
