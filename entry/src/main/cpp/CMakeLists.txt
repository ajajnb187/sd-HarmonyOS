# CMakeLists.txt - NCNN YOLOv8 推理模块
# 基于 NCNN 框架实现本地 YOLOv8 推理

cmake_minimum_required(VERSION 3.4.1)
project(yolov8_ncnn)

# 设置 C++ 标准
set(CMAKE_CXX_STANDARD 11)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# 添加 NCNN 库路径（需要预先编译好的 NCNN 库）
# 请将 NCNN 库放置在 entry/src/main/cpp/ncnn 目录下
set(NCNN_DIR ${CMAKE_CURRENT_SOURCE_DIR}/ncnn)

# 包含 NCNN 头文件
include_directories(${NCNN_DIR}/include)

# 链接 NCNN 库
link_directories(${NCNN_DIR}/lib/${OHOS_ARCH})

# 添加源文件
add_library(yolov8_ncnn SHARED
    yolov8_ncnn.cpp
    napi_yolov8.cpp
)

# 链接库
target_link_libraries(yolov8_ncnn
    PUBLIC
    ncnn
    ace_napi.z
    hilog_ndk.z
    rawfile.z
)
