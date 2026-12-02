
// 2. Bypass INVocabulary crash (blocks sharedVocabulary from initializing)
    Class inVocab = objc_getClass(“INVocabulary”);
    if (inVocab) {
        Method origVocab = class_getClassMethod(inVocab, @selector(sharedVocabulary));
        Method swizVocab = class_getClassMethod(self, @selector(sb_sharedVocabulary));
        if (origVocab && swizVocab) {
            method_exchangeImplementations(origVocab, swizVocab);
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

+ (id)sb_sharedVocabulary {
    return nil;
}

@end
