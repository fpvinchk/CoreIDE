# r5-24 — Android Gradle release config

## Scope
- `android/app/build.gradle.kts`
- `android/gradle.properties` (reviewed, no changes)

## Changes (`android/app/build.gradle.kts`)
1. **buildTypes.release**
   - `isMinifyEnabled = true`
   - `isShrinkResources = true`
   - `proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")` (default + project rules)
2. **signingConfigs / signing**
   - No dedicated release keystore in repo (no secrets/passwords stored).
   - `release.signingConfig = signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")` — signs with debug key **only when** no separate `release` signingConfig exists (MVP).
   - Comment documents PROD path: add a real `release` signingConfig sourced from env/CI secrets (`KEYSTORE_PATH`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`); never commit keystore/secrets.
3. **Versioning (single source of truth)**
   - `versionCode = 1`, `versionName = "0.1.0"` (semver, MVP) — defined in `defaultConfig` as the single source of truth; comment notes monotonic bump per release.
4. **SDK levels (verified)**
   - `minSdk = 26` (>=26, OK), `targetSdk = 34`, `compileSdk = 34` — reasonable/stable for MVP.

## ProGuard
- `android/app/proguard-rules.pro` already exists (project-specific keep rules placeholder); referenced by release.

## Safety / constraints
- No secrets, passwords, or keystore material added.
- `gradle.properties` unchanged (no secrets).
- Kotlin DSL syntax preserved; brace balance 16/16.
- No git commit made.