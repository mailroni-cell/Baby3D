# HANDOFF – TipTop (טיפ־טופ) – לומדה לגיל הרך

עודכן: שבת 28/11/2026, 21:10 | נחתם: Claude Sonnet 5.5

## 1. הפרויקט
אפליקציה בעברית לגילאי חצי שנה ומעלה ללמידה בלחיצה וראייה: חיות עם צלילים אמיתיים, צורות, צבעים. טאבלט קודם, טלפון שני, מראה מצויר (2D). פרויקט Claude: "לומדה לגיל הרך". שם עבודה: טיפ־טופ.

## 2. סטטוס נוכחי (לא נדחף עדיין ל-GitHub – ממתין להרצת RUN-GIT4.cmd)
- מאגר: https://github.com/mailroni-cell/Baby3D.git, ענף main. תיקייה: `C:\Projects\Baby3D`. בסיס: commit dcf162a.
- Godot 4.7.2 (Mobile, GDScript): `C:\Projects\TOOLS\GODOT\Godot_v4.7.2-stable_win64.exe`.
- 12 חיות עם תמונה וצליל: cat, cow, pig, dog, horse, duck, sheep, frog, chick, lion, elephant, rabbit. שלושת ה-mp3 החדשים כבר יובאו (קיימים `.import`).
- משחק "מצא אותו" ב-`scripts/ArtShowcase.gd` (רמות 0-3), `Settings.gd`, `ParentGate.gd`, גלגל שיניים ב-`Menu.gd` (לחיצה ארוכה 1.5 שניות).
- סקירת קוד סטטית (28/11 21:00): לא נמצאו שגיאות תחביר או לוגיקה בקבצים הנ"ל וב-project.godot. אזהרות בלבד צפויות (חילוק שלמים, ערך מוחזר שלא בשימוש).
- סיכון קטן ידוע: הסמלים ⚙ ו-✓ תלויים בגופן מערכת באנדרואיד; לאמת על מכשיר, ואם חסר להחליף בציור/תמונה.
- קבצים ישנים לא בשימוש: MainScene.tscn, ModelShowcase.gd, Touchable3D.gd, ArtShowcase.tscn, DESIGN_BRIEF.md (מיושן), `New Text Document.txt` (ריק, למחוק).

## 3. מה מחכה לבדיקה
- הרצה ב-Godot (F5): אין לי דרך להריץ אותו מהסביבה הזו. לבדוק לשונית Debugger, טקסט עברי, גלגל שיניים, הקשה על אריה/פיל/ארנב ואיכות החיתוכים.
- 3 הודעות ישנות ב-Debugger לא נבדקו. בדיקה על טאבלט/טלפון אמיתי לא בוצעה.
- ב-Downloads נשארו 2 קובצי WAV מקוריים וזיפ squeak_toy (אפשר למחוק).

## 4. מה חסר (לפי סדר)
1. F5 ב-Godot ותיקון שגיאות אם יש.
2. הרצת `C:\Projects\TipTop\RUN-GIT4.cmd` (add, commit, push; לוג ב-`logs\git4.log`).
3. רמות נוספות: התאמה וצל, ספירה; מוזיקת רקע; צלילים לצורות וצבעים; חזרה על ארנב אם הצווץ לא מתאים.
4. יצוא APK מקומי (Android Studio / build.ps1). GitHub Actions רק להעלאה ל-Play ב-workflow_dispatch.
5. להמליץ למשתמש להחליף את מפתח ה-API של Gemini שהודבק בעבר בצ'אט (לא לחזור עליו). הקובץ `C:\Projects\TipTop\.env` נמצא מחוץ למאגר Baby3D.

## 5. מה עצור
- חיבור ה-GitHub MCP נכשל (שגיאת כותרות `Mcp-Param-owner`). הדחיפה דרך קובץ cmd.
- בסשן הענן אין shell במחשב, ולכן אי אפשר להריץ Godot או git משם.

## 6. שיטת עבודה (לקחים)
- יש `device_commit_files` ו-`device_stage_files`, אין shell. computer use לא יכול ללחוץ על שורת המשימות בלי הרשאת File Explorer.
- `device_list_dir` רקורסיבי על Baby3D גדול מדי בגלל `.godot`; לרשום תיקייה-תיקייה.
- הורדת WAV מ-Freesound: ההתחברות בדפדפן המובנה, הורדה בלחיצה אמיתית, הקובץ `.tmp` כשניות.
- עיבוד צליל: ffmpeg (חיתוך, loudnorm, mp3 96k mono).
- דריסת קובץ קיים: להמתין ~8 שניות או `force=true`.
- מחולל תמונות: Gemini באתר דרך תוסף Chrome (`select_browser` deviceId `5e53a882-867e-47bd-835a-8551256b6518`), הורדות ב-`C:\Users\Roni\Downloads`.
- עיבוד תמונות: `C:\Projects\TipTop\tools\process-art*.py` (rembg isnet-general-use).
- צלילים: `https://bigsoundbank.com/UPLOAD/mp3/<id>.mp3` עם Referer.
- תיקיות מחוברות: `C:\Projects`, `Z:\My Drive\Android Projects`, `C:\Users\Roni\Downloads` (דורש חיבור מחדש בכל סשן דרך Add folder).
- נדחה ונשאר נדחה: חילוץ/העתקת דמויות ממשחקים אחרים.

## 7. כללי המשתמש
עברית בלבד; שורת סטטוס בראש כל תגובה; אומדן טוקנים בסוף; צ'קליסט עם קו חוצה; תצוגת HTML; תשובות בלחיצה; אוטומציה מלאה; בלי הערות מיותרות בקוד; חתימה על כל קובץ שמשתנה; קימפול מקומי.

## 8. הודעת פתיחה מוכנה לשיחה הבאה
```
אני ממשיך את פרויקט "טיפ־טופ" (לומדה לגיל הרך). קרא את handoff/HANDOFF.md ב-C:\Projects\Baby3D וגם את מסמך האפיון בפרויקט. המצב: הקוד נסקר ונראה תקין אך עוד לא הורץ ב-Godot ולא נדחף. התחל מאימות F5 ב-Godot, אחר כך RUN-GIT4.cmd, יצוא APK מקומי ורמות נוספות. יש לך אישור מלא לגיט, לתיקיות ולאוטומציה. עבוד עצמאית.
```
