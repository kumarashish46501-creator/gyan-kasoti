# જ્ઞાન કસોટી — ગુજરાતી GK ક્વિઝ ગેમ (Flutter)

એક રંગીન, આકર્ષક અને મજેદાર **ગુજરાતી જનરલ નોલેજ ક્વિઝ ગેમ** જે Android અને iOS બંને માટે **Flutter** માં બનાવવામાં આવી છે.

## ગેમની મુખ્ય વિશેષતાઓ

- **સંપૂર્ણ ગુજરાતી UI** અને રંગીન કેઝ્યુઅલ ડિઝાઇન (એનિમેટેડ બેકગ્રાઉન્ડ + બાઉન્સી બટન + કોન્ફેટી સેલિબ્રેશન).
- **15 રસપ્રદ વિષયો + મિક્સ ચેલેન્જ (220 ચકાસેલા ઓફલાઈન ગુજરાતી પ્રશ્નો — રિપીટ થયા વગર!)**:
  1. ગુજરાત દર્શન (30)
  2. ભારત અને વિશ્વ (30)
  3. વિજ્ઞાન - અંતરિક્ષ (30)
  4. રમત અને કલા (30)
  5. ગણિત અને તર્ક (30 + ♾️ Unlimited)
  6. ઇતિહાસ (7)
  7. કમ્પ્યુટર અને ટેક (7)
  8. ફિલ્મ - મનોરંજન (7)
  9. સંગીત (7)
  10. સાહિત્ય - પુસ્તકો (7)
  11. પ્રાણી - પ્રકૃતિ (7)
  12. ખોરાક - આરોગ્ય (7)
  13. પુરાણ - સંસ્કૃતિ (7)
  14. વાહનો અને શોધ (7)
  15. સામાન્ય જ્ઞાન (7)
- **સ્માર્ટ નોન-રિપીટિંગ સિસ્ટમ**: દરેક રાઉન્ડમાં પહેલા નવા (ન જોયેલા) પ્રશ્નો જ આવે છે અને વિકલ્પોનો ક્રમ (`અ/બ/ક/ડ`) પણ દર વખતે બદલાઈ જાય છે!
- **🌐 1 લાખ+ ઓનલાઈન લાઈવ પૂલ (5 Free Live APIs — API key વગર!)**:
  1. **Open Trivia Database API** (`opentdb.com` — 4,000+ verified trivia, session token = zero repeats)
  2. **The Trivia API v2** (`the-trivia-api.com` — thousands of curated trivia questions)
  3. **REST Countries Live API** (`restcountries.com` — 250+ countries capitals & regions)
  4. **Wikipedia Live API** (`gu.wikipedia.org` & `en.wikipedia.org` — લાખો અસલી આર્ટિકલમાંથી લાઈવ GK પ્રશ્નો!)
  5. **♾️ Unlimited Gujarati Math Generator** — અસંખ્ય ગણિતના સવાલો!
- **🌐 22 ભારતીય ભાષાઓનું Auto Translation** (`🌐 ભાષા બટન` દબાવીને ગુજરાતી, હિન્દી, મરાઠી, તમિલ, તેલુગુ, કન્નડ, મલયાલમ, બંગાળી, પંજાબી, ઓડિયા, અસમિયા, ઉર્દૂ, સંસ્કૃત, નેપાળી, કોંકણી, સિંધી, કાશ્મીરી, મૈથિલી, ડોગરી, મણિપુરી, બોડો, સંતાલી + English માં ઓનલાઈન/ઓફલાઈન અનુવાદ! Android માટે `INTERNET` permission ઉમેરી છે.)
- **♾️ ગણિત અનલિમિટેડ (ગુજરાતીમાં)**: **ગણિત અને તર્ક** માં 30 પ્રશ્નો પૂરા થયા પછી આપોઆપ નવા ગુજરાતી ગણિતના પ્રશ્નો જનરેટ થાય છે!
- **3 કઠિનતા સ્તર**: સરળ (25s), મધ્યમ (20s), કઠિન (12s) — સ્કોર મલ્ટિપ્લાયર સાથે.
- **3 લાઇફલાઇન (દરેક રાઉન્ડમાં 1 વાર)**:
  - `50 : 50` — 2 ખોટા વિકલ્પો દૂર કરે.
  - `+15 સેકન્ડ` — વધારાનો સમય આપે.
  - `સ્કિપ` — લાઇફ કે સ્ટ્રીક ગુમાવ્યા વિના આગળનો પ્રશ્ન.
- **3 લાઇફ (Hearts)**, **કોમ્બો સ્ટ્રીક બોનસ**, **સિક્કા (Coins)** અને **સમજૂતી (Explanation)**.
- **જવાબોની સમીક્ષા (Review Mode)** — રાઉન્ડ પૂરો થયા પછી બધા સાચા જવાબો અને સમજૂતી જુઓ.
- **કોઈ ત્રીજા પક્ષના (Third-party) પેકેજ વિના** — Flutter ના કોઈપણ 3.x વર્ઝન પર તરત ચાલે છે.

## પ્રોજેક્ટ ફાઇલ સ્ટ્રક્ચર

```
gujarati_quiz_game/
├── pubspec.yaml
├── analysis_options.yaml
├── lib/
│   ├── main.dart
│   ├── theme/app_theme.dart
│   ├── models/quiz_models.dart
│   ├── data/quiz_data.dart
│   ├── state/game_stats.dart
│   ├── widgets/
│   │   ├── animated_background.dart
│   │   ├── bouncy_button.dart
│   │   └── confetti_overlay.dart
│   └── screens/
│       ├── home_screen.dart
│       ├── quiz_screen.dart
│       └── result_screen.dart
├── test/widget_test.dart
└── android/app/src/main/
    ├── AndroidManifest.xml
    └── kotlin/com/gyankasoti/gujarati_quiz_game/MainActivity.kt
```

## Android અને iOS પર ચલાવવાની રીત

તમારા કમ્પ્યુટરમાં **Flutter SDK** અને **Android Studio** (અથવા VS Code) ઇન્સ્ટોલ કરો. પછી આ ફોલ્ડરમાં ટર્મિનલ ખોલીને નીચેના કમાન્ડ ચલાવો:

```powershell
# 1. તમારા Flutter વર્ઝન મુજબ બાકીની Android/iOS wrapper ફાઇલો જનરેટ કરો
#    (નોંધ: --overwrite વાપરશો નહીં, જેથી lib/ અને AndroidManifest.xml સુરક્ષિત રહે)
flutter create --org com.gyankasoti --platforms=android,ios .

# 2. પેકેજ ડાઉનલોડ કરો
flutter pub get

# 3. ટેસ્ટ અને એનાલિસિસ ચકાસો
flutter analyze
flutter test

# 4. ફોન અથવા ઇમ્યુલેટર પર રન કરો
flutter run

# 5. Android APK ફાઇલ બનાવો
flutter build apk --release
```

APK ફાઇલ અહીં મળશે:
`build\app\outputs\flutter-apk\app-release.apk`

## આગળ શું ઉમેરી શકાય?

- **કાયમી સ્કોર સેવ કરવા માટે**: `shared_preferences` પેકેજ ઉમેરી શકો છો (હાલના વર્ઝનમાં એપ ચાલુ હોય ત્યાં સુધીનો સ્કોર/સિક્કા સેવ રહે છે).
- **મ્યુઝિક અને સાઉન્ડ ઇફેક્ટ્સ**: `audioplayers` પેકેજથી સાચા/ખોટા જવાબના સાઉન્ડ ઉમેરી શકો છો.
- **નવા પ્રશ્નો ઉમેરવા માટે**: સીધા `lib/data/quiz_data.dart` માં `QuizQuestion(...)` ઉમેરી દો!
