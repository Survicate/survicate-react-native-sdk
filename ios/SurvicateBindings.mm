#import "SurvicateBindings.h"
#import "SurvicateBridgeIntegration.h"
#import <Survicate/Survicate-Swift.h>
#import <CoreText/CoreText.h>

static NSString* postScriptNameForPath(NSString *relativePath)
{
    // Build absolute path to the font file inside the app bundle
    NSString *fullPath = [[NSBundle mainBundle].bundlePath
        stringByAppendingPathComponent:[relativePath lastPathComponent]];

    NSURL *fontURL = [NSURL fileURLWithPath:fullPath];

    // Read font descriptors from the file to extract metadata
    CFArrayRef descriptors = CTFontManagerCreateFontDescriptorsFromURL((__bridge CFURLRef)fontURL);
    if (!descriptors || CFArrayGetCount(descriptors) == 0) {
        if (descriptors) CFRelease(descriptors);
        return @"";
    }

    // Extract the PostScript name from the first font face in the file
    CTFontDescriptorRef descriptor = (CTFontDescriptorRef)CFArrayGetValueAtIndex(descriptors, 0);
    NSString *postScriptName = (__bridge_transfer NSString *)
        CTFontDescriptorCopyAttribute(descriptor, kCTFontNameAttribute);
    CFRelease(descriptors);
    
    return postScriptName ?: @"";
}

static NSDictionary* questionAnsweredBody(QuestionAnsweredEvent *event)
{
    return @{
        @"surveyId": event.surveyId,
        @"surveyName": event.surveyName,
        @"visitorUuid": event.visitorUUID,
        @"responseUuid": event.responseUUID,
        @"questionId": @(event.questionID),
        @"question": event.question,
        @"answerValue": event.answer.value ?: [NSNull null],
        @"answerId": event.answer.id ?: [NSNull null],
        @"answerType": event.answer.type ?: [NSNull null],
        @"answerIds": event.answer.ids ?: @[],
        @"panelAnswerUrl": event.panelAnswerUrl,
    };
}

static NSDictionary* integrationBody(NSString *providerName, NSDictionary *event)
{
    NSMutableDictionary *body = [event mutableCopy];
    body[@"providerName"] = providerName;
    return body;
}

@implementation SurvicateBindings
{
    bool hasListeners;
    NSMutableDictionary<NSString *, SurvicateBridgeIntegration *> *integrations;
}

+ (BOOL)requiresMainQueueSetup
{
    return NO;
}

- (instancetype)init
{
    if (self = [super init]) {
        integrations = [NSMutableDictionary dictionary];
    }
    return self;
}

- (dispatch_queue_t)methodQueue
{
    return dispatch_get_main_queue();
}

RCT_EXPORT_MODULE()

RCT_EXPORT_METHOD(enterScreen:(NSString *)screenName)
{
    [[SurvicateSdk shared] enterScreenWithValue:screenName];
}

RCT_EXPORT_METHOD(leaveScreen:(NSString *)screenName)
{
    [[SurvicateSdk shared] leaveScreenWithValue:screenName];
}

RCT_EXPORT_METHOD(invokeEvent:(NSString *)eventName eventProperties:(NSDictionary *) eventProperties)
{
    [[SurvicateSdk shared] invokeEventWithName:eventName with:eventProperties];
}

RCT_EXPORT_METHOD(setUserId:(NSString *)userId)
{
    [[SurvicateSdk shared] setUserTraitWithName:@"user_id" value:userId];
}

RCT_EXPORT_METHOD(setUserTrait:(NSString *)traitName traitValue:(NSString *)traitValue)
{
    [[SurvicateSdk shared] setUserTraitWithName:traitName value:traitValue];
}

RCT_EXPORT_METHOD(initializeSdk)
{
    [[SurvicateSdk shared] initialize];
    if (hasListeners) {
        [[SurvicateSdk shared] addListener:self];
    }
    for (SurvicateBridgeIntegration *integration in integrations.allValues) {
        [[SurvicateSdk shared] addListener:integration];
    }
}

RCT_EXPORT_METHOD(registerIntegration:(NSString *)providerName)
{
    if (integrations[providerName]) return;

    __weak __typeof(self) weakSelf = self;
    SurvicateBridgeIntegration *integration = [[SurvicateBridgeIntegration alloc]
        initWithProviderName:providerName
        onSurveyEvent:^(NSString *eventName, NSString *surveyId) {
            [weakSelf sendIntegrationEvent:eventName body:integrationBody(providerName, @{@"surveyId": surveyId})];
        }
        onQuestionAnswered:^(QuestionAnsweredEvent *event) {
            [weakSelf sendIntegrationEvent:@"onIntegrationQuestionAnswered" body:integrationBody(providerName, questionAnsweredBody(event))];
        }];
    integrations[providerName] = integration;
    [[SurvicateSdk shared] addListener:integration];
}

RCT_EXPORT_METHOD(unregisterIntegration:(NSString *)providerName)
{
    SurvicateBridgeIntegration *integration = integrations[providerName];
    if (!integration) return;

    [integrations removeObjectForKey:providerName];
    [[SurvicateSdk shared] removeListener:integration];
}

RCT_EXPORT_METHOD(setIntegrationPayload:(NSString *)providerName payload:(NSDictionary *)payload)
{
    integrations[providerName].payload = payload;
}

RCT_EXPORT_METHOD(reset)
{
    [[SurvicateSdk shared] reset];
}

RCT_EXPORT_METHOD(setWorkspaceKey:(NSString *)workspaceKey)
{
    NSError *error;
    [[SurvicateSdk shared] setWorkspaceKey:workspaceKey error: &error];
}

RCT_EXPORT_METHOD(setLocale:(NSString *)locale)
{
    [[SurvicateSdk shared] setLocale:locale];
}

RCT_EXPORT_METHOD(setResponseAttributes:(NSArray *)attributes)
{
    NSMutableArray<ResponseAttribute *> *list = [NSMutableArray array];
    for (NSDictionary *dict in attributes) {
        NSString *name = dict[@"name"];
        NSString *value = dict[@"value"];
        NSString *provider = dict[@"provider"] == [NSNull null] ? nil : dict[@"provider"];
        ResponseAttribute *attr = [[ResponseAttribute alloc] initWithName:name value:value provider:provider];
        [list addObject:attr];
    }
    [[SurvicateSdk shared] setResponseAttributes:list];
}

RCT_EXPORT_METHOD(setThemeMode:(NSString *)themeMode)
{
    ThemeMode mode = ThemeModeAuto;
    if ([themeMode isEqualToString:@"light"]) {
        mode = ThemeModeLight;
    } else if ([themeMode isEqualToString:@"dark"]) {
        mode = ThemeModeDark;
    }
    [[SurvicateSdk shared] setThemeMode:mode];
}

RCT_EXPORT_METHOD(setFonts:(NSDictionary *)fontSystem)
{
    SurvicateFontSystem *fonts = [[SurvicateFontSystem alloc]
        initWithRegular:postScriptNameForPath(fontSystem[@"regular"])
        regularItalic:postScriptNameForPath(fontSystem[@"regularItalic"])
        bold:postScriptNameForPath(fontSystem[@"bold"])
        boldItalic:postScriptNameForPath(fontSystem[@"boldItalic"])];
    [[SurvicateSdk shared] setFonts:fonts];
}

- (NSArray<NSString*> *)supportedEvents {
    return @[@"onQuestionAnswered", @"onSurveyClosed", @"onSurveyCompleted", @"onSurveyDisplayed",
             @"onIntegrationSurveyDisplayed", @"onIntegrationQuestionAnswered",
             @"onIntegrationSurveyCompleted", @"onIntegrationSurveyClosed"];
}

- (void)sendIntegrationEvent:(NSString *)name body:(NSDictionary *)body {
    if (!hasListeners) return;
    [self sendEventWithName:name body:body];
}

- (void)invalidate {
    NSArray<SurvicateBridgeIntegration *> *registered = integrations.allValues;
    [integrations removeAllObjects];
    for (SurvicateBridgeIntegration *integration in registered) {
        [[SurvicateSdk shared] removeListener:integration];
    }
    [super invalidate];
}

- (void)startObserving {
    hasListeners = YES;
    [[SurvicateSdk shared] addListener:self];
}

- (void)stopObserving {
    hasListeners = NO;
    [[SurvicateSdk shared] removeListener:self];
}

- (void)surveyDisplayedWithEvent:(SurveyDisplayedEvent * _Nonnull)event {
    if (!hasListeners) return;
    [self sendEventWithName:@"onSurveyDisplayed" body:@{@"surveyId": event.surveyId}];
}

- (void)questionAnswered:(QuestionAnsweredEvent * _Nonnull)event {
    if (!hasListeners) return;
    [self sendEventWithName:@"onQuestionAnswered" body:questionAnsweredBody(event)];
}

- (void)surveyCompletedWithEvent:(SurveyCompletedEvent * _Nonnull)event {
    if (!hasListeners) return;
    [self sendEventWithName:@"onSurveyCompleted" body:@{@"surveyId": event.surveyId}];
}

- (void)surveyClosedWithEvent:(SurveyClosedEvent * _Nonnull)event {
    if (!hasListeners) return;
    [self sendEventWithName:@"onSurveyClosed" body:@{@"surveyId": event.surveyId}];
}

// Don't compile this code when we build for the old architecture.
#ifdef RCT_NEW_ARCH_ENABLED
- (std::shared_ptr<facebook::react::TurboModule>)getTurboModule:
(const facebook::react::ObjCTurboModule::InitParams &)params
{
    return std::make_shared<facebook::react::NativeSurvicateModuleSpecJSI>(params);
}
#endif

@end
