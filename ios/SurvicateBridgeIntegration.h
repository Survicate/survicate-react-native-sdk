#import <Foundation/Foundation.h>
#import <Survicate/Survicate-Swift.h>

NS_ASSUME_NONNULL_BEGIN

@interface SurvicateBridgeIntegration : NSObject <IntegrationListener>

@property (nonatomic, readonly, copy) NSString *providerName;
@property (atomic, copy) NSDictionary<NSString *, NSString *> *payload;

- (instancetype)initWithProviderName:(NSString *)providerName
                       onSurveyEvent:(void (^)(NSString *eventName, NSString *surveyId))onSurveyEvent
                  onQuestionAnswered:(void (^)(QuestionAnsweredEvent *event))onQuestionAnswered NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
