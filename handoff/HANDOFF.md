# HANDOFF – TipTop (טיפ־טופ) – לומדה לגיל הרך

עודכן: שבת 28/11/2026, 20:35 | נחתם: Claude Sonnet 5.5

## 1. הפרויקט
אפליקציה בעברית לגילאי חצי שנה ומעלה ללמידה בלחיצה וראייה: חיות עם צלילים אמיתיים, צורות, צבעים. טאבלט קודם, טלפון שני, מראה איכותי ומצויר (2D). פרויקט Claude: "לומדה לגיל הרך". שם עבודה: טיפ־טופ.

## 2. סטטוס נוכחי (נדחף ל-GitHub, commit dcf162a)
- מאגר: https://github.com/mailroni-cell/Baby3D.git, ענף main. תיקייה: `C:\Projects\Baby3D`.
- Godot 4.7.2 (Mobile, GDScript): `C:\Projects\TOOLS\GODOT\Godot_v4.7.2-stable_win64.exe`.
- סצנה ראשית `scenes/Menu.tscn` + `scripts/Menu.gd`: שלוש אריחים גדולים (חיות / צורות / צבעים).
- `scripts/ArtShowcase.gd`: מסך אריחים (mode "images" או "colors"), קפיצה אלסטית בלחיצה, צליל, כפתור חזרה ורוד (`back_pressed`).
- `scripts/AudioManager.gd`: טוען mp3/wav/ogg מ-`assets/audio`, מפתח = שם קובץ באותיות קטנות.
- חיות (12): cat, cow, pig, dog, horse, duck, sheep, frog, chick, lion, elephant, rabbit ב-`assets/art/*.png` (שקופות).
- צורות (5): heart, square, circle, triangle, star ב-`assets/shapes`.
- צבעים (8): כדורים מבריקים מצוירים בקוד.
- צלילים קיימים: cow, horse, cat, dog, duck, pig, sheep, frog, chick, car_horn.
- קבצים ישנים לא בשימוש: MainScene.tscn, ModelShowcase.gd, Touchable3D.gd, ArtShowcase.tscn, DESIGN_BRIEF.md (מיושן), `New Text Document.txt` (ריק, למחוק).

## 3. מה מחכה לבדיקה
- 3 הודעות במסך Debugger של Godot לא נבדקו.
- בדיקה על טאבלט/טלפון אמיתי עדיין לא בוצעה.

## 4. מה חסר (משימות הבאות לפי סדר)
1. צלילי CC0 לאריה, פיל, ארנב (אין ב-BigSoundBank; לנסות OpenGameArt / Freesound CC0). אופציונלי: צלילים לצורות ולצבעים.
2. עדכון `assets/audio/credits.json` עם pig (BigSoundBank 1658), sheep (2343), frog (0819), chick (0431).
3. רמות קושי, שער הורים, אולי משחקי התאמה ומוזיקת רקע.
4. יצוא APK מקומי (Android Studio / build.ps1). GitHub Actions רק להעלאה ל-Play ב-workflow_dispatch.
5. להמליץ למשתמש להחליף את מפתח ה-API של Gemini שהודבק בעבר בצ'אט (לא לחזור עליו).

## 5. מה עצור
כלום. אין חסימות פתוחות.

## 6. שיטת עבודה שעובדת (לקח טכני)
- אין shell על המחשב: כותבים קבצים לתיקיות המחוברות עם `device_commit_files`, מפעילים `.cmd` בלחיצה כפולה ב-Explorer, וקוראים לוגים עם `device_stage_files`.
- דריסת קובץ קיים: להמתין ~8 שניות, להשתמש ב-`force=true` או בשם קובץ חדש.
- מחולל תמונות: Gemini באתר דרך תוסף Chrome (`select_browser` deviceId `5e53a882-867e-47bd-835a-8551256b6518`). פרומפט: "Create an image: a cute, colorful, glossy 3D-rendered cartoon <animal> for a toddler learning app ... plain pure white background, no text, no shadow". להמתין ~20 שניות לפני הורדה; הורדה בלחיצה אמיתית (לא JS). הורדות ב-`C:\Users\Roni\Downloads`.
- עיבוד תמונות: `C:\Projects\TipTop\tools\process-art*.py` (rembg isnet-general-use, חיתוך לפי alpha>60, עד 768px) לפי קובץ JSON עם `since`, `out`, `names` (שם ריק = דילוג).
- צלילים: `https://bigsoundbank.com/UPLOAD/mp3/<id>.mp3` עם Referer; חיפוש דרך WebFetch.
- git: `C:\Projects\TipTop\RUN-GIT.cmd` (add, commit, push). Push רק בסוף סבב.
- תיקיות מחוברות: `C:\Projects`, `Z:\My Drive\Android Projects`, `C:\Users\Roni\Downloads`.
- נדחה ונשאר נדחה: חילוץ/העתקת דמויות ממשחקים אחרים.

## 7. כללי המשתמש
עברית בלבד; שורת סטטוס בראש כל תגובה; אומדן טוקנים בסוף; צ'קליסט עם קו חוצה; תצוגת HTML; תשובות בלחיצה (AskUserQuestion) ולא מספרים; אוטומציה מלאה בלי לשלוח את המשתמש לבצע שלבים; בלי הרצאות חוקיות; בלי הערות מיותרות בקוד; חתימה על כל קובץ שמשתנה; קימפול מקומי.

## 8. הודעת פתיחה מוכנה לשיחה הבאה
```
אני ממשיך את פרויקט "טיפ־טופ" (לומדה לגיל הרך). קרא את handoff/HANDOFF.md במאגר mailroni-cell/Baby3D (או ב-C:\Projects\Baby3D\handoff) ואת מסמך האפיון בפרויקט. המצב: תפריט + חיות/צורות/צבעים עובדים ב-Godot 4.7.2, נדחף ב-commit dcf162a. המשך משם: צלילי CC0 לאריה, פיל וארנב, עדכון credits.json, אחר כך רמות קושי ושער הורים ויצוא APK מקומי. יש לך אישור מלא לגיט, לתיקיות ולאוטומציה. עבוד עצמאית.
```
