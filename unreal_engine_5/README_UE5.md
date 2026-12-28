# CLOUD HARBORS | مرافئ الغيم — نسخة Unreal Engine 5.4 (للكمبيوتر)

يحتوي هذا المجلد على مشروع **Unreal Engine 5.4 (Paper2D + C++)** مهيّأ للتصدير إلى Android (وضع أفقي Landscape).

## خطوات الفتح والبناء محليًا على جهازك
1. افتح `CloudHarbors.uproject` باستخدام **Unreal Engine 5.4** (أو أحدث) واختر **Yes** لبناء وحدة `CloudHarbors` البرمجية.
2. استورد الخلفيات المرسومة يدويًا والشخصية والصوتيات من مجلد `../assets/art/` و`../assets/audio/` داخل مجلد `Content/` في محرر Unreal.
3. تأكد من تثبيت Android SDK/NDK عبر Android Studio ثم اختر:
   **Platforms → Android → Package Project** لإنتاج ملف APK.

> **ملاحظة:** ملف APK الجاهز للبناء التلقائي عبر GitHub Actions في هذا المستودع يُبنى من نسخة **Godot 4.3** الكاملة الموجودة في جذر المستودع.
