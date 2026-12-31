extends RefCounted

const INTRO := [
	["7afozli9", "آه... السلام عليكم.", "Oh... peace be upon you."],
	[
		"YOU",
		"وعليكم السلام، مالك جالس بوحدك هنا؟",
		"And upon you. Why are you sitting here all alone?"
	],
	[
		"7afozli9",
		"كنت مزوج بزرزور... كان هو كلشي فحياتي.",
		"Zarzour and I were married. He was my whole world."
	],
	[
		"7afozli9",
		"تخاصمنا وتفرقنا... دازت سنين وباقي كنبغيه.",
		"One big fight. Years apart. I still love him."
	],
	["YOU", "علاش ما ترجعش تهضر معاه؟", "Why don't you go talk to him?"],
	[
		"7afozli9",
		"ما عنديش الوجه... وزيدون الطريق خايبة.",
		"I can't face him. Besides, the road is terrible."
	],
	["YOU", "إيوا نوض، يالله نمشيو.", "Get up. I'll take you to him."],
	[
		"7afozli9",
		"الله يرحم ليك الوالدين... غير خليني نسوّب الطريق.",
		"Bless you. Let me go ahead and fix the road."
	],
]
const FISH := [
	[
		"FISHERMAN",
		"ضاعت ليا القصبة. قلّب عليها عاد دوز.",
		"Find my lost fishing rod and I'll let you through."
	],
	[
		"7afozli9",
		"خصنا نرجعو للبحر. أنا شفتها تما.",
		"We'll have to swim back out. I saw it offshore."
	],
	["YOU", "وهادي اللي فإيدك؟", "What's that in your hand?"],
	["FISHERMAN", "هادي؟ آه... شكون حطها هنا؟", "This? Ah... who put that there?"],
	[
		"7afozli9",
		"أنا. دابا رد بالك، حيّدت شي مسامر.",
		"Me. Watch your step. I took out a few nails."
	],
]
const REUNION := [
	["7afozli9", "زرزور... واش بصح نتا؟", "Zarzour... is it really you?"],
	["ZARZOUR", "علاش رجعتي؟", "Why did you come back?"],
	["7afozli9", "حيت باقي كنبغيك.", "Because I still love you."],
	["ZARZOUR", "باقي؟ من بعد داكشي كامل؟", "Still? After everything you did?"],
]
const FIGHT := [
	["7afozli9", "كنت غالط... بغيت غير نشوفك.", "I was wrong. I just wanted to see you again."],
	[
		"ZARZOUR",
		"واش نسيتي شنو درتي ليا؟ نتا السبب فكلشي!",
		"Have you forgotten? This was all your fault!"
	],
	["7afozli9", "سكت! قلت ليك سكت!", "Shut up! I said shut up!", "quake"],
	["ZARZOUR", "واش غادي تعاود نفس الفيلم؟", "Are we really doing this again?"],
]
const LOVE := [
	[
		"YOU",
		"شوفو تصاور العرس... شكون كلا آخر طرف ديال البيتزا؟",
		"Look at the wedding photos. Who ate the last slice?"
	],
	["7afozli9", "أنا... سمح ليا. حتى الجوانب كليتهم.", "I did. I'm sorry. Even the crust."],
	[
		"ZARZOUR",
		"سمحت ليك آ حبيبي. يالله نرجعو بحال زمان.",
		"I forgive you, my love. Let's start over."
	],
	["ZARZOUR", "غير سير غسل الماعن.", "Just go wash the dishes.", "quake"],
]
const TURN := [
	["7afozli9", "آآآآآآآآآآآآآآآآآ!", "SUPER SIEN  /  ULTRA INSTINCT 7AFOZLI9", "transform"],
	["ZARZOUR", "آش هاد الضو؟", "What's that light?"],
	["7afozli9", "أنا... ما بقيتش نفس الإنسان.", "I'm a different man now.", "strike"],
	["7afozli9", "ونتا...", "And you...", "silence"],
	["YOU", "أنا؟ شنو درت أنا؟", "Me? What did I do?"],
	["7afozli9", "نتا اللي جبتني لهنا.", "You're the one who brought me here."],
	["YOU", "آ خويا أنا غير بغيت نصلح بيناتكم!", "I only wanted to fix your relationship!"],
	["7afozli9", "دابا غادي نصلح ليك وجهك.", "Now I'm going to fix your face."],
]
const THIRST := [
	["YOU", "صافي... صافي... نجيت!", "That's it... I made it!"],
	[
		"YOU",
		"آه... الما... بغيت غير شوية ديال الما...",
		"Water... I just need a little water...",
		"collapse"
	],
	["7afozli9   /   FAR AWAY", "حتى أنا عطشان...", "I'm thirsty too..."],
]
const BAG := [
	"Sand receipt",
	"Wet sock",
	"Diet salt",
	"One left sandal",
	"Hotel soap",
	"Expired sunblock",
	"Wireless anchor",
	"Emergency onion",
	"Empty bottle",
	"Tiny tax return",
	"A second left sandal",
	"Dry ice",
	"Souvenir air",
	"Spare moustache",
	"Pizza insurance"
]
