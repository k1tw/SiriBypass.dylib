#import <Foundation/Foundation.h>
#import <objc/runtime.h>

@interface FakeIntents : NSObject
+ (id)sharedPreferences;
+ (id)sharedVocabulary;
@end

@implementation FakeIntents
+ (id)sharedPreferences {
    return nil; // bypass entitlement check
}
+ (id)sharedVocabulary {
    return nil; // bypass entitlement check
}
@end

// Helper to swap methods
void swizzleClassMethod(Class origClass, SEL origSel, Class fakeClass, SEL fakeSel) {
    Method origMethod = class_getClassMethod(origClass, origSel);
    Method fakeMethod = class_getClassMethod(fakeClass, fakeSel);
    if (origMethod && fakeMethod) {
        method_exchangeImplementations(origMethod, fakeMethod);
        NSLog(@"[Hook] Swizzled %@ on %@", NSStringFromSelector(origSel), origClass);
    }
}

static void __attribute__((constructor)) initialize(void) {
    NSLog(@"[Hook] Initializing Siri bypass tweak...");
    swizzleClassMethod(@("Intents"), @selector(sharedPreferences), @("FakeIntents"), @selector(sharedPreferences));
    swizzleClassMethod(@("Intents"), @selector(sharedVocabulary), @("FakeIntents"), @selector(sharedVocabulary));
}
