// 引入 UIKit 框架：提供字体 UIFont、动态颜色 UIColor、居中段落样式 NSMutableParagraphStyle 等排版能力
#import <UIKit/UIKit.h>
// 引入 Foundation 框架：提供字符串、集合、JSON 解析、日期格式化、NSUserDefaults、GCD 队列等基础能力
#import <Foundation/Foundation.h>
// 引入 Objective-C Runtime 头文件：提供关联对象（用于防重复绑定双指快捷菜单手势）
#import <objc/runtime.h>

// =============================================================================
// 第一部分：抖音 IM 原生类接口声明（仅告诉编译器方法签名，避免 ARC 编译警告或报错）
// =============================================================================

// 声明 TIMXMessageORM 数据库行模型常用属性
@interface TIMXMessageORM : NSObject
@property (nonatomic, strong) NSString *identifier;
@property (nonatomic, assign) long long serverMessageID;
@property (nonatomic, assign) long long pullIndex;
@property (nonatomic, assign) long long orderIndex;
@property (nonatomic, assign) long long indexInConversationV2;
@property (nonatomic, strong) NSString *belongingConversationIdentifier;
@property (nonatomic, strong) NSString *content;
@property (nonatomic, strong) NSDictionary *contentDictionary;
@property (nonatomic, strong) NSString *ext;
@property (nonatomic, strong) NSDictionary *extDictionary;
@property (nonatomic, assign) long long type;
@property (nonatomic, assign) BOOL deleted;
@property (nonatomic, assign) long long sender;
@property (nonatomic, strong) NSString *senderSecID;
@property (nonatomic, strong) NSDate *serverCreatedAt;
@property (nonatomic, strong) NSDate *createdAt;
@property (nonatomic, strong) NSDictionary *userProfileDictionary;
@end

// 声明消息基类 AWEIMMessage 常用字段及抖音原生按 UID 查群/私聊显示名方法
@interface AWEIMMessage : NSObject
@property (nonatomic, copy) NSString *messageID;
@property (nonatomic, copy) NSString *conversationID;
@property (nonatomic, copy) NSString *fromUid;
@property (nonatomic, assign) long long messageType;
@property (nonatomic, assign) long long aweType;
@property (nonatomic, assign) long long createTime;
@property (nonatomic, assign) long long globalIndex;
@property (nonatomic, assign) long long pullIndex;
@property (nonatomic, assign) long long messageState;
- (id)getContentDict;
- (id)attributedContent;
- (NSString *)getQuoteUserShowNameWithSenderUID:(NSString *)senderUID;
- (NSString *)groupQuoteTitleWithOriginalSenderUID:(NSString *)senderUID;
- (NSString *)quoteTitleWithOriginalSenderUID:(NSString *)senderUID;
@end

// 声明抖音原生撤回提示插件组件与服务（用于把离线未命中推送的“对方撤回了一条消息”升级为真实昵称）
@interface AWEIMMessageNotice_Recall_Plugin : NSObject
@end

@interface IESIMRecallMessageTextService : NSObject
@end

// 声明抖音后台 APNs 推送通知扩展主类（即使抖音被彻底划掉杀后台，收到私信时系统也会唤醒它并传入消息原文！）
@interface AWEExtensionNotificationService : NSObject
@end

// 声明原生系统提示消息类 AWEIMNoticeMessage（支持持久化入库与居中灰字展示）
@interface AWEIMNoticeMessage : AWEIMMessage
@property (nonatomic, strong) NSString *tips;
@property (nonatomic, assign) BOOL isFakeNotice;
- (id)initWithTips:(NSString *)tips templateArray:(NSArray *)templateArray;
@end

// 声明聊天列表数据组件 AWEIMMessageListDataComponent（用于获取最新消息、查人名、点击定位并高亮）
@interface AWEIMMessageListDataComponent : NSObject
- (id)addLocalMessageService;
- (id)latestMessage;
- (void)doReloadAllMessage;
- (void)reloadTableView;
- (BOOL)p_containsMessageWithID:(id)messageID;
- (BOOL)scrollToMessageIDIfPossible:(id)messageID;
- (BOOL)scrollToMessageIDIfPossible:(id)messageID completion:(id)completion;
- (void)scrollToMessageLocationIfNeedWithMessageID:(id)messageID completion:(id)completion;
- (void)p_tryHighlightMsgCellWithMessageID:(id)messageID;
@end

// 声明原生本地加消息交互组件 AWEIMMessageAddLocalMessageInteractor（负责把居中提示写入当前会话和数据库）
@interface AWEIMMessageAddLocalMessageInteractor : NSObject
@property (nonatomic, strong) id fullDetailUser;
@property (nonatomic, weak) id messageListData;
@property (nonatomic, assign) BOOL isFetchMessageFinished;
- (id)vcParent;
- (id)groups;
- (id)p_noticeWithContent:(id)content aweType:(long long)aweType;
- (void)addLocalMessageWithMessage:(id)message insertIntoDB:(BOOL)insertIntoDB completion:(id)completion;
- (void)addLocalMessage:(id)message withCompletion:(id)completion;
@end

// 声明 YYText 富文本点击高亮与标签类（运行时通过 NSClassFromString / %hook 动态绑定，零链接依赖）
@interface YYTextHighlight : NSObject
@property (nonatomic, copy) void (^tapAction)(UIView *containerView, NSAttributedString *text, NSRange range, CGRect rect);
- (void)setColor:(UIColor *)color;
@end

@interface YYLabel : UIView
@property (nonatomic, copy) NSAttributedString *attributedText;
@end

// 声明聊天主页面控制器（用于绑定双指轻点快捷开关菜单）
@interface AWEIMMessageListViewController : UIViewController
- (void)dar_handleSettingsTwoFingerTap:(UITapGestureRecognizer *)gr;
@end

// 声明 TIMX 底层长连接与回退网络请求类（用于第 3 层单向防已读 Protobuf 兜底防火墙）
@interface TIMXLongConnectionPBRequest : NSObject
@property (nonatomic, strong) id message;
@end

@interface TIMXAutoFallbackRequest : NSObject
@property (nonatomic, assign) BOOL shouldSkipNetworkRequest;
@end

// 声明其他运行时安全探测方法（实际调用前均会先用 respondsToSelector: 检查）
@interface NSObject (DARRuntimeMethods)
- (void)setExtDictionary:(NSDictionary *)extDictionary;
- (void)setSyncedExt:(NSDictionary *)syncedExt;
- (void)setExt:(id)ext;
- (void)setDeleted:(BOOL)deleted;
- (void)setRecalled:(BOOL)recalled;
- (void)setConversationID:(NSString *)conversationID;
- (NSString *)conversationID;
- (NSString *)identifier;
- (NSString *)alias;
- (NSString *)nickname;
- (NSString *)displayName;
- (id)conversation;
- (id)addLocalMessageService;
- (void)removeAll;
@end

// =============================================================================
// 第二部分：功能开关持久化（防撤回 / 单向防已读回执）+ 三套持久化 ID 集合与预览映射
// 说明：
//   - 在任意聊天页「双指轻点」即可弹出快捷开关菜单，实时切换、无需重启抖音；
//   - 同时同步写入共享 App Group，后台通知扩展 AwemeNotificationService 也能实时读取开关状态。
// =============================================================================

static NSString *const kDARAppGroupID = @"group.com.ss.iphone.ugc.Aweme.extension";
static const NSUInteger kDARMaxAPNsCacheEntries = 120;

static NSString *const kDARAntiRecallEnabledDefaultsKey = @"dar_anti_recall_enabled_v1";
static NSString *const kDARBlockReadReceiptEnabledDefaultsKey = @"dar_block_read_receipt_enabled_v1";
static const void *kDARTwoFingerGestureAttachedKey = &kDARTwoFingerGestureAttachedKey;

static BOOL gDARAntiRecallEnabled = YES;
static BOOL gDARBlockReadReceiptEnabled = YES;

static NSString *dar_appGroupCachesDir(void) {
    static NSString *dirPath = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSURL *groupURL = [[NSFileManager defaultManager] containerURLForSecurityApplicationGroupIdentifier:kDARAppGroupID];
        if (groupURL.path.length > 0) {
            NSString *caches = [[groupURL.path stringByAppendingPathComponent:@"Library"] stringByAppendingPathComponent:@"Caches"];
            [[NSFileManager defaultManager] createDirectoryAtPath:caches withIntermediateDirectories:YES attributes:nil error:nil];
            dirPath = caches;
        }
    });
    return dirPath;
}

static NSString *dar_sharedSettingsFilePath(void) {
    NSString *dir = dar_appGroupCachesDir();
    return dir.length > 0 ? [dir stringByAppendingPathComponent:@"dar_settings_v1.plist"] : nil;
}

static void dar_loadSettingsOnce(void) {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
        NSNumber *ar = [ud objectForKey:kDARAntiRecallEnabledDefaultsKey];
        NSNumber *rr = [ud objectForKey:kDARBlockReadReceiptEnabledDefaultsKey];

        // 若当前进程（如通知扩展）的 standardUserDefaults 中尚未写入，则从共享 App Group 文件同步
        if (!ar || !rr) {
            NSString *path = dar_sharedSettingsFilePath();
            NSDictionary *shared = path.length > 0 ? [NSDictionary dictionaryWithContentsOfFile:path] : nil;
            if ([shared isKindOfClass:[NSDictionary class]]) {
                if (!ar && [shared[kDARAntiRecallEnabledDefaultsKey] respondsToSelector:@selector(boolValue)]) {
                    ar = shared[kDARAntiRecallEnabledDefaultsKey];
                }
                if (!rr && [shared[kDARBlockReadReceiptEnabledDefaultsKey] respondsToSelector:@selector(boolValue)]) {
                    rr = shared[kDARBlockReadReceiptEnabledDefaultsKey];
                }
            }
        }

        // 首次安装默认两项功能均开启
        gDARAntiRecallEnabled = ar ? [ar boolValue] : YES;
        gDARBlockReadReceiptEnabled = rr ? [rr boolValue] : YES;
    });
}

static void dar_persistSettings(void) {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    [ud setBool:gDARAntiRecallEnabled forKey:kDARAntiRecallEnabledDefaultsKey];
    [ud setBool:gDARBlockReadReceiptEnabled forKey:kDARBlockReadReceiptEnabledDefaultsKey];
    NSString *path = dar_sharedSettingsFilePath();
    if (path.length > 0) {
        NSDictionary *dict = @{
            kDARAntiRecallEnabledDefaultsKey: @(gDARAntiRecallEnabled),
            kDARBlockReadReceiptEnabledDefaultsKey: @(gDARBlockReadReceiptEnabled)
        };
        [dict writeToFile:path atomically:YES];
    }
}

static BOOL dar_isAntiRecallEnabled(void) {
    dar_loadSettingsOnce();
    return gDARAntiRecallEnabled;
}

static BOOL dar_isBlockReadReceiptEnabled(void) {
    dar_loadSettingsOnce();
    return gDARBlockReadReceiptEnabled;
}

// 后台通知扩展每次收到推送时直接读取磁盘最新共享配置（确保主进程刚关掉防撤回后扩展立刻生效）
static BOOL dar_isAntiRecallEnabledForExtension(void) {
    NSString *path = dar_sharedSettingsFilePath();
    if (path.length > 0) {
        NSDictionary *shared = [NSDictionary dictionaryWithContentsOfFile:path];
        if ([shared isKindOfClass:[NSDictionary class]] &&
            [shared[kDARAntiRecallEnabledDefaultsKey] respondsToSelector:@selector(boolValue)]) {
            return [shared[kDARAntiRecallEnabledDefaultsKey] boolValue];
        }
    }
    return YES;
}

static void dar_setAntiRecallEnabled(BOOL enabled) {
    dar_loadSettingsOnce();
    gDARAntiRecallEnabled = enabled;
    dar_persistSettings();
}

static void dar_setBlockReadReceiptEnabled(BOOL enabled) {
    dar_loadSettingsOnce();
    gDARBlockReadReceiptEnabled = enabled;
    dar_persistSettings();
}

// 根据系统语言自动切换中文/英文菜单文案
static BOOL dar_isChineseLocale(void) {
    NSString *lang = [NSLocale preferredLanguages].firstObject;
    return ([lang isKindOfClass:[NSString class]] && [lang hasPrefix:@"zh"]);
}

static inline NSString *dar_L(NSString *zh, NSString *en) {
    return dar_isChineseLocale() ? zh : en;
}

// 顶部悬浮轻量提示条（切换开关后 1.4 秒自动淡出，不打断聊天操作）
static void dar_showFloatingToast(UIView *hostView, NSString *text) {
    if (!hostView || text.length == 0) return;
    dispatch_async(dispatch_get_main_queue(), ^{
        UIView *container = hostView.window ?: hostView;
        UILabel *pill = [[UILabel alloc] init];
        pill.text = text;
        pill.font = [UIFont systemFontOfSize:13.5 weight:UIFontWeightMedium];
        pill.textColor = [UIColor whiteColor];
        pill.textAlignment = NSTextAlignmentCenter;
        pill.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.82];
        pill.layer.cornerRadius = 18.0;
        pill.layer.masksToBounds = YES;
        pill.userInteractionEnabled = NO;
        pill.alpha = 0.0;

        CGSize textSize = [text sizeWithAttributes:@{NSFontAttributeName: pill.font}];
        CGFloat w = MIN(container.bounds.size.width - 40.0, ceil(textSize.width) + 34.0);
        CGFloat h = 36.0;
        CGFloat topInset = container.safeAreaInsets.top;
        CGFloat y = MAX(topInset + 12.0, 56.0);
        pill.frame = CGRectMake((container.bounds.size.width - w) * 0.5, y, w, h);
        [container addSubview:pill];

        [UIView animateWithDuration:0.2 animations:^{
            pill.alpha = 1.0;
        } completion:^(BOOL finished) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.4 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [UIView animateWithDuration:0.25 animations:^{
                    pill.alpha = 0.0;
                } completion:^(BOOL done) {
                    [pill removeFromSuperview];
                }];
            });
        }];
    });
}

static NSString *const kDARSelfRecalledDefaultsKey = @"dar_self_recalled_ids";
static const NSUInteger kDARMaxSavedSelfIDs = 200;

static NSString *const kDARInterceptedRecalledDefaultsKey = @"dar_intercepted_recalled_ids_v4";
static const NSUInteger kDARMaxSavedInterceptedIDs = 500;

static NSString *const kDARNoticedRecalledDefaultsKey = @"dar_noticed_recalled_ids_v4";
static const NSUInteger kDARMaxSavedNoticedIDs = 500;

static NSString *const kDARNoticeTargetMapDefaultsKey = @"dar_notice_target_map_v1";
static NSString *const kDARNoticeTargetOrderDefaultsKey = @"dar_notice_target_order_v1";
static const NSUInteger kDARMaxSavedNoticeTargets = 500;

static NSString *const kDARPreviewMapDefaultsKey = @"dar_msg_preview_map_v2";
static NSString *const kDARPreviewOrderDefaultsKey = @"dar_msg_preview_order_v2";
static const NSUInteger kDARMaxSavedPreviews = 500;

// 弱引用追踪当前打开的聊天组件
__weak static id gDARActiveLocalInteractor = nil;
__weak static id gDARActiveListDataComp = nil;

// 懒加载三套 ID 集合
static NSMutableSet<NSString *> *dar_selfIDSet(void) {
    static NSMutableSet<NSString *> *set = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSArray<NSString *> *saved = [[NSUserDefaults standardUserDefaults] arrayForKey:kDARSelfRecalledDefaultsKey];
        set = saved ? [NSMutableSet setWithArray:saved] : [NSMutableSet set];
    });
    return set;
}

static NSMutableArray<NSString *> *dar_selfIDOrder(void) {
    static NSMutableArray<NSString *> *order = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSArray<NSString *> *saved = [[NSUserDefaults standardUserDefaults] arrayForKey:kDARSelfRecalledDefaultsKey];
        order = saved ? [saved mutableCopy] : [NSMutableArray array];
    });
    return order;
}

static NSMutableSet<NSString *> *dar_interceptedIDSet(void) {
    static NSMutableSet<NSString *> *set = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSArray<NSString *> *saved = [[NSUserDefaults standardUserDefaults] arrayForKey:kDARInterceptedRecalledDefaultsKey];
        set = saved ? [NSMutableSet setWithArray:saved] : [NSMutableSet set];
    });
    return set;
}

static NSMutableArray<NSString *> *dar_interceptedIDOrder(void) {
    static NSMutableArray<NSString *> *order = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSArray<NSString *> *saved = [[NSUserDefaults standardUserDefaults] arrayForKey:kDARInterceptedRecalledDefaultsKey];
        order = saved ? [saved mutableCopy] : [NSMutableArray array];
    });
    return order;
}

static NSMutableSet<NSString *> *dar_noticedIDSet(void) {
    static NSMutableSet<NSString *> *set = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSArray<NSString *> *saved = [[NSUserDefaults standardUserDefaults] arrayForKey:kDARNoticedRecalledDefaultsKey];
        set = saved ? [NSMutableSet setWithArray:saved] : [NSMutableSet set];
    });
    return set;
}

static NSMutableArray<NSString *> *dar_noticedIDOrder(void) {
    static NSMutableArray<NSString *> *order = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSArray<NSString *> *saved = [[NSUserDefaults standardUserDefaults] arrayForKey:kDARNoticedRecalledDefaultsKey];
        order = saved ? [saved mutableCopy] : [NSMutableArray array];
    });
    return order;
}

// 持久化原消息预览表（key = clientID / serverID -> @{preview, convID, clientID, serverID, senderUID}）
static NSMutableDictionary<NSString *, NSDictionary *> *dar_previewStore(void) {
    static NSMutableDictionary<NSString *, NSDictionary *> *dict = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSDictionary *saved = [[NSUserDefaults standardUserDefaults] dictionaryForKey:kDARPreviewMapDefaultsKey];
        dict = [saved isKindOfClass:[NSDictionary class]] ? [saved mutableCopy] : [NSMutableDictionary dictionary];
    });
    return dict;
}

static NSMutableArray<NSString *> *dar_previewOrder(void) {
    static NSMutableArray<NSString *> *order = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSArray *saved = [[NSUserDefaults standardUserDefaults] arrayForKey:kDARPreviewOrderDefaultsKey];
        if ([saved isKindOfClass:[NSArray class]]) {
            order = [saved mutableCopy];
        } else {
            order = [[dar_previewStore() allKeys] mutableCopy] ?: [NSMutableArray array];
        }
    });
    return order;
}

// 内存中 UID -> 显示名缓存（群聊/私聊消息渲染时顺手积累，查人名毫秒级命中）
static NSMutableDictionary<NSString *, NSString *> *dar_uidNameCache(void) {
    static NSMutableDictionary<NSString *, NSString *> *dict = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        dict = [NSMutableDictionary dictionary];
    });
    return dict;
}

// 持久化待补发队列（存放离线恢复/后台或刷视频时拦到的新撤回提示；严格按非空 convID 分桶，重启抖音也不丢）
static NSString *const kDARPendingNoticesDefaultsKey = @"dar_pending_notices_by_conv_v1";

static NSMutableDictionary<NSString *, NSMutableArray<NSDictionary *> *> *dar_pendingNoticesByConv(void) {
    static NSMutableDictionary<NSString *, NSMutableArray<NSDictionary *> *> *dict = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        dict = [NSMutableDictionary dictionary];
        NSDictionary *saved = [[NSUserDefaults standardUserDefaults] dictionaryForKey:kDARPendingNoticesDefaultsKey];
        if ([saved isKindOfClass:[NSDictionary class]]) {
            for (id k in saved) {
                if ([k isKindOfClass:[NSString class]] && [saved[k] isKindOfClass:[NSArray class]]) {
                    dict[k] = [saved[k] mutableCopy];
                }
            }
        }
    });
    return dict;
}

static void dar_persistPendingNoticesLocked(NSDictionary<NSString *, NSMutableArray<NSDictionary *> *> *pending) {
    if (!pending) return;
    NSMutableDictionary *snapshot = [NSMutableDictionary dictionaryWithCapacity:pending.count];
    for (NSString *k in pending) {
        NSArray *arr = pending[k];
        if (arr.count > 0) snapshot[k] = [arr copy];
    }
    [[NSUserDefaults standardUserDefaults] setObject:snapshot forKey:kDARPendingNoticesDefaultsKey];
}

// 辅助函数：把非空、非 "0" 的字符串/数字加入集合
static void dar_addValidIDValue(id val, NSMutableSet<NSString *> *ids) {
    if (!val || !ids) return;
    if ([val isKindOfClass:[NSString class]]) {
        NSString *s = (NSString *)val;
        if (s.length > 0 && ![s isEqualToString:@"0"]) [ids addObject:s];
    } else if ([val isKindOfClass:[NSNumber class]]) {
        NSString *numStr = [(NSNumber *)val stringValue];
        if (numStr.length > 0 && ![numStr isEqualToString:@"0"]) [ids addObject:numStr];
    }
}

static long long dar_readMessageType(id obj) {
    if (!obj) return 0;
    if ([obj respondsToSelector:@selector(type)]) {
        @try { return [(TIMXMessageORM *)obj type]; } @catch (NSException *e) {}
    }
    if ([obj respondsToSelector:@selector(messageType)]) {
        @try {
            id mt = [obj valueForKey:@"messageType"];
            if ([mt respondsToSelector:@selector(longLongValue)]) return [mt longLongValue];
        } @catch (NSException *e) {}
    }
    return 0;
}

static NSString *dar_firstValidValueFromExtKeys(id obj, NSArray<NSString *> *extKeys) {
    if (!obj || !extKeys) return nil;
    NSArray<NSString *> *holderKeys = @[@"extDictionary", @"syncedExt", @"ext"];
    for (NSString *targetKey in extKeys) {
        for (NSString *holderKey in holderKeys) {
            SEL sel = NSSelectorFromString(holderKey);
            if (![obj respondsToSelector:sel]) continue;
            @try {
                id raw = [obj valueForKey:holderKey];
                NSDictionary *dict = nil;
                if ([raw isKindOfClass:[NSDictionary class]]) {
                    dict = (NSDictionary *)raw;
                } else if ([raw isKindOfClass:[NSString class]] && [(NSString *)raw length] > 2) {
                    NSData *data = [(NSString *)raw dataUsingEncoding:NSUTF8StringEncoding];
                    id parsed = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
                    if ([parsed isKindOfClass:[NSDictionary class]]) dict = (NSDictionary *)parsed;
                }
                if (dict) {
                    NSMutableSet<NSString *> *tmp = [NSMutableSet set];
                    dar_addValidIDValue(dict[targetKey], tmp);
                    if (tmp.count > 0) return [tmp anyObject];
                }
            } @catch (NSException *e) {}
        }
    }
    return nil;
}

static void dar_collectIDsFromExtKeys(id obj, NSArray<NSString *> *extIDKeys, NSMutableSet<NSString *> *outIDs) {
    if (!obj || !extIDKeys || !outIDs) return;
    NSArray<NSString *> *holderKeys = @[@"extDictionary", @"syncedExt", @"ext"];
    for (NSString *holderKey in holderKeys) {
        SEL sel = NSSelectorFromString(holderKey);
        if (![obj respondsToSelector:sel]) continue;
        @try {
            id raw = [obj valueForKey:holderKey];
            NSDictionary *dict = nil;
            if ([raw isKindOfClass:[NSDictionary class]]) {
                dict = (NSDictionary *)raw;
            } else if ([raw isKindOfClass:[NSString class]] && [(NSString *)raw length] > 2) {
                NSData *data = [(NSString *)raw dataUsingEncoding:NSUTF8StringEncoding];
                id parsed = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
                if ([parsed isKindOfClass:[NSDictionary class]]) dict = (NSDictionary *)parsed;
            }
            if (dict) {
                for (NSString *idKey in extIDKeys) {
                    dar_addValidIDValue(dict[idKey], outIDs);
                }
            }
        } @catch (NSException *e) {}
    }
}

static NSString *dar_firstValidIDFromProps(id obj, NSArray<NSString *> *propKeys) {
    if (!obj || !propKeys) return nil;
    for (NSString *key in propKeys) {
        SEL sel = NSSelectorFromString(key);
        if (![obj respondsToSelector:sel]) continue;
        @try {
            NSMutableSet<NSString *> *tmp = [NSMutableSet set];
            dar_addValidIDValue([obj valueForKey:key], tmp);
            if (tmp.count > 0) return [tmp anyObject];
        } @catch (NSException *e) {}
    }
    return nil;
}

static void dar_extractPreferredClientAndServerID(id obj, NSString **outClientID, NSString **outServerID) {
    NSString *clientID = nil;
    NSString *serverID = nil;
    if (obj) {
        long long msgType = dar_readMessageType(obj);
        clientID = dar_firstValidValueFromExtKeys(obj, @[@"s:target_client_message_id", @"s:client_message_id"]);
        serverID = dar_firstValidValueFromExtKeys(obj, @[@"s:target_server_message_id", @"s:server_message_id", @"server_message_id"]);

        if (msgType != 40001) {
            if (clientID.length == 0) {
                clientID = dar_firstValidIDFromProps(obj, @[@"identifier", @"messageID", @"clientMessageId", @"clientMessageID", @"compatibleIdentifier"]);
            }
            if (serverID.length == 0) {
                serverID = dar_firstValidIDFromProps(obj, @[@"serverMessageID", @"serverMessageId"]);
            }
        }
    }
    if (outClientID) *outClientID = clientID;
    if (outServerID) *outServerID = serverID;
}

static NSSet<NSString *> *dar_extractMessageIDs(id obj) {
    if (!obj) return [NSSet set];
    if ([obj isKindOfClass:[NSString class]]) {
        NSString *str = (NSString *)obj;
        return (str.length > 0 && ![str isEqualToString:@"0"]) ? [NSSet setWithObject:str] : [NSSet set];
    }
    if ([obj isKindOfClass:[NSNumber class]]) {
        NSString *numStr = [(NSNumber *)obj stringValue];
        return (numStr.length > 0 && ![numStr isEqualToString:@"0"]) ? [NSSet setWithObject:numStr] : [NSSet set];
    }

    NSMutableSet<NSString *> *ids = [NSMutableSet set];
    NSArray<NSString *> *keys = @[
        @"identifier", @"serverMessageID", @"serverMessageId",
        @"messageID", @"messageId", @"clientMessageId", @"clientMessageID",
        @"aweMessageID", @"localMessageID", @"compatibleIdentifier"
    ];
    for (NSString *key in keys) {
        SEL sel = NSSelectorFromString(key);
        if ([obj respondsToSelector:sel]) {
            @try { dar_addValidIDValue([obj valueForKey:key], ids); } @catch (NSException *e) {}
        }
    }
    dar_collectIDsFromExtKeys(obj, @[
        @"s:server_message_id", @"server_message_id", @"s:client_message_id", @"a:ref_msg_id"
    ], ids);

    SEL recalledMsgSel = NSSelectorFromString(@"recalledMsg");
    if ([obj respondsToSelector:recalledMsgSel]) {
        @try {
            id inner = [obj valueForKey:@"recalledMsg"];
            if (inner && inner != obj) [ids unionSet:dar_extractMessageIDs(inner)];
        } @catch (NSException *e) {}
    }
    return ids;
}

static NSSet<NSString *> *dar_extractTargetMessageIDs(id obj) {
    if (!obj) return [NSSet set];
    NSMutableSet<NSString *> *targetIDs = [NSMutableSet set];
    dar_collectIDsFromExtKeys(obj, @[
        @"s:target_server_message_id",
        @"s:target_client_message_id",
        @"s:server_message_id",
        @"s:client_message_id",
        @"server_message_id",
        @"a:ref_msg_id"
    ], targetIDs);

    if (dar_readMessageType(obj) == 40001 && targetIDs.count > 0) {
        return targetIDs;
    }
    [targetIDs unionSet:dar_extractMessageIDs(obj)];
    return targetIDs;
}

static void dar_addIDsToBoundedStore(NSSet<NSString *> *ids,
                                     NSMutableSet<NSString *> *set,
                                     NSMutableArray<NSString *> *order,
                                     NSUInteger maxCount,
                                     NSString *defaultsKey) {
    if (ids.count == 0 || !set || !order || !defaultsKey) return;
    @synchronized (set) {
        BOOL changed = NO;
        for (NSString *mid in ids) {
            if (![set containsObject:mid]) {
                [set addObject:mid];
                [order addObject:mid];
                changed = YES;
            }
        }
        while (order.count > maxCount) {
            NSString *oldest = order.firstObject;
            [order removeObjectAtIndex:0];
            if (oldest) [set removeObject:oldest];
        }
        if (changed) {
            [[NSUserDefaults standardUserDefaults] setObject:[order copy] forKey:defaultsKey];
        }
    }
}

static void dar_markSelfRecalled(id obj) {
    dar_addIDsToBoundedStore(dar_extractMessageIDs(obj),
                             dar_selfIDSet(),
                             dar_selfIDOrder(),
                             kDARMaxSavedSelfIDs,
                             kDARSelfRecalledDefaultsKey);
}

static BOOL dar_isSelfRecalled(id obj) {
    if (!obj) return NO;
    NSMutableSet<NSString *> *set = dar_selfIDSet();
    @synchronized (set) {
        if (set.count == 0) return NO;
        NSSet<NSString *> *ids = dar_extractMessageIDs(obj);
        for (NSString *mid in ids) {
            if ([set containsObject:mid]) return YES;
        }
    }
    return NO;
}

static void dar_markInterceptedRecall(id obj) {
    dar_addIDsToBoundedStore(dar_extractTargetMessageIDs(obj),
                             dar_interceptedIDSet(),
                             dar_interceptedIDOrder(),
                             kDARMaxSavedInterceptedIDs,
                             kDARInterceptedRecalledDefaultsKey);
}

static BOOL dar_isInterceptedRecall(id obj) {
    if (!obj || dar_isSelfRecalled(obj)) return NO;
    NSMutableSet<NSString *> *set = dar_interceptedIDSet();
    @synchronized (set) {
        if (set.count == 0) return NO;
        NSSet<NSString *> *ids = dar_extractMessageIDs(obj);
        for (NSString *mid in ids) {
            if ([set containsObject:mid]) return YES;
        }
    }
    return NO;
}

// 严格防刷屏去重：targetIDs 为空时直接返回 NO（修复旧版空 ID 返回 YES 导致刷屏的 Bug！）
static BOOL dar_markNoticedIfNew(NSSet<NSString *> *targetIDs) {
    if (targetIDs.count == 0) return NO;
    NSMutableSet<NSString *> *set = dar_noticedIDSet();
    NSMutableArray<NSString *> *order = dar_noticedIDOrder();
    @synchronized (set) {
        for (NSString *mid in targetIDs) {
            if ([set containsObject:mid]) return NO;
        }
        for (NSString *mid in targetIDs) {
            [set addObject:mid];
            [order addObject:mid];
        }
        while (order.count > kDARMaxSavedNoticedIDs) {
            NSString *oldest = order.firstObject;
            [order removeObjectAtIndex:0];
            if (oldest) [set removeObject:oldest];
        }
        [[NSUserDefaults standardUserDefaults] setObject:[order copy] forKey:kDARNoticedRecalledDefaultsKey];
    }
    return YES;
}

// =============================================================================
// 第三部分：严格白名单撤回标识识别、占位串检测与无隐私元数据日志
// =============================================================================

static BOOL dar_keyMatchesExactBase(NSString *lowerKey, NSString *base) {
    if (!lowerKey || !base) return NO;
    return [lowerKey isEqualToString:base] || [lowerKey hasSuffix:[@":" stringByAppendingString:base]];
}

static BOOL dar_isRecallOccurredBoolKey(NSString *lowerKey) {
    return dar_keyMatchesExactBase(lowerKey, @"is_recalled") ||
           dar_keyMatchesExactBase(lowerKey, @"recalled");
}

static BOOL dar_isRecallOccurredMetaKey(NSString *lowerKey) {
    return dar_keyMatchesExactBase(lowerKey, @"recall_uid") ||
           dar_keyMatchesExactBase(lowerKey, @"recaller_uid") ||
           dar_keyMatchesExactBase(lowerKey, @"recall_time") ||
           dar_keyMatchesExactBase(lowerKey, @"recall_role") ||
           dar_keyMatchesExactBase(lowerKey, @"recaller_role");
}

static BOOL dar_isRecallOccurredKey(NSString *lowerKey) {
    return dar_isRecallOccurredBoolKey(lowerKey) || dar_isRecallOccurredMetaKey(lowerKey);
}

static BOOL dar_dictHasRecallFlag(NSDictionary *dict) {
    if (![dict isKindOfClass:[NSDictionary class]] || dict.count == 0) return NO;
    for (id keyObj in dict) {
        NSString *lowerKey = [[keyObj description] lowercaseString];
        NSString *val = [[dict[keyObj] description] lowercaseString];
        if (dar_isRecallOccurredBoolKey(lowerKey)) {
            if ([val isEqualToString:@"1"] || [val isEqualToString:@"true"]) return YES;
        } else if (dar_isRecallOccurredMetaKey(lowerKey)) {
            if (val.length > 0 && ![val isEqualToString:@"0"] && ![val isEqualToString:@"false"]) return YES;
        }
    }
    return NO;
}

static BOOL dar_extIndicatesRecall(id orm) {
    if (!orm) return NO;
    NSArray<NSString *> *dictKeys = @[@"extDictionary", @"syncedExt"];
    for (NSString *k in dictKeys) {
        SEL sel = NSSelectorFromString(k);
        if ([orm respondsToSelector:sel]) {
            @try {
                if (dar_dictHasRecallFlag([orm valueForKey:k])) return YES;
            } @catch (NSException *e) {}
        }
    }
    if ([orm respondsToSelector:@selector(ext)]) {
        @try {
            id extObj = [orm valueForKey:@"ext"];
            if ([extObj isKindOfClass:[NSDictionary class]]) {
                if (dar_dictHasRecallFlag((NSDictionary *)extObj)) return YES;
            } else if ([extObj isKindOfClass:[NSString class]] && [(NSString *)extObj length] > 0) {
                NSData *data = [(NSString *)extObj dataUsingEncoding:NSUTF8StringEncoding];
                id parsed = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
                if ([parsed isKindOfClass:[NSDictionary class]]) {
                    if (dar_dictHasRecallFlag((NSDictionary *)parsed)) return YES;
                } else {
                    NSString *lower = [(NSString *)extObj lowercaseString];
                    if ([lower containsString:@"is_recalled\":\"1"] ||
                        [lower containsString:@"is_recalled\":\"true"] ||
                        [lower containsString:@"is_recalled\":true"] ||
                        [lower containsString:@"is_recalled\":1"]) {
                        return YES;
                    }
                }
            }
        } @catch (NSException *e) {}
    }
    return NO;
}

// 识别抖音服务端离线抹空占位串 "Recall Content Hided"（同时兼容 ORM NSString 与 AWEIMMessage 字典属性）
static BOOL dar_contentIsServerRecallPlaceholder(id orm) {
    if (!orm) return NO;
    NSArray<NSString *> *contentProps = @[@"content", @"contentDictionary", @"rawContentDict"];
    for (NSString *k in contentProps) {
        SEL sel = NSSelectorFromString(k);
        if (![orm respondsToSelector:sel]) continue;
        @try {
            id c = [orm valueForKey:k];
            if ([c isKindOfClass:[NSString class]]) {
                if ([(NSString *)c containsString:@"Recall Content Hided"]) return YES;
            } else if ([c isKindOfClass:[NSDictionary class]]) {
                id txt = ((NSDictionary *)c)[@"text"];
                if ([txt isKindOfClass:[NSString class]] && [(NSString *)txt containsString:@"Recall Content Hided"]) return YES;
            }
        } @catch (NSException *e) {}
    }
    if ([orm respondsToSelector:@selector(getContentDict)]) {
        @try {
            id d = [(AWEIMMessage *)orm getContentDict];
            if ([d isKindOfClass:[NSDictionary class]]) {
                id txt = ((NSDictionary *)d)[@"text"];
                if ([txt isKindOfClass:[NSString class]] && [(NSString *)txt containsString:@"Recall Content Hided"]) return YES;
            }
        } @catch (NSException *e) {}
    }
    return NO;
}

// 检查一条消息是否已经在本机预览表里留过原正文（同时穿透检查 TIMXOMessage.internalModel，防止初始化中途属性尚未拷贝完）
static BOOL dar_hasPreviewInStore(id obj) {
    if (!obj) return NO;
    NSMutableSet<NSString *> *ids = [NSMutableSet setWithSet:dar_extractTargetMessageIDs(obj)];
    if ([obj respondsToSelector:NSSelectorFromString(@"internalModel")]) {
        @try {
            id inner = [obj valueForKey:@"internalModel"];
            if (inner && inner != obj) [ids unionSet:dar_extractTargetMessageIDs(inner)];
        } @catch (NSException *e) {}
    }
    if (ids.count == 0) return NO;
    NSMutableDictionary<NSString *, NSDictionary *> *store = dar_previewStore();
    @synchronized (store) {
        for (NSString *mid in ids) {
            if (store[mid]) return YES;
        }
    }
    return NO;
}

// 黄金准则：只有当本机确凿持有真实有效原正文时，才压制 recalled=NO 保住原气泡！
// 凡是 AWEIMRecallMessage 提示自身、40001/50002、服务端占位串 "Recall Content Hided"、或者空壳 "{}"，
// 一律返回 NO（保持原生 recalled=YES），彻底消灭白色空白气泡和黑色空胶囊，让离线撤回正常显示原生“xxx撤回了一条消息”！
static BOOL dar_shouldForceKeepUnrecalled(id obj) {
    if (!dar_isAntiRecallEnabled() || !obj || dar_isSelfRecalled(obj)) return NO;
    Class recallCls = NSClassFromString(@"AWEIMRecallMessage");
    if (recallCls && [obj isKindOfClass:recallCls]) return NO;

    long long msgType = dar_readMessageType(obj);
    if (msgType == 40001 || msgType == 50002) return NO;
    if (dar_contentIsServerRecallPlaceholder(obj)) return NO;

    // 1. 最可靠证据：本机预览库里确实登记过这条消息的真实原内容
    if (dar_hasPreviewInStore(obj)) {
        return YES;
    }

    // 2. 次级证据：当前对象身上直接挂着非空、非占位的有效内容（文本消息还必须包含非空 text 字段）
    NSArray<NSString *> *contentProps = @[@"content", @"contentDictionary", @"rawContentDict"];
    for (NSString *k in contentProps) {
        SEL sel = NSSelectorFromString(k);
        if (![obj respondsToSelector:sel]) continue;
        @try {
            id c = [obj valueForKey:k];
            if ([c isKindOfClass:[NSString class]]) {
                NSString *s = (NSString *)c;
                if (s.length > 2) {
                    if (msgType == 7) {
                        NSData *d = [s dataUsingEncoding:NSUTF8StringEncoding];
                        id p = d ? [NSJSONSerialization JSONObjectWithData:d options:0 error:nil] : nil;
                        if ([p isKindOfClass:[NSDictionary class]]) {
                            id t = ((NSDictionary *)p)[@"text"];
                            return ([t isKindOfClass:[NSString class]] && [(NSString *)t length] > 0);
                        }
                    }
                    return YES;
                }
            } else if ([c isKindOfClass:[NSDictionary class]]) {
                NSDictionary *dict = (NSDictionary *)c;
                if (dict.count > 0) {
                    if (msgType == 7) {
                        id t = dict[@"text"];
                        return ([t isKindOfClass:[NSString class]] && [(NSString *)t length] > 0);
                    }
                    return YES;
                }
            }
        } @catch (NSException *e) {}
    }

    if ([obj respondsToSelector:@selector(getContentDict)]) {
        @try {
            id d = [(AWEIMMessage *)obj getContentDict];
            if ([d isKindOfClass:[NSDictionary class]] && [(NSDictionary *)d count] > 0) {
                if (msgType == 7) {
                    id t = ((NSDictionary *)d)[@"text"];
                    return ([t isKindOfClass:[NSString class]] && [(NSString *)t length] > 0);
                }
                return YES;
            }
        } @catch (NSException *e) {}
    }

    return NO;
}

static NSDictionary *dar_cleanedExtDict(NSDictionary *dict) {
    if (![dict isKindOfClass:[NSDictionary class]] || dict.count == 0) return dict;
    NSMutableDictionary *cleaned = [NSMutableDictionary dictionaryWithCapacity:dict.count];
    BOOL removedAny = NO;
    for (id keyObj in dict) {
        if (dar_isRecallOccurredKey([[keyObj description] lowercaseString])) {
            removedAny = YES;
            continue;
        }
        cleaned[keyObj] = dict[keyObj];
    }
    return removedAny ? [cleaned copy] : dict;
}

static void dar_stripRecallFromExt(id msg) {
    if (!msg) return;
    if ([msg respondsToSelector:@selector(extDictionary)] && [msg respondsToSelector:@selector(setExtDictionary:)]) {
        @try {
            id d = [msg valueForKey:@"extDictionary"];
            if ([d isKindOfClass:[NSDictionary class]]) {
                NSDictionary *cleaned = dar_cleanedExtDict((NSDictionary *)d);
                if (cleaned != d) [msg setExtDictionary:cleaned];
            }
        } @catch (NSException *e) {}
    }
    if ([msg respondsToSelector:@selector(syncedExt)] && [msg respondsToSelector:@selector(setSyncedExt:)]) {
        @try {
            id d = [msg valueForKey:@"syncedExt"];
            if ([d isKindOfClass:[NSDictionary class]]) {
                NSDictionary *cleaned = dar_cleanedExtDict((NSDictionary *)d);
                if (cleaned != d) [msg setSyncedExt:cleaned];
            }
        } @catch (NSException *e) {}
    }
    if ([msg respondsToSelector:NSSelectorFromString(@"syncedExtInternal")] &&
        [msg respondsToSelector:NSSelectorFromString(@"setSyncedExtInternal:")]) {
        @try {
            id d = [msg valueForKey:@"syncedExtInternal"];
            if ([d isKindOfClass:[NSDictionary class]]) {
                NSDictionary *cleaned = dar_cleanedExtDict((NSDictionary *)d);
                if (cleaned != d) [msg setValue:cleaned forKey:@"syncedExtInternal"];
            }
        } @catch (NSException *e) {}
    }
    if ([msg respondsToSelector:@selector(ext)]) {
        @try {
            id extObj = [msg valueForKey:@"ext"];
            if ([extObj isKindOfClass:[NSMutableDictionary class]]) {
                NSMutableDictionary *mDict = (NSMutableDictionary *)extObj;
                NSMutableArray *keysToRemove = [NSMutableArray array];
                for (id k in mDict) {
                    if (dar_isRecallOccurredKey([[k description] lowercaseString])) [keysToRemove addObject:k];
                }
                if (keysToRemove.count > 0) [mDict removeObjectsForKeys:keysToRemove];
            } else if ([extObj isKindOfClass:[NSDictionary class]] && [msg respondsToSelector:@selector(setExt:)]) {
                NSDictionary *cleaned = dar_cleanedExtDict((NSDictionary *)extObj);
                if (cleaned != extObj) [msg setExt:cleaned];
            } else if ([extObj isKindOfClass:[NSString class]] &&
                       [(NSString *)extObj length] > 0 &&
                       [msg respondsToSelector:@selector(setExt:)]) {
                NSData *data = [(NSString *)extObj dataUsingEncoding:NSUTF8StringEncoding];
                id jsonObj = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
                if ([jsonObj isKindOfClass:[NSDictionary class]]) {
                    NSDictionary *cleaned = dar_cleanedExtDict((NSDictionary *)jsonObj);
                    if (cleaned != jsonObj) {
                        NSData *outData = [NSJSONSerialization dataWithJSONObject:cleaned options:0 error:nil];
                        if (outData) {
                            NSString *outStr = [[NSString alloc] initWithData:outData encoding:NSUTF8StringEncoding];
                            if (outStr) [msg setExt:outStr];
                        }
                    }
                }
            }
        } @catch (NSException *e) {}
    }
    if ([msg respondsToSelector:@selector(setDeleted:)]) {
        @try { [msg setDeleted:NO]; } @catch (NSException *e) {}
    }
    if ([msg respondsToSelector:@selector(setRecalled:)]) {
        @try { [msg setRecalled:NO]; } @catch (NSException *e) {}
    }
}

static void dar_readORMMeta(id orm, NSUInteger *outContentLen, long long *outType, BOOL *outDeleted) {
    NSUInteger len = 0;
    long long msgType = dar_readMessageType(orm);
    BOOL del = NO;
    if (orm) {
        if ([orm respondsToSelector:@selector(content)]) {
            @try {
                id c = [orm valueForKey:@"content"];
                if ([c isKindOfClass:[NSString class]]) len = [(NSString *)c length];
                else if ([c isKindOfClass:[NSDictionary class]]) len = ([(NSDictionary *)c count] > 0 ? 100 : 0);
            } @catch (NSException *e) {}
        }
        if ([orm respondsToSelector:@selector(deleted)]) {
            @try { del = [(TIMXMessageORM *)orm deleted]; } @catch (NSException *e) {}
        }
    }
    if (outContentLen) *outContentLen = len;
    if (outType) *outType = msgType;
    if (outDeleted) *outDeleted = del;
}

static NSString *dar_extractConversationID(id obj) {
    if (!obj) return nil;
    NSArray<NSString *> *keys = @[
        @"belongingConversationIdentifier", @"conversationID", @"conversationId", @"convID", @"recallConversationID"
    ];
    for (NSString *k in keys) {
        SEL sel = NSSelectorFromString(k);
        if ([obj respondsToSelector:sel]) {
            @try {
                id val = [obj valueForKey:k];
                if ([val isKindOfClass:[NSString class]] && [(NSString *)val length] > 0) return (NSString *)val;
            } @catch (NSException *e) {}
        }
    }
    if ([obj respondsToSelector:@selector(conversation)]) {
        @try {
            id conv = [obj conversation];
            if (conv && conv != obj) {
                if ([conv respondsToSelector:@selector(identifier)]) {
                    id cid = [conv identifier];
                    if ([cid isKindOfClass:[NSString class]] && [(NSString *)cid length] > 0) return (NSString *)cid;
                }
                if ([conv respondsToSelector:@selector(conversationID)]) {
                    id cid = [conv conversationID];
                    if ([cid isKindOfClass:[NSString class]] && [(NSString *)cid length] > 0) return (NSString *)cid;
                }
            }
        } @catch (NSException *e) {}
    }
    return nil;
}

static NSString *dar_extractSenderUID(id obj) {
    if (!obj) return nil;
    // 优先读取撤回操作者 UID（s:recall_uid）
    NSString *ruid = dar_firstValidValueFromExtKeys(obj, @[@"s:recall_uid", @"recall_uid", @"s:recaller_uid"]);
    if (ruid.length > 0) return ruid;

    // 其次读取原消息发送者 UID（fromUid / sender）
    NSString *fuid = dar_firstValidIDFromProps(obj, @[@"fromUid", @"sender", @"recallUserID"]);
    return fuid;
}

// 底层无隐私纯元数据写日志 helper（仅在 Debug 编译时启用，Release 正式包零磁盘写入；绝不记录聊天正文或昵称）
static void dar_appendMetaLogLine(NSString *body) {
#ifdef DEBUG
    if (!body) return;
    NSString *line = [NSString stringWithFormat:@"[%.0f] %@\n", CFAbsoluteTimeGetCurrent(), body];
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{
        NSString *logPath = [NSHomeDirectory() stringByAppendingPathComponent:@"Documents/DouyinRecallEvents.log"];
        NSFileHandle *fh = [NSFileHandle fileHandleForWritingAtPath:logPath];
        if (fh) {
            @try {
                [fh seekToEndOfFile];
                [fh writeData:[line dataUsingEncoding:NSUTF8StringEncoding]];
                [fh closeFile];
            } @catch (NSException *e) {}
        } else {
            [line writeToFile:logPath atomically:YES encoding:NSUTF8StringEncoding error:nil];
        }
    });
#else
    (void)body;
#endif
}

static void dar_logRecallEvent(NSString *tag, id savedMsg, id newMsg) {
#ifdef DEBUG
    NSUInteger savedLen = 0, newLen = 0;
    long long savedType = 0, newType = 0;
    BOOL savedDel = NO, newDel = NO;
    dar_readORMMeta(savedMsg, &savedLen, &savedType, &savedDel);
    dar_readORMMeta(newMsg, &newLen, &newType, &newDel);
    BOOL newPh = dar_contentIsServerRecallPlaceholder(newMsg);

    NSString *body = [NSString stringWithFormat:
        @"%@ saved(len=%lu,type=%lld,del=%d,extR=%d) new(len=%lu,type=%lld,del=%d,extR=%d,ph=%d)",
        tag ?: @"",
        (unsigned long)savedLen, savedType, savedDel ? 1 : 0, dar_extIndicatesRecall(savedMsg) ? 1 : 0,
        (unsigned long)newLen, newType, newDel ? 1 : 0, dar_extIndicatesRecall(newMsg) ? 1 : 0, newPh ? 1 : 0];
    dar_appendMetaLogLine(body);
#else
    (void)tag; (void)savedMsg; (void)newMsg;
#endif
}

// 严格版覆盖拦截判断：彻底移除旧版误杀视频点赞/表情回应的 extR=0 兜底条件！
// 只有明确带有撤回 ext 标记或 "Recall Content Hided" 占位串时才认定为对方撤回
static BOOL dar_isRemoteRecallOverwrite(id savedMsg, id newMsg) {
    if (!dar_isAntiRecallEnabled() || !savedMsg || !newMsg) return NO;
    if (dar_isSelfRecalled(savedMsg) || dar_isSelfRecalled(newMsg)) return NO;

    NSUInteger savedLen = 0, newLen = 0;
    long long savedType = 0, newType = 0;
    BOOL savedDel = NO, newDel = NO;
    dar_readORMMeta(savedMsg, &savedLen, &savedType, &savedDel);
    dar_readORMMeta(newMsg, &newLen, &newType, &newDel);

    if (savedDel || savedType == 40001 || savedType == 50002) return NO;

    if (dar_contentIsServerRecallPlaceholder(newMsg) || dar_extIndicatesRecall(newMsg)) {
        return YES;
    }
    return NO;
}

// =============================================================================
// 第四部分：原消息预览缓存、多通道真实昵称解析 & 点击蓝字跳转定位
// =============================================================================

static NSString *dar_previewTextForTypeAndContent(long long msgType, id contentObj) {
    NSDictionary *dict = nil;
    if ([contentObj isKindOfClass:[NSDictionary class]]) {
        dict = (NSDictionary *)contentObj;
    } else if ([contentObj isKindOfClass:[NSString class]] && [(NSString *)contentObj length] > 2) {
        NSData *data = [(NSString *)contentObj dataUsingEncoding:NSUTF8StringEncoding];
        id parsed = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
        if ([parsed isKindOfClass:[NSDictionary class]]) dict = (NSDictionary *)parsed;
    }

    NSString *text = nil;
    id rawText = dict[@"text"];
    if ([rawText isKindOfClass:[NSString class]]) {
        NSString *trimmed = [(NSString *)rawText stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        if (trimmed.length > 0 && ![trimmed containsString:@"Recall Content Hided"]) {
            NSString *singleLine = [[trimmed componentsSeparatedByCharactersInSet:[NSCharacterSet newlineCharacterSet]] componentsJoinedByString:@" "];
            text = (singleLine.length > 60) ? [[singleLine substringToIndex:60] stringByAppendingString:@"..."] : singleLine;
        }
    }

    if (msgType == 7) return text ?: @"[文本消息]";
    if (msgType == 27 || msgType == 2 || msgType == 3) return @"[图片]";
    if (msgType == 5 || msgType == 8 || msgType == 51) return @"[表情]";
    if (msgType == 17 || msgType == 109) return @"[语音]";
    if (msgType == 30 || msgType == 26) return @"[视频]";
    return text ?: @"[消息]";
}

// 顺手把消息里的 UID -> 真实昵称 存入内存缓存（群聊/私聊都能自动收集成员真实名字）
static void dar_cacheSenderNameFromMessage(id msg) {
    if (!msg) return;
    NSString *uid = dar_extractSenderUID(msg);
    if (uid.length == 0) return;

    NSString *resolved = nil;
    if ([msg respondsToSelector:@selector(getQuoteUserShowNameWithSenderUID:)]) {
        @try {
            NSString *n = [(AWEIMMessage *)msg getQuoteUserShowNameWithSenderUID:uid];
            if ([n isKindOfClass:[NSString class]] && n.length > 0 && ![n isEqualToString:@"对方"]) {
                resolved = n;
            }
        } @catch (NSException *e) {}
    }
    if (resolved.length == 0 && [msg respondsToSelector:@selector(userProfileDictionary)]) {
        @try {
            NSDictionary *prof = [(TIMXMessageORM *)msg userProfileDictionary];
            if ([prof isKindOfClass:[NSDictionary class]]) {
                for (NSString *k in @[@"alias", @"nickname", @"nick_name", @"name"]) {
                    id v = prof[k];
                    if ([v isKindOfClass:[NSString class]] && [(NSString *)v length] > 0) {
                        resolved = (NSString *)v;
                        break;
                    }
                }
            }
        } @catch (NSException *e) {}
    }

    if (resolved.length > 0) {
        NSMutableDictionary *cache = dar_uidNameCache();
        @synchronized (cache) {
            if (cache.count > 400) [cache removeAllObjects];
            cache[uid] = resolved;
        }
    }
}

// 缓存正常原消息的预览 + 会话 ID + clientID/serverID + senderUID
static void dar_cacheOriginalMessagePreview(id msg) {
    if (!msg || dar_extIndicatesRecall(msg) || dar_contentIsServerRecallPlaceholder(msg)) return;
    NSUInteger len = 0;
    long long msgType = 0;
    BOOL del = NO;
    dar_readORMMeta(msg, &len, &msgType, &del);
    if (del || msgType == 50002 || msgType == 40001) return;
    if (len <= 2 && msgType == 0) return;

    dar_cacheSenderNameFromMessage(msg);

    id contentObj = nil;
    if ([msg respondsToSelector:@selector(content)]) {
        @try { contentObj = [msg valueForKey:@"content"]; } @catch (NSException *e) {}
    }
    if (!contentObj && [msg respondsToSelector:NSSelectorFromString(@"contentDictionary")]) {
        @try { contentObj = [msg valueForKey:@"contentDictionary"]; } @catch (NSException *e) {}
    }
    if (!contentObj && [msg respondsToSelector:NSSelectorFromString(@"rawContentDict")]) {
        @try { contentObj = [msg valueForKey:@"rawContentDict"]; } @catch (NSException *e) {}
    }
    if (!contentObj && [msg respondsToSelector:@selector(getContentDict)]) {
        @try { contentObj = [(AWEIMMessage *)msg getContentDict]; } @catch (NSException *e) {}
    }

    NSString *preview = dar_previewTextForTypeAndContent(msgType, contentObj);
    if (preview.length == 0) return;

    NSSet<NSString *> *ids = dar_extractMessageIDs(msg);
    if (ids.count == 0) return;
    NSString *convID = dar_extractConversationID(msg) ?: @"";
    NSString *clientID = nil, *serverID = nil;
    dar_extractPreferredClientAndServerID(msg, &clientID, &serverID);
    NSString *senderUID = dar_extractSenderUID(msg) ?: @"";

    NSDictionary *entry = @{
        @"preview": preview,
        @"convID": convID,
        @"clientID": clientID ?: @"",
        @"serverID": serverID ?: @"",
        @"senderUID": senderUID
    };

    NSMutableDictionary<NSString *, NSDictionary *> *store = dar_previewStore();
    NSMutableArray<NSString *> *order = dar_previewOrder();
    @synchronized (store) {
        BOOL changed = NO;
        for (NSString *mid in ids) {
            NSDictionary *existing = store[mid];
            if (!existing || ![existing isEqualToDictionary:entry]) {
                if (!existing) [order addObject:mid];
                store[mid] = entry;
                changed = YES;
            }
        }
        while (order.count > kDARMaxSavedPreviews) {
            NSString *oldest = order.firstObject;
            [order removeObjectAtIndex:0];
            if (oldest) [store removeObjectForKey:oldest];
            changed = YES;
        }
        if (changed) {
            [[NSUserDefaults standardUserDefaults] setObject:[store copy] forKey:kDARPreviewMapDefaultsKey];
            [[NSUserDefaults standardUserDefaults] setObject:[order copy] forKey:kDARPreviewOrderDefaultsKey];
        }
    }
}

static NSString *dar_formatCurrentTimeString(void) {
    static NSDateFormatter *fmt = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        fmt = [[NSDateFormatter alloc] init];
        fmt.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
        fmt.dateFormat = @"yyyy-MM-dd HH:mm:ss";
    });
    @synchronized (fmt) {
        return [fmt stringFromDate:[NSDate date]] ?: @"";
    }
}

static NSString *dar_interactorConversationID(id interactor) {
    if (!interactor) return nil;
    if ([interactor respondsToSelector:@selector(messageListData)]) {
        @try {
            NSString *cid = dar_extractConversationID([(AWEIMMessageAddLocalMessageInteractor *)interactor messageListData]);
            if (cid.length > 0) return cid;
        } @catch (NSException *e) {}
    }
    if ([interactor respondsToSelector:@selector(vcParent)]) {
        @try {
            NSString *cid = dar_extractConversationID([(AWEIMMessageAddLocalMessageInteractor *)interactor vcParent]);
            if (cid.length > 0) return cid;
        } @catch (NSException *e) {}
    }
    id listComp = gDARActiveListDataComp;
    if (listComp && [listComp respondsToSelector:@selector(latestMessage)]) {
        @try {
            NSString *cid = dar_extractConversationID([listComp latestMessage]);
            if (cid.length > 0) return cid;
        } @catch (NSException *e) {}
    }
    if ([interactor respondsToSelector:@selector(groups)]) {
        @try {
            id groupsObj = [(AWEIMMessageAddLocalMessageInteractor *)interactor groups];
            if ([groupsObj isKindOfClass:[NSArray class]] && [(NSArray *)groupsObj count] > 0) {
                id firstGroup = [(NSArray *)groupsObj firstObject];
                NSString *cid = dar_extractConversationID(firstGroup);
                if (cid.length > 0) return cid;
                if ([firstGroup respondsToSelector:NSSelectorFromString(@"messages")]) {
                    id msgs = [firstGroup valueForKey:@"messages"];
                    if ([msgs isKindOfClass:[NSArray class]] && [(NSArray *)msgs count] > 0) {
                        cid = dar_extractConversationID([(NSArray *)msgs firstObject]);
                        if (cid.length > 0) return cid;
                    }
                }
            }
        } @catch (NSException *e) {}
    }
    return nil;
}

// 清理引用标题末尾自带的冒号（例如 "张三：" -> "张三"）
static NSString *dar_cleanQuotedName(NSString *raw) {
    if (![raw isKindOfClass:[NSString class]] || raw.length == 0) return nil;
    NSCharacterSet *trim = [NSCharacterSet characterSetWithCharactersInString:@" \t\n:："];
    NSString *s = [raw stringByTrimmingCharactersInSet:trim];
    if (s.length == 0 || [s isEqualToString:@"对方"]) return nil;
    return s;
}

// 多通道解析真实撤回者名字（彻底解决旧版只能显示“对方”的问题，同时支持单聊备注和群聊成员昵称！）
static NSString *dar_resolveRecallerName(NSString *recallUID, NSString *convID, id interactor, id latestMsg) {
    NSString *src = @"fallback";
    NSString *name = nil;
    BOOL isDM = ([convID isKindOfClass:[NSString class]] && [convID hasPrefix:@"0:1:"]);

    // 通道 1（群聊+私聊通杀）：借用当前会话 AWEIMMessage 原生的按 UID 查显示名接口！
    if (recallUID.length > 0 && latestMsg) {
        if ([latestMsg respondsToSelector:@selector(getQuoteUserShowNameWithSenderUID:)]) {
            @try {
                name = dar_cleanQuotedName([(AWEIMMessage *)latestMsg getQuoteUserShowNameWithSenderUID:recallUID]);
                if (name.length > 0) src = @"quoteShowName";
            } @catch (NSException *e) {}
        }
        if (name.length == 0 && !isDM && [latestMsg respondsToSelector:@selector(groupQuoteTitleWithOriginalSenderUID:)]) {
            @try {
                name = dar_cleanQuotedName([(AWEIMMessage *)latestMsg groupQuoteTitleWithOriginalSenderUID:recallUID]);
                if (name.length > 0) src = @"groupQuoteTitle";
            } @catch (NSException *e) {}
        }
        if (name.length == 0 && [latestMsg respondsToSelector:@selector(quoteTitleWithOriginalSenderUID:)]) {
            @try {
                name = dar_cleanQuotedName([(AWEIMMessage *)latestMsg quoteTitleWithOriginalSenderUID:recallUID]);
                if (name.length > 0) src = @"quoteTitle";
            } @catch (NSException *e) {}
        }
    }

    // 通道 2：查内存中按 UID 缓存的真实昵称（由聊天记录加载时自动积累）
    if (name.length == 0 && recallUID.length > 0) {
        NSMutableDictionary *cache = dar_uidNameCache();
        @synchronized (cache) {
            NSString *cached = cache[recallUID];
            if ([cached isKindOfClass:[NSString class]] && cached.length > 0) {
                name = cached;
                src = @"uidCache";
            }
        }
    }

    // 通道 3（单聊专用）：查 interactor.fullDetailUser 的备注 alias / 昵称 nickname
    if (name.length == 0 && interactor && [interactor respondsToSelector:@selector(fullDetailUser)]) {
        @try {
            id user = [(AWEIMMessageAddLocalMessageInteractor *)interactor fullDetailUser];
            if (user) {
                if ([user respondsToSelector:@selector(alias)]) {
                    NSString *alias = [user alias];
                    if ([alias isKindOfClass:[NSString class]] && alias.length > 0) { name = alias; src = @"userAlias"; }
                }
                if (name.length == 0 && [user respondsToSelector:@selector(nickname)]) {
                    NSString *nick = [user nickname];
                    if ([nick isKindOfClass:[NSString class]] && nick.length > 0) { name = nick; src = @"userNick"; }
                }
                if (name.length == 0 && [user respondsToSelector:@selector(displayName)]) {
                    NSString *dn = [user displayName];
                    if ([dn isKindOfClass:[NSString class]] && dn.length > 0) { name = dn; src = @"userDisplay"; }
                }
            }
        } @catch (NSException *e) {}
    }

    // 通道 4（仅单聊 0:1: 兜底，群聊绝不误取群名）：读取聊天页导航栏标题（单聊标题即对方备注/昵称）
    if (name.length == 0 && isDM && interactor && [interactor respondsToSelector:@selector(vcParent)]) {
        @try {
            id vc = [(AWEIMMessageAddLocalMessageInteractor *)interactor vcParent];
            if ([vc isKindOfClass:[UIViewController class]]) {
                NSString *t = ((UIViewController *)vc).navigationItem.title ?: ((UIViewController *)vc).title;
                if ([t isKindOfClass:[NSString class]] && t.length > 0 && t.length <= 32) {
                    name = t;
                    src = @"dmVCTitle";
                }
            }
        } @catch (NSException *e) {}
    }

    dar_appendMetaLogLine([NSString stringWithFormat:@"NOTICE_NAME_SRC src=%@ hasUid=%d isDM=%d",
                           src, recallUID.length > 0 ? 1 : 0, isDM ? 1 : 0]);
    return (name.length > 0) ? name : @"对方";
}

// 持久化映射：tips / noticeMsgID -> 原消息目标 ID 数组（重启抖音后点击蓝色文字依然可定位）
static NSMutableDictionary<NSString *, NSArray<NSString *> *> *dar_noticeTargetDict(void) {
    static NSMutableDictionary<NSString *, NSArray<NSString *> *> *dict = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSDictionary *saved = [[NSUserDefaults standardUserDefaults] dictionaryForKey:kDARNoticeTargetMapDefaultsKey];
        dict = [saved isKindOfClass:[NSDictionary class]] ? [saved mutableCopy] : [NSMutableDictionary dictionary];
    });
    return dict;
}

static NSMutableArray<NSString *> *dar_noticeTargetOrder(void) {
    static NSMutableArray<NSString *> *order = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSArray *saved = [[NSUserDefaults standardUserDefaults] arrayForKey:kDARNoticeTargetOrderDefaultsKey];
        if ([saved isKindOfClass:[NSArray class]]) {
            order = [saved mutableCopy];
        } else {
            order = [[dar_noticeTargetDict() allKeys] mutableCopy] ?: [NSMutableArray array];
        }
    });
    return order;
}

static void dar_saveNoticeTargetMapping(NSString *tips,
                                        NSString *noticeMsgID,
                                        NSString *clientID,
                                        NSString *serverID,
                                        NSSet<NSString *> *allTargetIDs) {
    NSMutableArray<NSString *> *ordered = [NSMutableArray array];
    NSMutableSet<NSString *> *seen = [NSMutableSet set];
    void (^appendIfValid)(NSString *) = ^(NSString *val) {
        if ([val isKindOfClass:[NSString class]] && val.length > 0 && ![val isEqualToString:@"0"] && ![seen containsObject:val]) {
            [seen addObject:val];
            [ordered addObject:val];
        }
    };
    appendIfValid(clientID);
    appendIfValid(serverID);
    for (NSString *mid in allTargetIDs) appendIfValid(mid);
    if (ordered.count == 0) return;

    NSArray<NSString *> *finalList = [ordered copy];
    NSMutableDictionary<NSString *, NSArray<NSString *> *> *dict = dar_noticeTargetDict();
    NSMutableArray<NSString *> *order = dar_noticeTargetOrder();
    @synchronized (dict) {
        void (^saveUnderKey)(NSString *) = ^(NSString *k) {
            if (![k isKindOfClass:[NSString class]] || k.length == 0) return;
            if (!dict[k]) [order addObject:k];
            dict[k] = finalList;
        };
        saveUnderKey(tips);
        saveUnderKey(noticeMsgID);
        while (order.count > kDARMaxSavedNoticeTargets) {
            NSString *oldest = order.firstObject;
            [order removeObjectAtIndex:0];
            if (oldest) [dict removeObjectForKey:oldest];
        }
        [[NSUserDefaults standardUserDefaults] setObject:[dict copy] forKey:kDARNoticeTargetMapDefaultsKey];
        [[NSUserDefaults standardUserDefaults] setObject:[order copy] forKey:kDARNoticeTargetOrderDefaultsKey];
    }
}

static NSArray<NSString *> *dar_lookupTargetIDsForTips(NSString *tips, NSString *noticeMsgID) {
    NSMutableDictionary<NSString *, NSArray<NSString *> *> *dict = dar_noticeTargetDict();
    @synchronized (dict) {
        if ([noticeMsgID isKindOfClass:[NSString class]] && noticeMsgID.length > 0) {
            NSArray<NSString *> *byID = dict[noticeMsgID];
            if ([byID isKindOfClass:[NSArray class]] && byID.count > 0) return byID;
        }
        if ([tips isKindOfClass:[NSString class]] && tips.length > 0) {
            NSArray<NSString *> *byTips = dict[tips];
            if ([byTips isKindOfClass:[NSArray class]] && byTips.count > 0) return byTips;
        }
    }
    return nil;
}

static void dar_jumpToOriginalMessageForTips(NSString *tips, NSString *noticeMsgID) {
    NSArray<NSString *> *candidates = dar_lookupTargetIDsForTips(tips, noticeMsgID);
    if (candidates.count == 0) {
        dar_appendMetaLogLine(@"NOTICE_JUMP_TAP noCandidates");
        return;
    }

    dispatch_async(dispatch_get_main_queue(), ^{
        id comp = gDARActiveListDataComp;
        if (!comp) {
            dar_appendMetaLogLine(@"NOTICE_JUMP_TAP hasComp=0");
            return;
        }

        NSString *matchedID = nil;
        BOOL inMem = NO;
        if ([comp respondsToSelector:@selector(p_containsMessageWithID:)]) {
            for (NSString *cand in candidates) {
                @try {
                    if ([(AWEIMMessageListDataComponent *)comp p_containsMessageWithID:cand]) {
                        matchedID = cand;
                        inMem = YES;
                        break;
                    }
                } @catch (NSException *e) {}
            }
        }
        if (!matchedID) matchedID = candidates.firstObject;
        if (matchedID.length == 0) return;

        void (^highlightBlock)(void) = ^{
            dispatch_async(dispatch_get_main_queue(), ^{
                id activeComp = gDARActiveListDataComp ?: comp;
                if (activeComp && [activeComp respondsToSelector:@selector(p_tryHighlightMsgCellWithMessageID:)]) {
                    @try { [(AWEIMMessageListDataComponent *)activeComp p_tryHighlightMsgCellWithMessageID:matchedID]; } @catch (NSException *e) {}
                }
            });
        };

        BOOL jumped = NO;
        @try {
            if ([comp respondsToSelector:@selector(scrollToMessageIDIfPossible:completion:)]) {
                jumped = [(AWEIMMessageListDataComponent *)comp scrollToMessageIDIfPossible:matchedID completion:^{ highlightBlock(); }];
            }
            if (!jumped && !inMem && [comp respondsToSelector:@selector(scrollToMessageLocationIfNeedWithMessageID:completion:)]) {
                [(AWEIMMessageListDataComponent *)comp scrollToMessageLocationIfNeedWithMessageID:matchedID completion:^{ highlightBlock(); }];
                jumped = YES;
            } else if (!jumped && [comp respondsToSelector:@selector(scrollToMessageIDIfPossible:)]) {
                jumped = [(AWEIMMessageListDataComponent *)comp scrollToMessageIDIfPossible:matchedID];
            }
            // 当原消息本身就在当前屏幕可见区域内时，scrollToMessageIDIfPossible: 会返回 NO 且不调 completion；
            // 这里主动补一次高亮闪动，确保就算气泡就在眼前，点击也能看到清晰的高亮反馈！
            if (!jumped) {
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.12 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    highlightBlock();
                });
            }
        } @catch (NSException *e) {
            jumped = NO;
        }

        dar_appendMetaLogLine([NSString stringWithFormat:@"NOTICE_JUMP_TAP hasComp=1 candCnt=%lu inMem=%d jumped=%d",
                               (unsigned long)candidates.count, inMem ? 1 : 0, jumped ? 1 : 0]);
    });
}

// 构造并插入一条原生的三行居中提示消息（时间 / 已拦截 [真名] 撤回的消息 / 蓝色可点击预览）
static void dar_insertNoticeIntoInteractor(id interactor,
                                           NSString *preview,
                                           NSString *timeStr,
                                           NSString *recallUID,
                                           NSString *convIDHint,
                                           NSString *clientID,
                                           NSString *serverID,
                                           NSSet<NSString *> *targetIDs) {
    if (!interactor || preview.length == 0) return;

    id latestMsg = nil;
    id listComp = gDARActiveListDataComp;
    if (listComp && [listComp respondsToSelector:@selector(latestMessage)]) {
        @try { latestMsg = [listComp latestMessage]; } @catch (NSException *e) {}
    }

    NSString *convID = (convIDHint.length > 0) ? convIDHint : dar_interactorConversationID(interactor);
    if (convID.length == 0 && latestMsg) convID = dar_extractConversationID(latestMsg);

    NSString *nick = dar_resolveRecallerName(recallUID, convID, interactor, latestMsg);
    NSString *tStr = (timeStr.length > 0) ? timeStr : dar_formatCurrentTimeString();
    NSString *tips = [NSString stringWithFormat:@"%@\n已拦截 %@ 撤回的消息\n%@", tStr, nick, preview];

    id notice = nil;
    Class noticeCls = NSClassFromString(@"AWEIMNoticeMessage");
    if (noticeCls) {
        @try {
            AWEIMNoticeMessage *inst = [noticeCls alloc];
            if ([inst respondsToSelector:@selector(initWithTips:templateArray:)]) {
                notice = [inst initWithTips:tips templateArray:@[]];
            }
        } @catch (NSException *e) { notice = nil; }
    }
    if (!notice) return;

    NSString *noticeMid = nil;
    @try {
        if ([notice respondsToSelector:@selector(setTips:)]) [(AWEIMNoticeMessage *)notice setTips:tips];
        if ([notice respondsToSelector:@selector(setMessageID:)]) {
            NSString *curMid = [notice respondsToSelector:@selector(messageID)] ? [(AWEIMNoticeMessage *)notice messageID] : nil;
            if (![curMid isKindOfClass:[NSString class]] || curMid.length == 0) {
                curMid = [NSString stringWithFormat:@"dar_notice_%@", [[NSUUID UUID] UUIDString]];
                [(AWEIMNoticeMessage *)notice setMessageID:curMid];
            }
            noticeMid = curMid;
        }
        if (convID.length > 0 && [notice respondsToSelector:@selector(setConversationID:)]) {
            [(AWEIMNoticeMessage *)notice setConversationID:convID];
        }
        if ([notice respondsToSelector:@selector(setMessageType:)]) {
            if ([(AWEIMNoticeMessage *)notice messageType] == 0) [(AWEIMNoticeMessage *)notice setMessageType:1];
        }
        if ([notice respondsToSelector:@selector(setCreateTime:)]) {
            long long ct = 0;
            if (latestMsg && [latestMsg respondsToSelector:@selector(createTime)]) {
                long long lct = [(AWEIMMessage *)latestMsg createTime];
                if (lct > 0) ct = lct + 1;
            }
            if (ct == 0) ct = (long long)[[NSDate date] timeIntervalSince1970];
            [(AWEIMNoticeMessage *)notice setCreateTime:ct];
        }
        if (latestMsg && [notice respondsToSelector:@selector(setGlobalIndex:)] && [latestMsg respondsToSelector:@selector(globalIndex)]) {
            long long gi = [(AWEIMMessage *)latestMsg globalIndex];
            if (gi > 0) [(AWEIMNoticeMessage *)notice setGlobalIndex:gi + 1];
        }
        if (latestMsg && [notice respondsToSelector:@selector(setPullIndex:)] && [latestMsg respondsToSelector:@selector(pullIndex)]) {
            long long pi = [(AWEIMMessage *)latestMsg pullIndex];
            if (pi > 0) [(AWEIMNoticeMessage *)notice setPullIndex:pi];
        }
        if ([notice respondsToSelector:@selector(setMessageState:)]) {
            if ([(AWEIMNoticeMessage *)notice messageState] == 0) [(AWEIMNoticeMessage *)notice setMessageState:3];
        }
        if ([notice respondsToSelector:@selector(setIsFakeNotice:)]) {
            [(AWEIMNoticeMessage *)notice setIsFakeNotice:NO];
        }
    } @catch (NSException *e) {}

    // 入库渲染前先登记跳转映射，保证第 3 行立即渲染为可点击链接蓝
    dar_saveNoticeTargetMapping(tips, noticeMid, clientID, serverID, targetIDs);

    @try {
        if ([interactor respondsToSelector:@selector(addLocalMessageWithMessage:insertIntoDB:completion:)]) {
            [(AWEIMMessageAddLocalMessageInteractor *)interactor addLocalMessageWithMessage:notice insertIntoDB:YES completion:^{
                dar_appendMetaLogLine(@"ADD_LOCAL_DONE");
            }];
        } else if ([interactor respondsToSelector:@selector(addLocalMessage:withCompletion:)]) {
            [(AWEIMMessageAddLocalMessageInteractor *)interactor addLocalMessage:notice withCompletion:^{
                dar_appendMetaLogLine(@"ADD_LOCAL_DONE");
            }];
        }
    } @catch (NSException *e) {}
}

// 严格版触发居中提示（彻底根治刷屏与串会话！）：
//   条件 1：targetIDs 必须非空且通过原子去重（dar_markNoticedIfNew）；
//   条件 2：本地必须真实存在对应的原消息预览（savedMsg 或 dar_previewStore 命中），
//           绝不对启动同步到的历史 40001 / 离线抹空消息乱刷假提示！
//   条件 3：会话 ID 必须非空，且只在 activeConvID 与 finalConvID 严格相等时才插入当前窗口，绝不串会话！
static void dar_emitNoticeForLiveInterceptedRecall(id recallPacket, id fallbackSavedMsg) {
    NSMutableSet<NSString *> *targetIDs = [NSMutableSet set];
    if (recallPacket) [targetIDs unionSet:dar_extractTargetMessageIDs(recallPacket)];
    if (fallbackSavedMsg) [targetIDs unionSet:dar_extractTargetMessageIDs(fallbackSavedMsg)];
    if (targetIDs.count == 0) return;

    NSString *preview = nil;
    NSString *convID = dar_extractConversationID(fallbackSavedMsg) ?: dar_extractConversationID(recallPacket);
    NSString *clientID = nil, *serverID = nil;
    NSString *recallUID = dar_extractSenderUID(recallPacket);
    if (recallUID.length == 0) recallUID = dar_extractSenderUID(fallbackSavedMsg);

    if (fallbackSavedMsg) {
        dar_extractPreferredClientAndServerID(fallbackSavedMsg, &clientID, &serverID);
        NSUInteger sLen = 0; long long sType = 0; BOOL sDel = NO;
        dar_readORMMeta(fallbackSavedMsg, &sLen, &sType, &sDel);
        if (sLen > 2 || sType != 0) {
            id sContent = [fallbackSavedMsg respondsToSelector:@selector(content)] ? [fallbackSavedMsg valueForKey:@"content"] : nil;
            preview = dar_previewTextForTypeAndContent(sType, sContent);
        }
    }
    if (recallPacket) {
        NSString *pCid = nil, *pSid = nil;
        dar_extractPreferredClientAndServerID(recallPacket, &pCid, &pSid);
        if (clientID.length == 0 && pCid.length > 0) clientID = pCid;
        if (serverID.length == 0 && pSid.length > 0) serverID = pSid;
    }

    // 在持久化预览表中查原消息（同时补全 convID / clientID / serverID / senderUID）
    NSMutableDictionary<NSString *, NSDictionary *> *store = dar_previewStore();
    @synchronized (store) {
        for (NSString *mid in targetIDs) {
            NSDictionary *entry = store[mid];
            if (entry) {
                if (preview.length == 0) preview = entry[@"preview"];
                if (convID.length == 0 && [entry[@"convID"] length] > 0) convID = entry[@"convID"];
                if (clientID.length == 0 && [entry[@"clientID"] length] > 0) clientID = entry[@"clientID"];
                if (serverID.length == 0 && [entry[@"serverID"] length] > 0) serverID = entry[@"serverID"];
                if (recallUID.length == 0 && [entry[@"senderUID"] length] > 0) recallUID = entry[@"senderUID"];
                break;
            }
        }
    }

    // 关键防刷屏门禁：如果本地根本没存过这条原消息（如历史旧撤回或离线已抹空），绝不凭空插提示！
    if (preview.length == 0 || convID.length == 0) {
        return;
    }

    // 确认要发提示后再消费去重名额（确保 50002 / updateSavedMessage 只插入唯一一条）
    if (!dar_markNoticedIfNew(targetIDs)) {
        return;
    }

    NSString *timeStr = dar_formatCurrentTimeString();
    NSString *finalConvID = [convID copy];
    NSString *finalPreview = [preview copy];
    NSString *finalRecallUID = [recallUID copy];
    NSString *finalClientID = [clientID copy];
    NSString *finalServerID = [serverID copy];
    NSSet<NSString *> *finalTargets = [targetIDs copy];

    dispatch_async(dispatch_get_main_queue(), ^{
        id interactor = gDARActiveLocalInteractor;
        if (!interactor && gDARActiveListDataComp && [gDARActiveListDataComp respondsToSelector:@selector(addLocalMessageService)]) {
            @try { interactor = [gDARActiveListDataComp addLocalMessageService]; } @catch (NSException *e) {}
        }

        NSString *activeConvID = interactor ? dar_interactorConversationID(interactor) : nil;
        // 严格会话相等匹配：绝不在 activeConvID 为空或不等时错插进别的聊天窗口！
        BOOL strictConvMatch = (interactor != nil &&
                                activeConvID.length > 0 &&
                                [activeConvID isEqualToString:finalConvID]);

        if (strictConvMatch) {
            dar_insertNoticeIntoInteractor(interactor, finalPreview, timeStr, finalRecallUID, finalConvID, finalClientID, finalServerID, finalTargets);
            return;
        }

        // 若对方撤回时你正在刷视频或别的聊天框，安全按精确 finalConvID 排队，等你点进那个聊天时再插入
        NSMutableDictionary<NSString *, NSMutableArray<NSDictionary *> *> *pending = dar_pendingNoticesByConv();
        @synchronized (pending) {
            NSMutableArray *list = pending[finalConvID];
            if (!list) {
                list = [NSMutableArray array];
                pending[finalConvID] = list;
            }
            if (list.count < 15) {
                [list addObject:@{
                    @"preview": finalPreview,
                    @"time": timeStr,
                    @"recallUID": finalRecallUID ?: @"",
                    @"convID": finalConvID,
                    @"clientID": finalClientID ?: @"",
                    @"serverID": finalServerID ?: @"",
                    @"targetIDs": [finalTargets allObjects] ?: @[]
                }];
                dar_persistPendingNoticesLocked(pending);
            }
        }
    });
}

// 进入某聊天会话且聊天记录加载完毕后，补发严格属于该 convID 的待插提示
static void dar_doFlushPendingForInteractorNow(id interactor) {
    if (!interactor) return;
    if ([interactor respondsToSelector:@selector(isFetchMessageFinished)] &&
        ![(AWEIMMessageAddLocalMessageInteractor *)interactor isFetchMessageFinished]) {
        return;
    }
    NSString *convID = dar_interactorConversationID(interactor);
    if (convID.length == 0) return;

    NSArray<NSDictionary *> *toEmit = nil;
    NSMutableDictionary<NSString *, NSMutableArray<NSDictionary *> *> *pending = dar_pendingNoticesByConv();
    @synchronized (pending) {
        NSMutableArray *list = pending[convID];
        if (list.count > 0) {
            toEmit = [list copy];
            [pending removeObjectForKey:convID];
            dar_persistPendingNoticesLocked(pending);
        }
    }
    for (NSDictionary *item in toEmit) {
        NSSet<NSString *> *tSet = [item[@"targetIDs"] isKindOfClass:[NSArray class]]
            ? [NSSet setWithArray:item[@"targetIDs"]]
            : [NSSet set];
        dar_insertNoticeIntoInteractor(interactor,
                                       item[@"preview"],
                                       item[@"time"],
                                       item[@"recallUID"],
                                       item[@"convID"],
                                       item[@"clientID"],
                                       item[@"serverID"],
                                       tSet);
    }
}

static void dar_flushPendingNoticesForInteractor(id interactor) {
    if (!interactor) return;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.35 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        dar_doFlushPendingForInteractorNow(interactor);
    });
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.95 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        dar_doFlushPendingForInteractorNow(interactor);
    });
}

static BOOL dar_isOurRecallNotice(id noticeObj) {
    if (!noticeObj || ![noticeObj respondsToSelector:@selector(tips)]) return NO;
    @try {
        NSString *tips = [(AWEIMNoticeMessage *)noticeObj tips];
        return ([tips isKindOfClass:[NSString class]] &&
                [tips containsString:@"已拦截 "] &&
                [tips containsString:@"撤回的消息"]);
    } @catch (NSException *e) {}
    return NO;
}

// 三行居中富文本渲染：第 1 行浅灰时间 / 第 2 行灰字“已拦截 真名 撤回的消息” / 第 3 行暖橙黄色可点击原文预览
static NSAttributedString *dar_styledAttributedNoticeForTips(NSString *tips, NSString *noticeMsgID, BOOL hasChatBg) {
    if (![tips isKindOfClass:[NSString class]] || tips.length == 0) return nil;

    NSArray<NSString *> *lines = [tips componentsSeparatedByString:@"\n"];
    NSMutableAttributedString *result = [[NSMutableAttributedString alloc] init];

    NSMutableParagraphStyle *para = [[NSMutableParagraphStyle alloc] init];
    para.alignment = NSTextAlignmentCenter;
    para.lineSpacing = 4.0;

    UIColor *timeColor = hasChatBg
        ? [[UIColor whiteColor] colorWithAlphaComponent:0.78]
        : [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *tc) {
            return (tc.userInterfaceStyle == UIUserInterfaceStyleDark)
                ? [UIColor colorWithRed:0.55 green:0.55 blue:0.58 alpha:1.0]
                : [UIColor colorWithRed:0.58 green:0.58 blue:0.60 alpha:1.0];
        }];

    UIColor *labelColor = hasChatBg
        ? [[UIColor whiteColor] colorWithAlphaComponent:0.86]
        : [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *tc) {
            return (tc.userInterfaceStyle == UIUserInterfaceStyleDark)
                ? [UIColor colorWithRed:0.62 green:0.62 blue:0.65 alpha:1.0]
                : [UIColor colorWithRed:0.50 green:0.50 blue:0.53 alpha:1.0];
        }];

    // 保留用户喜欢的抖音原生暖橙黄色高亮风格
    UIColor *linkOrangeColor = hasChatBg
        ? [UIColor colorWithRed:1.00 green:0.70 blue:0.25 alpha:1.0]
        : [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *tc) {
            return (tc.userInterfaceStyle == UIUserInterfaceStyleDark)
                ? [UIColor colorWithRed:0.99 green:0.65 blue:0.20 alpha:1.0]
                : [UIColor colorWithRed:0.92 green:0.52 blue:0.08 alpha:1.0];
        }];

    if (lines.count >= 3) {
        NSString *line1 = [lines[0] stringByAppendingString:@"\n"];
        NSString *line2 = [lines[1] stringByAppendingString:@"\n"];
        NSString *line3 = [[lines subarrayWithRange:NSMakeRange(2, lines.count - 2)] componentsJoinedByString:@" "];

        NSArray<NSString *> *targets = dar_lookupTargetIDsForTips(tips, noticeMsgID);
        BOOL clickable = (targets.count > 0 && ![line3 containsString:@"离线"]);

        [result appendAttributedString:[[NSAttributedString alloc] initWithString:line1 attributes:@{
            NSFontAttributeName: [UIFont systemFontOfSize:12.0 weight:UIFontWeightRegular],
            NSForegroundColorAttributeName: timeColor,
            NSParagraphStyleAttributeName: para
        }]];
        [result appendAttributedString:[[NSAttributedString alloc] initWithString:line2 attributes:@{
            NSFontAttributeName: [UIFont systemFontOfSize:13.0 weight:UIFontWeightRegular],
            NSForegroundColorAttributeName: labelColor,
            NSParagraphStyleAttributeName: para
        }]];

        NSMutableDictionary *line3Attrs = [@{
            NSFontAttributeName: [UIFont systemFontOfSize:13.5 weight:UIFontWeightMedium],
            NSForegroundColorAttributeName: (clickable ? linkOrangeColor : timeColor),
            NSParagraphStyleAttributeName: para
        } mutableCopy];

        if (clickable) {
            Class hlCls = NSClassFromString(@"YYTextHighlight");
            if (hlCls) {
                YYTextHighlight *hl = (YYTextHighlight *)[[hlCls alloc] init];
                if ([hl respondsToSelector:@selector(setColor:)]) {
                    [hl setColor:[UIColor colorWithRed:0.85 green:0.46 blue:0.08 alpha:1.0]];
                }
                NSString *tipsCopy = [tips copy];
                NSString *midCopy = [noticeMsgID copy];
                if ([hl respondsToSelector:@selector(setTapAction:)]) {
                    hl.tapAction = ^(UIView *containerView, NSAttributedString *text, NSRange range, CGRect rect) {
                        dar_jumpToOriginalMessageForTips(tipsCopy, midCopy);
                    };
                }
                line3Attrs[@"YYTextHighlight"] = hl;
            }
        }
        [result appendAttributedString:[[NSAttributedString alloc] initWithString:line3 attributes:line3Attrs]];
    } else {
        [result appendAttributedString:[[NSAttributedString alloc] initWithString:tips attributes:@{
            NSFontAttributeName: [UIFont systemFontOfSize:13.0 weight:UIFontWeightRegular],
            NSForegroundColorAttributeName: labelColor,
            NSParagraphStyleAttributeName: para
        }]];
    }
    return [result copy];
}

// =============================================================================
// 第五部分（A）：跨进程 APNs 推送共享缓存（突破杀后台离线撤回限制！）
// 核心原理：
//   即使抖音主进程被彻底划掉杀后台，对方发来文字消息的那一秒，iOS 系统也会唤醒抖音后台通知扩展
//   `AwemeNotificationService`（BundleID: com.ss.iphone.ugc.Aweme.PushNotificationAttachment）。
//   我们在通知扩展收到推送的第一时间，把文字正文与会话/消息元数据写入抖音官方共享 App Group
//   （group.com.ss.iphone.ugc.Aweme.extension）。等之后打开抖音拉到被服务端擦成
//   "Recall Content Hided" 或 "{}" 的离线撤回空壳（type=7）时，直接从 App Group 缓存把真实文字
//   填回消息体并生成居中提示，真正做到杀后台离线文字防撤回！
// =============================================================================

// （kDARAppGroupID / kDARMaxAPNsCacheEntries / dar_appGroupCachesDir 已定义在第二部分，供开关与推送缓存共用）

static NSString *dar_apnsCacheFilePath(void) {
    NSString *dir = dar_appGroupCachesDir();
    return dir.length > 0 ? [dir stringByAppendingPathComponent:@"dar_apns_text_cache_v1.plist"] : nil;
}

// 后台通知扩展无隐私纯元数据日志（仅 Debug 编译时启用，Release 正式包零磁盘写入；绝不记录聊天文字或昵称）
static void dar_appendNSEMetaLog(NSString *body) {
#ifdef DEBUG
    NSString *dir = dar_appGroupCachesDir();
    if (dir.length == 0 || body.length == 0) return;
    NSString *logPath = [dir stringByAppendingPathComponent:@"dar_nse_meta.log"];
    NSString *line = [NSString stringWithFormat:@"[%.0f] %@\n", [[NSDate date] timeIntervalSince1970], body];
    NSFileHandle *fh = [NSFileHandle fileHandleForWritingAtPath:logPath];
    if (fh) {
        @try {
            [fh seekToEndOfFile];
            [fh writeData:[line dataUsingEncoding:NSUTF8StringEncoding]];
            [fh closeFile];
        } @catch (NSException *e) {}
    } else {
        [line writeToFile:logPath atomically:YES encoding:NSUTF8StringEncoding error:nil];
    }
#else
    (void)body;
#endif
}

// 递归挖掘 APNs userInfo 字典（含嵌套 JSON 字符串与 open_url 查询参数）里的消息 ID、会话 ID、msg_index 与撤回标记
static void dar_harvestPushUserInfo(id node,
                                    NSMutableSet<NSString *> *allIDs,
                                    NSString **ioConvID,
                                    NSString **ioSenderUID,
                                    NSString **ioMsgIndex,
                                    BOOL *ioIsWithdraw,
                                    int depth) {
    if (!node || depth > 6) return;

    if ([node isKindOfClass:[NSArray class]]) {
        for (id item in (NSArray *)node) {
            dar_harvestPushUserInfo(item, allIDs, ioConvID, ioSenderUID, ioMsgIndex, ioIsWithdraw, depth + 1);
        }
        return;
    }

    if (![node isKindOfClass:[NSDictionary class]]) return;
    NSDictionary *dict = (NSDictionary *)node;

    for (id rawKey in dict) {
        NSString *key = [[rawKey description] lowercaseString];
        id val = dict[rawKey];

        // 1. 识别撤回推送标记（withdraw_type / is_recalled）
        if ([key isEqualToString:@"withdraw_type"] || [key hasSuffix:@":is_recalled"] || [key isEqualToString:@"is_recalled"]) {
            NSString *vs = [[val description] lowercaseString];
            if ([vs isEqualToString:@"true"] || [vs integerValue] > 0) {
                if (ioIsWithdraw) *ioIsWithdraw = YES;
            }
        }

        // 2. 识别会话 ID
        if ([key isEqualToString:@"conversation_id"] ||
            [key isEqualToString:@"conversation_identifier"] ||
            [key isEqualToString:@"gconversation_id"] ||
            [key isEqualToString:@"conv_id"] ||
            [key isEqualToString:@"stranger_conv_id"] ||
            [key isEqualToString:@"cid"]) {
            NSString *vs = [val isKindOfClass:[NSString class]] ? (NSString *)val : ([val isKindOfClass:[NSNumber class]] ? [val stringValue] : nil);
            if (vs.length > 0 && ![vs isEqualToString:@"0"] && ioConvID && (*ioConvID).length == 0) {
                *ioConvID = vs;
            }
        }

        // 3. 识别会话内消息序号 msg_index
        if ([key isEqualToString:@"msg_index"] ||
            [key isEqualToString:@"index_in_conversation"] ||
            [key isEqualToString:@"index_in_conversation_v2"] ||
            [key isEqualToString:@"order_index"] ||
            [key isEqualToString:@"pull_index"]) {
            NSString *vs = [val isKindOfClass:[NSString class]] ? (NSString *)val : ([val isKindOfClass:[NSNumber class]] ? [val stringValue] : nil);
            if (vs.length > 0 && ![vs isEqualToString:@"0"]) {
                if (ioMsgIndex && (*ioMsgIndex).length == 0) *ioMsgIndex = vs;
                dar_addValidIDValue(vs, allIDs);
            }
        }

        // 4. 识别消息唯一 ID
        if ([key isEqualToString:@"server_message_id"] ||
            [key isEqualToString:@"s:server_message_id"] ||
            [key isEqualToString:@"message_id"] ||
            [key isEqualToString:@"msg_id"] ||
            [key isEqualToString:@"client_message_id"] ||
            [key isEqualToString:@"s:client_message_id"] ||
            [key isEqualToString:@"rid"] ||
            [key isEqualToString:@"mid"]) {
            dar_addValidIDValue(val, allIDs);
        }

        // 5. 识别发送者 UID（优先保留纯数字 UID）
        if ([key isEqualToString:@"sender"] ||
            [key isEqualToString:@"sender_id"] ||
            [key isEqualToString:@"sender_uid"] ||
            [key isEqualToString:@"from_uid"] ||
            [key isEqualToString:@"from_user_id"] ||
            [key isEqualToString:@"sec_sender"] ||
            [key isEqualToString:@"sec_target_uid"]) {
            NSString *vs = [val isKindOfClass:[NSString class]] ? (NSString *)val : ([val isKindOfClass:[NSNumber class]] ? [val stringValue] : nil);
            if (vs.length > 0 && ![vs isEqualToString:@"0"] && ioSenderUID) {
                BOOL curEmpty = ((*ioSenderUID).length == 0);
                BOOL newIsDigits = ([vs rangeOfCharacterFromSet:[[NSCharacterSet decimalDigitCharacterSet] invertedSet]].location == NSNotFound);
                if (curEmpty || newIsDigits) {
                    *ioSenderUID = vs;
                }
            }
        }

        // 6. 递归展开子字典、JSON 字符串字段或 URL Scheme 查询参数
        if ([val isKindOfClass:[NSDictionary class]] || [val isKindOfClass:[NSArray class]]) {
            dar_harvestPushUserInfo(val, allIDs, ioConvID, ioSenderUID, ioMsgIndex, ioIsWithdraw, depth + 1);
        } else if ([val isKindOfClass:[NSString class]]) {
            NSString *strVal = [(NSString *)val stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
            if (([strVal hasPrefix:@"{"] && [strVal hasSuffix:@"}"]) ||
                ([strVal hasPrefix:@"["] && [strVal hasSuffix:@"]"])) {
                NSData *jsonData = [strVal dataUsingEncoding:NSUTF8StringEncoding];
                id parsed = jsonData ? [NSJSONSerialization JSONObjectWithData:jsonData options:0 error:nil] : nil;
                if (parsed) {
                    dar_harvestPushUserInfo(parsed, allIDs, ioConvID, ioSenderUID, ioMsgIndex, ioIsWithdraw, depth + 1);
                }
            } else if ([strVal containsString:@"://"] || ([strVal containsString:@"?"] && [strVal containsString:@"="])) {
                NSURLComponents *comp = [NSURLComponents componentsWithString:strVal];
                if (comp.queryItems.count > 0) {
                    NSMutableDictionary *qDict = [NSMutableDictionary dictionaryWithCapacity:comp.queryItems.count];
                    for (NSURLQueryItem *qi in comp.queryItems) {
                        if (qi.name.length > 0 && qi.value.length > 0) qDict[qi.name] = qi.value;
                    }
                    if (qDict.count > 0) {
                        dar_harvestPushUserInfo(qDict, allIDs, ioConvID, ioSenderUID, ioMsgIndex, ioIsWithdraw, depth + 1);
                    }
                }
            }
        }
    }
}

// 在后台通知扩展中记录收到的一条推送正文到 App Group 共享缓存（自动忽略撤回覆盖推送）
static void dar_recordIncomingAPNsPush(NSString *reqID, id contentObj, NSDictionary *fallbackUserInfo, NSString *stageTag) {
    if (!contentObj) return;
    NSString *title = nil, *subtitle = nil, *body = nil, *threadID = nil;
    NSDictionary *userInfo = fallbackUserInfo;

    @try {
        id t = [contentObj valueForKey:@"title"];
        if ([t isKindOfClass:[NSString class]]) title = (NSString *)t;
        id st = [contentObj valueForKey:@"subtitle"];
        if ([st isKindOfClass:[NSString class]]) subtitle = (NSString *)st;
        id b = [contentObj valueForKey:@"body"];
        if ([b isKindOfClass:[NSString class]]) body = (NSString *)b;
        id th = [contentObj valueForKey:@"threadIdentifier"];
        if ([th isKindOfClass:[NSString class]]) threadID = (NSString *)th;
        id ui = [contentObj valueForKey:@"userInfo"];
        if ([ui isKindOfClass:[NSDictionary class]] && [(NSDictionary *)ui count] > 0) userInfo = (NSDictionary *)ui;
    } @catch (NSException *e) {}

    NSMutableSet<NSString *> *allIDs = [NSMutableSet set];
    if (reqID.length > 0) dar_addValidIDValue(reqID, allIDs);
    NSString *convID = nil, *senderUID = nil, *msgIndex = nil;
    BOOL isWithdraw = NO;

    if ([userInfo isKindOfClass:[NSDictionary class]]) {
        dar_harvestPushUserInfo(userInfo, allIDs, &convID, &senderUID, &msgIndex, &isWithdraw, 0);
    }
    if (convID.length == 0 && threadID.length > 0) {
        convID = threadID;
    }

    NSString *trimmedBody = [body isKindOfClass:[NSString class]]
        ? [body stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]]
        : @"";

    if ([trimmedBody containsString:@"撤回了一条消息"] || [trimmedBody containsString:@"Recall Content Hided"]) {
        isWithdraw = YES;
    }

    dar_appendNSEMetaLog([NSString stringWithFormat:@"NSE_%@ bodyLen=%lu hasTitle=%d hasConv=%d hasSender=%d hasIdx=%d idCnt=%lu withdraw=%d",
                          stageTag ?: @"PUSH",
                          (unsigned long)trimmedBody.length,
                          title.length > 0 ? 1 : 0,
                          convID.length > 0 ? 1 : 0,
                          senderUID.length > 0 ? 1 : 0,
                          msgIndex.length > 0 ? 1 : 0,
                          (unsigned long)allIDs.count,
                          isWithdraw ? 1 : 0]);

    // 绝不保存撤回覆盖推送、也绝不覆盖之前已抓到的原消息正文！
    if (isWithdraw || trimmedBody.length == 0) {
        return;
    }

    NSString *cachePath = dar_apnsCacheFilePath();
    if (cachePath.length == 0) return;

    static NSObject *sAPNsFileLock = nil;
    static dispatch_once_t lockOnce;
    dispatch_once(&lockOnce, ^{ sAPNsFileLock = [[NSObject alloc] init]; });

    @synchronized (sAPNsFileLock) {
        double nowSec = [[NSDate date] timeIntervalSince1970];
        NSArray *loaded = [NSArray arrayWithContentsOfFile:cachePath];
        NSMutableArray<NSMutableDictionary *> *entries = [NSMutableArray array];
        if ([loaded isKindOfClass:[NSArray class]]) {
            for (id item in loaded) {
                if ([item isKindOfClass:[NSDictionary class]]) {
                    double ts = [item[@"arriveTime"] doubleValue];
                    // 自动清理超过 48 小时的旧推送缓存
                    if (ts > 0 && (nowSec - ts) < 172800.0) {
                        [entries addObject:[item mutableCopy]];
                    }
                }
            }
        }

        // 若同一个 reqID 先走了 RAW 再走 FINAL（富通知扩展处理完成），合并补全字段
        NSMutableDictionary *existing = nil;
        if (reqID.length > 0) {
            for (NSMutableDictionary *e in entries) {
                if ([e[@"reqID"] isKindOfClass:[NSString class]] && [e[@"reqID"] isEqualToString:reqID]) {
                    existing = e;
                    break;
                }
            }
        }

        if (existing) {
            if (trimmedBody.length > 0) existing[@"body"] = trimmedBody;
            if (title.length > 0 && ![title isEqualToString:@"抖音"]) existing[@"title"] = title;
            else if ([existing[@"title"] length] == 0 && title.length > 0) existing[@"title"] = title;
            if (subtitle.length > 0) existing[@"subtitle"] = subtitle;
            if (convID.length > 0) existing[@"convID"] = convID;
            if (senderUID.length > 0) existing[@"senderUID"] = senderUID;
            if (msgIndex.length > 0) existing[@"msgIndex"] = msgIndex;
            NSMutableSet *mergedIDs = [NSMutableSet setWithArray:(existing[@"allIDs"] ?: @[])];
            [mergedIDs unionSet:allIDs];
            existing[@"allIDs"] = [mergedIDs allObjects];
        } else {
            NSMutableDictionary *newEntry = [@{
                @"reqID": reqID ?: @"",
                @"arriveTime": @(nowSec),
                @"title": title ?: @"",
                @"subtitle": subtitle ?: @"",
                @"body": trimmedBody,
                @"rawBody": trimmedBody,
                @"convID": convID ?: @"",
                @"senderUID": senderUID ?: @"",
                @"msgIndex": msgIndex ?: @"",
                @"allIDs": [allIDs allObjects] ?: @[],
                @"matchedPrimaryID": @""
            } mutableCopy];
            [entries addObject:newEntry];
        }

        while (entries.count > kDARMaxAPNsCacheEntries) {
            [entries removeObjectAtIndex:0];
        }
        [entries writeToFile:cachePath atomically:YES];
    }
}

// 从离线拉取的消息模型上提取消息在服务端的创建时间戳（统一归一化为秒）
static double dar_extractMessageCreateTimeSeconds(id msg) {
    if (!msg) return 0;
    double rawVal = 0;

    NSString *extTS = dar_firstValidValueFromExtKeys(msg, @[
        @"s:server_message_create_time", @"a:im_client_send_msg_time", @"im_sdk_client_send_msg_time"
    ]);
    if (extTS.length > 0) {
        rawVal = [extTS doubleValue];
    }

    if (rawVal <= 0 && [msg respondsToSelector:@selector(serverCreatedAt)]) {
        @try {
            id dt = [(TIMXMessageORM *)msg serverCreatedAt];
            if ([dt isKindOfClass:[NSDate class]]) rawVal = [(NSDate *)dt timeIntervalSince1970];
        } @catch (NSException *e) {}
    }
    if (rawVal <= 0 && [msg respondsToSelector:@selector(createdAt)]) {
        @try {
            id dt = [(TIMXMessageORM *)msg createdAt];
            if ([dt isKindOfClass:[NSDate class]]) rawVal = [(NSDate *)dt timeIntervalSince1970];
        } @catch (NSException *e) {}
    }
    if (rawVal <= 0 && [msg respondsToSelector:@selector(createTime)]) {
        @try {
            id ct = [msg valueForKey:@"createTime"];
            if ([ct respondsToSelector:@selector(doubleValue)]) rawVal = [ct doubleValue];
        } @catch (NSException *e) {}
    }

    // 毫秒级时间戳（如 1765981234567）自动转为秒；微秒级也自动缩放
    if (rawVal > 100000000000000.0) rawVal /= 1000000.0;
    else if (rawVal > 100000000000.0) rawVal /= 1000.0;
    return rawVal;
}

// 提取离线消息身上可用于对齐 APNs 推送的全部 ID 与会话序号
static NSSet<NSString *> *dar_extractAllMessageAndIndexIDs(id msg, NSSet<NSString *> **outIndexIDs) {
    NSMutableSet<NSString *> *ids = [NSMutableSet setWithSet:dar_extractTargetMessageIDs(msg)];
    dar_collectIDsFromExtKeys(msg, @[@"old_client_message_id"], ids);

    NSMutableSet<NSString *> *idxSet = [NSMutableSet set];
    NSArray<NSString *> *idxProps = @[
        @"indexInConversationV2", @"indexInConversation", @"pullIndex", @"orderIndex", @"orderInConversation"
    ];
    for (NSString *k in idxProps) {
        SEL sel = NSSelectorFromString(k);
        if (![msg respondsToSelector:sel]) continue;
        @try {
            id v = [msg valueForKey:k];
            if ([v respondsToSelector:@selector(longLongValue)]) {
                long long lv = [v longLongValue];
                if (lv > 0) {
                    [idxSet addObject:[NSString stringWithFormat:@"%lld", lv]];
                    if (lv > 10000 && (lv % 1000 == 0)) {
                        [idxSet addObject:[NSString stringWithFormat:@"%lld", lv / 1000]];
                    }
                }
            }
        } @catch (NSException *e) {}
    }
    if (outIndexIDs) *outIndexIDs = idxSet;
    return ids;
}

// 智能剥离推送横幅里自带的“私信了你： / 给你发来私信： / 发送者昵称: ”等前缀，保留用户自己正文里的冒号
static NSString *dar_cleanRestoredPushBody(NSString *body, NSString *pushTitle, NSString *convID, NSString *senderUID, id msg) {
    if (body.length == 0) return body;
    NSString *res = [body stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];

    // 1. 优先精准剥离抖音推送固定文案（如“私信了你：xxx”、“4ever私信了你：xxx”、“给你发了私信：xxx”、“回复了你：xxx”等）
    NSArray<NSString *> *actionPhrases = @[
        @"给你发来一条私信", @"给你发来私信", @"给你发了私信", @"发来一条私信", @"发来私信",
        @"给你发来一条消息", @"给你发来消息", @"给你发了消息", @"发来一条消息",
        @"私信了你", @"回复了你", @"在群里@了你", @"@了你"
    ];
    NSCharacterSet *leadSepSet = [NSCharacterSet characterSetWithCharactersInString:@" :：\t\n"];
    for (NSString *phrase in actionPhrases) {
        NSRange r = [res rangeOfString:phrase];
        if (r.location != NSNotFound && r.location <= 24 && (r.location + r.length) < res.length) {
            NSString *before = [res substringToIndex:r.location];
            if ([before rangeOfCharacterFromSet:[NSCharacterSet newlineCharacterSet]].location == NSNotFound) {
                NSString *after = [res substringFromIndex:(r.location + r.length)];
                // 仅剥离紧跟在动作短语后面的冒号与空格，绝不误删正文末尾符号
                NSUInteger idx = 0;
                while (idx < after.length && [leadSepSet characterIsMember:[after characterAtIndex:idx]]) {
                    idx++;
                }
                if (idx < after.length) {
                    res = [after substringFromIndex:idx];
                    return res;
                }
            }
        }
    }

    // 2. 剥离已知发送者昵称/备注 + 冒号（如 “4ever: xxx” / “4ever：xxx”）
    NSMutableArray<NSString *> *candidateNames = [NSMutableArray array];
    if (pushTitle.length > 0 && ![pushTitle isEqualToString:@"抖音"]) {
        [candidateNames addObject:pushTitle];
    }
    if (senderUID.length > 0) {
        NSMutableDictionary *cache = dar_uidNameCache();
        @synchronized (cache) {
            NSString *cached = cache[senderUID];
            if (cached.length > 0) [candidateNames addObject:cached];
        }
    }
    if (msg && [msg respondsToSelector:@selector(userProfileDictionary)]) {
        @try {
            NSDictionary *prof = [(TIMXMessageORM *)msg userProfileDictionary];
            if ([prof isKindOfClass:[NSDictionary class]]) {
                for (NSString *k in @[@"alias", @"nickname", @"nick_name", @"name"]) {
                    id v = prof[k];
                    if ([v isKindOfClass:[NSString class]] && [(NSString *)v length] > 0) {
                        [candidateNames addObject:(NSString *)v];
                    }
                }
            }
        } @catch (NSException *e) {}
    }

    for (NSString *name in candidateNames) {
        for (NSString *sep in @[@": ", @"：", @":"]) {
            NSString *prefix = [name stringByAppendingString:sep];
            if ([res hasPrefix:prefix] && res.length > prefix.length) {
                return [[res substringFromIndex:prefix.length] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
            }
        }
    }

    // 3. 若标题只是“抖音”（或群聊标题不是个人昵称），且前 20 个字符内含“昵称: 正文”结构，则剥离首段昵称前缀
    BOOL isGroupConv = (convID.length > 0 && ![convID hasPrefix:@"0:1:"]);
    if (pushTitle.length == 0 || [pushTitle isEqualToString:@"抖音"] || isGroupConv) {
        NSRange r1 = [res rangeOfString:@": "];
        NSRange r2 = [res rangeOfString:@"："];
        NSRange pick = NSMakeRange(NSNotFound, 0);
        if (r1.location != NSNotFound && (r2.location == NSNotFound || r1.location < r2.location)) pick = r1;
        else if (r2.location != NSNotFound) pick = r2;

        if (pick.location != NSNotFound && pick.location > 0 && pick.location <= 20 && (pick.location + pick.length) < res.length) {
            NSString *head = [res substringToIndex:pick.location];
            if (![head.lowercaseString isEqualToString:@"http"] &&
                ![head.lowercaseString isEqualToString:@"https"] &&
                [head rangeOfCharacterFromSet:[NSCharacterSet newlineCharacterSet]].location == NSNotFound) {
                return [[res substringFromIndex:(pick.location + pick.length)] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
            }
        }
    }

    return res;
}

// 尝试从 App Group 的 APNs 推送缓存中找回离线被服务端抹空的文字消息（type=7）
static NSString *dar_tryRestoreOfflineTextFromAPNsCache(id msg) {
    if (!msg || dar_readMessageType(msg) != 7) return nil;
    NSString *cachePath = dar_apnsCacheFilePath();
    if (cachePath.length == 0 || ![[NSFileManager defaultManager] fileExistsAtPath:cachePath]) return nil;

    NSSet<NSString *> *idxIDs = nil;
    NSSet<NSString *> *msgIDs = dar_extractAllMessageAndIndexIDs(msg, &idxIDs);
    if (msgIDs.count == 0) return nil;

    NSString *clientID = nil, *serverID = nil;
    dar_extractPreferredClientAndServerID(msg, &clientID, &serverID);
    NSString *primaryID = (serverID.length > 0) ? serverID : ((clientID.length > 0) ? clientID : [msgIDs anyObject]);

    NSString *msgConvID = dar_extractConversationID(msg) ?: @"";
    NSString *msgSenderUID = dar_extractSenderUID(msg) ?: @"";
    NSString *msgSenderSecID = nil;
    if ([msg respondsToSelector:@selector(senderSecID)]) {
        @try {
            id sec = [(TIMXMessageORM *)msg senderSecID];
            if ([sec isKindOfClass:[NSString class]]) msgSenderSecID = (NSString *)sec;
        } @catch (NSException *e) {}
    }
    double msgCreateSec = dar_extractMessageCreateTimeSeconds(msg);

    static NSObject *sMainAPNsLock = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{ sMainAPNsLock = [[NSObject alloc] init]; });

    @synchronized (sMainAPNsLock) {
        NSArray *loaded = [NSArray arrayWithContentsOfFile:cachePath];
        if (![loaded isKindOfClass:[NSArray class]] || loaded.count == 0) return nil;

        NSMutableArray<NSMutableDictionary *> *entries = [NSMutableArray arrayWithCapacity:loaded.count];
        for (id item in loaded) {
            if ([item isKindOfClass:[NSDictionary class]]) [entries addObject:[item mutableCopy]];
        }

        NSMutableDictionary *matched = nil;
        NSString *matchWay = nil;

        // 通道 0（幂等重入匹配）：同一条离线消息经过 Puller -> Inserter -> Store 多层 Hook 时返回同一结果
        for (NSMutableDictionary *e in entries) {
            NSString *boundID = e[@"matchedPrimaryID"];
            if ([boundID isKindOfClass:[NSString class]] && boundID.length > 0 && [msgIDs containsObject:boundID]) {
                matched = e;
                matchWay = @"idempotent";
                break;
            }
        }

        // 通道 1（精确消息 ID 或 同会话 msg_index 命中）
        if (!matched) {
            for (NSMutableDictionary *e in entries) {
                if ([e[@"matchedPrimaryID"] length] > 0) continue;
                NSArray *eIDs = [e[@"allIDs"] isKindOfClass:[NSArray class]] ? e[@"allIDs"] : @[];
                for (NSString *eid in eIDs) {
                    if ([msgIDs containsObject:eid]) {
                        matched = e;
                        matchWay = @"exactID";
                        break;
                    }
                }
                if (matched) break;

                NSString *eIdx = e[@"msgIndex"];
                NSString *eConv = e[@"convID"];
                if ([eIdx isKindOfClass:[NSString class]] && eIdx.length > 0 && [idxIDs containsObject:eIdx]) {
                    if (msgConvID.length == 0 || eConv.length == 0 || [msgConvID isEqualToString:eConv]) {
                        matched = e;
                        matchWay = @"msgIndex";
                        break;
                    }
                }
            }
        }

        // 通道 2（会话/发送者对齐 + 消息发送时间与 APNs 到达时间紧窗口 [-45s, +240s] 按时间顺序 FIFO 匹配）
        if (!matched && msgCreateSec > 1000000000.0) {
            for (NSMutableDictionary *e in entries) {
                if ([e[@"matchedPrimaryID"] length] > 0) continue;
                double arriveSec = [e[@"arriveTime"] doubleValue];
                double dt = arriveSec - msgCreateSec;
                if (dt < -45.0 || dt > 240.0) continue;

                NSString *eConv = [e[@"convID"] isKindOfClass:[NSString class]] ? e[@"convID"] : @"";
                NSString *eSender = [e[@"senderUID"] isKindOfClass:[NSString class]] ? e[@"senderUID"] : @"";

                BOOL convCompatible = YES;
                if (eConv.length > 0 && msgConvID.length > 0) {
                    convCompatible = ([eConv isEqualToString:msgConvID] ||
                                      [msgConvID containsString:eConv] ||
                                      [eConv containsString:msgConvID]);
                } else if (eSender.length > 0 && (msgSenderUID.length > 0 || msgSenderSecID.length > 0 || msgConvID.length > 0)) {
                    convCompatible = ((msgSenderUID.length > 0 && [eSender isEqualToString:msgSenderUID]) ||
                                      (msgSenderSecID.length > 0 && [eSender isEqualToString:msgSenderSecID]) ||
                                      (msgConvID.length > 0 && [msgConvID containsString:eSender]));
                } else {
                    // 若推送 payload 未携带显式 convID/senderUID，要求更严苛的时间差 [-20s, +120s]
                    convCompatible = (dt >= -20.0 && dt <= 120.0);
                }

                if (convCompatible) {
                    matched = e;
                    matchWay = @"timeWindowFIFO";
                    break;
                }
            }
        }

        if (!matched) {
            return nil;
        }

        if ([matched[@"matchedPrimaryID"] length] == 0 && primaryID.length > 0) {
            matched[@"matchedPrimaryID"] = primaryID;
            [entries writeToFile:cachePath atomically:YES];
        }

        NSString *rawBody = [matched[@"body"] isKindOfClass:[NSString class]] ? matched[@"body"] : @"";
        NSString *pushTitle = [matched[@"title"] isKindOfClass:[NSString class]] ? matched[@"title"] : @"";
        NSString *cleanText = dar_cleanRestoredPushBody(rawBody, pushTitle, msgConvID, msgSenderUID, msg);

        dar_appendMetaLogLine([NSString stringWithFormat:@"APNS_OFFLINE_HIT way=%@ restoredLen=%lu",
                               matchWay ?: @"hit", (unsigned long)cleanText.length]);
        return cleanText.length > 0 ? cleanText : nil;
    }
}

// 把从 APNs 找回的真实文字写回离线消息对象（兼容 NSString JSON 与 NSDictionary 两种 content 存储形态）
static BOOL dar_applyRestoredTextToMessage(id msg, NSString *restoredText) {
    if (!msg || restoredText.length == 0) return NO;
    NSDictionary *restoredDict = @{
        @"text": restoredText,
        @"aweType": @(0)
    };
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:restoredDict options:0 error:nil];
    NSString *restoredJSON = jsonData ? [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding] : nil;
    if (restoredJSON.length == 0) return NO;

    BOOL applied = NO;
    @try {
        if ([msg respondsToSelector:@selector(content)]) {
            id cur = [msg valueForKey:@"content"];
            if ([cur isKindOfClass:[NSDictionary class]]) {
                [msg setValue:restoredDict forKey:@"content"];
                applied = YES;
            } else {
                [msg setValue:restoredJSON forKey:@"content"];
                applied = YES;
            }
        }
        if ([msg respondsToSelector:@selector(setContentDictionary:)]) {
            [(TIMXMessageORM *)msg setContentDictionary:restoredDict];
            applied = YES;
        }
    } @catch (NSException *e) {}
    return applied;
}

// =============================================================================
// 第五部分（B）：来包分流（同时拦截 50002 与 40001 保住原气泡 + APNs 离线文字还原）
// =============================================================================

static BOOL dar_handleIncomingRecallCandidate(id msg, NSString *tag) {
    if (!msg) return NO;
    if (!dar_isAntiRecallEnabled()) {
        // 防撤回开关关闭时 100% 放行原生流程
        return NO;
    }
    if (dar_isSelfRecalled(msg)) return NO;

    BOOL extRecall = dar_extIndicatesRecall(msg);
    BOOL isPlaceholder = dar_contentIsServerRecallPlaceholder(msg);
    if (!extRecall && !isPlaceholder) {
        // 正常消息（包括 extR=0 的点赞/表情回应）：缓存原消息预览与发送者并 100% 放行
        dar_cacheOriginalMessagePreview(msg);
        return NO;
    }

    NSUInteger len = 0;
    long long msgType = 0;
    BOOL del = NO;
    dar_readORMMeta(msg, &len, &msgType, &del);

    // 1. 实测证明：type=50002（在线撤回覆盖指令）和 type=40001（空占位指令）必须拦截丢弃！
    if (msgType == 50002 || msgType == 40001) {
        dar_markInterceptedRecall(msg);
        dar_logRecallEvent(tag ?: @"DROP_RECALL", nil, msg);
        // 只有实时在线撤回推送（type==50002 且 extR==1 且 !del）才触发居中提示，绝不因历史 40001 刷屏
        if (msgType == 50002 && extRecall && !del) {
            dar_emitNoticeForLiveInterceptedRecall(msg, nil);
        }
        return YES;
    }

    // 2. 离线已被服务端抹空成 "Recall Content Hided" 或 "{}"（len<=2）的普通类型消息（如 type=7/27/5）：
    //    - 先尝试从后台 APNs 推送共享缓存（AwemeNotificationService 抓到的原文）还原文字消息（type=7）！
    //    - 若本机既无原消息又无 APNs 推送缓存（例如装插件前的旧历史撤回或离线图片）：放行进库并按原生显示“真名 撤回了一条消息”！
    //    - 若本机已经存过原消息（dar_hasPreviewInStore == YES）：直接拦截丢弃，绝不让它覆盖本机原文！
    if (isPlaceholder || len <= 2 || del) {
        if (!del && !dar_hasPreviewInStore(msg)) {
            if (msgType == 7) {
                NSString *restoredText = dar_tryRestoreOfflineTextFromAPNsCache(msg);
                if (restoredText.length > 0 && dar_applyRestoredTextToMessage(msg, restoredText)) {
                    NSString *savedRecallUID = dar_extractSenderUID(msg);
                    dar_markInterceptedRecall(msg);
                    dar_stripRecallFromExt(msg);
                    dar_cacheOriginalMessagePreview(msg);
                    dar_logRecallEvent(@"RESTORE_OFFLINE_FROM_APNS", nil, msg);
                    if (savedRecallUID.length > 0 || dar_hasPreviewInStore(msg)) {
                        dar_emitNoticeForLiveInterceptedRecall(msg, msg);
                    }
                    return NO;
                }
            }
            dar_logRecallEvent(@"PASS_OFFLINE_WIPED_STUB", nil, msg);
            return NO;
        }
        dar_markInterceptedRecall(msg);
        dar_logRecallEvent(tag ?: @"DROP_RECALL", nil, msg);
        return YES;
    }

    // 3. 离线拉取时服务端仍保留了非占位完整正文（如 type=7 len=115 / type=27 len=4688 / type=5 len=1033）：
    //    注意顺序：必须先提取 recallUID、再洗白撤回 ext，最后再缓存原消息预览并触发居中提示，保证离线原图/原文和提示全都保留！
    NSString *savedRecallUID = dar_extractSenderUID(msg);
    dar_markInterceptedRecall(msg);
    dar_stripRecallFromExt(msg);
    dar_cacheOriginalMessagePreview(msg);
    dar_logRecallEvent(@"KEEP_OFFLINE_RECALL", nil, msg);
    if (savedRecallUID.length > 0 || dar_hasPreviewInStore(msg)) {
        dar_emitNoticeForLiveInterceptedRecall(msg, msg);
    }
    return NO;
}

static id dar_filterRecallMessages(id messagesObj) {
    if (![messagesObj isKindOfClass:[NSArray class]]) return messagesObj;
    NSArray *arr = (NSArray *)messagesObj;
    if (arr.count == 0) return messagesObj;

    NSMutableArray *filtered = [NSMutableArray arrayWithCapacity:arr.count];
    BOOL droppedAny = NO;

    for (id msg in arr) {
        if (dar_handleIncomingRecallCandidate(msg, @"DROP_AT_INSERT_MESSAGES")) {
            droppedAny = YES;
            continue;
        }
        [filtered addObject:msg];
    }

    return droppedAny ? [filtered copy] : messagesObj;
}

// 对于离线期间未命中推送（如图片）的消息，把抖音原生渲染的“对方撤回了一条消息”自动升级为“真实昵称 撤回了一条消息”
static NSAttributedString *dar_upgradeNativeOfflineRecallText(NSAttributedString *origAttr, id msg) {
    if (![origAttr isKindOfClass:[NSAttributedString class]] || origAttr.length == 0) return origAttr;
    NSString *s = origAttr.string;
    if (![s hasPrefix:@"对方撤回了一条消息"]) return origAttr;

    NSString *uid = dar_extractSenderUID(msg);
    NSString *convID = dar_extractConversationID(msg);
    id latestMsg = (gDARActiveListDataComp && [gDARActiveListDataComp respondsToSelector:@selector(latestMessage)])
        ? [gDARActiveListDataComp latestMessage] : msg;
    NSString *realName = dar_resolveRecallerName(uid, convID, gDARActiveLocalInteractor, latestMsg);
    if (realName.length == 0 || [realName isEqualToString:@"对方"]) return origAttr;

    NSMutableAttributedString *m = [origAttr mutableCopy];
    [m replaceCharactersInRange:NSMakeRange(0, 2) withString:[NSString stringWithFormat:@"%@ ", realName]];
    return [m copy];
}

// =============================================================================
// 第六部分：抖音主进程 Hook 组（DARMainAppGroup）
// =============================================================================

%group DARMainAppGroup

%hook TIMXMessageUpdater

- (void)recallMessage:(id)msg inConversation:(id)conv role:(long long)role completion:(id)completion {
    dar_markSelfRecalled(msg);
    %orig;
}

%end

%hook TIMXOMessage

- (void)setUpWithModel:(id)model {
    %orig;
    dar_cacheOriginalMessagePreview(self);
}

- (void)recallMessageWithCompletion:(id)completion {
    dar_markSelfRecalled(self);
    %orig;
}

- (BOOL)recalled {
    BOOL orig = %orig;
    if (!orig) return NO;
    return dar_shouldForceKeepUnrecalled(self) ? NO : YES;
}

// 只有确凿持有原正文的消息才拦住 setRecalled:YES；离线空壳 "{}" 保持原生 recalled=YES 以免变成空白气泡！
- (void)setRecalled:(BOOL)recalled {
    if (recalled && dar_shouldForceKeepUnrecalled(self)) {
        %orig(NO);
        dar_markInterceptedRecall(self);
        return;
    }
    %orig;
}

%end

%hook AWEIMMenuRecallComponent

- (void)didClickItemWithMessage:(id)msg context:(id)ctx {
    dar_markSelfRecalled(msg);
    %orig;
}

- (void)p_executeRecallWithMessage:(id)msg context:(id)ctx conversation:(id)conv chatAuth:(id)auth conContext:(id)conCtx {
    dar_markSelfRecalled(msg);
    %orig;
}

%end

// =============================================================================
// 第七部分：网络拉取上游 + TIMX SQLite 存库/附件防删除保护
// =============================================================================

%hook TIMXPullerMessageHandler

- (void)handleNewMessage:(id)msg inbox:(int)inbox context:(id)ctx {
    if (dar_handleIncomingRecallCandidate(msg, @"DROP_PULLER_HANDLE_NEW")) return;
    %orig;
}

- (void)realHandleNewMessage:(id)msg inbox:(int)inbox context:(id)ctx {
    if (dar_handleIncomingRecallCandidate(msg, @"DROP_PULLER_REAL_HANDLE_NEW")) return;
    %orig;
}

%end

%hook TIMXPullerInserter

- (long long)insertMessages:(id)messages conversationExtraMap:(id)map inInbox:(int)inbox reason:(id)reason context:(id)ctx completion:(id)comp {
    id filtered = dar_filterRecallMessages(messages);
    return %orig(filtered, map, inbox, reason, ctx, comp);
}

- (long long)insertMessagesBatch:(id)messages conversationExtraMap:(id)map inInbox:(int)inbox reason:(id)reason context:(id)ctx completion:(id)comp {
    id filtered = dar_filterRecallMessages(messages);
    return %orig(filtered, map, inbox, reason, ctx, comp);
}

%end

%hook TIMXNewMessageStore

- (void)handleRecallMessageLocal:(id)msgID belogningConversationID:(id)convID role:(long long)role recallUserID:(id)uid completion:(id)completion {
    dar_markSelfRecalled(msgID);
    %orig;
}

- (void)insertMessages:(id)messages conversationExtraMap:(id)convMap files:(id)files inbox:(int)inbox reason:(id)reason context:(id)context completion:(id)completion {
    id filtered = dar_filterRecallMessages(messages);
    %orig(filtered, convMap, files, inbox, reason, context, completion);
}

- (void)insertMessages:(id)messages conversationExtraMap:(id)convMap files:(id)files inbox:(int)inbox reason:(id)reason context:(id)context preBlock:(id)preBlock completion:(id)completion {
    id filtered = dar_filterRecallMessages(messages);
    %orig(filtered, convMap, files, inbox, reason, context, preBlock, completion);
}

// 严格版双重保险：只拦明确带有撤回 ext 或占位串的覆盖写，彻底杜绝点赞/表情回应误报！
- (void)updateSavedMessage:(id)savedMessage withMessage:(id)message update:(id)update messageKVOArray:(id)kvoArray {
    if (dar_isRemoteRecallOverwrite(savedMessage, message)) {
        dar_logRecallEvent(@"updateSavedMessage", savedMessage, message);
        dar_markInterceptedRecall(savedMessage);
        dar_markInterceptedRecall(message);
        dar_emitNoticeForLiveInterceptedRecall(message, savedMessage);
        return;
    }
    %orig;
}

- (void)hardDeleteFilesBelongToMessage:(id)msgID InConversation:(id)convID {
    if (dar_isAntiRecallEnabled() && msgID && !dar_isSelfRecalled(msgID)) {
        dar_logRecallEvent(@"BLOCK_HARD_DELETE_FILES", msgID, nil);
        return;
    }
    %orig;
}

- (void)softDeleteMessageWithIdentifier:(id)mid serverMessageID:(long long)sid inConversationWithIdentifier:(id)cid completion:(id)comp {
    if (dar_isAntiRecallEnabled() && ((mid && dar_isInterceptedRecall(mid)) || (sid != 0 && dar_isInterceptedRecall(@(sid))))) {
        dar_logRecallEvent(@"BLOCK_SOFT_DELETE_MSG", mid, nil);
        return;
    }
    %orig;
}

%end

%hook TIMXECOMMessageNewStore

- (void)dealWithRecallWhenUpdateMessageExtWithMessage:(id)message savedMessage:(id)savedMessage update:(id)update reason:(id)reason {
    if (dar_isAntiRecallEnabled() && !dar_isSelfRecalled(savedMessage) && !dar_isSelfRecalled(message)) {
        dar_logRecallEvent(@"ecomDealWithRecall", savedMessage, message);
        dar_markInterceptedRecall(savedMessage);
        dar_markInterceptedRecall(message);
        dar_emitNoticeForLiveInterceptedRecall(message, savedMessage);
        return;
    }
    %orig;
}

%end

// =============================================================================
// 第八部分：数据模型保护 + AWEIMNoticeMessage 三行居中蓝色可点击排版
// =============================================================================

%hook TIMXMessageORM

- (BOOL)recalled {
    BOOL orig = %orig;
    if (!orig) return NO;
    return dar_shouldForceKeepUnrecalled(self) ? NO : YES;
}

%end

%hook AWEIMMessage

- (id)initWithContentDict:(id)dict {
    id ret = %orig;
    dar_cacheOriginalMessagePreview(ret);
    return ret;
}

- (BOOL)recalled {
    BOOL orig = %orig;
    if (!orig) return NO;
    return dar_shouldForceKeepUnrecalled(self) ? NO : YES;
}

- (void)setRecalled:(BOOL)recalled {
    if (recalled && dar_shouldForceKeepUnrecalled(self)) {
        %orig(NO);
        dar_markInterceptedRecall(self);
        return;
    }
    %orig;
}

- (BOOL)updateUnavailableWithItem:(id)item {
    if (dar_isAntiRecallEnabled() && dar_isInterceptedRecall(self)) return NO;
    return %orig;
}

- (void)updateUnavailableBubbleModel {
    if (dar_isAntiRecallEnabled() && dar_isInterceptedRecall(self)) return;
    %orig;
}

%end

%hook AWEIMNoticeMessage

- (BOOL)shouldBeDeletedAfterQuitConv {
    if (dar_isOurRecallNotice(self)) return NO;
    return %orig;
}

- (id)calculateAttributedContent {
    if (dar_isOurRecallNotice(self)) {
        NSString *mid = [self respondsToSelector:@selector(messageID)] ? [self messageID] : nil;
        NSAttributedString *styled = dar_styledAttributedNoticeForTips([self tips], mid, NO);
        if (styled) return styled;
    }
    return %orig;
}

- (id)calculateAttributedContentWithChatBackground:(BOOL)hasChatBackground {
    if (dar_isOurRecallNotice(self)) {
        NSString *mid = [self respondsToSelector:@selector(messageID)] ? [self messageID] : nil;
        NSAttributedString *styled = dar_styledAttributedNoticeForTips([self tips], mid, hasChatBackground);
        if (styled) return styled;
    }
    return %orig;
}

- (id)calculateAttributedContentWithFont:(id)font
                              lineHeight:(double)lineHeight
                         useYYAttachment:(BOOL)useYYAttachment
                       hasChatBackground:(BOOL)hasChatBackground {
    if (dar_isOurRecallNotice(self)) {
        NSString *mid = [self respondsToSelector:@selector(messageID)] ? [self messageID] : nil;
        NSAttributedString *styled = dar_styledAttributedNoticeForTips([self tips], mid, hasChatBackground);
        if (styled) return styled;
    }
    return %orig;
}

- (id)attributedContent {
    id orig = %orig;
    if (dar_isOurRecallNotice(self)) {
        BOOL hasOurText = ([orig isKindOfClass:[NSAttributedString class]] && [[(NSAttributedString *)orig string] containsString:@"已拦截 "]);
        BOOL hasHL = NO;
        if (hasOurText && [(NSAttributedString *)orig length] > 0) {
            hasHL = ([(NSAttributedString *)orig attribute:@"YYTextHighlight" atIndex:([(NSAttributedString *)orig length] - 1) effectiveRange:NULL] != nil);
        }
        if (!hasOurText || !hasHL) {
            NSString *mid = [self respondsToSelector:@selector(messageID)] ? [self messageID] : nil;
            NSAttributedString *styled = dar_styledAttributedNoticeForTips([self tips], mid, NO);
            if (styled) return styled;
        }
    }
    return orig;
}

%end

%hook AWEIMMessageCombineShareContentMessage

- (BOOL)recalled {
    BOOL orig = %orig;
    if (!dar_isAntiRecallEnabled() || !orig || dar_isSelfRecalled(self)) return orig;
    return NO;
}

- (void)setRecalled:(BOOL)recalled {
    if (dar_isAntiRecallEnabled() && recalled && !dar_isSelfRecalled(self)) {
        %orig(NO);
        return;
    }
    %orig;
}

%end

%hook AWEIMCoreStrangerMessageUtil

+ (BOOL)im_messageRecalled:(id)msg {
    BOOL orig = %orig;
    if (!orig) return NO;
    return dar_shouldForceKeepUnrecalled(msg) ? NO : YES;
}

%end

%hook AWEIMMessageNotice_Recall_Plugin

- (id)recallAttributedTextForMessage:(id)msg actionBlock:(id)actionBlock {
    return dar_upgradeNativeOfflineRecallText(%orig, msg);
}

%end

%hook IESIMRecallMessageTextService

- (id)attributedTextForSystemRecallMessage:(id)msg textAttributes:(id)attrs {
    return dar_upgradeNativeOfflineRecallText(%orig, msg);
}

- (id)attributedTextForSystemRecallMessage:(id)msg textAttributes:(id)attrs conversation:(id)conv {
    return dar_upgradeNativeOfflineRecallText(%orig, msg);
}

%end

%hook BDECIMMessage
- (BOOL)isRecalled { BOOL orig = %orig; return (!dar_isAntiRecallEnabled() || !orig || dar_isSelfRecalled(self)) ? orig : NO; }
%end

%hook BDECPigeonMessageV2
- (BOOL)isRecalled { BOOL orig = %orig; return (!dar_isAntiRecallEnabled() || !orig || dar_isSelfRecalled(self)) ? orig : NO; }
%end

%hook BDECPigeonParseMessage
- (BOOL)isRecalled { BOOL orig = %orig; return (!dar_isAntiRecallEnabled() || !orig || dar_isSelfRecalled(self)) ? orig : NO; }
%end

%hook AWEECOMIMPaasMessageBridgeNew
- (BOOL)isRecalled { BOOL orig = %orig; return (!dar_isAntiRecallEnabled() || !orig || dar_isSelfRecalled(self)) ? orig : NO; }
%end

// =============================================================================
// 第九部分：聊天组件生命周期追踪、防原气泡被替换与 YYLabel 交互保障
// =============================================================================

%hook AWEIMMessageAddLocalMessageInteractor

- (void)componentDidMounted:(id)ctx {
    %orig;
    gDARActiveLocalInteractor = self;
}

- (void)afterInitialComponentAllResolved:(id)ctx {
    %orig;
    gDARActiveLocalInteractor = self;
    dar_flushPendingNoticesForInteractor(self);
}

- (void)fetchMsgDidFinished {
    %orig;
    gDARActiveLocalInteractor = self;
    dar_flushPendingNoticesForInteractor(self);
}

- (void)didFetchMsgWithMessageGroupArray:(id)arr hasMore:(BOOL)more direction:(unsigned long long)dir shouldAutoLoadMore:(BOOL)autoMore isFirstLoad:(BOOL)first {
    %orig;
    gDARActiveLocalInteractor = self;
    dar_flushPendingNoticesForInteractor(self);
}

%end

%hook AWEIMMessageListDataComponent

- (void)hostVC_viewDidLoad {
    %orig;
    gDARActiveListDataComp = self;
    if ([self respondsToSelector:@selector(addLocalMessageService)]) {
        id svc = [self addLocalMessageService];
        if (svc) gDARActiveLocalInteractor = svc;
    }
}

- (void)msgList_viewWillAppear {
    %orig;
    gDARActiveListDataComp = self;
    if ([self respondsToSelector:@selector(addLocalMessageService)]) {
        id svc = [self addLocalMessageService];
        if (svc) {
            gDARActiveLocalInteractor = svc;
            dar_flushPendingNoticesForInteractor(svc);
        }
    }
}

- (void)msgList_viewWillDisappear {
    %orig;
    if (gDARActiveListDataComp == self) {
        gDARActiveListDataComp = nil;
        if ([self respondsToSelector:@selector(addLocalMessageService)]) {
            id svc = [self addLocalMessageService];
            if (svc && gDARActiveLocalInteractor == svc) gDARActiveLocalInteractor = nil;
        }
    }
}

- (void)recallMessage:(id)oldMsg toMessage:(id)newMsg {
    if (!dar_isAntiRecallEnabled() || dar_isSelfRecalled(oldMsg) || dar_isSelfRecalled(newMsg)) {
        %orig;
        return;
    }
    dar_markInterceptedRecall(oldMsg);
    dar_markInterceptedRecall(newMsg);
    dar_emitNoticeForLiveInterceptedRecall(newMsg ?: oldMsg, oldMsg);
}

- (void)didUpdateWithMessage:(id)msg {
    if (msg && dar_shouldForceKeepUnrecalled(msg)) {
        NSString *clsName = NSStringFromClass([msg class]);
        if ([clsName containsString:@"Recall"] || dar_extIndicatesRecall(msg) || dar_contentIsServerRecallPlaceholder(msg)) {
            dar_logRecallEvent(@"DROP_UI_DID_UPDATE", nil, msg);
            dar_markInterceptedRecall(msg);
            return;
        }
    }
    %orig;
}

%end

// 在聊天主页面绑定“双指轻点”快捷开关菜单（防撤回 / 单向防已读回执，实时生效免重启）
%hook AWEIMMessageListViewController

- (void)viewDidLoad {
    %orig;
    if (!objc_getAssociatedObject(self, kDARTwoFingerGestureAttachedKey) && self.view) {
        objc_setAssociatedObject(self, kDARTwoFingerGestureAttachedKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        UITapGestureRecognizer *twoFingerTap = [[UITapGestureRecognizer alloc]
            initWithTarget:self
                    action:@selector(dar_handleSettingsTwoFingerTap:)];
        twoFingerTap.numberOfTouchesRequired = 2;
        // 绝不拦截单指滑动、点赞、长按菜单或点击蓝/橙字跳转
        twoFingerTap.cancelsTouchesInView = NO;
        twoFingerTap.delaysTouchesBegan = NO;
        [self.view addGestureRecognizer:twoFingerTap];
    }
}

%new
- (void)dar_handleSettingsTwoFingerTap:(UITapGestureRecognizer *)gr {
    if (!gr || gr.state != UIGestureRecognizerStateEnded) return;

    BOOL antiRecallOn = dar_isAntiRecallEnabled();
    BOOL blockReadOn = dar_isBlockReadReceiptEnabled();

    NSString *title = dar_L(@"DouyinAntiRecall 快捷开关", @"DouyinAntiRecall Settings");
    NSString *statusLine = [NSString stringWithFormat:
        dar_L(@"防撤回：%@   |   防已读：%@\n（开启单向防已读后，对方看不到“已读”，自己红点照常消除）",
              @"Anti-Recall: %@   |   No Read Receipt: %@\n(Stealth read: peers won't see 'Read', while your own unread badges clear normally)"),
        antiRecallOn ? dar_L(@"已开启", @"ON") : dar_L(@"已关闭", @"OFF"),
        blockReadOn ? dar_L(@"已开启", @"ON") : dar_L(@"已关闭", @"OFF")];

    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:title
                                                                   message:statusLine
                                                            preferredStyle:UIAlertControllerStyleActionSheet];

    NSString *arTitle = antiRecallOn
        ? dar_L(@"🛡 消息防撤回：✅ 已开启（点击关闭）", @"🛡 Anti-Recall: ON (Tap to Disable)")
        : dar_L(@"🛡 消息防撤回：⭕️ 已关闭（点击开启）", @"🛡 Anti-Recall: OFF (Tap to Enable)");
    [sheet addAction:[UIAlertAction actionWithTitle:arTitle style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        BOOL nextVal = !antiRecallOn;
        dar_setAntiRecallEnabled(nextVal);
        dar_showFloatingToast(self.view, nextVal
            ? dar_L(@"✅ 已开启消息防撤回", @"✅ Anti-Recall Enabled")
            : dar_L(@"⭕️ 已关闭消息防撤回", @"⭕️ Anti-Recall Disabled"));
    }]];

    NSString *rrTitle = blockReadOn
        ? dar_L(@"👁 单向防已读回执：✅ 已开启（点击关闭）", @"👁 Block Read Receipts: ON (Tap to Disable)")
        : dar_L(@"👁 单向防已读回执：⭕️ 已关闭（点击开启）", @"👁 Block Read Receipts: OFF (Tap to Enable)");
    [sheet addAction:[UIAlertAction actionWithTitle:rrTitle style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        BOOL nextVal = !blockReadOn;
        dar_setBlockReadReceiptEnabled(nextVal);
        dar_showFloatingToast(self.view, nextVal
            ? dar_L(@"✅ 已开启单向防已读（对方看不到已读）", @"✅ Stealth Read Enabled")
            : dar_L(@"⭕️ 已关闭防已读（恢复正常已读回执）", @"⭕️ Read Receipts Restored"));
    }]];

    [sheet addAction:[UIAlertAction actionWithTitle:dar_L(@"取消", @"Cancel") style:UIAlertActionStyleCancel handler:nil]];

    if (sheet.popoverPresentationController) {
        sheet.popoverPresentationController.sourceView = self.view;
        sheet.popoverPresentationController.sourceRect = CGRectMake(self.view.bounds.size.width * 0.5,
                                                                    self.view.bounds.size.height * 0.5,
                                                                    1.0, 1.0);
    }

    [self presentViewController:sheet animated:YES completion:nil];
}

- (void)recallMessage:(id)msg {
    if (!dar_isAntiRecallEnabled() || dar_isSelfRecalled(msg)) {
        %orig;
        return;
    }
    dar_markInterceptedRecall(msg);
}

%end

%hook AWEIMAudioMessagePlayerManager
- (void)stopPlayerIfRecalledMessageIsPlaying:(id)msg { if (!dar_isAntiRecallEnabled() || dar_isSelfRecalled(msg)) %orig; }
%end

%hook AWEIMMediaDisplayDataController
- (void)p_clearRecalledMessageAwemeModel:(id)msg { if (!dar_isAntiRecallEnabled() || dar_isSelfRecalled(msg)) %orig; }
- (void)handleMessageRecallNotification:(id)noti { if (!dar_isAntiRecallEnabled() || dar_isSelfRecalled(noti)) %orig; }
%end

%hook AWEIMHistoryMediaDataManager
- (void)recallMessage:(id)oldMsg toMessage:(id)newMsg { if (!dar_isAntiRecallEnabled() || dar_isSelfRecalled(oldMsg) || dar_isSelfRecalled(newMsg)) %orig; }
%end

%hook AWEIMHistoryMediaDisplayDataCenter
- (void)recallMessage:(id)oldMsg toMessage:(id)newMsg { if (!dar_isAntiRecallEnabled() || dar_isSelfRecalled(oldMsg) || dar_isSelfRecalled(newMsg)) %orig; }
%end

// =============================================================================
// 第九部分（B）：三层单向防已读回执引擎（我消红点，对方看不到“已读”，仍可查看对方已读）
//   第 1 层：TIMXMessageMarkAsReadOperator / TIMXECOMMarkConversationReadHandler
//            把抖音原生的 sendToServer 参数改为 NO —— 本地未读红点照常清零，且不向服务端发包！
//   第 2 层：TIMXMarkReadSendToServerManager
//            拦截所有延迟/批量已读上报任务入队与执行。
//   第 3 层：TIMXAutoFallbackRequest / TIMXLongConnectionPBRequest
//            底层 Protobuf 出口防火墙，识别并清空任何漏网的外发已读回执 PB 请求体。
//   注：完全不干扰 TIMXOConversationReadReceipt / TIMXOMessageReadReceipt 拉取别人的已读状态！
// =============================================================================

static BOOL dar_neutralizeOutgoingReadReceiptPB(id pbReq) {
    if (!pbReq) return NO;
    id body = nil;
    @try {
        if ([pbReq respondsToSelector:NSSelectorFromString(@"body")]) {
            body = [pbReq valueForKey:@"body"];
        }
    } @catch (NSException *e) {
        return NO;
    }
    if (!body) return NO;

    BOOL matched = NO;
    NSArray<NSString *> *flagKeys = @[
        @"hasMarkConversationReadBody",
        @"hasBatchMarkReadBody",
        @"hasMarkMessageReadRequestBody",
        @"hasMarkConversationMessageReadRequestBody",
        @"hasMarkStrangerConversationReadBody",
        @"hasMarkStrangerAllConversationReadBody",
        @"hasMarkCsbConvReadBody"
    ];

    for (NSString *fk in flagKeys) {
        SEL sel = NSSelectorFromString(fk);
        if (![body respondsToSelector:sel]) continue;
        @try {
            id v = [body valueForKey:fk];
            if ([v respondsToSelector:@selector(boolValue)] && [v boolValue]) {
                matched = YES;
                break;
            }
        } @catch (NSException *e) {}
    }

    if (!matched) return NO;

    // 抹空外发已读回执 PB 中的目标会话与已读游标，防止任何漏网包在服务端生效
    @try {
        if ([body respondsToSelector:NSSelectorFromString(@"hasMarkConversationReadBody")] &&
            [[body valueForKey:@"hasMarkConversationReadBody"] boolValue]) {
            id sub = [body valueForKey:@"markConversationReadBody"];
            if (sub) {
                if ([sub respondsToSelector:NSSelectorFromString(@"setConversationId:")]) [sub setValue:@"" forKey:@"conversationId"];
                if ([sub respondsToSelector:NSSelectorFromString(@"setConversationShortId:")]) [sub setValue:@(0) forKey:@"conversationShortId"];
                if ([sub respondsToSelector:NSSelectorFromString(@"setReadMessageIndex:")]) [sub setValue:@(0) forKey:@"readMessageIndex"];
                if ([sub respondsToSelector:NSSelectorFromString(@"setReadMessageIndexV2:")]) [sub setValue:@(0) forKey:@"readMessageIndexV2"];
                if ([sub respondsToSelector:NSSelectorFromString(@"setReadBadgeCount:")]) [sub setValue:@(0) forKey:@"readBadgeCount"];
                if ([sub respondsToSelector:NSSelectorFromString(@"setServerMessageId:")]) [sub setValue:@(0) forKey:@"serverMessageId"];
                if ([sub respondsToSelector:NSSelectorFromString(@"setSecurityConversationId:")]) [sub setValue:@"" forKey:@"securityConversationId"];
            }
        }
        if ([body respondsToSelector:NSSelectorFromString(@"hasBatchMarkReadBody")] &&
            [[body valueForKey:@"hasBatchMarkReadBody"] boolValue]) {
            id sub = [body valueForKey:@"batchMarkReadBody"];
            id arr = [sub respondsToSelector:NSSelectorFromString(@"markReadRequestsArray")] ? [sub valueForKey:@"markReadRequestsArray"] : nil;
            if ([arr isKindOfClass:[NSMutableArray class]]) [(NSMutableArray *)arr removeAllObjects];
        }
        if ([body respondsToSelector:NSSelectorFromString(@"hasMarkMessageReadRequestBody")] &&
            [[body valueForKey:@"hasMarkMessageReadRequestBody"] boolValue]) {
            id sub = [body valueForKey:@"markMessageReadRequestBody"];
            if (sub && [sub respondsToSelector:NSSelectorFromString(@"setConversationShortId:")]) [sub setValue:@(0) forKey:@"conversationShortId"];
            id arr = [sub respondsToSelector:NSSelectorFromString(@"messageIdsArray")] ? [sub valueForKey:@"messageIdsArray"] : nil;
            if (arr && [arr respondsToSelector:@selector(removeAll)]) {
                [arr removeAll];
            }
        }
    } @catch (NSException *e) {}

    return YES;
}

%hook TIMXMessageMarkAsReadOperator

- (void)ecom_markConversationAsRead:(id)conv tillPullIndex:(id)pullIdx tillBadgeCount:(id)badge convUnreadUnion:(id)unionObj sendToServer:(BOOL)send {
    if (send && dar_isBlockReadReceiptEnabled()) {
        dar_appendMetaLogLine(@"BLOCK_MARK_READ_OP ecom send=1->0");
        %orig(conv, pullIdx, badge, unionObj, NO);
        return;
    }
    %orig;
}

- (void)markConversationAsRead:(id)conv tillPullIndex:(id)pullIdx tillBadgeCount:(id)badge tillMuteReadBadgeCountInfos:(id)muteInfos sendToServer:(BOOL)send {
    if (send && dar_isBlockReadReceiptEnabled()) {
        dar_appendMetaLogLine(@"BLOCK_MARK_READ_OP mute5 send=1->0");
        %orig(conv, pullIdx, badge, muteInfos, NO);
        return;
    }
    %orig;
}

- (void)markConversationAsRead:(id)conv tillPullIndex:(id)pullIdx tillBadgeCount:(id)badge tillMuteReadBadgeCountInfos:(id)muteInfos sendToServer:(BOOL)send completion:(id)completion {
    if (send && dar_isBlockReadReceiptEnabled()) {
        dar_appendMetaLogLine(@"BLOCK_MARK_READ_OP mute6 send=1->0");
        %orig(conv, pullIdx, badge, muteInfos, NO, completion);
        return;
    }
    %orig;
}

- (void)markConversationAsRead:(id)conv tillPullIndex:(id)pullIdx tillBadgeCount:(id)badge tillThreadbadgeCountInfo:(id)threadInfo tillMuteReadBadgeCountInfos:(id)muteInfos sendToServer:(BOOL)send completion:(id)completion {
    if (send && dar_isBlockReadReceiptEnabled()) {
        dar_appendMetaLogLine(@"BLOCK_MARK_READ_OP thread7 send=1->0");
        %orig(conv, pullIdx, badge, threadInfo, muteInfos, NO, completion);
        return;
    }
    %orig;
}

- (void)markConversationAsRead:(id)conv tillPullIndex:(id)pullIdx tillBadgeCount:(id)badge tillThreadbadgeCountInfo:(id)threadInfo tillMuteReadBadgeCountInfos:(id)muteInfos sendToServer:(BOOL)send context:(id)context completion:(id)completion {
    if (send && dar_isBlockReadReceiptEnabled()) {
        dar_appendMetaLogLine(@"BLOCK_MARK_READ_OP thread8 send=1->0");
        %orig(conv, pullIdx, badge, threadInfo, muteInfos, NO, context, completion);
        return;
    }
    %orig;
}

- (void)markStrangerBoxConversationsAsReadWithSendToServerFlag:(BOOL)send {
    if (send && dar_isBlockReadReceiptEnabled()) {
        dar_appendMetaLogLine(@"BLOCK_MARK_READ_OP strangerBox send=1->0");
        %orig(NO);
        return;
    }
    %orig;
}

- (void)markAllConversationsAsReadWithSendToServerFlag:(BOOL)send {
    if (send && dar_isBlockReadReceiptEnabled()) {
        dar_appendMetaLogLine(@"BLOCK_MARK_READ_OP allConv send=1->0");
        %orig(NO);
        return;
    }
    %orig;
}

- (void)p_markConversationsAsReadWithReadIndexChangedConversations:(id)convs readIndexChangedConversationModels:(id)models sendToServerFlag:(BOOL)send {
    if (send && dar_isBlockReadReceiptEnabled()) {
        dar_appendMetaLogLine(@"BLOCK_MARK_READ_OP batchChanged send=1->0");
        %orig(convs, models, NO);
        return;
    }
    %orig;
}

%end

%hook TIMXECOMMarkConversationReadHandler

- (void)markConversationAsRead:(id)conv tillPullIndex:(id)pullIdx tillBadgeCount:(id)badge sendToServer:(BOOL)send {
    if (send && dar_isBlockReadReceiptEnabled()) {
        dar_appendMetaLogLine(@"BLOCK_ECOM_READ_HANDLER4 send=1->0");
        %orig(conv, pullIdx, badge, NO);
        return;
    }
    %orig;
}

- (void)markConversationAsRead:(id)conv tillPullIndex:(id)pullIdx tillBadgeCount:(id)badge convUnreadUnion:(id)unionObj sendToServer:(BOOL)send {
    if (send && dar_isBlockReadReceiptEnabled()) {
        dar_appendMetaLogLine(@"BLOCK_ECOM_READ_HANDLER5 send=1->0");
        %orig(conv, pullIdx, badge, unionObj, NO);
        return;
    }
    %orig;
}

- (void)syncMarkConversationAsRead:(id)conv tillPullIndex:(id)pullIdx tillBadgeCount:(id)badge convUnreadUnion:(id)unionObj sendToServer:(BOOL)send {
    if (send && dar_isBlockReadReceiptEnabled()) {
        dar_appendMetaLogLine(@"BLOCK_ECOM_READ_SYNC5 send=1->0");
        %orig(conv, pullIdx, badge, unionObj, NO);
        return;
    }
    %orig;
}

%end

%hook TIMXMarkReadSendToServerManager

- (void)addTask:(id)task withId:(id)taskId {
    if (dar_isBlockReadReceiptEnabled()) {
        dar_appendMetaLogLine(@"BLOCK_MARK_READ_SERVER_MGR addTask");
        return;
    }
    %orig;
}

- (void)runTaskWithTaskId:(id)taskId {
    if (dar_isBlockReadReceiptEnabled()) {
        dar_appendMetaLogLine(@"BLOCK_MARK_READ_SERVER_MGR runTask");
        return;
    }
    %orig;
}

%end

%hook TIMXAutoFallbackRequest

- (void)configureWSRequest:(id)wsReq {
    %orig;
    if (dar_isBlockReadReceiptEnabled() && wsReq && [wsReq respondsToSelector:@selector(message)]) {
        id msg = nil;
        @try { msg = [wsReq valueForKey:@"message"]; } @catch (NSException *e) {}
        if (dar_neutralizeOutgoingReadReceiptPB(msg)) {
            dar_appendMetaLogLine(@"BLOCK_FALLBACK_WS_READ_RECEIPT");
            if ([self respondsToSelector:@selector(setShouldSkipNetworkRequest:)]) {
                self.shouldSkipNetworkRequest = YES;
            }
        }
    }
}

%end

%hook TIMXLongConnectionPBRequest

- (void)willSend {
    if (dar_isBlockReadReceiptEnabled() && dar_neutralizeOutgoingReadReceiptPB(self.message)) {
        dar_appendMetaLogLine(@"NEUTRALIZE_PB_READ_RECEIPT");
    }
    %orig;
}

%end

// 确保渲染防撤回居中提示的 YYLabel 开启触摸交互（保留抖音原生的暖橙黄色高亮样式，不强改颜色）
%hook YYLabel

- (void)setAttributedText:(NSAttributedString *)attributedText {
    %orig;

    NSString *str = [attributedText isKindOfClass:[NSAttributedString class]] ? attributedText.string : nil;
    BOOL isOurNotice = ([str isKindOfClass:[NSString class]] &&
                        [str containsString:@"已拦截 "] &&
                        [str containsString:@"撤回的消息"]);
    if (!isOurNotice) {
        return;
    }

    self.userInteractionEnabled = YES;
    UIView *sv = self.superview;
    for (int depth = 0; depth < 2 && sv != nil; depth++) {
        if ([sv isKindOfClass:[UITableViewCell class]] || [sv isKindOfClass:[UICollectionViewCell class]]) break;
        sv.userInteractionEnabled = YES;
        sv = sv.superview;
    }

    if (NSClassFromString(@"YYTextHighlight") == nil) {
        BOOL alreadyAdded = NO;
        for (UIGestureRecognizer *gr in self.gestureRecognizers) {
            if ([gr.name isEqualToString:@"dar_jump_tap"]) {
                alreadyAdded = YES;
                break;
            }
        }
        if (!alreadyAdded) {
            UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(dar_handleNoticeFallbackTap:)];
            tap.name = @"dar_jump_tap";
            [self addGestureRecognizer:tap];
        }
    }
}

%new
- (void)dar_handleNoticeFallbackTap:(UITapGestureRecognizer *)gr {
    if (!gr || gr.state != UIGestureRecognizerStateEnded) return;
    CGFloat h = self.bounds.size.height;
    CGPoint pt = [gr locationInView:self];
    if (h > 0 && pt.y >= h * 0.55) {
        NSString *str = [self.attributedText isKindOfClass:[NSAttributedString class]] ? self.attributedText.string : nil;
        if (str.length > 0) {
            dar_jumpToOriginalMessageForTips(str, nil);
        }
    }
}

%end

%end // end %group DARMainAppGroup

// =============================================================================
// 第十部分：抖音后台通知扩展 Hook 组（DARNotificationExtensionGroup）
// 说明：当抖音被彻底关闭时，系统推送唤醒 AwemeNotificationService，第一时间把文字消息存入共享 App Group！
// =============================================================================

%group DARNotificationExtensionGroup

%hook AWEExtensionNotificationService

- (void)didReceiveNotificationRequest:(id)request withContentHandler:(void (^)(id))contentHandler {
    if (!dar_isAntiRecallEnabledForExtension()) {
        %orig;
        return;
    }
    NSString *reqID = nil;
    id rawContent = nil;
    NSDictionary *rawUserInfo = nil;

    @try {
        if (request) {
            id rid = [request valueForKey:@"identifier"];
            if ([rid isKindOfClass:[NSString class]]) reqID = (NSString *)rid;
            rawContent = [request valueForKey:@"content"];
            if (rawContent) {
                id ui = [rawContent valueForKey:@"userInfo"];
                if ([ui isKindOfClass:[NSDictionary class]]) rawUserInfo = (NSDictionary *)ui;
            }
        }
    } @catch (NSException *e) {}

    // 1. 收到 APNs 原始包的第一时间立即落盘保存
    if (rawContent) {
        dar_recordIncomingAPNsPush(reqID, rawContent, rawUserInfo, @"RAW");
    }

    if (!contentHandler) {
        %orig;
        return;
    }

    // 2. 包装 contentHandler：当抖音通知扩展组装完 Communication 富通知（带准确发送者标题和纯净正文）后再次补全字段
    NSString *reqIDCopy = [reqID copy];
    NSDictionary *rawUserInfoCopy = [rawUserInfo copy];
    void (^wrappedHandler)(id) = ^(id finalContent) {
        if (finalContent) {
            dar_recordIncomingAPNsPush(reqIDCopy, finalContent, rawUserInfoCopy, @"FINAL");
        }
        contentHandler(finalContent);
    };

    %orig(request, wrappedHandler);
}

%end

%end // end %group DARNotificationExtensionGroup

// =============================================================================
// 构造函数（%ctor）：按当前进程精确分流加载，通知扩展零多余内存开销
// =============================================================================

%ctor {
    @autoreleasepool {
        NSString *bundleID = [[NSBundle mainBundle] bundleIdentifier] ?: @"";
        NSString *procName = [[NSProcessInfo processInfo] processName] ?: @"";
        if ([bundleID isEqualToString:@"com.ss.iphone.ugc.Aweme.PushNotificationAttachment"] ||
            [procName isEqualToString:@"AwemeNotificationService"]) {
            dar_appendNSEMetaLog(@"NSE_CTOR_LOADED");
            %init(DARNotificationExtensionGroup);
        } else {
            %init(DARMainAppGroup);
        }
    }
}
