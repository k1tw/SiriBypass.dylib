#import <Foundation/Foundation.h>
#import <Intents/Intents.h>
#import <objc/runtime.h>

@implementation NSObject (SiriBypass)

+ (void)load {
    Class inPrefs = objc_getClass(“INPreferences”);
    if (inPrefs) {
        Method origStatus = class_getClassMethod(inPrefs, @selector(siriAuthorizationStatus));
        Method swizStatus = class_getClassMethod(self, @selector(sb_siriAuthorizationStatus));
        if (origStatus && swizStatus) {
            method_exchangeImplementations(origStatus, swizStatus);
        }

        Method origReq = class_getClassMethod(inPrefs, @selector(requestSiriAuthorization:));
        Method swizReq = class_getClassMethod(self, @selector(sb_requestSiriAuthorization:));
        if (origReq && swizReq) {
            method_exchangeImplementations(origReq, swizReq);
        }
    }
}
+ (INSiriAuthorizationStatus)sb_siriAuthorizationStatus {
    return INSiriAuthorizationStatusAuthorized;
}

+ (void)sb_requestSiriAuthorization:(void (^)(INSiriAuthorizationStatus))handler {
    if (handler) {
        handler(INSiriAuthorizationStatusAuthorized);
    }
}

@end
