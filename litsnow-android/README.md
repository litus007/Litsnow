# Litsnow Android (personal)

Closca Android mínima (`cat.litsnow.web`) que carrega el client web de Litsnow a
pantalla completa dins d'un `WebView`. És per a ús personal: no es publica a cap
botiga i no inclou cap dependència d'AndroidX ni Gradle. L'APK fa uns 38 KB.

## Què fa

- Carrega l'origen configurat i recorda l'adreça entre arrencaments.
- **Primer arrencament**: demana la URL del servidor; si cancel·les, es tanca.
- **Canviar la URL després**: prem enrere quan la web ja no pot retrocedir més i
  surt el diàleg «Servidor» (amb un botó **Surt**). No cal reinstal·lar res.
- Accepta `http://` i `https://`; si no poses esquema s'hi afegeix `https://`, i
  només es desa l'origen (sense camí).
- Avisa amb un toast si el servidor no respon (el pla gratuït de Render s'adorm).
- Pantalla sempre encesa, pantalla completa immersiva, micròfon per a la veu i
  enllaços externs oberts al navegador del telèfon.

## Compilar

Cal un JDK 17 i l'Android SDK amb `build-tools;34.0.0` i `platforms;android-34`:

```cmd
set "JAVA_HOME=C:\ruta\al\jdk-17"
set "ANDROID_SDK_ROOT=C:\ruta\a\android-sdk"
build.cmd
```

Si no hi són, l'script fa servir `.work\android-tools\jdk-17.0.21.1+2` i
`.work\android-tools\sdk` (la toolchain local del projecte). El resultat és
`Litsnow-web.apk`, signat amb `litsnow-debug.keystore` (es genera si no existeix;
clau `android`). Conserva aquest keystore: si canvia, Android tracta l'APK com una
app diferent i cal desinstal·lar l'anterior abans d'instal·lar-la.

## Instal·lar al mòbil

Amb cable i depuració USB:

```cmd
platform-tools\adb.exe install -r Litsnow-web.apk
```

Sense cable: copia `Litsnow-web.apk` al telèfon (Drive, correu, USB), obre'l des
del gestor de fitxers i permet «Instal·la aplicacions desconegudes» per a aquesta
aplicació.

## Canviar la URL del servidor

1. Obre Litsnow; al primer arrencament surt el diàleg «Servidor».
2. Escriu l'origen, per exemple `https://litsnow-web.onrender.com` (o
   `http://192.168.1.50:3210` per a un servidor de la teva xarxa).
3. **Desa**: la pàgina es recarrega a l'instant.

Més endavant: prem **enrere** fins que la web ja no retrocedeixi (o al primer
arrencament), i torna a sortir el diàleg per editar-la.

## Limitacions conegudes

- L'entrada del joc és de teclat, ratolí i comandament; en un telèfon no hi ha
  controls tàctils, així que veuràs la sessió però no podràs jugar-hi sense
  afegir-hi una capa de botons virtuals.
- `usesCleartextTraffic` està activat per poder apuntar a servidors `http://`
  propis; en producció fes servir HTTPS.
- La icona i el nom surten de `res/mipmap-*/` i `res/values/strings.xml`.
