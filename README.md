# couchto5k

Nine-week run-walk plan from nothing to five kilometres: three sessions a week, pace and breathing guidance, and a simple log.

- Package: `com.roidnet.couchto5k`
- Name: Couch to 5K Plan / خطة من الأريكة إلى خمسة كيلومترات
- Content: 50 guide entries in English and Arabic, 10 sections, 9 programme weeks, 5 log fields.
- Languages: English and Arabic, full RTL, Latin digits.
- Storage: on device only (shared_preferences). No account, no network calls, no analytics, no ads.

## Checks

```
flutter pub get
flutter analyze
flutter test
```

`test/owner_rules_guard_test.dart` is the fleet guard. `test/content_test.dart` fails when a section or entry is thin, when Arabic is missing, or when the sources and disclaimer are not there.

## Sources

- NHS: Couch to 5K: https://www.nhs.uk/better-health/get-active/get-running-with-couch-to-5k/
- NHS: Exercise: https://www.nhs.uk/live-well/exercise/
- WHO: physical activity guidelines: https://www.who.int/publications/i/item/9789240015128
- NHS: Shin splints: https://www.nhs.uk/conditions/shin-splints/

## Status

Built, analysed and tested locally. Not uploaded to Google Play or the App Store, not signed with his keys, not published. Store copy is in `docs/store-copy.md`.
