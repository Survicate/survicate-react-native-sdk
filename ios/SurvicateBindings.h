#import <Survicate/Survicate-Swift.h>
#import <React/RCTEventEmitter.h>

#ifdef RCT_NEW_ARCH_ENABLED
#if __has_include(<RNSurvicateSpec/RNSurvicateSpec.h>)
#import <RNSurvicateSpec/RNSurvicateSpec.h>
#else
#import "RNSurvicateSpec.h"
#endif

@interface SurvicateBindings : RCTEventEmitter<NativeSurvicateModuleSpec, SurvicateDelegate>
#else
#import <React/RCTBridgeModule.h>

@interface SurvicateBindings : RCTEventEmitter<RCTBridgeModule, SurvicateDelegate>
#endif

@end
