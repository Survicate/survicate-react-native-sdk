package com.survicate.react;

import androidx.annotation.NonNull;

import com.facebook.react.bridge.ReactApplicationContext;
import com.facebook.react.bridge.WritableMap;
import com.facebook.react.modules.core.DeviceEventManagerModule;
import com.survicate.surveys.IntegrationListener;
import com.survicate.surveys.IntegrationPayload;
import com.survicate.surveys.QuestionAnsweredEvent;
import com.survicate.surveys.SurveyClosedEvent;
import com.survicate.surveys.SurveyCompletedEvent;
import com.survicate.surveys.SurveyDisplayedEvent;

import java.util.Collections;
import java.util.HashMap;
import java.util.Map;

class SurvicateBridgeIntegration extends IntegrationListener {

    private static final String PROVIDER_NAME = "providerName";

    private final ReactApplicationContext reactContext;
    private final String providerName;

    private volatile Map<String, IntegrationPayload> payload = Collections.emptyMap();

    SurvicateBridgeIntegration(ReactApplicationContext reactContext, String providerName) {
        this.reactContext = reactContext;
        this.providerName = providerName;
    }

    void setPayload(Map<String, Object> values) {
        Map<String, IntegrationPayload> updated = new HashMap<>();
        for (Map.Entry<String, Object> entry : values.entrySet()) {
            if (entry.getValue() != null) {
                updated.put(entry.getKey(), new IntegrationPayload(entry.getValue().toString()));
            }
        }
        payload = Collections.unmodifiableMap(updated);
    }

    @NonNull
    @Override
    public String getProviderName() {
        return providerName;
    }

    @NonNull
    @Override
    public Map<String, IntegrationPayload> onWillSendAnswer() {
        return payload;
    }

    @Override
    public void onSurveyDisplayed(@NonNull SurveyDisplayedEvent event) {
        sendEvent("onIntegrationSurveyDisplayed", SurvicateEventMapper.toMap(event));
    }

    @Override
    public void onQuestionAnswered(@NonNull QuestionAnsweredEvent event) {
        sendEvent("onIntegrationQuestionAnswered", SurvicateEventMapper.toMap(event));
    }

    @Override
    public void onSurveyCompleted(@NonNull SurveyCompletedEvent event) {
        sendEvent("onIntegrationSurveyCompleted", SurvicateEventMapper.toMap(event));
    }

    @Override
    public void onSurveyClosed(@NonNull SurveyClosedEvent event) {
        sendEvent("onIntegrationSurveyClosed", SurvicateEventMapper.toMap(event));
    }

    private void sendEvent(String eventName, WritableMap params) {
        params.putString(PROVIDER_NAME, providerName);
        reactContext
                .getJSModule(DeviceEventManagerModule.RCTDeviceEventEmitter.class)
                .emit(eventName, params);
    }
}
