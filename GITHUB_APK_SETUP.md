# تشغيل التطبيق من GitHub Actions

يوفّر هذا الملف بناء APK تلقائيًا عند كل دفع إلى فرع `main` أو عند الضغط على
`Run workflow` في GitHub Actions.

## 1. رفع المشروع إلى GitHub

بعد إضافة الملفات ودمجها، تأكد أن فرع المستودع هو `main`:

```bash
git add .
git commit -m "Prepare Supabase store build"
git push origin main
```

## 2. إضافة مفاتيح Supabase إلى GitHub

في مستودع GitHub افتح:

```text
Settings > Secrets and variables > Actions > New repository secret
```

أضف السرّين التاليين:

| اسم السر | القيمة |
|---|---|
| `SUPABASE_URL` | رابط مشروعك، مثل `https://xxxx.supabase.co` |
| `SUPABASE_ANON_KEY` | المفتاح العام Anon أو Publishable فقط |

لا تضف أو ترفع أي `service_role key`.

## 3. تشغيل البناء

بعد دفع الكود أو تعديل الأسرار:

```text
GitHub Repository > Actions > Build Android APK > Run workflow
```

## 4. تنزيل ملف التثبيت

بعد اكتمال المهمة بنجاح:

```text
Actions > Build Android APK > آخر تشغيل ناجح > Artifacts > store-release-apk
```

وحّد الملف المحمل باسم:

```text
app-release.apk
```

افتحه على هاتف Android للسماح بتثبيت التطبيقات من المصدر المطلوب، ثم ثبّته.

## 5. تحديث التطبيق

منتجات المتجر وإعداداته تُحدّث مباشرة من Supabase ولا تحتاج رفع APK جديد عند تغييرها.

لاستخدام إصدار جديد من الكود، قم بالدمج على `main`؛ سيتم إنشاء APK جديد تلقائيًا.
