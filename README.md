# 📱 Lecture 10 Exercises - Flutter & Firebase Integration

هذا المشروع هو تطبيق متكامل مبني باستخدام **Flutter** و **Firebase**، يغطي التمارين الثلاثة المطلوبة في المحاضرة العاشرة (نظام الدخول، قاعدة البيانات، ونظام المفضلة).

---

## 🚀 التمارين المنجزة (Implemented Exercises)

### 1. نظام المصادقة (Exercise 1: Authentication)
* تسجيل مستخدم جديد (Sign Up) وإرسال البيانات لـ Firebase Auth.
* تسجيل الدخول (Login) للمستخدمين المسجلين.
* إدارة حالة المستخدم (Auth State) باستخدام `StreamBuilder`.

### 2. قائمة المنتجات (Exercise 2: Cloud Firestore)
* ربط التطبيق بقاعدة بيانات **Cloud Firestore**.
* جلب المنتجات من مجموعة `products` وعرضها في شاشة المتجر.
* تحديث البيانات لحظياً باستخدام `Snapshots`.

### 3. نظام المفضلة (Exercise 3: Personal Favorites)
* إضافة زر "قلب" لكل منتج لحفظه في المفضلة.
* تخزين المفضلة في مسار خاص لكل مستخدم: `users/{userId}/favorites`.
* إمكانية إضافة وحذف المنتجات من المفضلة بضغطة زر.

---

## 🛠️ التقنيات المستخدمة (Tech Stack)
* **Framework:** Flutter
* **Database:** Cloud Firestore
* **Auth:** Firebase Authentication
* **Architecture:** Services & Models structure

---

## 🔧 كيفية التشغيل (Setup Instructions)
1. قم بتحميل المستودع (Clone).
2. تأكد من وجود ملف `google-services.json` في مجلد `android/app/`.
3. نفذ الأمر `flutter pub get` لتحميل المكتبات.
4. شغل التطبيق باستخدام `flutter run`.

---

زيد  الشاذلي 