extends RefCounted

# Speaker, Darija, English, voice cue, optional scene effect.
const INTRO := [
	["7afozli9", "آه... السلام عليكم.", "Oh... peace be upon you.", "intro0"],
	[
		"YOU",
		"وعليكم السلام، مالك جالس بوحدك هنا؟",
		"And upon you. Why are you sitting here all alone?",
		"intro1"
	],
	[
		"7afozli9",
		"كنت مزوج بزرزور... كان هو كلشي فحياتي.",
		"Zarzour and I were married. He was my whole world.",
		"intro2"
	],
	[
		"7afozli9",
		"تخاصمنا وتفرقنا... دازت سنين وباقي كنبغيه.",
		"One big fight. Years apart. I still love him.",
		"intro3"
	],
	["YOU", "علاش ما ترجعش تهضر معاه؟", "Why don't you go talk to him?", "intro4"],
	[
		"7afozli9",
		"ما عنديش الوجه... وزيدون الطريق خايبة.",
		"I can't face him. Besides, the road is terrible.",
		"intro5"
	],
	["YOU", "إيوا نوض، يالله نمشيو.", "Get up. I'll take you to him.", "intro6"],
	[
		"7afozli9",
		"الله يرحم ليك الوالدين... غير خليني نسوّب الطريق.",
		"Bless you. Let me go ahead and fix the road.",
		"intro7"
	],
]
const FISH := [
	[
		"FISHERMAN",
		"ضاعت ليا القصبة. قلّب عليها عاد دوز.",
		"Find my lost fishing rod and I'll let you through.",
		"fish0"
	],
	[
		"7afozli9",
		"خصنا نرجعو للبحر. أنا شفتها تما.",
		"We'll have to swim back out. I saw it offshore.",
		"fish1"
	],
	["YOU", "وهادي اللي فإيدك؟", "What's that in your hand?", "fish2"],
	["FISHERMAN", "هادي؟ آه... شكون حطها هنا؟", "This? Ah... who put that there?", "fish3"],
	[
		"7afozli9",
		"أنا. دابا رد بالك، حيّدت شي مسامر.",
		"Me. Watch your step. I took out a few nails.",
		"fish4"
	],
]
const REUNION := [
	["7afozli9", "زرزور... واش بصح نتا؟", "Zarzour... is it really you?", "reunion0"],
	["ZARZOUR", "علاش رجعتي؟", "Why did you come back?", "reunion1"],
	["7afozli9", "حيت باقي كنبغيك.", "Because I still love you.", "reunion2"],
	["ZARZOUR", "باقي؟ من بعد داكشي كامل؟", "Still? After everything you did?", "reunion3"],
]
const FIGHT := [
	[
		"7afozli9",
		"كنت غالط... بغيت غير نشوفك.",
		"I was wrong. I just wanted to see you again.",
		"fight0"
	],
	[
		"ZARZOUR",
		"واش نسيتي شنو درتي ليا؟ نتا السبب فكلشي!",
		"Have you forgotten? This was all your fault!",
		"fight1"
	],
	["7afozli9", "سكت! قلت ليك سكت!", "Shut up! I said shut up!", "fight2", "quake"],
	["ZARZOUR", "واش غادي تعاود نفس الفيلم؟", "Are we really doing this again?", "fight3"],
]
const LOVE := [
	[
		"YOU",
		"شوفو تصاور العرس... شكون كلا آخر طرف ديال البيتزا؟",
		"Look at the wedding photos. Who ate the last slice?",
		"love0"
	],
	[
		"7afozli9",
		"أنا... سمح ليا. حتى الجوانب كليتهم.",
		"I did. I'm sorry. Even the crust.",
		"love1"
	],
	[
		"ZARZOUR",
		"سمحت ليك آ حبيبي. يالله نرجعو بحال زمان.",
		"I forgive you, my love. Let's start over.",
		"love2"
	],
	["ZARZOUR", "غير سير غسل الماعن.", "Just go wash the dishes.", "love3", "quake"],
]
const TURN := [
	[
		"7afozli9",
		"آآآآآآآآآآآآآآآآآ!",
		"SUPER SIEN  /  ULTRA INSTINCT 7AFOZLI9",
		"turn0",
		"transform"
	],
	["ZARZOUR", "آش هاد الضو؟", "What's that light?", "turn1"],
	["7afozli9", "أنا... ما بقيتش نفس الإنسان.", "I'm a different man now.", "turn2", "strike"],
	["7afozli9", "ونتا...", "And you...", "turn3", "silence"],
	["YOU", "أنا؟ شنو درت أنا؟", "Me? What did I do?", "turn4"],
	["7afozli9", "نتا اللي جبتني لهنا.", "You're the one who brought me here.", "turn5"],
	[
		"YOU",
		"آ خويا أنا غير بغيت نصلح بيناتكم!",
		"I only wanted to fix your relationship!",
		"turn6"
	],
	["7afozli9", "دابا غادي نصلح ليك وجهك.", "Now I'm going to fix your face.", "turn7"],
]
const THIRST := [
	["YOU", "صافي... صافي... نجيت!", "That's it... I made it!", "thirst0"],
	[
		"YOU",
		"آه... الما... بغيت غير شوية ديال الما...",
		"Water... I just need a little water...",
		"thirst1",
		"collapse"
	],
	["7afozli9   /   FAR AWAY", "حتى أنا عطشان...", "I'm thirsty too...", "thirst2"],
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
