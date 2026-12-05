# Play Store Release Checklist

This checklist is not a claim of Google Play compliance. The owner must verify
the current Play Console policies and exact build declarations at release time.

## Offline and privacy declarations

- [ ] Confirm no Internet permission in the exact release variant.
- [ ] Confirm no camera, microphone, location, contacts, or storage permission.
- [ ] Confirm data-safety answers match the exact release artifact.
- [ ] Confirm cloud backup/device-transfer exclusions on target Android versions.
- [ ] Confirm uninstall and app-data deletion behavior.

## Child-directed status

- [ ] Complete the current target-audience and child-directed declaration.
- [ ] Confirm the app contains no ads, analytics, tracking, or external purchase.
- [ ] Confirm no prohibited child-directed data collection.
- [ ] Confirm content rating with current IARC questions.
- [ ] Confirm age-appropriate language and real media licenses.
- [ ] Confirm no achievement, score, ranking, failure, or pressure mechanic.

## Media and release

- [ ] Supply licensed photographs and the father's voice recordings.
- [ ] Run the asset encryption tool outside source control.
- [ ] Keep signing keys outside source control.
- [ ] Review the release APK/AAB permissions and asset contents.
- [ ] Test on small and large phones, system font scaling, Android versions,
  low memory, lifecycle interruption, and offline startup.
- [ ] Prepare Vietnamese and English store copy.
- [ ] Prepare store screenshots and app icon.

## Submission limitation

The current repository is placeholder-only and has no real-device or Play
Console policy verification. Do not publish or claim compliance until these
items are completed.

## Public policy review completed

The repository owner reviewed Google's public Play policy pages for Families,
Data safety, and general spam/UGC requirements. These reviews establish
release questions but do not constitute Play Console compliance:

- Google Play Families Policies:
  https://support.google.com/googleplay/android-developer/answer/9893335
- Provide information for Google Play's Data safety section:
  https://support.google.com/googleplay/android-developer/answer/10787469

Before submission, complete the exact Play Console target-audience, child-
directed, Data safety, IARC, privacy-policy, and content declarations.
