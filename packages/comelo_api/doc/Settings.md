# comelo_api.model.Settings

## Load the model package
```dart
import 'package:comelo_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**locale** | **String** |  | [default to 'en']
**timezone** | **String** | IANA time zone name, for example `Europe/Rome`. \"Today\" is computed in this zone. | [default to 'UTC']
**showcaseThresholdDays** | **int** | Items expiring within this many days appear in the showcase. | [default to 7]
**notificationsEnabled** | **bool** |  | [default to true]
**notificationTime** | **String** | Local time of the daily notification, `HH:MM`, 24 hours, in `timezone`. | [default to '08:00']
**notificationScope** | **String** | `due_soon` notifies about expired items and items expiring today or tomorrow; `threshold` notifies about items up to `showcase_threshold_days`.  | [default to 'due_soon']
**appearance** | **String** | `system` follows the device's light or dark mode; `light` is the day look, `dark` the evening look.  | [default to 'system']

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


