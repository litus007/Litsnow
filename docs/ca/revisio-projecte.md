# Revisió del projecte Lits now

Aquest document recull la revisió feta sobre la branca `main` (commit `f9f59c8`) i els
canvis aplicats en aquesta còpia de treball.

## 1. Què és i com està organitzat

Lits now és un client de GeForce NOW dividit en tres peces:

| Peça | Tecnologia | Responsabilitat |
| --- | --- | --- |
| `litsnow-qt/` | C++20 + Qt Quick (QML) | Interfície, finestres, focus, superposicions |
| `native/litsnow-core/` | Rust | Comptes, configuració, catàleg, sessions, actualitzacions |
| `native/litsnow-streamer/` | Rust | Transport NVST, descodificació, àudio, entrada, gravació |

La comunicació Qt ↔ nucli és un protocol JSON versionat (`docs/core-protocol.md`), i el
streamer s'incrusta al procés Qt per una ABI C versionada. El vídeo es queda a la GPU i
Qt dibuixa els menús a sobre, sense navegador incrustat.

Punts forts que val la pena mantenir:

- **Separació neta per responsabilitats.** La interfície no sap res de NVST i el nucli no
  sap res de QML.
- **Vocabulari de text centralitzat.** Tots els textos d'interfície passen per
  `locales/en.json` i `Localization`, i el CI comprova que cap `qsTr()` quedi sense clau.
- **Diagnòstics pensats per compartir.** Exportació anonimitzada, límits de mida i
  redacció abans d'exportar.
- **Documentació tècnica real.** `docs/` descriu el contracte de filferro del mando, els
  rerefons de vídeo i els criteris d'acceptació amb prou detall per reproduir-los.
- **Automatització de versions.** Nou fluxos de GitHub Actions cobreixen Windows, Linux,
  macOS, ARM64, Flatpak i Decky.

## 2. Punts febles observats

1. **Claus de localització opaques.** La majoria de claus de `qt.*` són
   `s_<hash>` (per exemple `qt.s_a1000035`) en lloc de noms descriptius. Dificulta les
   revisions, fa que un canvi de text a `en.json` obligui a tocar el hash i empeny els
   traductors a treballar a cegues. Recomanació: migrar progressivament a claus
   semàntiques (`qt.session.coopLocal`) quan es toqui cada bloc.
2. **Textos duplicats al catàleg.** Hi ha valors repetits amb claus diferents (per
   exemple «Favourites» o «Owned» apareixen en diversos contexts). `Localization` desempata
   el mapa text→clau, però dues cadenes idèntiques en contexts diferents no es poden
   traduir de manera independent (en català, «Preferits» i «Favorits» podrien divergir).
   Recomanació: una comprovació al CI que llisti els textos font duplicats.
3. **`scripts/check-translations.mjs` només validava la sintaxi JSON** dels fitxers que no
   són `en.json`. No comprovava que les traduccions conservessin els marcadors `%1` ni
   `{{count}}`, ni que no tinguessin claus desconegudes. Era el forat més fàcil
   d'explotar: un traductor pot trencar un text i ningú no se n'adona fins que algú obre
   aquella pantalla en aquell idioma. **Corregit en aquesta còpia** (vegeu la secció 3).
4. **Catàleg molt gran (4.185 cadenes).** Cap traductor individual el pot mantenir;
   depèn de Crowdin. Convé publicar a la documentació quina part de la interfície queda
   coberta per cada idioma en lloc de fer-ho servir com a assumpte intern.
5. **134 marques `TODO`/`FIXME`/`HACK`** repartides entre `litsnow-qt/src`, `litsnow-qt/qml`
   i `native`. No hi ha cap política escrita sobre quines s'accepten; un fitxer
   `docs/known-issues.md` estalviaria revisions.
6. **Missatge d'estat de plataforma dispers.** El README explica que Qt és experimental,
   però la informació útil (què funciona a Windows, Linux, macOS, quin rerefons de vídeo,
   quin transport) viu repartida entre `litsnow-qt/README.md`, `docs/qt-acceptance.md` i
   els fluxos de CI. Una taula única per plataforma reduiria molt el suport.
7. **No hi ha objectiu Android en aquest repositori.** El client Android es distribueix
   per Google Play com a projecte separat. Això vol dir que «compilar per Android» no és
   una ordre d'aquest repositori (vegeu `compilacio-windows-i-android.md`).

## 3. Canvis aplicats en aquesta còpia

- **Nou idioma: català (`locales/ca.json`)**, amb les 4.185 cadenes de `en.json`
  traduïdes (100 %). L'única clau amb valor buit és `desktopRenewControls.label`, que ja
  és buida a `en.json`; `Localization::translate` fa la reserva a l'anglès per clau, així
  que la interfície no queda mai sense text.
  - No cal tocar codi perquè aparegui al selector: `litsnow-qt/cmake/Resources.cmake`
    inclou `locales/*.json` al recurs `/locales` i `Localization` descobreix els idiomes
    llegint aquest directori.
  - `crowdin.yml` ja apunta a `/locales/%two_letters_code%.json`, així que Crowdin
    recollirà el fitxer sense canvis de configuració.
  - Els marcadors `%1`, `%2` i `{{valor}}` s'han conservat; els valida
    `scripts/check-translations.mjs` i, durant la traducció, un validador local a
    `.work/` que reconstrueix el fitxer des de lots TSV (no forma part del projecte).
- **Comprovació de claus i marcadors per a tots els idiomes al CI.**
  `scripts/check-translations.mjs` (que el flux `qt-checks.yml` ja executava amb
  `npm run locales:check`) ara, per a cada `locales/*.json`:
  - reporta com a avís, no com a error, les claus que no existeixen a `en.json` (claus
    òrfenes), perquè no trenquen res en execució;
  - falla si els marcadors `%1`, `%L1` o `{{nom}}` d'una traducció no coincideixen
    exactament amb els del text anglès, que és l'error que sí que trenca la interfície;
  - manté la validació de JSON i la de textos `qsTr()`/`I18n.text()` de QML.
  El pas del flux s'ha dividit en «Validate localization keys, placeholders, and QML
  sources» i «Test the localization checks», i les proves de
  `scripts/check-translations.test.mjs` cobreixen els dos casos nous.
- **Dos problemes reals que la comprovació ha destapat**:
  - 891 claus òrfenes `qt.s_onboarding_*` (81 a cadascun dels 11 idiomes ja existents),
    restes d'una versió anterior de la introducció. Es reporten com a avís; eliminar-les
    correspon a la sincronització de Crowdin.
  - `settings.input.mouseAcceleratorHint` de `tr.json` escrivia `%1` i `%150` en lloc de
    `1 %` i `150 %`, cosa que Qt hauria intentat substituir com a marcadors. S'ha
    corregit.
- **Documentació en català**: aquesta revisió, la guia de compilació i l'anàlisi del mando
  virtual.

## 4. Recomanacions prioritzades

| Prioritat | Recomanació | Cost |
| --- | --- | --- |
| Fet | Validar claus i marcadors de tots els fitxers de `locales/` al CI | Baix |
| Alta | Detectar textos font duplicats a `en.json` | Baix |
| Mitjana | Taula única d'estat per plataforma | Baix |
| Mitjana | Migrar `qt.s_<hash>` a claus semàntiques per pantalla | Mitjà |
| Baixa | Fitxer `docs/known-issues.md` amb els `TODO` acceptats | Baix |
| Baixa | Unificar la redacció de noms de producte («GeForce NOW», «NVIDIA») | Baix |

## 5. Què no s'ha pogut verificar

Aquesta revisió és estàtica: s'ha llegit el codi, la documentació i el catàleg de text,
però **no s'ha compilat ni executat l'aplicació** en aquest entorn (falten Qt 6.8, CMake,
Cargo i un compilador de C++). Per tant:

- El fitxer `locales/ca.json` està validat com a JSON i contra `en.json` (claus i
  marcadors), però no s'ha vist la interfície amb el català actiu.
- Les proves de `litsnow-qt/tests/tst_localization.cpp` no s'han executat.
