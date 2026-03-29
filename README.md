# 🚗 АвтоУчет (Kotlin + Room)

Полностью готовое Android-приложение на **Kotlin** для учета автомобилей и технического обслуживания в стиле приложений типа Drivvo/Fuelio.

## Что умеет приложение

- Список автомобилей на главном экране (`RecyclerView + CardView`)
- Добавление автомобиля (марка, модель, год, пробег)
- Экран деталей автомобиля:
  - информация об авто
  - список ТО
  - общая сумма расходов
- Добавление ТО:
  - тип ТО через `Spinner`
  - пробег
  - дата через `DatePicker`
  - стоимость
- Локальная БД через **Room** (`Car` ↔ `Maintenance`, связь 1:N)

## Стек технологий

- Kotlin
- AndroidX + Material Design 3
- Room (SQLite)
- RecyclerView, CardView
- Coroutines (`lifecycleScope`)

## Структура проекта

```text
CarCare/
  settings.gradle
  build.gradle
  gradle.properties
  app/
    build.gradle
    proguard-rules.pro
    src/main/
      AndroidManifest.xml
      java/com/example/carcare/
        MainActivity.kt
        data/
          Car.kt
          Maintenance.kt
          CarDao.kt
          MaintenanceDao.kt
          AppDatabase.kt
        ui/
          HomeActivity.kt
          AddCarActivity.kt
          CarDetailActivity.kt
          AddMaintenanceActivity.kt
          adapters/
            CarAdapter.kt
            MaintenanceAdapter.kt
        utils/
          Extensions.kt
      res/
        layout/
        drawable/
        values/
        anim/
```

## Инструкция по запуску

1. Скачайте проект.
2. Откройте Android Studio → **File → Open** → выберите папку проекта.
3. Дождитесь Gradle Sync.
4. Выполните **Build → Make Project**.
5. Запустите на эмуляторе или реальном устройстве (**Run app**).

## Зависимости

Основные зависимости находятся в `app/build.gradle`:

- `com.google.android.material:material`
- `androidx.recyclerview:recyclerview`
- `androidx.cardview:cardview`
- `androidx.room:room-runtime`
- `androidx.room:room-ktx`
- `androidx.room:room-compiler` (kapt)

## Возможные проблемы и решения

- **Gradle sync failed**:
  - проверьте интернет-соединение
  - нажмите *File → Sync Project with Gradle Files*
- **SDK not found**:
  - установите Android SDK Platform 34 в SDK Manager
- **Kotlin/Gradle version mismatch**:
  - используйте Android Studio Giraffe+ / Hedgehog+
  - пересинхронизируйте проект

## Примечание

Все тексты интерфейса в приложении сделаны на русском языке.
