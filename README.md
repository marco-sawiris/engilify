# Engilify (انجيلفاي)

> بدل ما تسمع سبوتفاي اسمع الإنجيل

تطبيق Flutter مجاني وبدون إعلانات لقراءة الكتاب المقدس والاستماع إليه وصلاة الأجبية، للأندرويد.
A free, ad-free Flutter app for reading and listening to the Bible and praying the Agpeya (Coptic Orthodox). Arabic UI, Cairo font.

> المستودع خاص. النصوص والتسجيلات ملك أصحابها. المصادر والتراخيص التفصيلية في [CREDITS.md](CREDITS.md).

## Intellectual Property & Copyright Notice

Engilify and all its original components, including but not limited to its source code, software architecture, user interfaces, visual designs, branding, graphics, project files, and GitHub repository, are the exclusive intellectual property of Marco Sawiris, the application's original designer and owner.

All rights are reserved. No individual or entity may copy, modify, distribute, publish, reproduce, reuse, or create derivative works from this application or any part of its original components, in whole or in part, without the prior express written permission of the application owner and intellectual property rights holder.

Any unauthorized use, reproduction, modification, or redistribution of these materials constitutes an infringement of intellectual property rights. The owner reserves the right to take appropriate legal action to protect these rights.

© 2026 Engilify — Marco Sawiris. All Rights Reserved.

(النسخة العربية: [README_AR.md](README_AR.md))

## ماذا يقدّم التطبيق

- **الكتاب المقدس** بالعربية (ترجمة سميث فان دايك) مع الترجمة الإنجليزية KJV، إصحاحاً إصحاحاً.
- **أصوات متعددة للقراءة**: برسوم القمص إسحق، د. عادل نصحي، الكتاب المقدس الدرامي، والترجمة العربية الجديدة (Biblica ONAV). لكل صوت الأسفار المتاحة له.
- **التفسير**: القمص تادرس يعقوب ملطي والقمص أنطونيوس فكري، لعدد من الأسفار.
- **الأجبية** (ضمن المنجلية): النصوص، وتسجيلات ستة قراء: برسوم القمص إسحق، بولس ملاك، عادل ماهر، فريق الشهيد العظيم أبو فام، جرجس فلتاؤس، ساتر ميخائيل. عناوين التسجيلات من أسماء الملفات الأصلية.
- **التحميل للاستماع أوفلاين**: زر "تحميل" في كل إصحاح وفي كل صلاة. الترجمة العربية الجديدة (ONAV) بث أونلاين فقط ولا تُحمَّل.
- **أدوات القراءة**: سرعة الصوت، مؤقت النوم، وضع التركيز، حجم الخط وسُمكه، التشكيل، تلوين الآيات ونسخها ومشاركتها، البحث، والعلامات.

## عِش الأجواء

اصنع أجواءً تساعدك على قراءة كلمة الله والاستماع إليها والتأمل فيها، في لحظات من السلام والهدوء.

- **الأصوات المحيطة**: أصوات الطبيعة الهادئة (مطر، رياح، مياه وغيرها) رفيقاً لك أثناء القراءة (`assets/ambient/`).
- **الصور**: خلفيات هادئة لشاشة القراءة (`assets/bg/`).
- **المشاهد المرئية**: مشاهد طبيعية هادئة كخلفية متحركة، والفيديوهات داخل التطبيق نفسه (`assets/vid/`).

## الاستضافة

ملفات الصوت الكبيرة **ليست** في المستودع ولا داخل الـ APK. هي ملفات ثابتة على Cloudflare Pages (خطة مجانية)، موزعة على مشاريع منفصلة:

| المشروع | المحتوى | الصيغة |
|---|---|---|
| `engilify-nosshy` | الكتاب المقدس، د. عادل نصحي | `<BOOK>/<BOOK>_NNN.opus` |
| `engilify-barsoum` | برسوم القمص إسحق: البشائر والأسفار والتراتيل | `.opus` |
| `engilify-agpeya` | تسجيلات الأجبية لستة قراء | `<reader>/<NN>.opus` |
| `engilify-drama1` إلى `engilify-drama4` | الكتاب المقدس الدرامي (1189 إصحاحاً) | `<BOOK>/<BOOK>_NNN.mp3` |

- الروابط مولّدة في `lib/hosted_audio.dart`، والتحميل أوفلاين في `lib/offline.dart` (يقبل روابط مشاريعنا فقط).
- الترجمة العربية الجديدة (ONAV) بث مباشر من الموقع الرسمي فقط، وتنسيب Biblica في `CREDITS.md` وشاشة "عن التطبيق".
- لا مفاتيح ولا توكنات في المستودع. النشر يتم بتوكن خارج المستودع.
- بنية الأسفار والمعرّفات ثابتة (Stable book IDs).

## البناء

المتطلبات: Flutter (Dart SDK `^3.9.0`) وAndroid SDK.

```bash
flutter pub get
flutter analyze lib
flutter run                # تشغيل على جهاز أو محاكي
flutter build apk --release
```

- النسخة الحالية: `0.1.2+3` (من `pubspec.yaml`).
- مفاتيح التوقيع (keystore) **غير موجودة** في المستودع ولا يجب إضافتها. توقيع الـ debug ثابت حتى تبقى التحديثات متوافقة.
- الخط: Cairo فقط (`assets/fonts/`).

## هيكل المشروع

- `lib/`: الشيفرة. `screens/` الشاشات، `content/` المحتوى المحلي والأجبية، `audio.dart` المشغّل، `tracks.dart` قوائم الأصوات، `hosted_audio.dart` الروابط المستضافة.
- `assets/`: الكتاب المقدس (مضغوط)، الصوت المحيط، الخلفيات والفيديوهات، الخطوط، المحتوى المحلي.
- `CREDITS.md`: المصادر والتراخيص.
