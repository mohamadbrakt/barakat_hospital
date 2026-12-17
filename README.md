# Barakat Hospital - مشفى البركات
## web_version (النسخة الأحدث، HTML/JS)
افتح web_version/index.html بالمتصفح. فيها كل التعديلات.
مدير تجريبي: admin@barakat.sy / admin123 (للعرض فقط، غير آمن)
البيانات وهمية وتُمسح عند تحديث الصفحة.

## lib (نسخة Flutter، أقدم ولا تتضمن آخر التعديلات)
flutter create . --platforms web && flutter pub get && flutter run -d chrome

## المساعد الذكي (Chatbot)
- البيانات: web_version/hospital_data.json (تجريبية، عدّلها).
- الكود: lib/web_gen/chat_widget.dart (CSS وHTML وJS للشات).
- التوليد: `dart run tool/generate_html.dart` يحقن الشات في web_version/index.html ويستبدل الحقن القديم، فما بيتكرر ولا بيضيع.
- الـ Worker لازم: يسمح بـ CORS، ويجيب JSON فيه reply (أو answer/response/message/text)، ويحط قواعد "hospitalInfo.rules" بالـ system prompt عنده. لا تكتب مفتاح الـ API بالواجهة.
