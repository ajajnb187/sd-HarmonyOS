# NCNN 库集成说明

## 目录结构

```
entry/src/main/cpp/
├── CMakeLists.txt          # CMake 编译配置
├── yolov8_ncnn.h           # YOLOv8 NCNN 推理引擎头文件
├── yolov8_ncnn.cpp         # YOLOv8 NCNN 推理引擎实现
├── napi_yolov8.cpp         # NAPI 封装层
├── README_NCNN.md          # 本文档
└── ncnn/                   # NCNN 库目录（需要手动添加）
    ├── include/            # NCNN 头文件
    │   └── ncnn/
    │       ├── net.h
    │       ├── mat.h
    │       └── ...
    └── lib/                # NCNN 库文件
        ├── arm64-v8a/      # ARM64 架构
        │   └── libncnn.a
        ├── armeabi-v7a/    # ARM32 架构
        │   └── libncnn.a
        └── x86_64/         # x86_64 架构（模拟器）
            └── libncnn.a
```

## NCNN 库获取方式

### 方法一：从官方仓库编译（推荐）

1. 克隆 NCNN 仓库：
```bash
git clone https://github.com/Tencent/ncnn.git
cd ncnn
```

2. 编译 HarmonyOS 版本：
```bash
# 编译 ARM64 版本
mkdir build-harmonyos-arm64
cd build-harmonyos-arm64
cmake -DCMAKE_TOOLCHAIN_FILE=../toolchains/harmonyos-arm64.cmake \
      -DCMAKE_BUILD_TYPE=Release \
      -DNCNN_VULKAN=OFF \
      -DNCNN_BUILD_EXAMPLES=OFF \
      ..
make -j4
make install

# 编译 x86_64 版本（模拟器）
mkdir build-harmonyos-x86_64
cd build-harmonyos-x86_64
cmake -DCMAKE_TOOLCHAIN_FILE=../toolchains/harmonyos-x86_64.cmake \
      -DCMAKE_BUILD_TYPE=Release \
      -DNCNN_VULKAN=OFF \
      -DNCNN_BUILD_EXAMPLES=OFF \
      ..
make -j4
make install
```

3. 复制编译产物到项目：
```bash
# 复制头文件
cp -r install/include/ncnn entry/src/main/cpp/ncnn/include/

# 复制库文件
mkdir -p entry/src/main/cpp/ncnn/lib/arm64-v8a
cp install/lib/libncnn.a entry/src/main/cpp/ncnn/lib/arm64-v8a/

mkdir -p entry/src/main/cpp/ncnn/lib/x86_64
cp install/lib/libncnn.a entry/src/main/cpp/ncnn/lib/x86_64/
```

### 方法二：使用预编译库

如果官方提供了 HarmonyOS 预编译库，可以直接下载使用。

## 验证 NCNN 库安装

确保以下文件存在：

```
entry/src/main/cpp/ncnn/
├── include/ncnn/
│   ├── net.h
│   ├── mat.h
│   ├── layer.h
│   └── ...
└── lib/
    ├── arm64-v8a/libncnn.a
    └── x86_64/libncnn.a
```

## 编译项目

1. 确保 NCNN 库已正确放置
2. 在 DevEco Studio 中编译项目
3. 检查编译日志，确认 NCNN 库被正确链接

## 常见问题

### Q: 编译时找不到 NCNN 头文件
A: 检查 `entry/src/main/cpp/ncnn/include/ncnn/` 目录是否存在且包含所需头文件

### Q: 链接时找不到 libncnn.a
A: 检查 `entry/src/main/cpp/ncnn/lib/${OHOS_ARCH}/` 目录是否存在对应架构的库文件

### Q: 运行时崩溃
A: 
1. 检查模型文件是否正确放置在 `entry/src/main/resources/rawfile/models/` 目录
2. 检查 NAPI 模块是否正确注册
3. 查看日志输出，定位具体错误

## 注意事项

1. NCNN 库需要针对不同架构分别编译
2. 模拟器使用 x86_64 架构，真机使用 arm64-v8a 架构
3. 确保 NCNN 版本与 YOLOv8 模型兼容
4. 编译时关闭 Vulkan 支持（HarmonyOS 暂不支持）
