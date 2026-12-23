package com.survicate.react;

import androidx.annotation.NonNull;

import com.facebook.react.bridge.ReactApplicationContext;
import com.facebook.react.bridge.ReactContext;
import com.facebook.react.bridge.WritableMap;
import com.facebook.react.modules.core.DeviceEventManagerModule;
import com.survicate.surveys.SurvicateEventListener;
import com.survicate.surveys.SurveyDisplayedEvent;
import com.survicate.surveys.QuestionAnsweredEvent;
import com.survicate.surveys.SurveyClosedEvent;
import com.survicate.surveys.SurveyCompletedEvent;

import javax.annotation.Nullable;

class SurvicateRNEventListener extends SurvicateEventListener {

    private ReactApplicationContext reactContext;

    public SurvicateRNEventListener(ReactApplicationContext reactContext) {
        this.reactContext = reactContext;
    }

    @Override
    public void onSurveyDisplayed(@NonNull SurveyDisplayedEvent event) {
        sendEvent(reactContext, "onSurveyDisplayed", SurvicateEventMapper.toMap(event));
    }

    @Override
    public void onQuestionAnswered(@NonNull QuestionAnsweredEvent event) {
        sendEvent(reactContext, "onQuestionAnswered", SurvicateEventMapper.toMap(event));
    }

    @Override
    public void onSurveyClosed(@NonNull SurveyClosedEvent event) {
        sendEvent(reactContext, "onSurveyClosed", SurvicateEventMapper.toMap(event));
    }

    @Override
    public void onSurveyCompleted(@NonNull SurveyCompletedEvent event) {
        sendEvent(reactContext, "onSurveyCompleted", SurvicateEventMapper.toMap(event));
    }

    private void sendEvent(ReactContext reactContext, String eventName, @Nullable WritableMap params) {
        reactContext
                .getJSModule(DeviceEventManagerModule.RCTDeviceEventEmitter.class)
                .emit(eventName, params);
    }
}
