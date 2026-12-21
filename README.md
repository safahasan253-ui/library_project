# Frontend 2 — Catalog, Book Management, Favorites (Flutter)

UI follows the "E-Shelf E-Library" design (green gradient, cream bottom bar). English only.

## كيف تشغّله (مهم)

1) افتح مجلداً فارغاً وولّد مشروع Flutter عادي:

```bash
flutter create --project-name library_app library_app
cd library_app
```

2) **احذف** المجلد `lib` الموجود، ثم انسخ من الـ zip فوق المشروع:
   `lib/` + **`assets/`** + `pubspec.yaml` + `analysis_options.yaml` + `test/`
   (وافق على الاستبدال). مجلد `assets/categories/` فيه صور الأقسام، ومعرّف في `pubspec.yaml`.

3) ثم:

```bash
flutter pub get
flutter run
```

يشتغل مباشرة ببيانات تجريبية (Mock) بدون Laravel.

للـ API الحقيقي:
`flutter run --dart-define=USE_MOCK=false --dart-define=BASE_URL=http://10.0.2.2:8000/api`

للأندرويد (أغلفة الكتب من الإنترنت): تأكد من وجود
`<uses-permission android:name="android.permission.INTERNET"/>`
في `android/app/src/main/AndroidManifest.xml` (خارج وسم application).

## الشاشات

Home (Top Picks + Recommended) · Categories · Books by category · Search ·
Book details · Saved Books · Add/Edit Book · Inventory · Profile (placeholder)

## API المفترض

- `GET /categories`
- `GET /books?category_id=&search=` ، `GET /books/{id}`
- `POST /books` ، `PUT /books/{id}` ، `DELETE /books/{id}`  (title, category_id, author, quantity, price, description)
- `GET /favorites` ، `POST /favorites {book_id}` ، `DELETE /favorites/{book_id}`

## نقاط الربط مع الفريق

- `core/session.dart`: بديل مؤقت لـ Frontend 1 (الدور والاسم والتوكن).
- زر Borrow Now يفتح شاشة الطلب (`new_order_screen.dart`)، والطلبات من Profile > My Orders.
- شاشة Profile شكلية فقط، وتبديل الدور فيها للتجربة.

## صور الأقسام

الأقسام العشرة: Mystery · Historical Fiction · Adventure · Fantasy · Meditation · Biography ·
Science Fiction · Horror · Poetry · Self Help.
الصور في `assets/categories/` (اسم الملف = اسم القسم بأحرف صغيرة و`_`).
الربط بين اسم القسم والصورة، ومكان القص داخل الصورة، في `lib/core/category_art.dart`
(بالكلمات المفتاحية، فيشتغل حتى لو اسم القسم بالباك اختلف شوي).
قسم جديد بدون صورة يظهر بتدرّج لوني تلقائياً. إذا الباك رجّع `image_url` للقسم تُستخدم أولاً.

## تسجيل الدخول (مدموج)

شاشات الدخول/التسجيل/التحقق/تعديل الحساب من الزميل مدموجة. التدفق:
`AuthGate` -> `LoginScreen` -> نجاح الدخول ينادي `SessionProvider.signIn(...)` -> يظهر التطبيق تلقائياً.
Logout من تبويب Profile يرجّع لشاشة الدخول.

حسابات الزميل حالياً محلية (بالذاكرة، بدون Laravel): سجّل حساب جديد، وكود التحقق دائماً `123456`.
عند ربط الـ API الحقيقي: بدّل `lib/services/auth_service.dart`، ومرّر توكن Laravel بدل `'local-<id>'` بـ `login_screen.dart`.
لتجاوز شاشة الدخول أثناء التطوير: `--dart-define=REQUIRE_LOGIN=false`.

## الطلبات (Frontend 3)

- `Borrow Now` → `NewOrderScreen`: الكمية، تاريخ الإرجاع (من الغد فما بعد)، العنوان، طريقة الدفع.
- `Profile > My Orders` → `MyOrdersScreen` (قائمة طلباتي) → `OrderDetailsScreen`
  (مراحل الطلب Preparing → Shipped → Received، التفاصيل، زر Check order status، وسحب للتحديث).
- الباك إند: `POST /orders` و`GET /my-orders` (للمستعير فقط). الحالات: `preparing` / `shipped` / `received`؛ الدفع `unpaid` / `paid`.
- مع `USE_MOCK=true` تتغيّر حالة الطلب تلقائياً (بعد 20 ثانية Shipped ثم 40 ثانية Received) لتجربة التتبّع.
- الملفات: `models/order_models.dart` · `services/order_repository.dart` · `providers/orders_provider.dart`.
