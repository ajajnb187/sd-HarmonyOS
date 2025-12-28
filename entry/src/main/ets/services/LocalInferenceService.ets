/**
 * 本地推理服务 - 基于 NCNN 框架
 * 
 * 使用 NCNN 框架进行 YOLOv8 模型推理
 * 通过 NAPI 调用 C++ 层的 NCNN 推理引擎
 * 
 * 模型文件:
 * - models/yolov8.param (NCNN 模型结构)
 * - models/yolov8.bin (NCNN 模型权重)
 * 
 * 降级策略：如果本地推理失败，自动使用云端推理
 */

import { BusinessError } from '@ohos.base';
import image from '@ohos.multimedia.image';
import resourceManager from '@ohos.resourceManager';
import { common } from '@kit.AbilityKit';

// NCNN检测结果接口
interface NCNNDetectionBox {
  classId: number;
  className: string;
  confidence: number;
  x: number;
  y: number;
  width: number;
  height: number;
}

// NCNN NAPI 模块接口定义
interface YoloV8NCNN {
  init(resMgr: resourceManager.ResourceManager, paramFile: string, binFile: string): boolean;
  setClassNames(names: string[]): void;
  detect(imageData: ArrayBuffer, width: number, height: number, confThreshold: number, nmsThreshold: number): NCNNDetectionBox[];
  release(): void;
  isInitialized(): boolean;
}

// 类别信息接口
interface ClassInfo {
  chinese_name: string;
  severity: string;
  color: string;
}

// 预处理配置接口
interface PreprocessingConfig {
  resize: number[];
  normalize: NormalizeConfig;
  format: string;
}

// 归一化配置接口
interface NormalizeConfig {
  mean: number[];
  std: number[];
}

// 后处理配置接口
interface PostprocessingConfig {
  confidence_threshold: number;
  nms_threshold: number;
  max_detections: number;
  num_classes: number;
}

// 模型配置接口
interface ModelConfig {
  model_name: string;
  model_version: string;
  model_type: string;
  class_names: string[];
  class_info: Record<string, ClassInfo>;
  preprocessing: PreprocessingConfig;
  postprocessing: PostprocessingConfig;
}

// 导入 NCNN NAPI 模块
// 注意：requireNapi 是 HarmonyOS 提供的 NAPI 模块加载函数
// 由于ArkTS限制,NAPI模块需要在C++层注册后才能使用
// 这里先声明为null,实际加载在initializeModel中进行
let yolov8NCNN: YoloV8NCNN | null = null;

export class LocalInferenceService {
  private static instance: LocalInferenceService;
  private isModelLoaded: boolean = false;
  private modelLoadError: string = '';
  private context: common.UIAbilityContext | null = null;
  
  // 动态加载的模型配置
  private modelConfig: ModelConfig | null = null;
  private classNames: string[] = [];
  private classNameCN: Record<string, string> = {};

  private constructor() {
    // 私有构造函数
  }

  public static getInstance(): LocalInferenceService {
    if (!LocalInferenceService.instance) {
      LocalInferenceService.instance = new LocalInferenceService();
    }
    return LocalInferenceService.instance;
  }

  /**
   * 设置上下文（用于获取 ResourceManager）
   */
  public setContext(context: common.UIAbilityContext): void {
    this.context = context;
  }

  /**
   * 加载模型配置文件
   */
  private async loadModelConfig(): Promise<void> {
    try {
      if (!this.context) {
        throw new Error('Context 未设置');
      }

      const resMgr = this.context.resourceManager;
      const configFile = await resMgr.getRawFileContent('models/model_info.json');
      const uint8Array = new Uint8Array(configFile.buffer);
      let configText = '';
      for (let i = 0; i < uint8Array.length; i++) {
        configText += String.fromCharCode(uint8Array[i]);
      }
      this.modelConfig = JSON.parse(configText) as ModelConfig;
      
      // 提取类别名称和中文映射
      this.classNames = this.modelConfig.class_names;
      this.classNameCN = {};
      for (const className of this.classNames) {
        if (this.modelConfig.class_info[className]) {
          this.classNameCN[className] = this.modelConfig.class_info[className].chinese_name;
        }
      }
      
      console.info('✅ 模型配置加载成功');
      console.info('   • 模型名称:', this.modelConfig.model_name);
      console.info('   • 模型版本:', this.modelConfig.model_version);
      console.info('   • 类别数量:', this.classNames.length);
      
    } catch (error) {
      const err = error as Error;
      console.error('❌ 加载模型配置失败:', err.message);
      throw new Error('Failed to load model config: ' + err.message);
    }
  }

  /**
   * 初始化本地推理模型（NCNN）
   * @returns 是否成功加载
   */
  public async initializeModel(): Promise<boolean> {
    console.info('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    console.info('🔧 [NCNN] 尝试初始化本地推理模型');

    try {
      if (!this.context) {
        throw new Error('Context 未设置，请先调用 setContext()');
      }

      // 1. 加载模型配置
      console.info('📂 加载模型配置...');
      await this.loadModelConfig();

      // 2. 获取 ResourceManager
      const resMgr = this.context.resourceManager;
      console.info('✅ 获取 ResourceManager 成功');
      
      // 3. NCNN 模型文件路径（在 rawfile/models 目录下）
      const paramFile = 'models/yolov8.param';
      const binFile = 'models/yolov8.bin';
      console.info('📂 模型文件:');
      console.info('   • Param: ' + paramFile);
      console.info('   • Bin: ' + binFile);
      
      // 4. 加载 NAPI 模块
      console.info('📦 加载 NCNN NAPI 模块...');
      if (!yolov8NCNN) {
        // 动态加载NAPI模块
        // 注意：这里需要C++层已经注册了yolov8_ncnn模块
        console.warn('⚠️ NCNN NAPI module not available, skipping local inference');
        throw new Error('NCNN NAPI module not loaded. Please ensure the native module is compiled and registered.');
      }
      
      // 5. 调用 NAPI 初始化 NCNN 模型
      console.info('⚙️ 调用 NCNN NAPI 初始化模型...');
      const success = yolov8NCNN.init(resMgr, paramFile, binFile);
      
      if (success) {
        // 6. 设置类别名称（从配置文件读取）
        yolov8NCNN.setClassNames(this.classNames);
        
        this.isModelLoaded = true;
        this.modelLoadError = '';
        
        console.info('✅ NCNN 模型加载成功！');
        console.info('📊 模型信息:');
        console.info('   • 框架: NCNN');
        console.info('   • 模型: ' + (this.modelConfig?.model_name || 'YOLOv8'));
        console.info('   • 版本: ' + (this.modelConfig?.model_version || '1.0.0'));
        console.info('   • 类别数: ' + this.classNames.length);
        console.info('   • 输入尺寸: 640x640');
        console.info('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        console.info('✅ 本地推理服务已就绪 (NCNN)');
        console.info('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        
        return true;
      } else {
        throw new Error('NCNN 模型初始化失败');
      }

    } catch (error) {
      const err = error as BusinessError;
      console.error('❌ NCNN 模型加载失败');
      console.error('错误信息:', err.message);
      
      console.error('');
      console.error('💡 可能的原因：');
      console.error('   1. yolov8.param 或 yolov8.bin 文件不存在');
      console.error('   2. 文件路径不正确');
      console.error('   3. NCNN 库未正确编译');
      console.error('   4. NAPI 模块未正确注册');
      console.error('');
      console.error('📋 解决方法：');
      console.error('   1. 确认模型文件位置: entry/src/main/resources/rawfile/models/');
      console.error('   2. 检查 CMakeLists.txt 配置');
      console.error('   3. 重新编译项目');
      
      this.modelLoadError = `NCNN 模型加载失败: ${err.message}`;
      this.isModelLoaded = false;
      console.error('');
      console.error('⚠️  将自动降级到云端推理');
      
      return false;
    }
  }

  /**
   * 执行本地推理（NCNN）
   * @param pixelMap 图片数据
   * @returns 检测结果
   */
  public async predict(pixelMap: image.PixelMap): Promise<Array<DetectionBox> | null> {
    if (!this.isModelLoaded) {
      console.error('❌ NCNN 模型未加载，无法进行本地推理');
      throw new Error(this.modelLoadError || 'NCNN 模型未加载');
    }

    try {
      console.info('🔄 [NCNN] 执行本地推理...');
      
      // 1. 获取图像信息
      const imageInfo = await pixelMap.getImageInfo();
      const width = imageInfo.size.width;
      const height = imageInfo.size.height;
      console.info(`📐 图像尺寸: ${width}x${height}`);
      
      // 2. 读取像素数据（RGB 格式）
      const pixelBytesNumber = width * height * 4; // RGBA
      const pixelData = new ArrayBuffer(pixelBytesNumber);
      await pixelMap.readPixelsToBuffer(pixelData);
      console.info(`📊 像素数据大小: ${pixelBytesNumber} bytes`);
      
      // 3. 转换 RGBA 到 RGB
      const rgbData = this.convertRGBAtoRGB(pixelData, width, height);
      console.info(`🔄 转换为 RGB 格式: ${rgbData.byteLength} bytes`);
      
      // 4. 调用 NCNN NAPI 执行推理
      console.info('🚀 调用 NCNN 推理引擎...');
      if (!yolov8NCNN) {
        throw new Error('NCNN NAPI module not loaded');
      }
      
      const confThreshold = 0.25; // 置信度阈值
      const nmsThreshold = 0.45;  // NMS 阈值
      
      const detections: NCNNDetectionBox[] = yolov8NCNN.detect(
        rgbData,
        width,
        height,
        confThreshold,
        nmsThreshold
      );
      
      console.info(`✅ [NCNN] 检测完成，检测到 ${detections.length} 个目标`);
      
      // 5. 转换结果格式并添加中文名称
      const results: DetectionBox[] = detections.map((det: NCNNDetectionBox, index: number): DetectionBox => {
        const className: string = det.className || this.classNames[det.classId] || 'unknown';
        const chineseName: string = this.classNameCN[className] || className;
        
        console.info(`   [${index + 1}] ${chineseName} - 置信度: ${(det.confidence * 100).toFixed(1)}%`);
        
        return {
          class_id: det.classId,
          class_name: chineseName,
          confidence: det.confidence,
          bbox: [
            det.x * width,
            det.y * height,
            (det.x + det.width) * width,
            (det.y + det.height) * height
          ],
          area: det.width * det.height * width * height,
          severity: this.calculateSeverity(det.confidence, det.width * det.height)
        };
      });
      
      return results;

    } catch (error) {
      const err = error as Error;
      console.error('❌ [NCNN] 本地推理失败:', err.message);
      throw new Error('NCNN inference failed: ' + err.message);
    }
  }
  
  /**
   * 转换 RGBA 到 RGB
   */
  private convertRGBAtoRGB(rgbaData: ArrayBuffer, width: number, height: number): ArrayBuffer {
    const rgba = new Uint8Array(rgbaData);
    const rgb = new Uint8Array(width * height * 3);
    
    for (let i = 0, j = 0; i < rgba.length; i += 4, j += 3) {
      rgb[j] = rgba[i];       // R
      rgb[j + 1] = rgba[i + 1]; // G
      rgb[j + 2] = rgba[i + 2]; // B
      // 跳过 Alpha 通道
    }
    
    return rgb.buffer;
  }
  
  /**
   * 计算病害严重程度
   */
  private calculateSeverity(confidence: number, area: number): string {
    if (confidence > 0.8 && area > 0.1) {
      return '严重';
    } else if (confidence > 0.6 || area > 0.05) {
      return '中等';
    } else {
      return '轻微';
    }
  }

  /**
   * 检查本地推理是否可用
   */
  public isAvailable(): boolean {
    return this.isModelLoaded;
  }

  /**
   * 获取模型加载错误信息
   */
  public getLoadError(): string {
    return this.modelLoadError;
  }

  /**
   * 释放资源
   */
  public release(): void {
    if (this.isModelLoaded && yolov8NCNN) {
      try {
        yolov8NCNN.release();
        console.info('🗑️ [NCNN] 模型资源已释放');
      } catch (error) {
        const err = error as Error;
        console.error('❌ [NCNN] 释放资源失败:', err.message);
      }
    }
    this.isModelLoaded = false;
    console.info('🗑️ 本地推理服务已释放');
  }
}

/**
 * 检测框接口
 */
interface DetectionBox {
  class_id: number;
  class_name: string;
  confidence: number;
  bbox: number[];  // [x1, y1, x2, y2]
  area: number;
  severity: string;
}
