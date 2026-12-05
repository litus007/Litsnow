# Compilar Lits now per a Windows i Android

## 1. Per a Windows (aplicació d'escriptori Qt)

### Requisits

- Windows 10/11 x64 o ARM64.
- Qt 6.8 o superior amb els mòduls **Quick**, **QuickControls2**, **Gui**, **Network**,
  **Multimedia**, **Test**, **ShaderTools** i **Svg** (si la instal·lació el porta a part).
- CMake 3.24 o superior i un compilador de C++20 (MSVC 2022 o clang-cl).
- SDL3 amb el seu paquet de CMake: `CMakeLists.txt` fa `find_package(SDL3 REQUIRED CONFIG)`
  i el repositori no en porta cap còpia (el CI el compila amb `.github/actions/sdl3`).
- Cargo i Rust estable (per al nucli i el streamer).
- Un compte de GeForce NOW només és necessari per provar l'inici de sessió i el joc.

### Ordre de compilació

```shell
git clone --branch main https://github.com/litus007/Litsnow.git
cd Litsnow

cmake -S litsnow-qt -B build/litsnow-qt -DCMAKE_BUILD_TYPE=Release
cmake --build build/litsnow-qt --config Release

ctest --test-dir build/litsnow-qt --output-on-failure
```

Per generar el paquet instal·lable:

```shell
cmake --build build/litsnow-qt --config Release --target package
```

L'empaquetador desplega amb `windeployqt` i inclou el reproductor natiu al costat de
`bin/Litsnow.exe`. A Windows, `--target package` genera un **ZIP**: `Packaging.cmake` fixa
`CPACK_GENERATOR` a `ZIP` i no inclou cap generador d'instal·ladors. El `-setup.exe` que
publiquen les versions oficials el construeix el CI a partir d'aquest ZIP (pas «Build
setup.exe» de `qt-build.yml` i `qt-release-candidate.yml`), no pas la comanda local.

### Alternativa recomanada: CI

El repositori ja té els fluxos necessaris i signa les versions:

- `.github/workflows/qt-build.yml` — compilació per plataforma.
- `.github/workflows/qt-ci.yml` — compilació i proves a la branca `dev`.
- `.github/workflows/qt-release-candidate.yml` — paquets signats de Windows, Linux i
  macOS en x64 i ARM64.

Per obtenir un binari sense muntar l'entorn local: fes una fork, activa Actions i
descarrega els artefactes d'una execució correcta de `qt-ci` sobre `dev`.

### Estat en aquest entorn

**No s'ha generat cap binari de Windows.** L'ordinador on s'ha fet aquesta revisió no té
`cmake`, `cargo`, `rustc`, `ninja`, un compilador de C++ ni cap instal·lació de Qt, i
instal·lar-los requereix diversos GB i permisos d'administrador. Els passos de dalt són
els que documenten `litsnow-qt/README.md` i `litsnow-qt/CMakeLists.txt`, i no s'han
executat.

## 2. Per a Android

### El client Android no és en aquest repositori

L'aplicació Android és un projecte a part, amb la seva pròpia distribució. En aquest repositori no hi ha
cap directori `android/`, cap `AndroidManifest.xml` ni cap objectiu CMake per a Android:

```shell
find . -maxdepth 3 -iname "*android*"   # no retorna res propi de l'aplicació
```

Per tant, **no existeix una ordre «compila per Android» en aquest codi**. Hi ha tres
camins possibles, amb costos molt diferents:

| Opció | Què implica | Cost |
| --- | --- | --- |
| A. Fer servir el client Android existent | Descarregar-lo de Google Play o del seu repositori | Cap |
| B. Portar `litsnow-qt` a Android | Qt per a Android, SDL3, descodificació MediaCodec (`docs/droiddeck-hardware-decoding.md`), entrada tàctil i mando, empaquetatge AAB | Alt: setmanes de feina i una API de plataforma nova al streamer |
| C. App Android com a comandament del PC | Vegeu `mando-virtual.md` | Mitjà, i no requereix portar el client |

Si l'objectiu és «jugar a GeForce NOW des del mòbil», l'opció A ja ho resol. Si l'objectiu
és «fer servir el mòbil com a mando del PC», l'opció C és la que té més sentit i molt
menys risc.

### Si algun dia es fa el port (resum del que caldria)

1. Afegir a `litsnow-qt/CMakeLists.txt` la configuració de Qt per a Android
   (`QT_ANDROID_PACKAGE_SOURCE_DIR`, `QT_ANDROID_ABIS`).
2. Compilar el nucli de Rust i el streamer per a les ABI d'Android
   (`aarch64-linux-android`, `armv7-linux-androideabi`, `x86_64-linux-android`) i
   enllaçar-los com a biblioteques estàtiques o `.so`.
3. Implementar el descodificador MediaCodec i la sortida d'àudio a `native/litsnow-streamer`.
4. Substituir la captura de teclat i ratolí per entrada tàctil i per mando Bluetooth.
5. Generar un `.aab` signat i provar-lo amb el flux d'acceptació de `docs/qt-acceptance.md`.

Cap d'aquests passos s'ha intentat aquí: no hi ha JDK, ni Android SDK, ni NDK a la
màquina, i el repositori no conté el projecte Android.
