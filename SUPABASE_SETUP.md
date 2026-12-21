# إعداد Supabase

## 1. إنشاء الجداول

افتح Supabase SQL Editor وشغّل ملف `supabase/store.sql`.

سيُنشئ مخططًا للبيانات التالية:

- `app_settings`: اسم المتجر والشعار واللون الأساسي والعملة.
- `products`: اسم المنتج، العلامة، الفئة، السعر، صورة، المخزون والحالة.
- `categories`: فئات المتجر والصور وترتيبها.
- `profiles`: ملفات المستخدمين ودور الأدمن.
- `cart_items`: سلة كل مستخدم.
- `orders` و`order_items`: الطلبات والعناصر.
- bucket باسم `product-images` للصور العامة.

## 2. تفعيل المصادقة

في Supabase افتح Authentication > Providers وفعّل Email.
يمكنك أيضًا إلغاء تأكيد البريد للاختبارات من Authentication > Providers > Email.

## 3. تشغيل التطبيق

افتح API keys من Project Settings > API واستخدم المفاتيح العامة فقط:

```bash
flutter pub get
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

لا تستخدم مفتاح `service_role` داخل تطبيق Flutter.

## 4. إدارة المتجر

من Supabase Table Editor:

- عدّل صف جدول `app_settings` لتغيير اسم المتجر، رابط الشعار، اللون، والعملة.
- أضف المنتجات إلى جدول `products`.
- ارفع صور المنتجات إلى bucket باسم `product-images`.
- ضع رابط الصورة العامة في `image_url`.
- اجعل `is_active=true` لإظهار المنتج.
- عدّل المخزون والسعر والحالة مباشرةً.
- راقب الطلبات من جدول `orders` وقم بتغيير `status`.
