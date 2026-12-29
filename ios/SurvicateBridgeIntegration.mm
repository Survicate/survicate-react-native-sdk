#import "SurvicateBridgeIntegration.h"

@implementation SurvicateBridgeIntegration
{
    void (^_onSurveyEvent)(NSString *, NSString *);
    void (^_onQuestionAnswered)(QuestionAnsweredEvent *);
}

- (instancetype)initWithProviderName:(NSString *)providerName
                       onSurveyEvent:(void (^)(NSString *, NSString *))onSurveyEvent
                  onQuestionAnswered:(void (^)(QuestionAnsweredEvent *))onQuestionAnswered
{
    if (self = [super init]) {
        _providerName = [providerName copy];
        _payload = @{};
        _onSurveyEvent = [onSurveyEvent copy];
        _onQuestionAnswered = [onQuestionAnswered copy];
    }
    return self;
}

- (NSDictionary<NSString *, IntegrationPayload *> *)onWillSendAnswer
{
    NSMutableDictionary<NSString *, IntegrationPayload *> *result = [NSMutableDictionary dictionary];
    [self.payload enumerateKeysAndObjectsUsingBlock:^(NSString *key, NSString *value, BOOL *stop) {
        result[key] = [[IntegrationPayload alloc] initWithString:value];
    }];
    return result;
}

- (void)surveyDisplayedWithEvent:(SurveyDisplayedEvent *)event
{
    _onSurveyEvent(@"onIntegrationSurveyDisplayed", event.surveyId);
}

- (void)surveyCompletedWithEvent:(SurveyCompletedEvent *)event
{
    _onSurveyEvent(@"onIntegrationSurveyCompleted", event.surveyId);
}

- (void)surveyClosedWithEvent:(SurveyClosedEvent *)event
{
    _onSurveyEvent(@"onIntegrationSurveyClosed", event.surveyId);
}

- (void)questionAnswered:(QuestionAnsweredEvent *)event
{
    _onQuestionAnswered(event);
}

@end
