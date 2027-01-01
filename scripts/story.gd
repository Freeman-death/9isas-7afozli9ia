extends RefCounted

# Speaker, exact subtitle, optional secondary caption, recording ID, scene effect.
const QUEST := "رجّع 7afozli9 عند Zarzour."
const EPILOGUE := "سبب الوفاة: العطش\nكان باغي غير يصلح بين جوج ديال الناس.\nما كانش خاصو يتدخل."
const AWARD := "ماشي شغلك آ صاحبي."

const INTRO := [
	["Player", "سلام، واش كلشي بخير؟ مالك جالس بوحدك؟", "", "beach01"],
	["7afozli9", "آه، لاباس... غير خليوني مع راسي شوية.", "", "beach02"],
	["Player", "آه سمح ليا، غير شفتك جالس هنا وقلت يمكن واقع ليك شي مشكل.", "", "beach03"],
	["7afozli9", "لا، ماشي مشكل جديد... غير نفس التخربيق ديما.", "", "beach04"],
	["Player", "كيفاش يعني؟", "", "beach05"],
	[
		"7afozli9",
		"شوف، كنت مزوج واحد المدة... وكان كلشي مزيان. حتى لواحد النهار تخربق كلشي وتفرقنا.",
		"",
		"beach06"
	],
	["Player", "آه، الله يسهل عليكم. وشحال هادي؟", "", "beach07"],
	["7afozli9", "سنين دابا... ولكن باقي كنخمم فيه.", "", "beach08"],
	["Player", "إيوا علاش ما تحاولش تهضر معاه؟", "", "beach09"],
	["7afozli9", "فين غادي نلقاه أصلاً؟ وزيد، ما عارفش واش باقي باغي يشوفني.", "", "beach10"],
	["Player", "شكون سميتو؟", "", "beach11"],
	["7afozli9", "Zarzour.", "", "beach12"],
	["Player", "Zarzour؟ وكتعرف فين ساكن؟", "", "beach13"],
	["7afozli9", "إيه، ولكن الطريق ليه ماشي ساهل.", "", "beach14"],
	["Player", "صافي، إلا بغيتي نمشيو عندو ونشوفو شنو يوقع.", "", "beach15"],
	["7afozli9", "واش نتا متأكد؟ ما بغيتش نصدعك معايا.", "", "beach16"],
	["Player", "آ صاحبي، راه غير نمشيو نهضرو معاه، ماشي غادي نحاربو معاه.", "", "beach17"],
	["7afozli9", "الله يجازيك بخير... يلا نمشيو.", "", "beach18"],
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
const JUMP := [
	["7afozli9", "آش هاد القفزة آ خويا؟ واش ضروري ندوزو من هنا؟", "", "leap01"],
	["Player", "عندك شي طريق آخر؟", "", "leap02"],
	["7afozli9", "إلا كان عندي كون ما بقيتش تابعك أصلاً.", "", "leap03"],
]

const FALL := [
	["7afozli9", "ههههه واش شفتي راسك؟", "", "trip01"],
	["Player", "ضحك ضحك، نتا حتى نتا غادي تطيح.", "", "trip02"],
	["7afozli9", "لا لا، أنا عندي تجربة فهادشي.", "", "trip03"],
	["7afozli9", "واااااااااااا!", "", "trip04"],
]

const WAIT := [
	["7afozli9", "آ خويا، باقي شحال؟", "", "wait01"],
	["Player", "ما عارفش، كنحاول نلقى الحل.", "", "wait02"],
	["7afozli9", "واخا، غير ما تطولش علينا، راه توحشتو.", "", "wait03"],
	["Player", "واش هادي هي الهدرة اللي كتقولها ليا كل خمس دقايق؟", "", "wait04"],
	["7afozli9", "حيت بصح توحشتو آ صاحبي.", "", "wait05"],
]

const REST := [
	["Player", "باقي كتحبو لهاد الدرجة؟", "", "rest01"],
	["7afozli9", "آه... ماشي ساهل تنسى شي واحد دوزتي معاه سنين من حياتك.", "", "rest02"],
	["Player", "ولكن حتى إلا كنتي كتبغيه، ماشي ضروري ترجعو لبعضياتكم.", "", "rest03"],
	[
		"7afozli9",
		"عارف... غير بغيت نشوفو ونهضر معاه. حتى إلا ما بغاش يرجع، على الأقل نكون جربت.",
		"",
		"rest04"
	],
]

const REUNION := [
	["7afozli9", "...Zarzour؟", "", "villa01"],
	["Zarzour", "7afozli9؟", "", "villa02"],
	["7afozli9", "سلام...", "", "villa03"],
	["Zarzour", "وعليكم السلام. شنو جابك لهنا؟", "", "villa04"],
	["7afozli9", "بغيت غير نشوفك ونهضر معاك شوية.", "", "villa05"],
	["Zarzour", "دابا؟ من بعد هاد السنين كاملين؟", "", "villa06"],
	["7afozli9", "عارف، وحقك تستغرب. ولكن... ما قدرتش نبقى ساكت أكثر من هكا.", "", "villa07"],
	["Zarzour", "وشنو بغيتي مني دابا؟", "", "villa08"],
	["7afozli9", "بغيت غير نعرف واش باقي كاين شي أمل بيناتنا.", "", "villa09"],
	["Zarzour", "واش نتا ناسي شنو وقع بيناتنا؟", "", "villa10"],
]

const FIGHT := [
	["7afozli9", "لا، ما نسيت والو.", "", "fight_scene01"],
	["Zarzour", "إيوا كيفاش جاي دابا بحال والو ما وقع؟", "", "fight_scene02"],
	[
		"7afozli9",
		"ما قلتش بحال والو ما وقع! غير بغيت نعطي فرصة أخرى لداكشي اللي كان بيناتنا.",
		"",
		"fight_scene03"
	],
	["Zarzour", "فرصة أخرى؟ وداكشي اللي دوزت أنا بوحدي شكون غادي يعوضو ليا؟", "", "fight_scene04"],
	["7afozli9", "حتى أنا ما كانش ساهل عليا!", "", "fight_scene05"],
	["Zarzour", "آه، ديما نتا حتى نتا! عمرك ما كتسمع، غير نتا ونتا!", "", "fight_scene06"],
	[
		"7afozli9",
		"صافي، باراكا! أنا جاي نهضر معاك ماشي باش نرجعو لنفس المشاكل.",
		"",
		"fight_scene07"
	],
	["Zarzour", "إيوا سير فحالك، ما عندي ما نهضر معاك فيه.", "", "fight_scene08"],
	["7afozli9", "يعني صافي؟ هادي هي؟", "", "fight_scene09"],
	["Zarzour", "إيه، صافي.", "", "fight_scene10"],
	["Player", "آ 7afozli9، صبر شوية، نقدروا نهضرو...", "", "fight_scene11"],
	["7afozli9", "سكت نتا.", "", "fight_scene12"],
	["Player", "آش؟", "", "fight_scene13"],
	["7afozli9", "قلت ليك سكت.", "", "fight_scene14", "quake"],
	["Zarzour", "آش واقع ليك؟ واش حمقتي؟", "", "fight_scene15"],
	["7afozli9", "سنين... سنين وأنا ساكت...", "", "fight_scene16"],
	["7afozli9", "وصافي... عييت.", "", "fight_scene17"],
	["7afozli9", "دابا غادي تعرف شكون ضيّعتي.", "", "fight_scene18"],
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
		"SUPER SAIYEN ULTRA INSTINCT 7AFOZLI9",
		"turn0",
		"transform"
	],
	["Zarzour", "لا لا، آش هادشي؟ 7afozli9، هبط شوية!", "", "betray01"],
	["", "…", "", "strike_pause", "strike"],
	["Player", "...", "", "pause", "silence"],
	["Player", "آ خويا...؟", "", "betray03"],
	["7afozli9", "نتا.", "", "betray04"],
	["Player", "آش درت أنا دابا؟", "", "betray05"],
	["7afozli9", "نتا اللي جبتني لهنا.", "", "turn5"],
	["Player", "واش كتضحك عليا؟ نتا اللي قلتي ليا نجيبو!", "", "betray07"],
	["7afozli9", "وكون ما جيتيش، ما كنتش غادي نشوف هادشي بعيني.", "", "betray08"],
	["Player", "آ خويا، أنا غير بغيت نعاونك! شنو دخلني أنا؟", "", "betray09"],
	["7afozli9", "دابا غادي نعاونك حتى نتا.", "", "betray10"],
	["Player", "كيفاش يعني...؟", "", "betray11"],
	["Player", "لا لا لا... آ صاحبي، نقدروا نتفاهمو!", "", "betray12"],
	["7afozli9", "هَرْب.", "", "run"],
	["Player", "شنو؟", "", "betray14"],
	["7afozli9", "قلت ليك هرب.", "", "betray15"],
]

const HUNT := [
	["7afozli9", "فين غادي آ صاحبي؟", "", "hunt_far"],
	["7afozli9", "عارفك هنا، خرج بلا تخربيق.", "", "hunt_hide"],
	["7afozli9", "ههههه، واش هادي هي السرعة ديالك؟", "", "hunt_fall"],
	["7afozli9", "شد راسك!", "", "hunt_near"],
	["7afozli9", "باقي ما ساليناش!", "", "hunt_flag"],
	["7afozli9", "آجي غير نهضرو شوية!", "", "hunt_slow"],
	["7afozli9", "صبر صبر، فين غادي؟", "", "hunt_exit"],
]

const PANIC := [
	["Player", "آ ولد القحبة، خليني فحالي!", "", "panic1"],
	["Player", "أنا شنو دخلني فهادشي أصلاً؟", "", "panic2"],
	["Player", "كون خليتك فالبحر كون حسن ليا!", "", "panic3"],
	["Player", "آش هاد النهار لكحل!", "", "panic4"],
	["Player", "آ عباد الله، شي حد يعاوني!", "", "panic5"],
	["Player", "ندمت، ندمت على نهار شفتك!", "", "panic6"],
]

const THIRST := [
	["Player", "ها... ها... صافي... نجيت...", "", "sand01"],
	["Player", "آه... عييت... عطشان...", "", "sand02", "collapse"],
	["Player", "غير شي قنينة ديال الما... عافاكم...", "", "sand03"],
	["7afozli9", "آه... حتى أنا عطشان...", "", "sand04"],
	["Player", "سير... تقود...", "", "sand05"],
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
