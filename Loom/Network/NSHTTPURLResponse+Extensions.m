#import "NSHTTPURLResponse+Extensions.h"


@implementation NSHTTPURLResponse (Extensions)

- (BOOL)successfulResponseCode {
  return self.statusCode >= 200 && self.statusCode <= 399;
}

@end