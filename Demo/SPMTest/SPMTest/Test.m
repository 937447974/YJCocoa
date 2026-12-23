//
//  Test.m
//  spm
//
//  Created by 阳君 on 2026/12/23.
//

#import "Test.h"
@import YJCocoa;

@interface YJTestModel : NSObject
@property (nonatomic, copy) NSString *name;
@property (nonatomic, assign) NSInteger age;
@end
@implementation YJTestModel
@end

static void YJTestAssert(BOOL condition, NSString *message, NSMutableArray<NSString *> *failures, NSUInteger *total) {
    (*total)++;
    if (condition) {
        YJLogDebug(@"[Test] 通过：%@", message);
    } else {
        [failures addObject:message];
        YJLogError(@"[Test] 失败：%@", message);
    }
}

@implementation Test

+ (NSString *)runTests {
    NSMutableArray<NSString *> *failures = [NSMutableArray array];
    NSUInteger total = 0;
    [self testCacheWithFailures:failures total:&total];
    [self testDirectoryWithFailures:failures total:&total];
    [self testFileManagerWithFailures:failures total:&total];
    [self testDictionaryModelWithFailures:failures total:&total];
    [self testSafetyWithFailures:failures total:&total];
    [self testLogWithFailures:failures total:&total];
    [self testCalendarWithFailures:failures total:&total];
    [self testURLWithFailures:failures total:&total];
    if (failures.count == 0) {
        NSString *result = [NSString stringWithFormat:@"YJCocoa ObjC 测试通过（%lu/%lu）", (unsigned long)total, (unsigned long)total];
        YJLogInfo(@"%@", result);
        return result;
    }
    NSString *result = [NSString stringWithFormat:@"YJCocoa ObjC 测试失败（%lu/%lu）：%@",
                        (unsigned long)(total - failures.count), (unsigned long)total, [failures componentsJoinedByString:@"; "]];
    YJLogError(@"%@", result);
    return result;
}

#pragma mark - Test

+ (void)testCacheWithFailures:(NSMutableArray<NSString *> *)failures total:(NSUInteger *)total {
    YJNSCache<NSString *, NSString *> *cache = [[YJNSCache alloc] init];
    [cache setObject:@"YJCocoa" forKey:@"name"];
    [cache setObject:@"SPM" forKey:@"type"];
    YJTestAssert(cache.count == 2 && [[cache objectForKey:@"name"] isEqualToString:@"YJCocoa"] && cache.allValues.count == 2,
                 @"YJNSCache 存取", failures, total);
    [cache removeObjectForKey:@"name"];
    YJTestAssert(cache.count == 1 && [cache objectForKey:@"name"] == nil && [cache.allKeys isEqual:@[@"type"]],
                 @"YJNSCache 删除", failures, total);
    [cache removeAllObjects];
    YJTestAssert(cache.count == 0, @"YJNSCache 清空", failures, total);
}

+ (void)testDirectoryWithFailures:(NSMutableArray<NSString *> *)failures total:(NSUInteger *)total {
    YJNSDirectory *directory = [[YJNSDirectory alloc] init];
    BOOL valid = directory.homePath.length > 0 && directory.documentPath.length > 0 && directory.cachesPath.length > 0 &&
                 directory.tempPath.length > 0 && [NSFileManager.defaultManager fileExistsAtPath:directory.documentPath];
    YJTestAssert(valid, @"YJNSDirectory 目录路径", failures, total);
    YJDirectory *swiftDirectory = [YJDirectory share];
    BOOL same = [directory.homePath isEqualToString:swiftDirectory.homePath] &&
                [directory.documentPath isEqualToString:swiftDirectory.documentPath] &&
                [directory.cachesPath isEqualToString:swiftDirectory.cachesPath] &&
                [directory.tempPath isEqualToString:swiftDirectory.tempPath];
    YJTestAssert(same, @"YJNSDirectory 与 YJDirectory 路径一致", failures, total);
}

+ (void)testFileManagerWithFailures:(NSMutableArray<NSString *> *)failures total:(NSUInteger *)total {
    NSFileManager *fileManager = NSFileManager.defaultManager;
    NSString *root = [NSTemporaryDirectory() stringByAppendingPathComponent:
                      [NSString stringWithFormat:@"YJCocoaTest-%@", NSUUID.UUID.UUIDString]];
    NSString *src = [root stringByAppendingPathComponent:@"src/a.txt"];
    NSString *dst = [root stringByAppendingPathComponent:@"dst/b.txt"];
    NSError *error = nil;
    BOOL ready = [fileManager createDirectoryAtPath:src.stringByDeletingLastPathComponent
                        withIntermediateDirectories:YES attributes:nil error:&error] &&
                 [@"YJCocoa" writeToFile:src atomically:YES encoding:NSUTF8StringEncoding error:&error];
    BOOL moved = ready && [fileManager moveSafeItemAtPath:src toPath:dst error:&error];
    NSString *content = [NSString stringWithContentsOfFile:dst encoding:NSUTF8StringEncoding error:nil];
    YJTestAssert(moved && [content isEqualToString:@"YJCocoa"], @"YJNSFileManager 移入并创建目标目录", failures, total);

    NSString *src2 = [root stringByAppendingPathComponent:@"src/c.txt"];
    BOOL ready2 = [@"New" writeToFile:src2 atomically:YES encoding:NSUTF8StringEncoding error:&error];
    BOOL replaced = ready2 && [fileManager moveSafeItemAtPath:src2 toPath:dst error:&error];
    content = [NSString stringWithContentsOfFile:dst encoding:NSUTF8StringEncoding error:nil];
    YJTestAssert(replaced && [content isEqualToString:@"New"], @"YJNSFileManager 覆盖已存在目标文件", failures, total);
    [fileManager removeItemAtPath:root error:nil];
}

+ (void)testDictionaryModelWithFailures:(NSMutableArray<NSString *> *)failures total:(NSUInteger *)total {
    YJTestModel *model = [[YJTestModel alloc] initWithModelDictionary:@{@"name": @"阳君", @"age": @18}];
    YJTestAssert([model.name isEqualToString:@"阳君"] && model.age == 18,
                 @"NSObject+YJNSDictionaryModel 字典转模型", failures, total);
    NSDictionary *dictionary = model.modelDictionary;
    YJTestAssert([dictionary[@"name"] isEqualToString:@"阳君"] && [dictionary[@"age"] isEqual:@18],
                 @"NSObject+YJNSDictionaryModel 模型转字典", failures, total);
}

+ (void)testSafetyWithFailures:(NSMutableArray<NSString *> *)failures total:(NSUInteger *)total {
    NSDictionary *dict = @{
        @"bool": @YES, @"int": @"12", @"float": @"1.5", @"str": @"YJCocoa",
        @"arr": @[@1, @2], @"set": [NSSet setWithObject:@1], @"sub": @{@"k": @"v"}
    };
    YJTestAssert([dict boolForKey:@"bool"] && [dict integerForKey:@"int"] == 12 && [dict floatForKey:@"float"] == 1.5f,
                 @"NSDictionary+YJSafety 基础类型读取", failures, total);
    YJTestAssert([dict stringForKey:@"str"].length == 7 && [dict arrayForKey:@"arr"].count == 2 &&
                 [dict setForKey:@"set"].count == 1 && [dict dictionaryForKey:@"sub"].count == 1,
                 @"NSDictionary+YJSafety 对象类型读取", failures, total);
    YJTestAssert(![dict boolForKey:@"missing"] && [dict integerForKey:@"missing"] == 0 && [dict stringForKey:@"missing"].length == 0,
                 @"NSDictionary+YJSafety 缺省值", failures, total);

    NSMutableDictionary *mutableDict = [NSMutableDictionary dictionary];
    [mutableDict setBOOL:YES forKey:@"bool"];
    [mutableDict setInteger:42 forKey:@"int"];
    [mutableDict setString:@"YJCocoa" forKey:@"str"];
    YJTestAssert([mutableDict[@"bool"] isEqual:@YES] && [mutableDict[@"int"] isEqual:@42] && [mutableDict[@"str"] isEqual:@"YJCocoa"],
                 @"NSMutableDictionary+YJSafety 写入", failures, total);

    NSArray *array = @[@YES, @"42", @"1.5"];
    YJTestAssert([array boolAtIndex:0] && [array integerAtIndex:1] == 42 && [array floatAtIndex:2] == 1.5f && ![array boolAtIndex:3],
                 @"NSArray+YJSafety 下标读取与越界保护", failures, total);
}

+ (void)testLogWithFailures:(NSMutableArray<NSString *> *)failures total:(NSUInteger *)total {
    YJLogBlock oldBlock = YJNSLog.logBLock;
    YJLogLevel oldLevel = YJNSLog.logLevel;
    __block YJLogLevel capturedLevel = 0;
    __block NSString *capturedLog = nil;
    YJNSLog.logLevel = YJLogLevelInfo | YJLogLevelError;
    YJNSLog.logBLock = ^(YJLogLevel level, NSString *str) {
        capturedLevel = level;
        capturedLog = str;
    };
    YJLogInfo(@"YJCocoa %@", @"Log");
    YJNSLog.logBLock = oldBlock;
    YJNSLog.logLevel = oldLevel;
    YJTestAssert(capturedLevel == YJLogLevelInfo && [capturedLog isEqualToString:@"YJCocoa Log"],
                 @"YJNSLog 日志输出回调", failures, total);
}

+ (void)testCalendarWithFailures:(NSMutableArray<NSString *> *)failures total:(NSUInteger *)total {
    NSDate *date = [NSDate date];
    NSCalendar *systemCalendar = [NSCalendar currentCalendar];
    NSDateComponents *components = [systemCalendar components:NSCalendarUnitYear | NSCalendarUnitMonth | NSCalendarUnitDay |
                                    NSCalendarUnitHour | NSCalendarUnitMinute | NSCalendarUnitSecond fromDate:date];
    YJCalendar *calendar = [[YJCalendar alloc] initWithDate:date calendar:systemCalendar];
    YJTestAssert(calendar.year == components.year && calendar.month == components.month && calendar.day == components.day &&
                 calendar.hour == components.hour && calendar.minute == components.minute && calendar.second == components.second,
                 @"YJCalendar 日期解析", failures, total);
    YJCalendar *current = [YJCalendar current];
    YJTestAssert(current.year > 2000 && current.month >= 1 && current.month <= 12, @"YJCalendar.current", failures, total);
}

+ (void)testURLWithFailures:(NSMutableArray<NSString *> *)failures total:(NSUInteger *)total {
    NSString *url = [YJURL assemblyWithUrl:@"https://example.com/search" params:@{@"wd": @"阳君", @"page": @1} encode:YES];
    NSDictionary<NSString *, id> *params = [YJURL analysisWithUrl:url decode:YES];
    YJTestAssert([url hasPrefix:@"https://example.com/search?"] && [params[@"wd"] isEqualToString:@"阳君"] &&
                 [params[@"page"] isEqualToString:@"1"], @"YJURL 参数组装与解析", failures, total);
}

@end
