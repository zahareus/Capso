# Capso — кастомна збірка (Victor)

Форк CleanShot-альтернативи **Capso** з власними правками.

- **Форк (наш):** https://github.com/zahareus/Capso
- **Upstream (оригінал):** https://github.com/lzhgus/Capso
- **Локальний клон:** `~/Claude Code/products/Capso`
- **Гілка кастомних змін:** `victor/custom-build`

## Як зібрати (без Xcode локально)

Збірка йде в хмарі через GitHub Actions (workflow `Build App`, файл `.github/workflows/build-app.yml`):

1. Push у гілку `victor/custom-build` **або** ручний запуск: GitHub → вкладка **Actions** → **Build App** → **Run workflow**.
2. Раннер `macos-15` ставить XcodeGen, генерує `.xcodeproj`, збирає **unsigned Release**.
3. Готовий застосунок — у **Artifacts** запуску, файл `Capso-custom.zip`.
4. Локально після розпакування зняти карантин (бо без підпису):
   ```bash
   xattr -dr com.apple.quarantine /Applications/Capso.app
   ```

## Зміни відносно upstream

### 1. Текстові анотації — стиль «Black on White» (CleanShot-like)
`Packages/AnnotationKit/.../Objects/TextObject.swift`
- Новий case `whiteLabel` у `TextStyle` (label «Black on White»).
- Чорний текст на **фіксованій білій** скругленій планці (radius 8), незалежно від обраного кольору обводки (`fixedBackgroundColor` / `fixedTextColor`).
- Зʼявляється в меню стилів автоматично (`TextStyle.allCases`), вибір памʼятається через `@AppStorage`.
- _Контекст:_ доповнює раніше додану систему з 7 стилів тексту (standard/rounded/outlined/mono/box/monoBox/roundedBox).

### 2. Меню-бар — пункт «Capture Area to Clipboard»
`App/Sources/MenuBar/MenuBarController.swift`
- Додано видимий пункт меню після «Capture Window», з показом хоткея (дефолт **⌥⇧7**).
- Дія й хоткей існували в коді, але не були показані в меню — тому були непомітні.

## Примітки
- Автокопіювання скріна в буфер «як є» вже існувало (налаштування `screenshotAutoCopy` + окремий хоткей `captureAreaToClipboard`). Код не змінювали — лише зробили дію видимою в меню (п.2).
- Збірка **без Apple-підпису** (у CI немає сертифіката). Для особистого використання ок; перший запуск — через зняття карантину (вище).
- Sparkle-автооновлення лишене як в upstream: офіційний апдейт може затерти кастомну збірку. За потреби вимкнути окремо.
