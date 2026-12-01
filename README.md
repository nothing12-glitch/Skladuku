# Складики 🦉 — вчимося читати по складах

Open-source тренажер читання для дошкільнят (українська мова).
Оригінальна реалізація ідеї «читання по складах»: власний код, дизайн і контент.

## Можливості
- 🧩 Таблиця складів: 21 приголосна × 6 голосних = 126 складів, озвучка кожного
- ▶️ Тап на приголосну — автоматичне прослуховування всього рядка
- 📖 43 слова з емодзі, 3 рівні складності, нагороди ⭐
- 🔊 Озвучка через системний TTS (uk-UA), регульована швидкість
- 🔠 Великі/малі літери, світла/темна тема
- 🔒 Налаштування за «батьківським замком»
- ✈️ Офлайн, без реклами, без збору даних

## Швидкий старт (Flutter ≥ 3.27)
```bash
git clone https://github.com/USERNAME/syllables_ua.git
cd syllables_ua
flutter create --platforms=android,ios,web .
flutter pub get
flutter run
```

### Android: доступ до TTS
У `android/app/src/main/AndroidManifest.xml` перед `</manifest>` додайте:
```xml
<queries>
  <intent><action android:name="android.intent.action.TTS_SERVICE"/></intent>
</queries>
```
На пристрої має бути встановлений український голос (Google Speech Services).

## Збірка
- APK локально: `flutter build apk --release`
- GitHub Actions автоматично збирає APK (вкладка Actions → артефакт)
- Демо: GitHub Pages (Settings → Pages → Source: GitHub Actions)

## Roadmap
- [ ] М'які склади та апостроф (м'я, б'ю, п'є)
- [ ] Гра «Збери слово зі складів»
- [ ] Власні записані аудіо замість TTS
- [ ] Наліпки/досягнення, статистика для батьків

## Ліцензія
MIT
