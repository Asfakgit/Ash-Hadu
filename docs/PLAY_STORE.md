# Publishing Ash Hadu on Google Play

Google's rules below were checked in December 2026. They change, so follow Play Console where it differs.

## 1. Before you publish

- [ ] Verified dhikr and hadith texts added (see the README). Without them those parts say "will be added soon".
- [ ] All ten adhan and iqamah recordings listened to, and their sources checked (see step 2).
- [ ] Malayalam wording read by a fluent speaker.
- [ ] Prayer times compared with a printed timetable from a few masjids.
- [ ] Tested on real phones for a few days: alerts with the app closed, after a restart and overnight. Include a Xiaomi, Oppo, Vivo or Samsung phone, since these limit background apps most.
- [ ] App ID `com.ashhadu.app` is final. **It can never change after the first upload.**

## 2. Check the recordings

Listen to each one in the app (Settings, Alerts, "Adhan voice" and "Iqamah voice") and read the notes in [SOUNDS.md](SOUNDS.md). To replace one, add the new file to `android/app/src/main/res/raw/`, and an MP3 copy to `web/sounds/`, under a **new** name and change `lib/domain/alert_sounds.dart`: Android never changes the sound of an existing notification channel.

## 3. Create your signing key (once)

    keytool -genkey -v -keystore ~/ashhadu-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload

Choose a strong password. Then create `android/key.properties`:

    storeFile=/home/YOU/ashhadu-upload.jks
    storePassword=YOUR PASSWORD
    keyAlias=upload
    keyPassword=YOUR PASSWORD

**Back up the `.jks` file and the password in two safe places, and never put them on GitHub or in a chat.** Git already ignores both files.

## 4. Build the release

1. In `pubspec.yaml`, set `version: 1.0.0+1`. For every later upload, increase the number after `+`.
2. Run:

       flutter test
       flutter build appbundle --release

3. The file to upload is `build/app/outputs/bundle/release/app-release.aab`.

To check that it is signed with your key and not the debug key:

    keytool -printcert -jarfile build/app/outputs/bundle/release/app-release.aab

The owner must be the name you typed in step 3, not `CN=Android Debug`.

## 5. Developer account

Register at https://play.google.com/console. There is a one-time fee and an identity check. An organisation account needs a D-U-N-S number.

**Personal accounts created after 13 November 2023** must run a closed test before publishing: at least 12 testers, opted in for 14 days in a row. Someone who leaves and returns starts again, so invite 15 to 18.

## 6. Privacy policy

Google requires a link, even for an app that collects nothing. Fill in the name, email and date in `docs/PRIVACY_POLICY.md`, then use its web address. If the GitHub repository is public, the file's page there works.

## 7. Create the app in Play Console

- **Name, texts and pictures:** from `docs/STORE_LISTING.md` and `store/`.
- **Default language:** Malayalam. Type: App. Free. (A free app can never become paid.)
- **App access:** everything is available without login.
- **Ads:** no.
- **Content rating:** answer the questionnaire; there is nothing sensitive in the app.
- **Target audience:** choosing ages under 13 brings extra rules for children's apps. 13 and over is simpler.
- **Data safety:** no data collected, no data shared. Location is used only on the phone, which Google does not count as collecting. Look at this again if you ever add ads, analytics or anything online.
- **Exact alarms:** the app uses `SCHEDULE_EXACT_ALARM`, which the user allows. Do not change it to `USE_EXACT_ALARM`: Google limits that to alarm clock, timer and calendar apps.

## 8. Test, then publish

1. **Internal testing:** upload the `.aab`, add your own email, and install from the link Google gives you.
2. **Closed testing:** add your testers. New personal accounts wait the 14 days here. Ask testers to really use the app, since Google looks at that.
3. **Apply for production** on the dashboard. The answer usually takes up to 7 days.
4. **Production:** start with a staged rollout, for example 20%, and watch the crash reports before going to 100%.

## 9. Updates

- Each August, Google raises the Android version that updates must target. The app now targets Android 16 (API 36), which is the current minimum. Updating Flutter normally raises it.
- Run `flutter test` before each upload, and test alerts on a phone after changing them.

## iPhone, later

The code is ready for iOS, but it has never been built or tested there. You need a Mac with Xcode and an Apple developer account (yearly fee). Known limits: alerts are planned only some days ahead, "vibrate" is silent, the adhan and iqamah recordings are not included yet (the usual notification sound plays), and a notification sound can be at most 30 seconds.

## Sources

- [Target API level](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en)
- [Testing rules for new personal accounts](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en)
- [Store graphics](https://support.google.com/googleplay/android-developer/answer/9866151?hl=en)
- [Data safety](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en)
- [Exact alarm rules](https://support.google.com/googleplay/android-developer/answer/16558241)
