# معماری فنی نسخه نهایی v1.0.0

## اصول
- Godot 4.7.2، GDScript، بدون شبکه و بدون افزونه، سازگار با GL Compatibility.
- `main.tscn`: تنها ورودی؛ `scripts/main.gd` منطق اصلی وضعیت‌های MENU، SHOP، STORY، PLAYING، PAUSED، STAGE_CLEAR، WON و LOST.
- `scripts/level_data.gd`: داده‌های پنج فصل (نقشه، متن داستان، جای شخصیت، ستاره، سکه، سپر، تاج و خطرها).
- `scripts/room.gd`: اتاق با دیواره‌های ثابت، برخوردهای StaticBody2D و پناهگاه و خطرهای چشمک‌زن.
- `scripts/player.gd`: حرکت، دَش، استتار، پناه، سپر، نمایش تصویر اصلی و لباس‌های متناظر.
- `scripts/chaser.gd`: مسیریابی AStarGrid2D و حالت‌های chase، lured، search، patrol و stunned.
- `scripts/profile.gd`: ذخیره پیشرفت و تنظیمات در JSON مسیر `user://`.
- `scripts/hud.gd`: رابط برنامه، فروشگاه، منو، پیام و کنترل لمسی چندانگشتی.
- `scripts/relic.gd`, `scripts/star.gd`, `scripts/shield_pickup.gd`: انواع جمع‌کردنی‌ها.
- `scripts/fx.gd`, `scripts/sound.gd`: جلوه‌ها و صدای محلی.

## جریان بازی
MENU → STORY → PLAYING → STAGE_CLEAR → STORY مرحله بعد؛ مرحله پنجم → WON. از PLAYING امکان PAUSED و LOST وجود دارد. منوی اصلی به SHOP وصل است. خرید، نتایج پیروزی، انتخاب لباس و تنظیمات به‌صورت خودکار ذخیره می‌شوند. سکه‌های تلاش ناموفق ذخیره نمی‌شوند.

## رندر کاراکتر
- `princess.png`: آرت اصلی پرنسس؛ `tooth_puller.png`: آرت اصلی دشمن.
- `princess_costume_1/2/3.png`: تغییر لباس پایین بدن؛ سر و صورت دقیقاً مانند فایل اصلی.
- اسپرایت‌ها از فریم انیمیشن جدا استفاده نمی‌کنند؛ حرکت با bob/squash/flip نرم پیاده‌سازی شده تا چهره تغییر نکند. تصاویر اسپرایت‌شیت قدیمی در پوشه art فقط برای سابقه نگهداری شده‌اند و استفاده نمی‌شوند.

## مستندسازی تست
`tests/smoke_test.gd` برای بررسی با خود موتور، `docs/FINAL_TEST_CHECKLIST_FA.md` برای پذیرش دستی و `docs/FINAL_STATIC_VALIDATION_FA.md` برای نتایج ایستا.
