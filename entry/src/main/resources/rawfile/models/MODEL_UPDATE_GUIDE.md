# 模型更换指南

本文档说明如何更换 YOLOv8 模型以支持更多识别类型。

## 快速更换步骤

### 1. 准备新模型

训练好新的 YOLOv8 模型后，需要转换为 NCNN 格式：

```bash
# 使用 PNNX 工具转换 PyTorch 模型为 NCNN
# 参考: https://github.com/Tencent/ncnn/tree/master/tools/pnnx

# 1. 导出 ONNX 模型
yolo export model=your_model.pt format=onnx

# 2. 使用 PNNX 转换为 NCNN
pnnx your_model.onnx inputshape=[1,3,640,640]

# 3. 得到两个文件：
#    - your_model.ncnn.param
#    - your_model.ncnn.bin
```

### 2. 替换模型文件

将转换后的模型文件复制到项目中：

```bash
# 重命名并复制到 models 目录
cp your_model.ncnn.param entry/src/main/resources/rawfile/models/yolov8.param
cp your_model.ncnn.bin entry/src/main/resources/rawfile/models/yolov8.bin
```

### 3. 更新配置文件

编辑 `entry/src/main/resources/rawfile/models/model_info.json`：

```json
{
  "model_name": "your_model_name",
  "model_version": "2.0.0",
  "model_type": "YOLOv8",
  "input_format": "RGB",
  "input_shape": [1, 3, 640, 640],
  "output_format": "FLOAT32",
  "class_names": [
    "class_1",
    "class_2",
    "class_3",
    "class_4",
    "class_5"
  ],
  "preprocessing": {
    "resize": [640, 640],
    "normalize": {
      "mean": [0, 0, 0],
      "std": [255, 255, 255]
    },
    "format": "RGB"
  },
  "postprocessing": {
    "confidence_threshold": 0.25,
    "nms_threshold": 0.45,
    "max_detections": 300,
    "num_classes": 5
  },
  "class_info": {
    "class_1": {
      "chinese_name": "类别1中文名",
      "severity": "low",
      "color": "#4CAF50"
    },
    "class_2": {
      "chinese_name": "类别2中文名",
      "severity": "medium",
      "color": "#FF9800"
    },
    "class_3": {
      "chinese_name": "类别3中文名",
      "severity": "high",
      "color": "#FF5722"
    }
  }
}
```

### 4. 更新类别名称文件（可选）

编辑 `entry/src/main/resources/rawfile/models/class_names.txt`：

```
class_1
class_2
class_3
class_4
class_5
```

### 5. 重新编译运行

1. 在 DevEco Studio 中清理项目：Build -> Clean Project
2. 重新编译：Build -> Rebuild Project
3. 运行应用测试新模型

## 配置说明

### model_info.json 字段说明

- **model_name**: 模型名称
- **model_version**: 模型版本号
- **model_type**: 模型类型（YOLOv8）
- **class_names**: 类别名称列表（英文，与模型训练时一致）
- **class_info**: 类别详细信息
  - **chinese_name**: 中文名称（用于显示）
  - **severity**: 严重程度（low/medium/high）
  - **color**: 显示颜色（十六进制）
- **preprocessing**: 预处理参数
  - **resize**: 输入尺寸
  - **normalize**: 归一化参数
- **postprocessing**: 后处理参数
  - **confidence_threshold**: 置信度阈值
  - **nms_threshold**: NMS 阈值
  - **num_classes**: 类别数量

## 注意事项

1. **类别数量必须匹配**：`class_names` 数组长度必须与 `num_classes` 一致
2. **类别名称必须匹配**：`class_names` 中的名称必须与模型训练时的类别名称完全一致
3. **输入尺寸**：默认为 640x640，如果模型使用其他尺寸需要修改
4. **文件命名**：模型文件必须命名为 `yolov8.param` 和 `yolov8.bin`
5. **编码格式**：JSON 文件使用 UTF-8 编码

## 验证模型

更换模型后，建议进行以下验证：

1. **编译检查**：确保项目能正常编译
2. **加载测试**：查看日志，确认模型加载成功
3. **推理测试**：使用测试图片进行推理，检查结果
4. **性能测试**：测试推理速度和准确率

## 示例：添加新类别

假设要添加"稻瘟病"类别：

1. 训练包含新类别的模型
2. 转换为 NCNN 格式
3. 更新 `model_info.json`：

```json
{
  "class_names": [
    "leaf_spot_disease",
    "brown_spot",
    "tungro",
    "bacterial_blight",
    "rice_blast"  // 新增类别
  ],
  "postprocessing": {
    "num_classes": 5  // 更新类别数量
  },
  "class_info": {
    "rice_blast": {
      "chinese_name": "稻瘟病",
      "severity": "high",
      "color": "#F44336"
    }
  }
}
```

4. 重新编译运行

## 故障排查

### 模型加载失败

- 检查文件路径是否正确
- 检查文件是否损坏
- 查看日志中的详细错误信息

### 推理结果异常

- 检查类别数量是否匹配
- 检查预处理参数是否正确
- 检查模型是否正确转换

### 性能问题

- 调整 `confidence_threshold` 和 `nms_threshold`
- 考虑使用更小的模型
- 检查是否启用了硬件加速

## 技术支持

如有问题，请查看：
- NCNN 官方文档：https://github.com/Tencent/ncnn
- YOLOv8 官方文档：https://docs.ultralytics.com/
- 项目 Issues：提交问题到项目仓库
