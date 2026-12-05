extends RefCounted
## Five handcrafted chapters. All coordinates use the same 1280 x 720 playfield.

const CHAPTERS: Array[Dictionary] = [
	{
		"title": "اتاق پرنسس", "mission": "۶ سکه از اتاق جمع کن", "mission_type": "coins", "mission_target": 6, "subtitle": "فصل ۱: فرار از اتاق", "theme": 0,
		"story": "صبح بود که صدای تق‌تق دندون‌کش از راهرو آمد!\nپرنسس باید پنج ستاره را پیدا کند و از در جادویی بگریزد.",
		"clear": "در اتاق باز شد! ستاره‌ها راه باغ آب‌نباتی را نشان می‌دهند.",
		"player": Vector2(135, 575), "enemy": Vector2(1170, 612), "shield": Vector2(828, 579),
		"exit": Vector2(1153, 166),
		"stars": [Vector2(185,184), Vector2(474,293), Vector2(762,316), Vector2(937,365), Vector2(1168,533)],
		"coins": [Vector2(135,380),Vector2(238,592),Vector2(410,562),Vector2(480,375),Vector2(711,525),Vector2(843,354),Vector2(1096,530),Vector2(1080,176)],
		"hides": [Vector2(245,293),Vector2(670,302),Vector2(1110,322),Vector2(635,521),Vector2(954,582)],
		"props": [
			["shelf",Rect2(278,194,160,65)], ["bed",Rect2(913,195,179,98)],
			["dresser",Rect2(552,199,78,151)], ["table",Rect2(272,423,157,91)],
			["shelf",Rect2(718,425,178,59)], ["plant",Rect2(1007,402,70,69)],
			["sofa",Rect2(538,558,162,70)], ["chest",Rect2(990,546,124,65)]
		], "hazards": []
	},
	{
		"title": "باغ آب‌نباتی", "mission": "دندون‌کش را حداقل یک بار در تله گرفتار کن", "mission_type": "trap", "mission_target": 1, "hazard_kind": "sticky", "subtitle": "فصل ۲: مسیر شیرینی‌ها", "theme": 1,
		"story": "باغ پر از شکلات و آب‌نبات است؛ اما دندون‌کش بو کشیدن شیرینی‌ها را بلد است!\nحلقه‌های عسلی سرعتت را کم می‌کنند؛ دندون‌کش را در تله بینداز!",
		"clear": "باغ را پشت سر گذاشتی! کلید کتابخانه در راهروی بعدی منتظر توست.",
		"player": Vector2(130,595), "enemy": Vector2(1170,582), "shield": Vector2(480,536),
		"exit": Vector2(1153,166),
		"stars": [Vector2(165,187),Vector2(467,292),Vector2(731,222),Vector2(906,371),Vector2(1135,508)],
		"coins": [Vector2(190,497),Vector2(346,602),Vector2(515,390),Vector2(634,180),Vector2(740,365),Vector2(878,575),Vector2(1090,352),Vector2(1110,205)],
		"hides": [Vector2(253,313),Vector2(680,296),Vector2(1089,314),Vector2(615,510),Vector2(930,580)],
		"props": [
			["candy",Rect2(265,197,145,71)], ["plant",Rect2(538,207,85,139)],
			["candy",Rect2(905,197,170,92)], ["table",Rect2(290,420,158,85)],
			["candy",Rect2(695,427,155,65)], ["plant",Rect2(999,428,77,70)],
			["sofa",Rect2(529,562,152,64)], ["chest",Rect2(1004,555,112,67)]
		], "hazards": [[Vector2(517,391), 25.0], [Vector2(865,575), 25.0]]
	},
	{
		"title": "کتابخانه اسرار", "mission": "بدون از دست دادن قلب از کتابخانه بگذر", "mission_type": "no_hit", "mission_target": 0, "subtitle": "فصل ۳: کتاب‌های جادویی", "theme": 2,
		"story": "کتاب‌ها می‌گویند تاج گمشده پشت تالار آینه پنهان است.\nمواظب چاله‌های جوهری باش؛ لمس حلقه‌های سرخ یک قلب کم می‌کند!",
		"clear": "سرنخ تاج را پیدا کردی! نوبت گذر از تالار آینه‌هاست.",
		"player": Vector2(130,590), "enemy": Vector2(1170,585), "shield": Vector2(765,560),
		"exit": Vector2(1153,166),
		"stars": [Vector2(181,180),Vector2(478,338),Vector2(787,191),Vector2(936,404),Vector2(1140,520)],
		"coins": [Vector2(159,352),Vector2(321,576),Vector2(518,500),Vector2(636,184),Vector2(727,375),Vector2(875,560),Vector2(1080,355),Vector2(1104,188)],
		"hides": [Vector2(253,292),Vector2(619,337),Vector2(1020,320),Vector2(456,570),Vector2(945,572)],
		"props": [
			["shelf",Rect2(279,205,160,68)], ["shelf",Rect2(600,209,90,125)],
			["shelf",Rect2(903,200,150,87)], ["shelf",Rect2(293,421,152,68)],
			["table",Rect2(590,427,150,65)], ["shelf",Rect2(935,424,130,59)],
			["dresser",Rect2(528,553,80,65)], ["chest",Rect2(994,555,128,63)]
		], "hazards": [ [Vector2(519,359), 27.0], [Vector2(824,506), 26.0] ]
	},
	{
		"title": "تالار آینه", "mission": "حداقل یک بار از جادوی استتار استفاده کن", "mission_type": "cloak", "mission_target": 1, "subtitle": "فصل ۴: گذر از انعکاس‌ها", "theme": 3,
		"story": "آینه‌های شیطون پرنسس را چند برابر نشان می‌دهند!\nحلقه‌های جادویی روشن و خاموش می‌شوند؛ مسیر امن را انتخاب کن.",
		"clear": "از آینه‌ها عبور کردی! حالا فقط قلعه دندون‌کش مانده است.",
		"player": Vector2(137,591), "enemy": Vector2(1160,578), "shield": Vector2(552,526),
		"exit": Vector2(1153,166),
		"stars": [Vector2(163,190),Vector2(462,320),Vector2(721,194),Vector2(964,389),Vector2(1133,518)],
		"coins": [Vector2(168,425),Vector2(373,589),Vector2(538,360),Vector2(634,174),Vector2(744,532),Vector2(909,565),Vector2(1070,326),Vector2(1102,202)],
		"hides": [Vector2(248,310),Vector2(632,312),Vector2(1005,310),Vector2(497,543),Vector2(944,562)],
		"props": [
			["mirror",Rect2(270,193,141,88)], ["mirror",Rect2(569,203,110,125)],
			["mirror",Rect2(903,191,160,91)], ["mirror",Rect2(286,418,159,81)],
			["mirror",Rect2(684,422,167,76)], ["mirror",Rect2(998,422,77,91)],
			["sofa",Rect2(547,570,126,58)], ["mirror",Rect2(1035,562,85,65)]
		], "hazards": [ [Vector2(501,408), 28.0], [Vector2(834,348), 27.0], [Vector2(961,524), 24.0] ]
	},
	{
		"title": "قلعه دندون‌کش", "mission": "تاج جادویی را پس بگیر و فرار کن", "mission_type": "crown", "mission_target": 1, "subtitle": "فصل ۵: نبرد نهایی", "theme": 4,
		"story": "آخرین ماجراجویی! دندون‌کش برای نگهبانی تاج آماده شده.\nپس از سه ستاره، موج جادویی‌اش را از روی حلقه قرمز بشناس و فرار کن!",
		"clear": "شاهزاده‌خانم تاجش را پس گرفت! دندون‌کش قول داد دیگر کسی را نترساند.",
		"player": Vector2(130,588), "enemy": Vector2(1138,580), "shield": Vector2(501,569),
		"exit": Vector2(1153,166), "crown": Vector2(785,337),
		"stars": [Vector2(174,185),Vector2(471,349),Vector2(732,182),Vector2(961,415),Vector2(1138,507)],
		"coins": [Vector2(159,416),Vector2(350,592),Vector2(523,494),Vector2(626,181),Vector2(704,546),Vector2(883,579),Vector2(1086,350),Vector2(1111,205)],
		"hides": [Vector2(261,316),Vector2(630,320),Vector2(1040,307),Vector2(639,525),Vector2(950,565)],
		"props": [
			["tooth",Rect2(270,195,155,86)], ["dresser",Rect2(576,196,100,120)],
			["tooth",Rect2(931,197,158,88)], ["table",Rect2(293,424,149,73)],
			["tooth",Rect2(714,422,145,79)], ["tooth",Rect2(1008,427,82,81)],
			["sofa",Rect2(543,564,143,70)], ["chest",Rect2(993,562,116,69)]
		], "hazards": [ [Vector2(519,377), 27.0], [Vector2(836,368), 27.0], [Vector2(960,535), 24.0] ]
	}
]

static func get_stage(index: int) -> Dictionary:
	return CHAPTERS[clampi(index, 0, CHAPTERS.size() - 1)]

static func total_stages() -> int:
	return CHAPTERS.size()
