```mermaid
stateDiagram-v2
    state "Initialization" as INIT_STATE
    state "WatchFace" as WATCHFACE_STATE
    state "App Manager" as APP_MANAGER {
        [*] --> App_Picker
        App_Picker --> Running_App : Selection
        Running_App --> App_Picker : Back/Exit
    }

    [*] --> INIT_STATE : Cold Boot
    INIT_STATE --> WATCHFACE_STATE : Onboarding Complete
    WATCHFACE_STATE --> APP_MANAGER : Swipe/Button Press
    APP_MANAGER --> WATCHFACE_STATE : App Closed
```
