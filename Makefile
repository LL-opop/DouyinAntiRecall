# 指定打包格式为 rootless（无根越狱，适配 Dopamine / palera1n 等现代越狱）
THEOS_PACKAGE_SCHEME = rootless

# 指定编译的目标 CPU 架构：arm64（A7~A11）和 arm64e（A12 及以上芯片）
ARCHS = arm64 arm64e
# 指定使用 clang 编译器、iOS 16.5 SDK、最低兼容 iOS 15.0
TARGET := iphone:clang:16.5:15.0
# 安装完成后自动重启抖音主进程 Aweme 及后台推送扩展进程 AwemeNotificationService，确保新代码立即生效
INSTALL_TARGET_PROCESSES = Aweme AwemeNotificationService

# 引入 Theos 的通用编译规则文件
include $(THEOS)/makefiles/common.mk

# 定义插件的名称（必须与 .plist 过滤文件名及下方变量前缀一致）
TWEAK_NAME = DouyinAntiRecall

# 指定需要编译的源文件列表
DouyinAntiRecall_FILES = Tweak.x
# 开启 Objective-C 自动引用计数（ARC），自动管理对象内存
DouyinAntiRecall_CFLAGS = -fobjc-arc
# 链接需要用到的系统框架（UIKit 用于监听启动通知，Foundation 提供字符串/文件/GCD）
DouyinAntiRecall_FRAMEWORKS = UIKit Foundation

# 引入 Theos 的 Tweak 专用编译打包规则
include $(THEOS_MAKE_PATH)/tweak.mk
