# Daily Notes — Flutter Starter

قاعدة بداية جاهزة لمهمة ربط تطبيق Daily Notes بـ Firebase Firestore.

الموجود:
- إضافة ملاحظة بعنوان ومحتوى.
- حفظها في Firestore داخل collection اسمها notes.
- عرض الملاحظات في List مرتبة بالأحدث.
- إظهار العنوان وتاريخ الإضافة.
- حذف الملاحظة.
- Loading وError messages.
- تنظيم مبدئي إلى screens / services / models.

مهم:
ملفات Firebase الخاصة بالمشروع غير موجودة في هذا الملف:
- Android: android/app/google-services.json
- iOS: ios/Runner/GoogleService-Info.plist

المطور يربط المشروع بFirebase ويضيف ملفات الإعداد الخاصة بالمنصة، ثم يشغل:
flutter pub get
flutter run

Firestore fields:
title: String
content: String
createdAt: Timestamp

لا يوجد Authentication.
