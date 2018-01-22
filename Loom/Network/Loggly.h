#import <Foundation/Foundation.h>

@interface Loggly : NSObject

@property (nonatomic, strong, nonnull) NSArray<NSString*>* tags;

- (void)logEvents:(nonnull NSArray<NSString*>*)events withTag:(nullable NSString*)tag andCompletionHandler:(nonnull void (^)(NSError * _Nullable error))completionHandler;

@end
