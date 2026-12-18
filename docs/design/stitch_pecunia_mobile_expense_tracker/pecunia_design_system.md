---
name: "Pecunia — Warm Terracotta"
description: "Тёплый, человечный и точный дизайн-система для мобильного приложения учёта доходов и расходов Pecunia."
---

## Overview

Pecunia — мобильное приложение для ежедневного учёта личных и семейных финансов без визуального шума и тревожного «банковского» холода. Интерфейс строится вокруг тёплого пергаментного фона, насыщенного терракотового акцента и спокойного глубокого бирюзового цвета для доходов.

Стиль **Crisp Bento**: чёткие карточки с мягким скруглением (`16px`), тонкими контурными границами (`1px`) и прозрачной иерархией цифр. Основная цель — дать пользователю мгновенно считать текущий баланс, увидеть динамику за период и добавить расход в одно касание.

## Colors

Палитра построена вокруг тёплого терракотового основного цвета (`#9B2F00` / `#C2410C`), глубокого тила для позитивных финансовых потоков (`#006A63`) и светлой кремово-бумажной поверхности (`#FCF9F6`).

- **Primary (Терракота):** Главные действия, кнопка `+`, активные фильтры и акценты расходов.
- **Secondary (Глубокий тил):** Доходы, позитивные дельты, рост баланса и переводы.
- **Surface (Тёплый пергамент):** Неутомительный светлый фон для длительной работы со списками транзакций.

```yaml
colors:
  income: "#006A63"
  on-income: "#FFFFFF"
  income-container: "#D8F5F1"
  on-income-container: "#003733"
  expense: "#C2410C"
  on-expense: "#FFFFFF"
  expense-container: "#FFEDE8"
  on-expense-container: "#5D1800"
  warning: "#B45309"
  on-warning: "#FFFFFF"
  light:
    primary: "#9B2F00"
    on-primary: "#FFFFFF"
    primary-container: "#C2410C"
    on-primary-container: "#FFECE7"
    secondary: "#006A63"
    on-secondary: "#FFFFFF"
    secondary-container: "#99EFE5"
    on-secondary-container: "#004F49"
    tertiary: "#0051AF"
    on-tertiary: "#FFFFFF"
    tertiary-container: "#0069DE"
    on-tertiary-container: "#ECF0FF"
    error: "#BA1A1A"
    on-error: "#FFFFFF"
    error-container: "#FFDAD6"
    on-error-container: "#93000A"
    background: "#FCF9F6"
    on-background: "#1B1C1A"
    surface: "#FCF9F6"
    surface-dim: "#DCDAD7"
    surface-bright: "#FCF9F6"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#F6F3F0"
    surface-container: "#F0EDEA"
    surface-container-high: "#EAE8E5"
    surface-container-highest: "#E5E2DF"
    on-surface: "#1B1C1A"
    surface-variant: "#FFDBD0"
    on-surface-variant: "#59413A"
    outline: "#8D7168"
    outline-variant: "#E6DDD8"
    inverse-surface: "#31302F"
    inverse-on-surface: "#F3F0ED"
    inverse-primary: "#FFB59D"
  dark:
    primary: "#FFB59D"
    on-primary: "#5D1800"
    primary-container: "#C2410C"
    on-primary-container: "#FFECE7"
    secondary: "#80D5CB"
    on-secondary: "#003733"
    secondary-container: "#007068"
    on-secondary-container: "#9AF0E5"
    tertiary: "#ADC6FF"
    on-tertiary: "#002E69"
    tertiary-container: "#0069DE"
    on-tertiary-container: "#ECF0FF"
    error: "#FFB4AB"
    on-error: "#690005"
    error-container: "#93000A"
    on-error-container: "#FFDAD6"
    background: "#131312"
    on-background: "#E5E2DF"
    surface: "#131312"
    surface-dim: "#131312"
    surface-bright: "#393937"
    surface-container-lowest: "#0E0E0D"
    surface-container-low: "#1B1C1A"
    surface-container: "#20201E"
    surface-container-high: "#2A2A28"
    surface-container-highest: "#353533"
    on-surface: "#E5E2DF"
    surface-variant: "#59413A"
    on-surface-variant: "#E1BFB5"
    outline: "#A88A81"
    outline-variant: "#412B24"
    inverse-surface: "#E5E2DF"
    inverse-on-surface: "#31302F"
    inverse-primary: "#AC3400"
```

## Typography

Шрифтовая пара сочетает геометричный **Onest** для заголовков и крупных сумм баланса, нейтральный **Inter** для списков транзакций и интерфейсных подписей, а также **IBM Plex Mono** для табличных чисел и точных финансовых значений. Все три гарнитуры имеют полную поддержку кириллицы и подключаются через Google Fonts.

Для всех денежных сумм, процентов и дат обязательно используется `tabular-nums`, чтобы столбцы цифр не смещались.

```yaml
typography:
  display-lg:
    fontFamily: "Onest"
    fontSize: 40px
    fontWeight: 700
    lineHeight: 46px
    letterSpacing: -0.75px
  display-lg-mobile:
    fontFamily: "Onest"
    fontSize: 32px
    fontWeight: 700
    lineHeight: 38px
    letterSpacing: -0.5px
  headline-lg:
    fontFamily: "Onest"
    fontSize: 28px
    fontWeight: 600
    lineHeight: 34px
    letterSpacing: -0.25px
  headline-md:
    fontFamily: "Onest"
    fontSize: 22px
    fontWeight: 600
    lineHeight: 28px
    letterSpacing: -0.15px
  title-lg:
    fontFamily: "Onest"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: 0px
  title-md:
    fontFamily: "Inter"
    fontSize: 15px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0px
  body-lg:
    fontFamily: "Inter"
    fontSize: 15px
    fontWeight: 400
    lineHeight: 22px
    letterSpacing: 0px
  body-md:
    fontFamily: "Inter"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
    letterSpacing: 0px
  body-sm:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 16px
    letterSpacing: 0.1px
  label-lg:
    fontFamily: "Inter"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 18px
    letterSpacing: 0px
  label-md:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0.1px
  label-sm:
    fontFamily: "Inter"
    fontSize: 11px
    fontWeight: 500
    lineHeight: 14px
    letterSpacing: 0.2px
  mono-md:
    fontFamily: "IBM Plex Mono"
    fontSize: 14px
    fontWeight: 500
    lineHeight: 18px
    letterSpacing: 0px
```

## Layout & Spacing

Макет строится по **Fluid Grid** модели для мобильного экрана (`390px`) с боковыми отступами `16px` (`page-margin`) и шагом сетки `4px` / `8px`. Карточки имеют внутренний отступ `16px`–`20px`, а группы транзакций отделяются друг от друга вертикальным ритмом `16px`–`20px`. Нижняя плавающая панель навигации (`HomeBottomOverlay`) закреплена внизу с достаточным нижним отступом у списка (`pb-28`), чтобы последние транзакции не перекрывались панелью.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 12px
  gutter-lg: 16px
  gutter-xl: 20px
  section: 24px
  page-margin: 16px
```

## Elevation & Depth

Используется подход **Crisp Bento**:
- Основные карточки (карточка баланса `TotalHeader`, группы транзакций) лежат на чистом белом фоне (`surface-container-lowest`) с тонкой контурной рамкой `1px` (`outline-variant`) и мягкой тенью.
- Вторичные элементы (подсказка `HomeTipBanner`, неактивные фильтры) используют тональный слой `surface-container-low`.
- Нижняя плавающая pill-панель навигации (`HomeBottomOverlay`) использует полупрозрачный фон с размытием (`backdrop-blur-md`) и деликатную тень, отделяющую её от прокручиваемого списка.

## Shapes

Чёткая и дружелюбная геометрия: карточки имеют скругление `16px` (`lg`), строки и иконки категорий — `12px` (`md`), фильтры периода и плавающая нижняя панель — полную капсулу (`full`).

```yaml
rounded:
  sm: 6px
  DEFAULT: 10px
  md: 12px
  lg: 16px
  xl: 20px
  full: 9999px
```

## Motion & Micro-interaction

Анимации быстрые, упругие и не задерживают ввод транзакций. Переключение фильтров и тапов срабатывает за `120ms`, появление листов и диалогов — за `240ms` с мягким замедлением.

```yaml
motion:
  state-change:
    duration: 120ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 240ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 160ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

- **Тон:** Спокойный, дружелюбный и конкретный, на русском языке. Без канцелярита и навязчивых восклицаний.
- **Регистр:** Sentence case (с заглавной буквы только первое слово) для заголовков, кнопок и фильтров (`Этот месяц`, `Прошлый месяц`, `Добавить расход`).
- **Терминология:** Единые термины: *Кошелёк*, *Доход*, *Расход*, *Перевод*, *Категория*, *Бюджет*.
- **Числа и даты:** Разделение разрядов пробелом (`148 520 ₽`), знак `−` для расходов (`−1 840 ₽`), `+` для доходов (`+45 000 ₽`). Даты в заголовках дней: `Сегодня, 14 дек`, `Вчера, 13 дек`.

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Chip** → `@components/chip.html` — `chip-action`, `chip-input`, `chip-with-icon`
- **List** → `@components/list.html` — `list-single`, `list-two-line`, `list-leading-icon`, `list-trailing-action`, `list-interactive`, `list-interactive-2`
