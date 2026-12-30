# Складуки 🦉 — вчимося читати по складах

> Open-source тренажер читання для дошкільнят (українська мова): власний код,
> дизайн і контент.

## Готові збірки
| Платформа | Файл |
| --- | --- |
| 🌐 Веб / PWA | <https://nothing12-glitch.github.io/Skladuku/> — «Встановити» з браузера |
| 🤖 Android | [`skladuku-v1.7.0.apk`](https://github.com/nothing12-glitch/Skladuku/releases/download/v1.7.0/skladuku-v1.7.0.apk) |
| 🛒 Play Store | [`skladuku-v1.7.0.aab`](https://github.com/nothing12-glitch/Skladuku/releases/download/v1.7.0/skladuku-v1.7.0.aab) — завантажити у Google Play Console |
| 🍎 iOS | [`skladuku-v1.7.0-unsigned.ipa`](https://github.com/nothing12-glitch/Skladuku/releases/download/v1.7.0/skladuku-v1.7.0-unsigned.ipa) — підписати й поставити через AltServer / Xcode |

Усі файли та нотатки — на старінці
[Release v1.7.0](https://github.com/nothing12-glitch/Skladuku/releases/tag/v1.7.0).

## Можливості
- 🧩 Таблиця складів: 21 приголосна × 6 голосних = 126 складів, озвучка кожного
- 🔤 М'які склади (дя, тю, ся…) та склади з апострофом (м'я, п'є…) — окремі вкладки
- ▶️ Тап на приголосну — автоматичне прослуховування всього рядка
- 📖 59 слів з емодзі, 3 рівні складності, нагороди ⭐
- 🗺️ Мапа пригод: 6 локацій × 4 рівні (таблиця, слова, «Збери слово», Меморі)
- 📚 Бібліотека з дев'яти світів: казки, нічні казки з голосами персонажів,
  словник, загадки, скоромовки, свята, прописи з перевіркою якості, караоке, голоси
- 🔢 Азбука (33 літери) і Лічба (11 цифр) з віршиками
- 🔊 Вбудований український нейроголос (626 записаних фраз) — однаково звучить на
  web, Android, iOS, Windows і Linux, плюс системний TTS як резерв
- 🔥 Щоденна серія з бонусом до зірок, 36 відзнак
- 👨‍👩‍👧 Статистика для батьків: прогрес по розділах і локаціях, що варто повторити,
  повне скидання
- 🔒 Налаштування та батьківська панель за «батьківським замком»
- ✈️ Офлайн, без реклами, без збору даних, без акаунтів

## Швидкий старт (Flutter ≥ 3.27)
```bash
git clone https://github.com/nothing12-glitch/Skladuku.git
cd Skladuku
flutter pub get
flutter run            # android/ і web/ у репозиторії; ios/ згенеруйте за потреби
```
Якщо потрібні файли платформ:
```bash
flutter create --platforms=android --org com.nothing12glitch --project-name skladuku .
flutter create --platforms=ios --org com.nothing12glitch --project-name skladuku .
```
Для Android-TTS резерву в `android/app/src/main/AndroidManifest.xml` вже додано
`<queries><intent><action android:name="android.intent.action.TTS_SERVICE"/></intent></queries>`.
Український голос у системі (Google Speech Services) покращує якість резервної озвучки;
вбудований нейроголос працює без нього.

## Іконки
Єдине джерело — `fastlane/metadata/android/uk/images/icon.jpg`. З нього
`tool/gen_icons.py` робить PWA-іконки, favicon, Android launcher/adaptive іконки та
iOS AppIcon:
```bash
pip install pillow
python3 tool/gen_icons.py all      # web + android (+ ios, якщо згенеровано)
```
У CI це роблять workflow **Bundle App & PWA Icons** (у репозиторій) і збірки iOS.

## Збірка і реліз
| Що | Як |
| --- | --- |
| Сайт (GitHub Pages) | пуш у `main` → workflow **GitHub Pages** |
| APK/AAB у PR-гілці | пуш у `main` → **Android APK** (артефакти) |
| IPA для sideload | вручну → **iOS IPA** |
| Реліз з файлами | тег `vX.Y.Z` → **Release Apps** (APK + AAB + unsigned IPA + нотатки) |

Версію змінюють у трьох місцях за раз — `pubspec.yaml`, `lib/version.dart`,
`CHANGELOG.md`; workflow **Verify** падає, якщо вони різняться.

```bash
# приклад: реліз 1.7.0
git tag v1.7.0 && git push origin v1.7.0   # створить Release і прикріпить додатки
```
Якщо тег уже існує, а треба перевипустити файли (наприклад, після правки
`release.yml`), запустіть **Release Apps** через `workflow_dispatch` з полем `tag`
— він збере код із тега, а логіку візьме з `main`:
```bash
gh workflow run release.yml --ref main -f tag=v1.7.0
```
Новий текст у `lib/` потребує оновленого вбудованого голосу: запустіть
**Bundle Ukrainian Voice** — він перегенерує `assets/voice` і зробить коміт.

## Roadmap
- [x] М'які склади та апостроф (м'я, б'ю, п'є)
- [x] Гра «Збери слово зі складів»
- [x] Власні записані аудіо замість TTS
- [x] Досягнення та статистика для батьків
- [ ] Режим «читання вголос диктором» із записом голосу дитини
- [ ] Памятні набори: власні слова від батьків
- [ ] Порти: F-Droid, App Store (потрібна підписана збірка iOS)

## Ліцензія
MIT
