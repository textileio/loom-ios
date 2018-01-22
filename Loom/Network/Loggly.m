#import "Loggly.h"
#import "Loom-Bridging-Header.h"

static NSString *const LogglyUrlFormat = @"https://logs-01.loggly.com/bulk/TOKEN_REMOVED/tag/%@/";

@interface Loggly ()

@property(nonatomic, strong) NSURLSession *session;

@end

@implementation Loggly

@synthesize tags;
@synthesize session;

- (instancetype)init {
  self = [super init];
  if (self) {
    NSURLSessionConfiguration *conf = [NSURLSessionConfiguration defaultSessionConfiguration];
    conf.timeoutIntervalForRequest = 5;
    conf.timeoutIntervalForResource = 30;
    session = [NSURLSession sessionWithConfiguration:conf];
    tags = @[];
  }
  return self;
}

- (void)logEvents:(nonnull NSArray<NSString*>*)events withTag:(nullable NSString *)tag andCompletionHandler:(nonnull void (^)(NSError *_Nullable error))completionHandler {
  NSString *urlString = [NSString stringWithFormat:LogglyUrlFormat, [self getAllTagsWithTag:tag]];
  NSURL *url = [[NSURL alloc] initWithString:urlString];
  NSMutableURLRequest *mutableRequest = [NSMutableURLRequest requestWithURL:url];
  mutableRequest.HTTPMethod = @"POST";
  [mutableRequest setValue:@"text/plain" forHTTPHeaderField:@"Content-Type"];
  NSString *eventsString = [events componentsJoinedByString:@"\n"];
  mutableRequest.HTTPBody = [eventsString dataUsingEncoding:NSUTF8StringEncoding];
  NSURLSessionDataTask *task = [session dataTaskWithRequest:mutableRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
    if (error != nil) {
      completionHandler(error);
      return;
    }
    if (!((NSHTTPURLResponse *)response).successfulResponseCode) {
      NSMutableDictionary *userInfo = [NSMutableDictionary dictionary];
      userInfo[NSLocalizedDescriptionKey] = @"Bad server response";
      NSError *e = [[NSError alloc] initWithDomain:@"io.textile.loom" code:0 userInfo:userInfo];
      completionHandler(e);
      return;
    }
    completionHandler(nil);
  }];
  [task resume];
}

- (NSString*)getAllTagsWithTag: (NSString*)tag {
  NSMutableArray *array = [NSMutableArray arrayWithArray:tags];
  [array addObject:tag];
  return [array componentsJoinedByString:@","];
}

@end
