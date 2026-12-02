#import <Foundation/Foundation.h>
#import <Intents/Intents.h>
#import <objc/runtime.h>
#import <dlfcn.h>

static INSiriAuthorizationStatus hook_siriAuthorizationStatus(id self, SEL _cmd) {
    return INSiriAuthorizationStatusAuthorized;
}

static void hook_requestSiriAuthorization(id self, SEL _cmd, void (^handler)(INSiriAuthorizationStatus)) {
    if (handler) {
        handler(INSiriAuthorizationStatusAuthorized);
    }
}

static id hook_sharedVocabulary(id self, SEL _cmd) {
    return nil;
}

static id hook_alloc(id self, SEL _cmd) {
    return nil;
}

static void hook_cacheBackupCode(id self, SEL _cmd, id code, void (^completion)(void)) {
    if (completion) {
        completion();
    }
}

__attribute__((constructor))
static void init_SiriBypass(void) {
    dlopen("/System/Library/Frameworks/Intents.framework/Intents", RTLD_NOW);

    Class inPrefsMeta = objc_getMetaClass("INPreferences");
    if (inPrefsMeta) {
        class_replaceMethod(inPrefsMeta, @selector(siriAuthorizationStatus), (IMP)hook_siriAuthorizationStatus, "q@:");
        class_replaceMethod(inPrefsMeta, @selector(requestSiriAuthorization:), (IMP)hook_requestSiriAuthorization, "v@:@?");
    }

    Class inVocabMeta = objc_getMetaClass("INVocabulary");
    if (inVocabMeta) {
        class_replaceMethod(inVocabMeta, @selector(sharedVocabulary), (IMP)hook_sharedVocabulary, "@@:");
        class_replaceMethod(inVocabMeta, @selector(alloc), (IMP)hook_alloc, "@@:");
    }

    // Bypass Musi's MBackupCodeCacheController crash
    Class backupCacheCls = objc_getClass("MBackupCodeCacheController");
    if (backupCacheCls) {
        class_replaceMethod(backupCacheCls, @selector(cacheBackupCode:completionBlock:), (IMP)hook_cacheBackupCode, "v@:@@?");
    }
}
