-- Traditional Chinese translation (English phrases are the keys)
local ADDON, WFD = ...
local L, loc = WFD:NewLocale("zhTW")

local T = {
    -- chat / log
    ["Diary"] = "日記",
    ["Travel diary active. Today is |cffffd100day %d|r. |cffffd100/wfd|r opens the diary."] =
        "旅行日記已啟用。今天是|cffffd100第%d天|r。輸入|cffffd100/wfd|r開啟日記。",
    ["%d creatures slain in total"] = "總共擊殺了%d個生物",
    ["First victory over the boss %s!"] = "首次擊敗首領%s！",
    ["Rare creature slain: %s"] = "擊殺稀有生物：%s",
    ["Boss %s defeated again (%dx)"] = "再次擊敗首領%s（%dx）",
    ["Died to %s in %s"] = "死於%s（%s）",
    ["Died in %s"] = "死亡（%s）",
    ["Met %s (%s)"] = "結識%s（%s）",
    ["Hearthstone bound to %s"] = "爐石綁定於：%s",
    ["Quest accepted: %s"] = "接受任務：%s",
    ["Quest abandoned: %s"] = "放棄任務：%s",
    ["Quest completed: %s"] = "完成任務：%s",
    ["First quest completed: %s"] = "完成第一個任務：%s",
    ["%d quests completed"] = "已完成%d個任務",
    ["Took a flight to %s"] = "飛往%s",
    ["Wealth reached: %s"] = "財富達到：%s",
    ["Found %s"] = "獲得：%s",
    ["Epic find: %s"] = "史詩級發現：%s",
    ["Rare find: %s"] = "精良發現：%s",
    ["Discovered a new land: %s"] = "發現新地區：%s",
    ["Entered %s"] = "抵達%s",
    ["Discovered: %s (%s)"] = "發現：%s（%s）",
    ["First visit to the dungeon %s"] = "首次造訪地城%s",
    ["Entered the dungeon %s"] = "進入地城%s",
    ["Level %d reached!"] = "達到%d級！",
    ["%s increased to %d"] = "%s提升至%d",
    ["%s mastered up to %d"] = "%s精通至%d",
    ["Used the hearthstone"] = "使用了爐石",
    ["%dh %02dm"] = "%d小時%02d分",
    ["%dm"] = "%d分鐘",

    -- window
    ["Travel Diary of %s"] = "%s的旅行日記",
    ["Day %d"] = "第%d天",
    ["Level %d"] = "等級%d",
    ["Level %s"] = "等級%s",
    ["online"] = "線上",
    ["Screenshot:"] = "截圖：",
    ["Click to read this day."] = "點擊閱讀這一天。",
    ["Click to open the diary."] = "點擊開啟日記。",
    ["%d kills today"] = "今天擊殺%d",
    ["%d quests today"] = "今天%d個任務",
    ["DEMO MODE: invented data"] = "示範模式：虛構資料",

    -- tabs
    ["Bestiary"] = "怪物圖鑑",
    ["People"] = "人物",
    ["Quest Book"] = "任務簿",

    -- journal
    ["Today"] = "今天",
    ["Chronicle"] = "編年史",
    ["Enemies slain"] = "擊敗的敵人",
    ["Quests completed"] = "完成的任務",
    ["People spoken to"] = "交談過的人",
    ["Distance travelled"] = "移動距離",
    ["Time online"] = "線上時間",
    ["Deaths"] = "死亡",
    ["Income"] = "收入",
    ["Expenses"] = "支出",
    ["Net"] = "淨額",
    ["Fallen foes"] = "倒下的敵人",
    ["Loot"] = "戰利品",

    -- map
    ["Kills"] = "擊殺",
    ["Quests"] = "任務",
    ["No map art available for this area."] = "此區域沒有可用的地圖圖片。",
    ["Play"] = "播放",
    ["Spoken to %d times"] = "交談%d次",
    ["I died here"] = "我在此陣亡",
    ["Killed by %s"] = "被%s擊殺",
    ["No travels recorded yet."] = "尚無旅行紀錄。",

    -- bestiary
    ["Boss"] = "首領",
    ["Rare"] = "稀有",
    ["Elite"] = "菁英",
    ["Normal"] = "普通",
    ["No portrait"] = "無肖像",

    -- people
    ["First met"] = "初次見面",
    ["No quests recorded."] = "沒有任務紀錄。",
    ["All"] = "全部",
    ["I have not talked to anyone yet."] = "我還沒有和任何人交談過。",
    ["Conversation"] = "交談",
    ["Vendor"] = "商人",
    ["Trainer"] = "訓練師",
    ["Flight master"] = "飛行管理員",
    ["Banker"] = "銀行員",
    ["Stable master"] = "獸欄管理員",
    ["Petitions"] = "公會申請",
    ["Auctioneer"] = "拍賣師",

    -- quests
    ["No quests recorded yet."] = "尚無任務紀錄。",

    -- statistics
    ["Gold"] = "金幣",
    ["In total: %d kills  |  %d quests  |  %s online  |  %.1f km on foot  |  %d deaths  |  %d jumps"] =
        "總計：擊殺%d  |  任務%d  |  線上%s  |  步行%.1f公里  |  死亡%d  |  跳躍%d",

    -- money categories
    ["Quest rewards"] = "任務獎勵",
    ["Vendor sales"] = "賣給商人",
    ["Mail"] = "郵件",
    ["Trading"] = "交易",
    ["Auction house"] = "拍賣場",
    ["Repairs"] = "修理",
    ["Purchases"] = "購買",
    ["Training"] = "訓練",
    ["Flights"] = "飛行",
    ["Bank"] = "銀行",
    ["Other"] = "其他",

    -- export / settings
    ["Born:"] = "誕生：",
    ["Select all"] = "全選",
    ["Ctrl+C copies the selection."] = "按Ctrl+C複製選取內容。",
    ["Take a screenshot at milestones"] = "在重要時刻自動截圖",
    ["Show minimap button"] = "顯示小地圖按鈕",

    -- redesigned interface
    ["Travel Diary"] = "旅行日記",
    ["Experience"] = "經驗",
    ["Conversations"] = "交談",
    ["On foot"] = "步行",
    ["Slain"] = "擊殺數",
    ["First kill"] = "首次擊殺",
    ["Last kill"] = "最後擊殺",
    ["Seen in"] = "出沒於",
    ["Killed me"] = "殺死我",
    ["Last met"] = "最後見面",
    ["Received from"] = "任務來源",
    ["Took"] = "耗時",
    ["Came from"] = "收入來源",
    ["Went to"] = "支出去向",
    ["Transcript"] = "文字紀錄",
    ["Settings"] = "設定",
    ["Demo"] = "示範",
    ["Start demo mode"] = "啟動示範模式",
    ["Leave demo mode"] = "離開示範模式",
    ["open or close the diary"] = "開啟或關閉日記",
    ["explore with invented data"] = "用虛構資料探索",
    ["screenshots on or off"] = "開啟或關閉截圖",
    ["minimap button on or off"] = "顯示或隱藏小地圖按鈕",
}
for k, v in pairs(T) do L[k] = v end

-- dates and diary entries
loc.date = "%Y/%m/%d"
loc.dayMonth = "%m/%d"
loc.weekdays = { "星期日", "星期一", "星期二", "星期三", "星期四", "星期五", "星期六" }
loc.months = { "一月", "二月", "三月", "四月", "五月", "六月", "七月", "八月", "九月", "十月", "十一月", "十二月" }
function loc.longDate(d)
    return string.format("%d年%d月%d日 %s", d.year, d.month, d.day, loc.weekdays[d.wday])
end
loc.listSep = "、"
loc.sentenceSep = ""
loc.quotes = { "「", "」" }

loc.narrator = {
    birth = {
        "第1天。我是%s%s，今天在%s醒來。接下來會怎樣？完全不知道。",
        "第1天。%s%s，剛到%s。走著瞧吧。",
    },
    begin = {
        "第1天。從今天起，我把路上發生的事記下來。",
    },
    open = {
        "第%d天，%s。",
        "第%d天。今天主要在%s。",
        "第%d天。又上路了，這次大多在%s一帶。",
    },
    far = "某個不知名的地方",
    walk = {
        "今天大概走了%s公里%s。",
        "腳告訴我：差不多%s公里%s。",
        "走了%s公里左右%s，腿都酸了。",
    },
    via = "（%s）",
    fly = "剩下的路是飛過去的。",
    kills = {
        "今天打倒了%d個敵人。",
        "解決了%d隻怪。",
        "世上又少了%d個敵人。",
    },
    top = {
        "其中最多的是%s（%d隻）。",
        "最常擋路的是%s（%d次）。",
    },
    special = "值得記住的：%s。",
    deaths = {
        "今天死了%d次。%s",
        "趴在地上%d次。%s",
    },
    deathBy = "最後一次是被%s幹掉的。",
    noDeath = {
        "今天一次都沒死。",
        "零死亡，不錯。",
    },
    questDone = {
        "完成了%d個任務：%s。",
        "從清單上劃掉：%s。",
    },
    questAcc = {
        "又接了%d個新任務。",
        "馬上又有%d個新任務在等著。",
    },
    questAccOnly = {
        "接了%d個新任務，還一個都沒完成。",
    },
    more = "等等",
    quote = {
        "%s說：%s",
        "%s的原話：%s",
    },
    quoteAnon = "記住了一句話：%s",
    npcs = {
        "跟%d個人聊過，包括%s。",
        "聊了%d次，比如跟%s。",
    },
    gain = {
        "錢包重了%s。",
        "算下來多賺了%s。",
    },
    loss = {
        "錢包輕了%s。",
        "算下來今天花掉%s。",
    },
    src = "收入大多來自：%s（%s）。",
    spent = "錢大多花在：%s（%s）。",
    ahSold = "在拍賣場賣出了%s，得到%s。",
    ahSoldMany = "在拍賣場賣出了%d件，得到%s，其中有%s。",
    ahBought = "在拍賣場買下了%s，花了%s。",
    ahBoughtMany = "在拍賣場買下了%d件，花了%s，其中有%s。",
    wear = "新換上的裝備：%s。",
    learn = "新學會：%s。",
    talent = "天賦：%s。",
    phase = {
        night = { "大部分的事發生在夜裡。", "今天夜色一路陪著我。" },
        morning = { "我大多在早上出門。", "大部分在晨光之中。" },
        afternoon = { "大部分在午後的陽光下。", "我大多在下午出門。" },
        evening = { "大部分在傍晚時分。", "我大多在傍晚出門。" },
    },
    firstNight = "我在這個世界的第一個夜晚。",
    at = { night = "（夜裡）", dawn = "（日出時）", dusk = "（黃昏時）" },
    item = {
        "今天最好的收穫：%s。",
        "今日戰利品：%s。",
    },
    levels = {
        "升到%s級了。",
        "等級%s！",
    },
    quiet = {
        "平靜的一天，沒什麼好寫的。",
        "今天沒發生什麼事。",
    },
    begun = {
        "這一天才剛開始。",
        "今天還早得很。",
        "新的一天才剛起步。",
    },
    ongoing = {
        "今天還沒結束。",
        "未完待續……",
        "看看今天還會發生什麼。",
    },
    close = {
        "今天就到這裡。",
        "夠了，明天繼續。",
        "先休息一下。",
        "看看明天會怎樣。",
    },
    closeLong = {
        "在外面跑了%s，今天夠了。",
        "跑了%s，累壞了。",
    },
    none = "這一天沒有記錄。",
}

-- book interface
L["Begun on %s"] = "始於%s"
L["Bookmark"] = "書籤"
L["Click to open today's entry."] = "點擊開啟今天的日記。"
L["Click to open"] = "點擊開啟"
L["Notes"] = "筆記"
L["of"] = "記錄者"

-- book pages (diary, appendix)
L["Arrival in %s"] = "抵達%s"
L["Days in %s"] = "%s的日子"
L["Shadows over %s"] = "籠罩%s的陰影"
L["The roads of %s"] = "%s之路"
L["Under the skies of %s"] = "在%s的天空下"
L["Awakening in %s"] = "於%s甦醒"
L["Return to %s"] = "重返%s"
L["Chapter"] = "篇章"
L["Level %d-%d"] = "等級%d-%d"
L["Days %d-%d"] = "第%d-%d天"
L["Level %d!"] = "等級%d！"
L["%d kills"] = "擊殺%d"
L["%d quests"] = "%d個任務"
L["died %dx"] = "死亡%d次"
L["Kept as a memory"] = "珍藏留念"
L["The pages are still empty. Go and live an adventure!"] = "書頁仍是一片空白。去展開一場冒險吧！"
L["Milestones"] = "里程碑"
L["The great moments of a life"] = "一生中的重大時刻"
L["No milestones yet."] = "尚無里程碑。"
L["Maps"] = "地圖"
L["%s spent here"] = "在此度過%s"
L["Route"] = "路線"
L["Kill sites"] = "擊殺地點"
L["First visit"] = "首次造訪"
L["Time spent"] = "停留時間"
L["Acquaintances here"] = "在此結識的人"
L["Slain %d times"] = "擊殺%d次"
L["Everyone I met on my way"] = "旅途中遇見的每一個人"
L["Every coin, in and out"] = "每一枚錢幣的進與出"
L["Balance"] = "結餘"
L["Day"] = "日期"
L["Tasks taken and done"] = "接下與完成的任務"
L["Copy the diary as text"] = "以文字複製日記"
L["Copy the diary as JSON"] = "以JSON複製日記"
L["Ledger"] = "帳本"

-- own notes
L["Click here to write your own notes ..."] = "點擊此處寫下你自己的筆記……"
L["My own thoughts:"] = "我的想法："
L["+ note"] = "+ 筆記"
L["edit note"] = "編輯筆記"
L["Save"] = "儲存"
L["Cancel"] = "取消"

-- cards
L["Acquaintance"] = "相識之人"
L["Click for the wanted poster."] = "點擊查看通緝令。"
L["Click for the portrait."] = "點擊查看肖像。"

-- collector's album
L["A collector's album of every creature slain"] = "所有擊殺生物的收藏圖鑑"
L["Bronze"] = "青銅"
L["Silver"] = "白銀"
L["Mithril"] = "秘銀"
L["Legend"] = "傳說"
L["Collect %d kinds of creatures."] = "收集%d種生物。"
L["Bosses"] = "首領"
L["%d kinds"] = "%d種"
L["Lv %s"] = "%s級"
L["NEW"] = "新"
L["not yet found"] = "尚未發現"

-- language switch
L["German"] = "德文"
L["English"] = "英文"
L["French"] = "法文"
L["Spanish"] = "西班牙文"
L["Portuguese"] = "葡萄牙文"
L["Russian"] = "俄文"
L["Korean"] = "韓文"
L["Chinese (traditional)"] = "中文（繁體）"
L["Language"] = "語言"
L["Game language (%s)"] = "遊戲語言（%s）"
L["The diary will reload the interface to switch the language."] = "日記將重新載入介面以切換語言。"
L["Korean and Chinese text needs a game client with those fonts."] = "韓文與中文需要具備對應字型的遊戲用戶端才能顯示。"

-- map spreads
L["Places of note"] = "值得一提的地點"
L["Grave"] = "墳墓"
L["Visits"] = "造訪次數"
L["Deaths here"] = "在此死亡"
L["Most hunted here"] = "在此最常狩獵"
L["Places discovered"] = "已發現的地點"

-- companions, honours, treasures, memories, obituary
L["%d days of life, %d creatures slain, %d quests completed"] = "生命%d天，擊殺%d個生物，完成%d個任務"
L["%d days"] = "%d天"
L["%d enemies fell that day."] = "那天有%d個敵人倒下。"
L["%d kills together"] = "共同擊殺%d"
L["%d times grouped"] = "組隊%d次"
L["%d treasures collected"] = "收集了%d件寶物"
L["%dx traded"] = "交易%d次"
L["A painted memory"] = "一幅畫下的回憶"
L["Book of honour"] = "榮譽之書"
L["Companions"] = "同伴"
L["Copy for forum or Discord (Markdown)"] = "複製到論壇或Discord（Markdown）"
L["Quickest to the level"] = "最快達到等級"
L["Fell in %s"] = "倒在%s"
L["Slain by %s"] = "被%s所殺"
L["Fellow adventurers"] = "冒險夥伴"
L["Fellowship"] = "同伴情誼"
L["Grouped with %s"] = "與%s組隊"
L["In memoriam"] = "紀念"
L["No trades yet."] = "尚無交易。"
L["No treasures found yet."] = "尚未找到寶物。"
L["Rested here"] = "在此休息"
L["Times rested here"] = "在此休息次數"
L["The last moment"] = "最後一刻"
L["Today, %d days ago"] = "%d天前的今天"
L["Trading partners"] = "交易夥伴"
L["Treasures"] = "寶物"
L["Who walked beside me"] = "與我同行的人"
L["I have not grouped with anyone yet."] = "我還沒有和任何人組隊過。"
L["I was in %s."] = "我待在%s。"
L["early in the morning"] = "清晨"
L["in the morning"] = "上午"
L["around noon"] = "中午時分"
L["in the afternoon"] = "下午"
L["in the evening"] = "傍晚"
L["late at night"] = "深夜"
L["earned"] = "已獲得"
L["first met %s"] = "初識於%s"

-- honours
L["Slayer"] = "屠戮者"
L["Specialist"] = "專家"
L["Naturalist"] = "博物學家"
L["Rare Hunter"] = "稀有獵人"
L["Giant Slayer"] = "巨人殺手"
L["Into the Depths"] = "深入地底"
L["Hunter"] = "獵人"
L["Helping Hand"] = "援手"
L["Explorer"] = "探險家"
L["Wanderer"] = "漫遊者"
L["Pathfinder"] = "開路者"
L["Frequent Flyer"] = "飛行常客"
L["Thrifty"] = "勤儉"
L["Seasoned"] = "老練"
L["Untouchable"] = "無懈可擊"
L["Faithful Chronicler"] = "忠實的編年史家"
L["Sociable"] = "善於交際"
L["Bouncy"] = "跳跳客"
L["Treasure Hunter"] = "尋寶者"

-- keepsake captions
L["Level up"] = "升級"
L["Epic find"] = "史詩發現"
L["Rare find"] = "稀有發現"
L["Death"] = "死亡"
L["New land"] = "新的土地"
L["Dungeon"] = "地城"
L["Quest"] = "任務"
L["Wealth"] = "財富"
L["Skill"] = "技能"
L["Hunt"] = "狩獵"
L["Moment"] = "時刻"

-- honour tiers, atlas, landmarks, secrets
L["%d honour points"] = "%d榮譽點數"
L["%d of %d regions explored"] = "已探索%d / %d個區域"
L["%d tiers earned"] = "已達成%d階"
L["A familiar face ..."] = "熟悉的面孔……"
L["A secret honour. Keep exploring!"] = "隱藏的榮譽。繼續探索吧！"
L["Adventure"] = "冒險"
L["Almost there"] = "即將達成"
L["Atlas"] = "地圖集"
L["Bad Day"] = "倒楣的一天"
L["Barterer"] = "以物易物者"
L["Be on the road before seven in the morning."] = "在早上七點前上路。"
L["Be on the road between midnight and four o'clock."] = "在午夜到凌晨四點之間上路。"
L["Bloodbath"] = "血洗"
L["Busy Bee"] = "勤勞的蜜蜂"
L["Capital Tourist"] = "首都觀光客"
L["Capitals"] = "首都"
L["Click for all landmarks."] = "點擊查看所有名勝。"
L["Click for the map of this region."] = "點擊查看此區域的地圖。"
L["Click to open this part of the book."] = "點擊翻開本書的這個部分。"
L["Collection"] = "收藏"
L["Combat"] = "戰鬥"
L["Complete %d quests in a single day."] = "在一天內完成%d個任務。"
L["Complete %d quests."] = "完成%d個任務。"
L["Complete!"] = "全部完成！"
L["Curiosities"] = "奇聞軼事"
L["Dark places, rich rewards"] = "幽暗之地，豐厚獎賞"
L["Defeat %d bosses."] = "擊敗%d個首領。"
L["Destination of the day"] = "今日目的地"
L["Devoted"] = "全心投入"
L["Die %d times and rise again."] = "死亡%d次並重新站起來。"
L["Die %d times in a single day."] = "在一天內死亡%d次。"
L["Discover %d places."] = "發現%d個地點。"
L["Do business with %d merchants."] = "與%d位商人做生意。"
L["Dungeons"] = "地城"
L["Eager Student"] = "好學不倦"
L["Early Bird"] = "早起的鳥兒"
L["Elite Slayer"] = "菁英殺手"
L["Encounters"] = "相遇"
L["Enter %d dungeons."] = "進入%d座地城。"
L["Epic Fortune"] = "史詩好運"
L["Every journey needs a pause ..."] = "每段旅程都需要停歇……"
L["Exploration"] = "探索"
L["Explored"] = "已探索"
L["Where I have been"] = "我去過的地方"
L["Famous places of Azeroth"] = "艾澤拉斯名勝"
L["Find %d epic items."] = "找到%d件史詩物品。"
L["Find %d landmarks."] = "找到%d處名勝。"
L["Find %d rare items."] = "找到%d件精良物品。"
L["Fortune and craft"] = "財富與技藝"
L["Globetrotter's Day"] = "環遊之日"
L["Group with %d other adventurers."] = "與%d位其他冒險者組隊。"
L["Haggler"] = "殺價高手"
L["Hoarder"] = "囤積者"
L["Homesick"] = "思鄉"
L["Honour earned: %s (%s)"] = "獲得榮譽：%s（%s）"
L["Honour earned: %s"] = "獲得榮譽：%s"
L["Honour points"] = "榮譽點數"
L["Honour"] = "榮譽"
L["Jump %d times."] = "跳躍%d次。"
L["Just one more quest ..."] = "再做一個任務就好……"
L["Keep this diary for %d days."] = "持續記錄這本日記%d天。"
L["Landmark discovered: %s"] = "發現名勝：%s"
L["Landmark"] = "名勝"
L["Landmarks"] = "名勝"
L["Loot %d items."] = "拾取%d件物品。"
L["Marathon"] = "馬拉松"
L["Master of a Craft"] = "技藝大師"
L["Meet %d people."] = "結識%d個人。"
L["Mouse wheel: zoom, drag: move, right click: reset"] = "滑鼠滾輪：縮放，拖曳：移動，右鍵：重設"
L["Next rank: %s"] = "下一階：%s"
L["Night Owl"] = "夜貓子"
L["Not every day is a good day ..."] = "不是每天都是好日子……"
L["Not yet explored"] = "尚未探索"
L["Own %d gold."] = "擁有%d枚金幣。"
L["Phoenix"] = "浴火鳳凰"
L["Play %d days in a row without dying."] = "連續%d天遊戲而不死亡。"
L["Raids"] = "團隊副本"
L["Raise a skill to %d."] = "將一項專業提升到%d。"
L["Reach level %d."] = "達到%d級。"
L["Regions explored"] = "已探索的區域"
L["Regular"] = "常客"
L["Rest at %d places."] = "在%d個地點休息。"
L["Secrets"] = "秘密"
L["Sightseer"] = "觀光客"
L["Slay %d creatures in a single day."] = "在一天內擊殺%d個生物。"
L["Slay %d creatures."] = "擊殺%d個生物。"
L["Slay %d elite creatures."] = "擊殺%d個菁英生物。"
L["Slay %d of a single kind."] = "擊殺同一種生物%d次。"
L["Slay %d rare creatures."] = "擊殺%d個稀有生物。"
L["So many roads, so little time ..."] = "路途這麼多，時間這麼少……"
L["Some honours stay hidden until I find them."] = "有些榮譽在我找到之前都是隱藏的。"
L["Spend %d hours in the world on a single day."] = "在一天內於世界中度過%d小時。"
L["Spend %d hours in the world."] = "在世界中度過%d小時。"
L["Take %d flights."] = "搭乘%d次飛行。"
L["Talk to the same person %d times."] = "與同一個人交談%d次。"
L["The early bird catches the worm ..."] = "早起的鳥兒有蟲吃……"
L["The purse over the days"] = "錢袋的每日變化"
L["There is no place like home ..."] = "金窩銀窩，不如自己的狗窩……"
L["This game client knows none of the landmarks."] = "此遊戲用戶端不認得任何名勝。"
L["Towns of Kalimdor"] = "卡林多的地點"
L["Towns of the Eastern Kingdoms"] = "東部王國的地點"
L["Trade with %d players."] = "與%d位玩家交易。"
L["Up, up and away ..."] = "飛向高空……"
L["Use the hearthstone %d times."] = "使用爐石%d次。"
L["Visit %d capital cities."] = "造訪%d座首都。"
L["Visit %d regions in a single day."] = "在一天內造訪%d個區域。"
L["Visit %d regions."] = "造訪%d個區域。"
L["Visit %d trainers."] = "拜訪%d位訓練師。"
L["Walk %d kilometres."] = "徒步走%d公里。"
L["Well Rested"] = "精神飽滿"
L["What is left to discover"] = "仍待發現之處"
L["When the moon stands highest ..."] = "當月亮升到最高時……"
L["Wings of the World"] = "世界之翼"
L["I have not seen this place yet."] = "我還沒有見過這個地方。"
L["I have seen every landmark. Remarkable!"] = "我已看遍所有名勝。了不起！"
L["days"] = "天"
L["done"] = "完成"
L["given up"] = "放棄"
L["kills"] = "擊殺"
L["open"] = "進行中"

-- treasure album, wanted posters
L["WANTED"] = "懸賞通緝"
L["of %d kinds"] = "/ %d種"
L["Next mark: %d slain"] = "下個目標：擊殺%d"
L["Every mark reached"] = "所有目標已達成"
L["Uncommon"] = "優秀"
L["Epic"] = "史詩"
L["Legendary"] = "傳說"

-- tasks of the day, pop-ups, week in review
L["Slay %d creatures today."] = "今天擊殺%d個生物。"
L["Complete %d quests today."] = "今天完成%d個任務。"
L["Meet %d new people."] = "結識%d個新朋友。"
L["Discover %d new places."] = "發現%d個新地點。"
L["Walk %d kilometres today."] = "今天徒步走%d公里。"
L["Find an uncommon or better item."] = "找到一件優秀或更好品質的物品。"
L["Visit the landmark %s."] = "造訪名勝：%s。"
L["Set foot in %s."] = "踏上%s的土地。"
L["Task of the day done: %s"] = "今日目標達成：%s"
L["All tasks of the day done! %d days in a row."] = "今日目標全部達成！連續%d天。"
L["All tasks of the day done!"] = "今日目標全部達成！"
L["Tasks of the day"] = "今日目標"
L["Task of the day"] = "今日目標"
L["Dungeon Crawler"] = "地城探險家"
L["Finish %d dungeon runs."] = "完成%d次地城探險。"
L["Diligent"] = "勤奮"
L["Do all tasks of the day on %d days."] = "累計%d天達成所有今日目標。"
L["Dutiful"] = "盡責"
L["Do all tasks of the day %d days in a row."] = "連續%d天達成所有今日目標。"
L["Open the diary"] = "翻開日記"
L["Close"] = "關閉"
L["The week in review"] = "本週回顧"
L["Creatures slain"] = "擊殺生物"
L["Levels"] = "等級"
L["Kilometres"] = "公里"
L["New places"] = "新地點"
L["New regions"] = "新區域"
L["Honours"] = "榮譽"
L["Best day"] = "最佳的一天"
L["The book waits for new stories."] = "這本書等待著新的故事。"
L["Show a note for new discoveries"] = "顯示新發現提示"
L["Weekly look back at login"] = "登入時顯示本週回顧"
L["Show when an item was first found in its tooltip"] = "在物品提示中顯示首次獲得的日期"
L["In the diary: first found on %s"] = "日記：%s首次獲得"
L["from %s"] = "來自%s"

-- records, level timeline, gallery, nemeses, dungeon reports
L["Records"] = "紀錄"
L["The best and the worst of days"] = "最好與最壞的日子"
L["Most creatures slain in a day"] = "單日最多擊殺"
L["Most quests in a day"] = "單日最多任務"
L["Richest day"] = "收入最多的一天"
L["Most experience in a day"] = "單日最多經驗"
L["Longest day in the world"] = "在世界中最長的一天"
L["Longest walk in a day"] = "單日最長徒步"
L["Most places discovered in a day"] = "單日最多新地點"
L["Most new faces in a day"] = "單日最多新面孔"
L["Fastest level"] = "最快的等級"
L["Slowest level"] = "最慢的等級"
L["Longest run without dying"] = "最長不死紀錄"
L["Darkest day"] = "最黑暗的一天"
L["Level timeline"] = "等級時間軸"
L["How long each level took"] = "每個等級花費的時間"
L["Played for these levels"] = "這些等級的遊戲時間"
L["Per level"] = "每級"
L["No level-ups recorded yet."] = "尚未記錄任何升級。"
L["Still on the way."] = "仍在路上。"
L["Reached the next level on day %d."] = "於第%d天升到下一級。"
L["Gallery"] = "畫廊"
L["Moments, painted in the gear of their day"] = "以當日裝備描繪的時刻"
L["The first painting waits for my first great moment."] = "第一幅畫正等待我的第一個偉大時刻。"
L["Nemeses"] = "宿敵"
L["Nemesis number one"] = "頭號宿敵"
L["Nobody has defeated me yet. Long may it last!"] = "還沒有人擊敗過我。願這能持續下去！"
L["Killed me %d times"] = "殺死我%d次"
L["Revenge taken"] = "已報仇"
L["Score unsettled"] = "仇未報"
L["I slew them %d times."] = "我擊殺了他們%d次。"
L["Dungeon reports"] = "地城報告"
L["No dungeon visited yet. The depths are waiting."] = "尚未造訪任何地城。深處正等待著你。"
L["Duration"] = "時長"
L["Fallen"] = "陣亡"
L["The group"] = "隊伍"
L["Me"] = "我"
L["Nobody fell."] = "無人陣亡。"

-- ledger figures, achievement pop-up, blocked functions, quotes
L["Per day"] = "每日平均"
L["Honour earned"] = "獲得榮譽"
L["Landmark discovered"] = "發現名勝"
L["Next tier:"] = "下一階："
L["Every tier earned!"] = "所有階級均已獲得！"
L["The game blocked the function %s. Please tell the author."] = "遊戲封鎖了函式 %s。請通知作者。"
L["This game client does not allow addons to take screenshots. Screenshots at milestones are now switched off."] = "此遊戲客戶端不允許插件擷取畫面。重要時刻的截圖已關閉。"
L['"Here the journey ends, but not the story."'] = '「旅程在此結束，但故事不會。」'

-- first times, family book, time capsule, gatherer's map, task of the week, search, the binding
L["First times"] = "第一次"
L["First time"] = "第一次"
L["Click for all first times."] = "點擊查看所有的第一次。"
L["First creature slain"] = "第一次擊殺"
L["First quest completed"] = "第一個完成的任務"
L["First level up"] = "第一次升級"
L["First uncommon item"] = "第一件優秀物品"
L["First death"] = "第一次死亡"
L["First group"] = "第一次組隊"
L["First elite slain"] = "第一次擊殺精英"
L["First trade"] = "第一次交易"
L["First hearthstone"] = "第一次使用爐石"
L["First landmark"] = "第一處名勝"
L["First honour"] = "第一份榮譽"
L["First rare item"] = "第一件精良物品"
L["First rare creature"] = "第一隻稀有怪"
L["First flight"] = "第一次飛行"
L["First gold coin"] = "第一枚金幣"
L["First dungeon"] = "第一個地城"
L["First boss"] = "第一個首領"
L["First skill at 75"] = "第一項技能達到75"
L["First mount"] = "第一匹坐騎"
L["First epic item"] = "第一件史詩物品"

L["Family book"] = "家族之書"
L["%d characters on this account"] = "此帳號共有%d個角色"
L["me"] = "我"
L["Last seen %s"] = "最後上線：%s"
L["Who got there first?"] = "誰先做到？"
L["Once I log in with my other characters, they will appear here."] = "只要我用其他角色登入一次，他們就會出現在這裡。"

L["Time capsule"] = "時光膠囊"
L["Letters to my future self"] = "寫給未來的自己"
L["Dear me, when you read this ..."] = "親愛的我，當你讀到這封信時……"
L["Seal the letter and open it ..."] = "封好這封信，在……開啟"
L["in a week"] = "一週後"
L["in a month"] = "一個月後"
L["at level %d"] = "%d級時"
L["Until then the letter stays sealed. Not even I can read it."] = "在那之前信會一直封著，連我自己也看不到。"
L["No letters yet."] = "還沒有信。"
L["Written on day %d, at level %d"] = "寫於第%d天，%d級時"
L["Opened on %s"] = "於%s開啟"
L["Sealed, opens on day %d"] = "已封存，第%d天開啟"
L["Sealed, opens at level %d"] = "已封存，%d級時開啟"
L["in %d days"] = "還有%d天"
L["A letter for later was sealed."] = "封好了一封寫給以後的信。"
L["A letter from the past has opened."] = "一封來自過去的信開啟了。"
L["Click to read the letter."] = "點擊閱讀這封信。"

L["Gatherer's map"] = "採集地圖"
L["Herbalism"] = "草藥學"
L["Mining"] = "採礦"
L["Skinning"] = "剝皮"
L["Fishing"] = "釣魚"

L["Task of the week"] = "本週目標"
L["Task of the week done: %s"] = "本週目標完成：%s"
L["Click for the next goals."] = "點擊查看下一個目標。"
L["Slay %d creatures this week."] = "本週擊殺%d隻怪物。"
L["Complete %d quests this week."] = "本週完成%d個任務。"
L["Walk %d kilometres this week."] = "本週步行%d公里。"
L["Meet %d new people this week."] = "本週結識%d個新朋友。"
L["Visit %d different regions this week."] = "本週造訪%d個不同的區域。"
L["Earn %d honour tiers this week."] = "本週達成%d個榮譽階段。"
L["Finish a dungeon run this week."] = "本週完成一次地城探險。"
L["Find %d new landmarks this week."] = "本週找到%d處新的名勝。"
L["Week by Week"] = "一週又一週"
L["Complete %d tasks of the week."] = "完成%d次本週目標。"

L["Search the diary"] = "搜尋日記"
L["%d more results, type a little more"] = "還有%d個結果，請再多輸入一些"

L["The binding"] = "書封"
L["Corner studs"] = "護角"
L["none yet"] = "還沒有"
L["Next metal at %d honour points (now %d)."] = "下一種金屬需要%d榮譽點數（目前%d）。"
L["Gems"] = "寶石"
L["One gem for every ten honour tiers (now %d)."] = "每十個榮譽階段一顆寶石（目前%d）。"
L["Gold marks on the spine"] = "書脊上的燙金"
L["One for every ten levels."] = "每十級一個。"

-- the bookplate on the endpaper
L["FROM THE LIBRARY OF"] = "藏書人"

-- sayings of the day (start page)
L["SAYING OF THE DAY"] = "每日一句"
L["Whoever wanders, gathers stories."] = "行旅之人，收集故事。"
L["Every road starts at your own door."] = "每條路都從自家門口開始。"
L["A full pack is light when the heart is lighter."] = "心情輕鬆，滿滿的行囊也不重。"
L["Maps show the way, but only feet know it."] = "地圖指出方向，真正認得路的是雙腳。"
L["The longest journey is the one you never write down."] = "最漫長的旅程，是從未寫下的那一段。"
L["Ink fades slower than memory."] = "墨水褪色得比記憶還慢。"
L["A good campfire turns strangers into companions."] = "一堆好營火，能讓陌生人成為同伴。"
L["The mountain does not care how tired you are. Just keep going."] = "山不在乎你有多累，只在乎你有沒有繼續走。"
L["Today's detour is tomorrow's best story."] = "今天繞的遠路，就是明天最好的故事。"
L["Gold comes and goes, the story stays."] = "金幣來來去去，故事會留下來。"
L["Count the days by friends, not by miles."] = "用朋友來數日子，而不是用里程。"
L["Even the smallest kobold guards a candle for someone."] = "再小的狗頭人，也在為某人守著一根蠟燭。"
L["Resting is part of the road."] = "休息也是旅程的一部分。"
L["Fear is a map with too many blank spots."] = "恐懼是一張空白太多的地圖。"
L["Every scar has a page in this book."] = "每一道傷疤，在這本書裡都有一頁。"
L["Look back now and then. The view is part of the journey."] = "偶爾回頭看看，風景也是旅程的一部分。"
L["The wise traveller asks the innkeeper first."] = "聰明的旅人，會先去問旅店老闆。"
L["Rain on the road, sunshine in the story."] = "路上下著雨，故事裡出著太陽。"
L["Whoever never falls never learns to get up."] = "從不跌倒的人，學不會站起來。"
L["A quest half done is still a step forward."] = "做到一半的任務，也是向前的一步。"
L["The horizon travels with you, which is why it never gets dull."] = "地平線跟著你旅行，所以永遠不會無聊。"
L["Write it down, or it never happened."] = "寫下來，不然就等於沒發生過。"
L["Old boots know more than new maps."] = "舊靴子懂的比新地圖還多。"
L["Courage is being afraid and saddling up anyway."] = "勇氣就是害怕，卻還是套上馬鞍。"
L["Tomorrow the road will still be there. Tonight the fire is warm."] = "明天路還在那裡，今晚的營火正暖。"
L["A traveller's purse is light, a traveller's diary is heavy."] = "旅人的錢袋很輕，日記卻很重。"
L["The best places are on no map."] = "最好的地方，都不在任何地圖上。"
L["Every hero once did not know the way."] = "每個英雄，都曾經不認得路。"
L["Share your bread, and the road shares its secrets."] = "分享你的麵包，道路就會分享它的秘密。"
L["The story is not over while a page is still blank."] = "只要還有空白的一頁，故事就沒有結束。"

-- covered cards in the bestiary: kinds your other characters know
L["Not yet discovered"] = "尚未發現"
L["Known to %s"] = "%s已經認識這種怪物"
L["%d to discover"] = "還有%d種未發現"
L["in the east"] = "東部"
L["in the south-east"] = "東南部"
L["in the south"] = "南部"
L["in the south-west"] = "西南部"
L["in the west"] = "西部"
L["in the north-west"] = "西北部"
L["in the north"] = "北部"
L["in the north-east"] = "東北部"
L["in the middle"] = "中部"
L["Screenshots at milestones: on"] = "重要時刻截圖：開啟"
L["Screenshots at milestones: off"] = "重要時刻截圖：關閉"
L["Demo mode is off."] = "示範模式已關閉。"
L["Demo mode is on. Nothing you do now is written into your diary. Type /wfd demo again to leave."] = "示範模式已開啟。現在做的事不會寫進你的日記，再輸入一次 /wfd demo 即可離開。"
L["I have died, but who did it slipped past the diary."] = "我已經倒下過，但是誰下的手，日記沒能記下。"
L["Angler"] = "釣客"
L["Raise Fishing to %d."] = "將釣魚提升到%d。"
L["Big Catch"] = "滿載而歸"
L["Catch %d fish."] = "釣到%d條魚。"
L["Field Medic"] = "戰地醫護"
L["Raise First Aid to %d."] = "將急救提升到%d。"
L["Camp Cook"] = "營地廚師"
L["Raise Cooking to %d."] = "將烹飪提升到%d。"
L["Sighted, not yet slain"] = "已發現，尚未擊殺"
L["perhaps %s"] = "也許在%s"
L["I have been %s of this area least of all. Something may still be waiting there."] = "這一帶我最少去的是%s，那裡或許還有東西在等著我。"
L["Defeat a boss."] = "擊敗一個首領。"
L["Slay a rare creature."] = "擊殺一隻稀有怪物。"
L["Slay an elite creature."] = "擊殺一隻精英怪物。"
L["Visit a capital city."] = "造訪一座主城。"
L["Enter a dungeon."] = "進入一個地城。"
L["Take a flight."] = "搭乘一次飛行。"
L["Group with another adventurer."] = "與另一位冒險者組隊。"
L["Visit a trainer."] = "拜訪一位訓練師。"
L["Trade with another player."] = "與另一位玩家交易。"
L["Complete a quest."] = "完成一個任務。"
L["Die once and rise again."] = "死亡一次並重新站起來。"
L["Finish a dungeon run."] = "完成一次地城探索。"
L["Do all tasks of the day on one day."] = "在一天內完成當天所有任務。"
L["Complete a task of the week."] = "完成一項每週任務。"
L["Find a rare item."] = "找到一件稀有物品。"
L["Find an epic item."] = "找到一件史詩物品。"
L["Dear me, if you are reading this, you made it through the first week. Did you ever find out who was stealing the candles in the mine?"] = "親愛的我：如果你正在讀這封信，代表你撐過了第一週。你後來查出是誰在礦坑裡偷蠟燭了嗎？"
L["Marker set on the map: %s (%d, %d)"] = "已在地圖上標記：%s（%d, %d）"
L["No marker can be set on this map."] = "這張地圖無法設置標記。"
L["Click to set a marker on the map."] = "點擊以在地圖上設置標記。"
L["Right-click for the map of this region."] = "右鍵點擊：查看此區域的地圖"
L["1 kind"] = "1種"
L["Discover a new place."] = "發現一個新地點。"
L["Walk one kilometre today."] = "今天走一公里。"
L["Just play, I'll write along. Every day you play becomes a page in this book."] = "盡情去玩吧，我會一路記下來。你玩的每一天都會變成這本書的一頁。"
L["Discover %d flight paths."] = "發現%d條飛行路線。"
L["A sketch: %d more and it is in colour."] = "素描：再 %d 隻就會上色。"
L["%d more and I am a connoisseur."] = "再 %d 隻我就能成為行家。"
L["Connoisseur of this kind"] = "此物種的行家"
L["First slain on day %d"] = "第 %d 天首次擊殺"
L["Best loot"] = "最佳戰利品"
L["Got me once."] = "曾擊倒我一次。"
L["Got me %d times."] = "曾擊倒我 %d 次。"
L["CONNOISSEUR"] = "行家"
L["Connoisseur"] = "行家"
L["Right-click to close."] = "右鍵點擊即可關閉。"
L["bookmark"] = "書籤"
L["Goals and honour"] = "目標與榮譽"
L["The world"] = "世界"
L["Hunt and loot"] = "狩獵與戰利品"
L["People and money"] = "人物與錢財"
L["Keepsakes"] = "紀念"
L["Best find for every slot"] = "每個部位的最佳發現"
L["worn right now"] = "目前穿戴中"
L["Click to show only these."] = "點擊只顯示這些。"
L["Click to show all again."] = "點擊再次顯示全部。"
L["Ctrl-click to set or remove a bookmark here."] = "Ctrl-點擊在此放置或移除書籤。"
L["Click to open, right-click to remove."] = "點擊翻開，右鍵移除。"
L["I am here."] = "我在這裡。"
L["Click for the hunting grounds of this area."] = "點擊查看此地區的獵場。"
L["%d more, then in colour"] = "再 %d 隻就上色"
L["%d more, then a connoisseur"] = "再 %d 隻就成為行家"
L["%d kinds, %d slain"] = "%d 種，擊殺 %d"
L["Hunting grounds"] = "狩獵場"
L["Versatile Hunter"] = "多才多藝的獵人"
L["Slay creatures of %d different types."] = "擊殺 %d 種不同類型的生物。"
L["Slay 50 of each of %d kinds."] = "擊殺 %d 個物種各 50 隻。"
L["Slay 50 of one kind."] = "擊殺同一物種 50 隻。"
L["Quick on its feet, but it never looks back."] = "腳程飛快，卻從不回頭。"
L["Its pelt would fetch a fair price in town."] = "牠的毛皮在城裡能賣個好價錢。"
L["Talks big, fights small."] = "口氣很大，身手很小。"
L["Carried more coins than sense."] = "身上的錢幣比腦子還多。"
L["Smells worse than it fights."] = "聞起來比打起來更可怕。"
L["Dead once already. Twice is a habit."] = "早就死過一次了，兩次就成了習慣。"
L["Burning eyes, burning temper."] = "燃燒的雙眼，火爆的脾氣。"
L["Whoever summoned this one owes me an apology."] = "召喚牠的人欠我一個道歉。"
L["Not alive, not dead, simply angry."] = "不生不死，只是憤怒。"
L["Left nothing behind but a puddle of fury."] = "只留下一灘怒火。"
L["Scales like armour. Mind the tail."] = "鱗片如鎧甲，小心尾巴。"
L["One day I will face its big brothers."] = "總有一天我會面對牠的兄長們。"
L["The ground shook long after it fell."] = "牠倒下後，大地仍震動許久。"
L["Big enough to have its own weather."] = "大到有自己的天氣。"
L["Gnomish work, no doubt. Loud and leaky."] = "肯定是地精的手藝，又吵又漏。"
L["It sparked, it whirred, it stopped."] = "它冒火花，它嗡嗡作響，然後停了。"
L["It never stood a chance."] = "牠從來沒有機會。"
L["Small, harmless and now a footnote."] = "小小的、無害的，如今成了一條註腳。"
L["A strange creature. I made a note, just in case."] = "奇怪的生物，我記了下來，以防萬一。"
L["Worth remembering, or at least worth writing down."] = "值得記住，至少值得寫下來。"
L["Back"] = "返回"
L["Size: %d%%"] = "大小：%d%%"
L["Next"] = "下一步"
L["Keys"] = "按鍵"
L["Notifications"] = "通知"
L["Important only"] = "僅重要的"
L["Quiet"] = "靜音"
L["Important: levels, bosses, rare creatures and finds, dungeons, honours and letters."] = "重要事項：等級、首領、稀有生物與發現、地城、榮譽與信件。"
L["Home"] = "Home"
L["End"] = "End"
L["today's entry"] = "今天的記錄"
L["Backspace"] = "Backspace"
L["back"] = "返回"
L["Ctrl + mouse wheel"] = "Ctrl + 滑鼠滾輪"
L["Ctrl + F"] = "Ctrl + F"
L["A key to open the book can be set in the game's key bindings, under AddOns."] = "可以在遊戲的按鍵設定中「插件」分類下指定開啟書本的按鍵。"
L["Right-click to go to a page."] = "右鍵點擊以前往某頁。"
L["%d new since I last read"] = "自上次閱讀以來新增 %d 項"
L["Right-click for the settings."] = "右鍵點擊開啟設定。"
L["Drag to move this button."] = "拖曳以移動此按鈕。"
L["Click to open."] = "點擊以開啟。"
L["Moving code"] = "搬家代碼"
L["This code holds the whole diary of this character. Copy it with Ctrl+C and keep it somewhere safe, for example in a text file. On the other computer, open the same window with \"Read a moving code\" and paste it there."] = "此代碼包含這個角色的整本日誌。用 Ctrl+C 複製，並妥善保存，例如存在文字檔中。在另一台電腦上，用「讀取搬家代碼」開啟視窗並貼上。"
L["The code could not be made."] = "無法產生代碼。"
L["%d days, %d characters. Now press Ctrl+C."] = "%d 天，%d 個字元。現在按下 Ctrl+C。"
L["Read a moving code"] = "讀取搬家代碼"
L["Paste the moving code of this character with Ctrl+V. The diary written on this computer is then replaced by the one from the code, and the interface is reloaded."] = "用 Ctrl+V 貼上這個角色的搬家代碼。這台電腦上的日誌會被代碼中的日誌取代，並重新載入介面。"
L["Waiting for a code ..."] = "等待代碼……"
L["Replace the diary and reload"] = "取代日誌並重新載入"
L["This is not a moving code of the diary."] = "這不是日誌的搬家代碼。"
L["The code is damaged or incomplete. Copy it again, all of it."] = "代碼已損壞或不完整。請重新完整複製。"
L["Diary of %s (%s), %d days, %d kinds of creatures, %d people."] = "%s（%s）的日誌，%d 天，%d 種生物，%d 位人物。"
L["Careful: this code belongs to %s, but you are playing %s."] = "注意：此代碼屬於 %s，但你正在使用 %s。"
L["The diary of this character on this computer will be replaced."] = "這台電腦上此角色的日誌將被取代。"
L["Leave demo mode first."] = "請先離開示範模式。"
L["moving code of this character"] = "此角色的搬家代碼"
L["read a moving code"] = "讀取搬家代碼"
L["Moving to another computer"] = "搬到另一台電腦"
L["Make a moving code"] = "產生搬家代碼"
L["Or simply take the WTF folder of the game with you: it holds the diaries of all characters."] = "或者直接帶走遊戲的 WTF 資料夾：裡面有所有角色的日誌。"
L["A small window with today's figures, the tasks and the honours closest to their next tier. Drag it by its title, fold it with the minus."] = "一個小視窗，顯示今天的數字、任務，以及最接近下一階的榮譽。拖曳標題可移動，按減號可收合。"
L["Appearance"] = "外觀"
L["Click to open the diary there."] = "點擊以在該處開啟日誌。"
L["Fold in or out"] = "收合或展開"
L["Leather and gold"] = "皮革與金飾"
L["Modern"] = "現代"
L["Next honours"] = "下一個榮譽"
L["Online"] = "在線"
L["Show the companion beside the game"] = "在遊戲旁顯示隨行視窗"
L["Size of the writing"] = "文字大小"
L["Strong contrast"] = "高對比"
L["Style of the book"] = "書本風格"
L["The companion can be shown again in the settings or with /wfd companion."] = "可以在設定中或用 /wfd companion 再次顯示隨行視窗。"
L["km"] = "公里"
L["show or hide the companion"] = "顯示或隱藏隨行視窗"
L["The diary found here belonged to an earlier character of the same name. It has been put aside and a new diary has been started for you. |cffffd100/wfd restore|r brings it back."] = "這裡原有的日記屬於先前一個同名角色。它已另外保存，並為你開始了一本新的日記。輸入 |cffffd100/wfd restore|r 可以取回。"
L["bring back the diary put aside"] = "取回另外保存的日記"
L["No diary has been put aside."] = "沒有另外保存的日記。"
L["The diary put aside is back. The interface is reloaded."] = "另外保存的日記已取回。介面將重新載入。"

-- Angler's log
L["Angler's log"] = "釣魚日誌"
L["A collector's album of everything the line brought up"] = "釣線所釣起一切事物的收藏圖鑑"
L["Land %d different catches."] = "釣起 %d 種不同的漁獲。"
L["Casts"] = "拋竿"
L["Fish"] = "魚"
L["Treasure"] = "寶物"
L["Junk"] = "雜物"
L["Odds and ends"] = "其他"
L["Nothing has bitten yet."] = "還沒有任何東西上鉤。"
L["Waters and tackle"] = "水域與釣具"
L["Where it bites, and what I fished with"] = "哪裡會上鉤，以及我用什麼釣"
L["Waters"] = "水域"
L["%d caught in %d casts"] = "拋竿 %d 次，釣到 %d 件"
L["Tackle"] = "釣具"
L["%d casts"] = "拋竿 %d 次"
L["No fishing pole seen yet."] = "還沒有看過釣竿。"
L["Casts with a lure"] = "使用魚餌的拋竿"
L["Casts in all"] = "拋竿總數"
L["CAUGHT"] = "已釣獲"
L["Caught"] = "已釣獲"
L["Of all catches"] = "佔所有漁獲"
L["First catch"] = "首次釣獲"
L["Last catch"] = "最近釣獲"
L["On a lure"] = "使用魚餌"
L["WHERE IT BIT"] = "上鉤地點"
L["Next mark: %d caught"] = "下一個目標：釣到 %d 件"
L["New catch: %s"] = "新的漁獲：%s"
L["Catch"] = "漁獲"
L["Fish Lore"] = "魚類通"
L["Fishing pole"] = "釣竿"
L["Lure"] = "魚餌"
L["Fishing gear"] = "釣魚裝備"

-- 0.1.11: the today page, group pages, dog-ears, search filters, the companion's offer
L["Click to go to a page."] = "點擊可跳到指定頁。"
L["Right-click for the contents."] = "右鍵點擊前往目錄。"
L["Click to set a bookmark here."] = "點擊在此放上書籤。"
L["Click to remove the bookmark."] = "點擊移除書籤。"
L["All %d bookmarks are in use. Remove one first."] = "%d 個書籤都已使用。請先移除一個。"
L["Before the diary"] = "日記之前"
L["open a part: today, bestiary, honour, ledger, atlas, settings ... or a day number"] = "開啟某個部分：today、bestiary、honour、ledger、atlas、settings…… 或日數"
L["Parchment"] = "羊皮紙"
L["Parchment is bright, like old quest paper."] = "羊皮紙明亮，如同舊任務紙張。"
L["General"] = "一般"
L["Tasks"] = "目標"
L["Day, week and month"] = "每日、每週與每月"
L["Perfect days"] = "完美的日子"
L["Longest run"] = "最長連續"
L["Tasks done"] = "完成的目標"
L["Weeks done"] = "完成的週數"
L["Months done"] = "完成的月數"
L["Task of the month"] = "本月目標"
L["Task of the month done: %s"] = "本月目標完成：%s"
L["Slay %d creatures this month."] = "本月擊殺%d隻怪物。"
L["Complete %d quests this month."] = "本月完成%d個任務。"
L["Walk %d kilometres this month."] = "本月步行%d公里。"
L["Meet %d new people this month."] = "本月結識%d個新朋友。"
L["Visit %d different regions this month."] = "本月造訪%d個不同的區域。"
L["Earn %d honour tiers this month."] = "本月達成%d個榮譽階段。"
L["Finish %d dungeon runs this month."] = "本月完成%d次地城探險。"
L["Find %d new landmarks this month."] = "本月找到%d處新的名勝。"
L["Waypoint set: %s"] = "已設定路徑點：%s"
L["Map controls"] = "地圖操作"
L["Mouse wheel: zoom"] = "滑鼠滾輪：縮放"
L["Drag: move the map"] = "拖曳：移動地圖"
L["Right click: reset"] = "右鍵點擊：重設"
L["New since I last read"] = "上次閱讀後的新內容"
L["Nothing new since I last read."] = "上次閱讀後沒有新內容。"
L["Fills as soon as there is something to tell."] = "一有故事可寫，這裡就會充實起來。"
L["%d new moments"] = "%d個新時刻"
L["Names from the game (places, creatures, items) stay in the language of the game client."] = "來自遊戲的名稱（地點、生物、物品）會維持遊戲用戶端的語言。"

L["%d days, %d kills, %d quests"] = "%d天，擊殺%d，任務%d"

-- memories and anniversaries
L["A memory"] = "回憶"
L["Read that day (day %d)"] = "閱讀那一天（第%d天）"
L["The diary's birthday"] = "日記的生日"
L["%d hours in the world"] = "在這個世界%d小時"
L["Anniversary"] = "紀念日"
L["Nothing from earlier days to remember today."] = "今天沒有可以回顧的往日記錄。"
L["A memory as a note at login"] = "登入時以便箋顯示回憶"
L["show today's memory again"] = "再次顯示今天的回憶"
loc.narrator.memory = {
    years = "%d年前的今天",
    days = "%d天前",
    intro = {
        "%s，我在%s。",
        "%s，我的路途經過%s。",
    },
    first = "還有一個第一次：%s。",
}
loc.narrator.jubilee = {
    born = "寫下這本日記的第一頁，已經是%d年前的事了。",
    hours = "在這個世界已經待了%d小時。走了好長一段路。",
    level = "%d年前的這個時候，我升到了%d級。",
}

-- fate: every death
L["Fate"] = "命運"
L["Every fall on the way"] = "旅途中的每一次倒下"
L["Places of death"] = "死亡地點"
L["Last death"] = "最近一次死亡"
L["Every death"] = "所有死亡"
L["Cause unknown"] = "原因不明"
L["Group: %d"] = "隊伍：%d人"
L["Stubborn"] = "不屈"
L["Defeat a foe that has defeated me three times."] = "擊敗一個曾三次擊敗我的敵人。"

-- the journey replayed on the atlas
L["My journey, day by day"] = "我的旅程，一天一天"
L["Day by day, from the first step to today."] = "一天又一天，從第一步到今天。"
L["Pause"] = "暫停"
L["Keep the picture"] = "留下這張圖"
L["Drag to go to a day."] = "拖曳以跳到某一天。"
L["Esc ends the replay."] = "按Esc結束播放。"
L["This game client does not allow addons to take screenshots."] = "此遊戲用戶端不允許插件擷取螢幕畫面。"
L["kill"] = "擊殺"
L["day"] = "天"
L["Nothing slain here yet."] = "這裡還沒有擊殺過任何生物。"
L["No places discovered here yet."] = "這裡還沒有發現任何地點。"
L["Every first, with its day and place"] = "每一個第一次，連同日子與地點"
L["Leather and gold is the classic book. Modern is flat and calm, strong contrast makes all writing brighter."] = "皮革與金飾是經典的書。現代風格簡潔沉穩，高對比讓所有文字更亮。"
L["Still to come"] = "尚未達成"
L["%d still to find"] = "尚有 %d 處待發現"
L["No nemesis yet: nobody has defeated me so far."] = "還沒有死對頭：到目前為止沒有人擊敗過我。"
L["Data"] = "資料"
L["Library"] = "圖書館"
L["Books I read along the way"] = "旅途中讀過的書"
L["Book"] = "書"
L["Note"] = "便條"
L["Plaque"] = "石碑"
L["%d books on the shelf"] = "書架上有%d本書"
L["To read later"] = "稍後閱讀"
L["The shelf is empty. Every book, note and plaque I read will stand here."] = "書架還是空的。我讀過的每本書、每張便條和每塊石碑都會放在這裡。"
L["Pages are missing: read the rest to complete this book."] = "缺少頁面：讀完其餘部分即可補全這本書。"
L["Read by %s on %s"] = "%s 於 %s 閱讀"
L["Read later"] = "稍後閱讀"
L["Bookworm"] = "書蟲"
L["Read %d books, notes and plaques."] = "閱讀%d本書、便條或石碑。"
L["Read a book, a note or a plaque."] = "閱讀一本書、一張便條或一塊石碑。"
L["Scholar"] = "學者"
L["Read %d books to the last page."] = "把%d本書讀到最後一頁。"
L["Read a book to the last page."] = "把一本書讀到最後一頁。"
L["My title"] = "我的稱號"
L["In the showcase"] = "在展示櫃中"
L["Showcase"] = "展示櫃"
L["Click to make this my title."] = "點擊以設為我的稱號。"
L["Click to give up this title."] = "點擊以放下這個稱號。"
L["Right-click to put it in the showcase."] = "右鍵點擊放入展示櫃。"
L["Right-click to take it out of the showcase."] = "右鍵點擊從展示櫃取出。"
L["Steel sharpened, name written down."] = "鋼已磨利，名字已記下。"
L["The road is longer, and so is the map."] = "路越走越長，地圖也越來越大。"
L["Strangers become faces in the book."] = "陌生人成了書中的面孔。"
L["Another line in the story of this life."] = "這段人生的故事又添一行。"
L["Not every treasure shines at first."] = "不是每件寶物一開始就閃閃發光。"
L["Some pages only open for the curious."] = "有些書頁只對好奇的人敞開。"
L["Hall of fame"] = "名人堂"
L["Goal reached"] = "目標達成"
L["Savings goal"] = "儲蓄目標"
L["Set a savings goal"] = "設定儲蓄目標"
L["Click to change the goal."] = "點擊以更改目標。"
L["Right-click to take the goal away."] = "右鍵點擊以移除目標。"
L["My own goals"] = "我的目標"
L["Remove this goal"] = "移除這個目標"
L["What I want to do next goes here, ticked off when it is done."] = "我接下來想做的事寫在這裡，完成後打勾。"
L["Add a goal"] = "新增目標"
L["What do I want to do next?"] = "我接下來想做什麼？"
L["%d days with entries"] = "有紀錄的天數：%d"
L["%d levels gained"] = "獲得等級：%d"
L["A year of travel in figures"] = "用數字看旅程的一年"
L["Best month: %s with %d kills"] = "最佳月份：%s，擊殺%d"
L["Busiest day: %s with %d kills"] = "最忙碌的一天：%s，擊殺%d"
L["Days"] = "天數"
L["Month by month"] = "逐月回顧"
L["The first year is still being written."] = "第一年仍在書寫中。"
L["Time online: %s"] = "上線時間：%s"
L["Year %d"] = "%d年"
L["Year book"] = "年鑑"
L["If you enjoy the diary, you can support its development:"] = "如果你喜歡這本日記，歡迎支持它的開發："
L["Support"] = "支持"
L["%d mounts"] = "%d匹坐騎"
L["%d rides"] = "%d次騎乘"
L["%d factions"] = "%d個陣營"
L["%d years ago today, %s brought me down in %s."] = "%d年前的今天，%s在%s將我擊倒。"
L["%d years ago today I fell in %s."] = "%d年前的今天，我在%s倒下。"
L["First ridden on day %d"] = "第%d天首次騎乘"
L["Into the chat"] = "傳到聊天"
L["Most days were: %s (%d)"] = "最多的日子是：%s（%d）"
L["Mounts"] = "坐騎"
L["My week: %d kills, %d quests, %s km, %d levels, %d new places."] = "我的一週：擊殺%d、任務%d、%s公里、升級%d次、新地點%d處。"
L["Narrow down the days: z:region  lv:20-30  d:30 (the last 30 days)"] = "篩選日子：z:地區  lv:20-30  d:30（最近30天）"
L["Reputation"] = "聲望"
L["Reputation steps up: %d"] = "聲望提升次數：%d"
L["Seen on day %d as %s"] = "第%d天見到，當時為%s"
L["The copy from before the update to version %s is back. The interface is reloaded."] = "版本%s更新前的備份已恢復。介面將重新載入。"
L["The first ride is still to come."] = "第一次騎乘還在等著你。"
L["There is no copy from before an update."] = "沒有更新前的備份。"
L["A day of battle"] = "戰鬥之日"
L["A day on the road"] = "旅途之日"
L["A day of quests"] = "任務之日"
L["A day of fortune"] = "幸運之日"
L["A quiet day"] = "平靜之日"
L["A day of mourning"] = "哀悼之日"
L["Every mount, and the day it was first ridden"] = "每一匹坐騎，以及第一次騎乘的那一天"
L["How the factions came to see me"] = "各陣營如何認識我"
L["bring back the copy from before the last update"] = "恢復上次更新前的備份"
L["Drag to move."] = "拖曳以移動。"
L["The notes are back at the top of the screen."] = "提示已回到畫面上方。"
L["put the notes back at the top of the screen"] = "把提示放回畫面上方"
L["Show a note to move it"] = "顯示提示以便移動"
L["Put the notes back at the top"] = "把提示放回上方"
L["Pop-up notes"] = "彈出提示"
L["Mouse wheel changes the size."] = "滑鼠滾輪可調整大小。"
L["A memory on Start"] = "首頁上的回憶"
L["All landmarks"] = "所有名勝"
L["All tasks and own goals"] = "所有目標與自訂目標"
L["Bookmarks"] = "書籤"
L["Change the language?"] = "要切換語言嗎？"
L["Collections"] = "收藏"
L["Commands"] = "指令"
L["Continue reading: %s"] = "繼續閱讀：%s"
L["Corner at the bottom right"] = "右下角"
L["Ctrl + mouse wheel changes the size of everything."] = "Ctrl + 滑鼠滾輪可調整整體大小。"
L["Drag to change the size of the window."] = "拖曳以調整視窗大小。"
L["Escape"] = "Esc"
L["Every honour is at its highest tier."] = "所有榮譽都已達最高階。"
L["Every landmark seen"] = "所有名勝皆已造訪"
L["Gold today"] = "今日金錢"
L["Help"] = "說明"
L["It can no longer be moved or resized by mistake."] = "這樣就不會不小心移動或改變大小。"
L["Keys while the mouse is over the window"] = "滑鼠位於視窗上時的按鍵"
L["Keys, mouse and commands"] = "按鍵、滑鼠與指令"
L["Language, export, moving, demo"] = "語言、匯出、搬家、示範"
L["Lock the window"] = "鎖定視窗"
L["Mouse"] = "滑鼠"
L["No tasks today."] = "今天沒有目標。"
L["Nothing to remember on this day yet. In a year, this card tells what happened today."] = "這一天還沒有回憶。一年後，這張卡片會告訴你今天發生了什麼。"
L["Open the settings"] = "開啟設定"
L["Read today's entry"] = "閱讀今天的日記"
L["Reload now"] = "立即重新載入"
L["Reset the position and size"] = "重設位置與大小"
L["Right-click a bookmark in the register"] = "在目錄中的書籤上按右鍵"
L["Set a waypoint"] = "設定路標"
L["Show all keys and commands"] = "顯示所有按鍵與指令"
L["Size of the window"] = "視窗大小"
L["Start"] = "首頁"
L["Style, size of the writing, language and data are in the settings of the diary."] = "風格、文字大小、語言與資料都在日記的設定裡。"
L["The window"] = "視窗"
L["closes what lies on top, then the window"] = "先關閉最上層的東西，再關閉視窗"
L["drag to change the size of the window"] = "拖曳以調整視窗大小"
L["drag to move the window"] = "拖曳以移動視窗"
L["list the commands in the chat"] = "在聊天中列出指令"
L["on foot"] = "步行"
L["size of the window"] = "視窗大小"
L["By area"] = "依地區"
L["By kind"] = "依種類"
L["By water"] = "依水域"
L["Closest to the next card"] = "最接近下一張卡"
L["Connoisseurs"] = "行家"
L["Filter by name"] = "依名稱篩選"
L["Kinds"] = "種類"
L["Last slain"] = "最近擊殺"
L["Most caught"] = "最常釣到"
L["Most slain"] = "最常擊殺"
L["Newest first"] = "最新優先"
L["Nothing here yet."] = "這裡還沒有東西。"
L["Nothing matches this choice."] = "沒有符合此選擇的項目。"
L["Previous"] = "上一個"
L["Rare and bosses"] = "稀有與首領"
L["Sketches"] = "素描"
L["Still to find"] = "尚待尋找"
L["To discover"] = "待發現"
L["Where the line was cast, and with what"] = "在哪裡、用什麼拋竿"
L["A to Z"] = "依字母排序"
L["Done"] = "已完成"
L["Flight masters"] = "飛行管理員"
L["Given up"] = "已放棄"
L["Merchants"] = "商人"
L["Met last"] = "最近認識"
L["Most spoken to"] = "最常交談"
L["Open"] = "進行中"
L["Quest givers"] = "任務發布者"
L["Regulars"] = "常客"
L["Trainers"] = "訓練師"
L["Best first"] = "最佳優先"
L["Best per slot"] = "每個部位最佳"
L["By category"] = "依類別"
L["By slot"] = "依部位"
L["Closest to the next tier"] = "最接近下一階"
L["Earned"] = "已獲得"
L["In progress"] = "進行中"
L["Secret"] = "秘密"
L["Tiers"] = "階級"
L["Title"] = "頭銜"
L["Worn now"] = "目前穿著"
L["%d goals at most: tick one off or remove it first."] = "最多 %d 個目標：請先完成或移除一個。"
L["%d new"] = "%d 個新項目"
L["%d parts"] = "%d 個部分"
L["Reload the interface"] = "重新載入介面"
L["Type /reload to finish."] = "輸入 /reload 以完成。"
L["%d bosses"] = "首領 %d 個"
L["%d fallen"] = "倒下 %d 人"
L["By dungeon"] = "依地城"
L["By foe"] = "依敵人"
L["By level"] = "依等級"
L["Creatures"] = "生物"
L["Dungeons, cities and other places of their own"] = "地城、城市及擁有獨立地圖的地點"
L["Fastest first"] = "最快優先"
L["Finds"] = "採集點"
L["First ridden"] = "依首次騎乘"
L["First ride"] = "首次騎乘"
L["Graves"] = "墳墓"
L["Highest standing"] = "聲望最高優先"
L["Most kills"] = "擊殺最多"
L["Most rides"] = "騎乘最多"
L["Most together"] = "最常同行"
L["Nobody fell"] = "無人倒下"
L["Other places"] = "其他地點"
L["Remove"] = "移除"
L["Resting places"] = "休息處"
L["Rides"] = "騎乘次數"
L["Show all %d days"] = "顯示全部 %d 天"
L["Show fewer"] = "顯示較少"
L["Show on the world map"] = "在世界地圖上顯示"
L["With fallen"] = "有人倒下"
L["World map"] = "世界地圖"
L["Chapters"] = "章節"
L["Day %d of %d"] = "第 %d 天，共 %d 天"
L["Day after"] = "後一天"
L["Day before"] = "前一天"
L["Go to day"] = "前往某天"
L["Remove the bookmark"] = "移除書籤"
L["Set a bookmark"] = "放上書籤"
L["Bosses and rares"] = "首領與稀有"
L["Experienced"] = "已經歷"
L["Oldest first"] = "最舊優先"
L["Places"] = "地點"
L["Books"] = "書籍"
L["Found"] = "已找到"
L["Pages are missing"] = "缺少頁面"
L["Plaques"] = "牌匾"
L["Button below a day"] = "某天下方的按鈕"
L["search the diary"] = "搜尋日誌"
L["Change the letter"] = "修改信件"
L["Write a letter"] = "寫一封信"
L["Click to read the week."] = "點擊閱讀這一週。"
L["Click to see them all on Start."] = "點擊在首頁查看全部。"
L["Week after"] = "後一週"
L["Week before"] = "前一週"
L["%d companions removed."] = "已移除 %d 名同伴。"
L["%d companions would be removed (strangers from battlegrounds): %s"] = "將移除 %d 名同伴（戰場上的陌生人）：%s"
L["Choose a style that suits you"] = "選擇適合你的風格"
L["Click for Start."] = "點擊前往首頁。"
L["First steps"] = "第一步"
L["Lock the companion in place"] = "固定同行視窗"
L["Lock the minimap button"] = "固定小地圖按鈕"
L["No companions to remove."] = "沒有需要移除的同伴。"
L["Put the card away"] = "收起卡片"
L["Read a day in the diary"] = "閱讀日誌中的一天"
L["Search the diary (Ctrl + F)"] = "搜尋日誌（Ctrl + F）"
L["Set a bookmark below a day"] = "在某天下方放上書籤"
L["The mouse wheel over its title changes its size."] = "在標題上滾動滑鼠滾輪可改變大小。"
L["Type /wfd cleanup yes to remove them."] = "輸入 /wfd cleanup yes 以移除他們。"
L["find strangers from battlegrounds among the companions"] = "在同伴中找出戰場上的陌生人"
L["list what the game blocked"] = "列出遊戲封鎖的項目"
L["open the look back at the week"] = "開啟一週回顧"
L["Change the goal"] = "更改目標"
L["A week of travel in figures"] = "以數字回顧旅程的一週"
L["In this place the game keeps secret what the creatures look like."] = "在這個地方，遊戲會隱藏生物的外貌。"
L["Place discovered"] = "發現地點"
L["%s already found this place."] = "%s 已經找到這個地點。"
L["Parts"] = "項目"
L["Nothing found under %s."] = "在%s中沒有找到。"
L["Search everywhere (%d)"] = "搜尋全部（%d）"
L["No day fits these filters."] = "沒有符合這些篩選條件的日子。"
L["Nothing found. Try a shorter word, or a name the way the diary writes it."] = "沒有找到。試試較短的詞，或照日記的寫法輸入名稱。"
L["Undo"] = "復原"
L["Bookmark removed: %s"] = "已移除書籤：%s"
L["Bookmark set: %s"] = "已加入書籤：%s"
L["The diary does not know \"%s\"."] = "日記不認得「%s」。"
L["Left / right arrow"] = "左 / 右方向鍵"
L["Up / down arrow, Page up / down"] = "上 / 下方向鍵、Page Up / Down"
L["scroll the open page"] = "捲動目前頁面"
L["Alt + left / right arrow"] = "Alt + 左 / 右方向鍵"
L["back and forward"] = "返回與前進"
L["Mouse buttons 4 and 5"] = "滑鼠按鍵 4 與 5"
L["removes it (the note at the foot can undo it)"] = "移除（下方提示可復原）"
L["Mouse wheel on the companion"] = "在旅伴上滾動滑鼠滾輪"
L["size of the companion"] = "旅伴大小"
L["Mouse wheel on a note"] = "在通知上滾動滑鼠滾輪"
L["size of the notes"] = "通知大小"
L["Right-click a note"] = "右鍵點擊通知"
L["closes it without opening the diary"] = "關閉通知而不開啟日記"
L["Reset filter"] = "重設篩選"
L["No first time yet. They come by themselves while I play."] = "還沒有第一次。玩著玩著它們自然會出現。"
L["When the window opens"] = "開啟視窗時"
L["Start after logging in"] = "登入後顯示首頁"
L["Where I left it"] = "上次離開的地方"
L["Back always leads to where the window was left, also after /reload."] = "返回一律回到上次離開視窗的地方，/reload 之後也一樣。"
L["The cover"] = "封面"
L["Never"] = "永不"
L["Only the very first time"] = "只在第一次"
L["After every login"] = "每次登入後"
L["Switched off, no note comes at all; the diary still writes everything down."] = "關閉後完全不會出現通知；日記仍會記下一切。"
L["Place of the notes"] = "通知位置"
L["Style and writing"] = "風格與文字"
L["Place and size"] = "位置與大小"
L["The companion"] = "旅伴"
L["Backups and tidying up"] = "備份與整理"
L["Bring back the diary put aside"] = "取回擱置的日記"
L["Bring back the copy from before the update"] = "取回更新前的副本"
L["Remove strangers from battlegrounds"] = "移除戰場上的陌生人"
L["A diary is put aside when another character's diary was found here; a copy is kept for 30 days when an update changes how the diary is stored."] = "在這裡發現其他角色的日記時，會把日記擱置；若更新改變了日記的儲存方式，會保留副本 30 天。"
L["Bring back"] = "取回"
L["The diary written now is put aside in its place. The interface is reloaded."] = "目前的日記會改為擱置。介面將重新載入。"
L["%d more"] = "還有%d個"
L["Accepted"] = "接受"
L["Click for the calling card."] = "點擊查看名片。"
L["Click: the report. Right-click: the day."] = "點擊：報告。右鍵：那一天。"
L["Days together"] = "同行的日子"
L["Given"] = "給出"
L["Grouped"] = "組隊"
L["Handed in"] = "交付"
L["Handed in to"] = "交付給"
L["It is written down by itself the first time it happens."] = "第一次發生時會自動記下。"
L["Last trade"] = "最後一次交易"
L["Received"] = "收到"
L["Reward"] = "獎勵"
L["Steps"] = "階段"
L["Trades"] = "交易"
L["All %d quests"] = "全部%d個任務"
L["Click to read the first day of this month."] = "點擊閱讀這個月的第一天。"
L["Click: the report."] = "點擊：報告。"
L["Click to edit."] = "點擊以編輯。"
L["Click: %s"] = "點擊：%s"
L["Edit the goal"] = "編輯目標"
L["Goal removed: %s"] = "已移除目標：%s"
L["The tasks of the day on Start"] = "首頁上的每日任務"
L["Tick off"] = "勾選完成"
L["%d still to come"] = "還有%d個待體驗"
L["A faction is noted as soon as my standing with it changes, and its steps appear here."] = "一旦我在某陣營的聲望改變就會被記下，它的階段會出現在這裡。"
L["Every quest I take is written down here: who gave it, where, and what it brought."] = "我接下的每個任務都會記在這裡：誰給的、在哪裡、帶來了什麼。"
L["Click to show them one by one."] = "點擊逐一顯示。"
L["Every coin I earn or spend is drawn here, day by day."] = "我賺取或花費的每一枚錢幣都會在這裡逐日畫出。"
L["Every creature I slay gets its card here: where it lives, how often it fell, what it left behind."] = "我擊殺的每種生物都會在這裡得到卡片：住在哪裡、倒下幾次、留下什麼。"
L["Every find of uncommon quality or better is kept here, with its day and who dropped it."] = "每件優秀以上品質的發現都會保存在這裡，附上日子和掉落者。"
L["Every visit to a dungeon gets its report: the group, the bosses, the loot, who fell."] = "每次造訪地城都會有報告：隊伍、首領、戰利品、倒下的人。"
L["Fish with a rod anywhere: every new catch gets its card here."] = "隨處用魚竿釣魚：每種新漁獲都會在這裡得到卡片。"
L["No boss fell this time."] = "這次沒有首領倒下。"
L["Not set yet"] = "尚未出現"
L["Nothing worth keeping this time."] = "這次沒有值得保留的東西。"
L["Everyone I speak to gets a calling card here: merchants, trainers, quest givers."] = "與我交談過的每個人都會在這裡得到一張名片：商人、訓練師、任務給予者。"
L["The diary writes itself while I play: every day gets its page, told as a story."] = "日記會在我遊玩時自行書寫：每一天都會得到自己的一頁，以故事講述。"
L["Filter"] = "篩選"
L["No longer read later"] = "取消稍後閱讀"
L["Size of the notes"] = "提示大小"
L["Turn the leaves visibly"] = "顯示翻頁動畫"
L["Notebook"] = "筆記本"
L["New page"] = "新頁面"
L["Untitled"] = "無標題"
L["Remove this page"] = "移除此頁"
L["Page removed."] = "已移除頁面。"
L["Changed %s"] = "修改於 %s"
L["Write here ..."] = "在這裡書寫 ..."
L["Pages"] = "頁面"
L["So far I have slain %d {creature|creatures} of %d {kind|kinds}. I met %s most often."] = "到目前為止我擊殺了 %d 隻生物，共 %d 種。最常遇到的是 %s。"
L["%d {fish|fish} of %d {kind|kinds} have gone onto my hook so far."] = "到目前為止，我的魚鉤上已釣起 %d 條魚，共 %d 種。"
L["I have met %d {person|people} on my way. I talked to %s most often."] = "一路上我遇見了 %d 個人。最常交談的是 %s。"
L["I have finished %d {quest|quests} so far, and %d {is|are} still waiting."] = "到目前為止我完成了 %d 個任務，還有 %d 個在等著。"
L["My diary holds %d {milestone|milestones} from %d {day|days}."] = "我的日記記下了 %d 個里程碑，橫跨 %d 天。"
L["%d of %d first times are behind me."] = "我已經歷了 %d 個第一次，共 %d 個。"
L["%d great {moment hangs|moments hang} in my gallery."] = "我的畫廊裡掛著 %d 個偉大時刻。"
L["I have found %d of %d landmarks."] = "我找到了 %d 處名勝，共 %d 處。"
L["%d {book, note or plaque stands|books, notes and plaques stand} on my shelf."] = "我的書架上放著 %d 本書、便條和石碑。"
L["I have travelled with %d {companion|companions}."] = "我曾與 %d 位同伴同行。"
L["%d {mount has|mounts have} carried me so far."] = "到目前為止，有 %d 匹坐騎載過我。"
L["%d {faction knows|factions know} my name."] = "有 %d 個陣營知道我的名字。"
L["I went into dungeons %d {time|times}, into %d different {one|ones}."] = "我進過地城 %d 次，共 %d 個不同的地城。"
L["I have died %d {time|times}. %s got me most often."] = "我陣亡了 %d 次。最常擊倒我的是 %s。"
L["%d {treasure has|treasures have} found {its|their} way into my bags."] = "有 %d 件寶物進了我的背包。"
L["I have earned %d of %d tiers of honour."] = "我已獲得 %d 個榮譽階段，共 %d 個。"
L["%d of %d"] = "%d / %d"
L["Order and search"] = "排序與搜尋"
L["All characters"] = "所有角色"
L["Slain by my characters"] = "我的角色擊殺"
L["Caught by my characters"] = "我的角色釣到"
L["My other characters count once they have been logged in with this version."] = "我的其他角色以此版本登入一次後便會計入。"
L["My own card"] = "我自己的卡片"
L["At a glance"] = "一覽"
L["The road ahead"] = "前方的路"
L["My way: %s"] = "我的路線：%s"

-- 0.4.1: errors noted quietly, the creature tooltip, the menu of the minimap button
L["Something went wrong and was noted. /wfd errors shows it."] = "發生了問題，已記錄下來。/wfd errors 可查看。"
L["The list of errors is empty again."] = "錯誤清單已清空。"
L["No errors noted."] = "沒有記錄到錯誤。"
L["Show in a creature's tooltip how often it fell"] = "在生物的滑鼠提示中顯示牠倒下的次數"
L["A note for today"] = "今天的筆記"
L["Right-click for a menu."] = "右鍵點擊開啟選單。"
L["Click to open. Right-click: its parts."] = "點擊開啟。右鍵：其中的部分。"
L["The whole book grows or shrinks: with Ctrl + mouse wheel, or drag its corner at the bottom right."] = "整本書放大或縮小：按住 Ctrl 滾動滑鼠滾輪，或拖曳右下角。"
L["(continued)"] = "(續)"
L["THE TRAVEL DIARY OF"] = "旅行日誌"
L["To the contents"] = "前往目錄"
L["In seven books"] = "共七冊"
L["%s on the road"] = "旅途%s"
L["Every time"] = "每次"
L["Space between the lines"] = "行距"
L["Tight"] = "緊密"
L["Wide"] = "寬鬆"
L["For the diary and the reports: more space makes long text easier to follow."] = "用於日誌與報告：行距較寬，長文更易閱讀。"
L["Plain headings"] = "簡潔標題"
L["Headings in the clear text font instead of the old book letters. Always so in Modern and strong contrast."] = "標題使用清晰的內文字體，而非古書字體。現代與高對比時一律如此。"
L["Close the book in a fight"] = "戰鬥時闔上書本"
L["Afterwards it opens again on the same page."] = "戰鬥結束後會在同一頁重新打開。"
L["COLOPHON"] = "版權頁"
L["Here ends for now"] = "旅行日記暫告一段落"
L["Here ends"] = "旅行日記到此結束"
L["the travel diary of"] = "旅人"
L["begun on %s"] = "始於 %s"
L["in %s,"] = "於 %s，"
L["who fell on %s in %s at level %d."] = "%s 於 %s 倒下，等級 %d。"
L["who reached level %d on %s."] = "%d 級，達成於 %s。"
L["who reached level %d."] = "達到 %d 級。"
L["To be continued."] = "未完待續。"
L["Set and kept by WoW Forever Diary"] = "由 WoW Forever Diary 排印與保存"
L["Pressed and pasted in"] = "壓製與黏貼"
L["Pressed on the day it was first picked."] = "首次採集當天壓製。"
L["Pasted in: the first of its kind."] = "黏貼：同類中的第一件。"
L["Lost from sight"] = "已不在視線中"
L["lost from sight"] = "已不在視線中"
L["Back to the list"] = "返回清單"
L["turn the leaf"] = "翻頁"
L["Dog's ears at the lower corners"] = "下方角落的折角"
L["Mouse wheel on the pages"] = "在頁面上滾動滑鼠滾輪"
L["Links at the foot of a page"] = "頁尾的連結"
L["to the entry before or after"] = "前往上一個或下一個條目"
L["Reading ribbon at the head of the book"] = "書頂的書籤帶"
L["back to the list or the place before"] = "返回清單或上一個位置"
L["Running head of a part"] = "部分的書眉"
L["back to its list"] = "返回其清單"
L["Running head of a book"] = "書冊的書眉"
L["Clasp"] = "書扣"
L["closes the book"] = "闔上書本"
L["Leather of the binding"] = "書皮皮革"
L["Screenshot - click to open."] = "螢幕截圖 - 點擊開啟"
L["Click: its parts."] = "點擊：其各部分。"
L["its overview; in Liber I the menu of its parts"] = "其總覽；在第一冊中為各部分的選單"
L["Back to %s"] = "返回%s"
L["Contents"] = "目錄"
L["by %s, %s"] = "%s，%s"
L["Pages of my own, for all my characters"] = "我自己的頁面，供我所有角色使用"
L["Appendix"] = "附錄"
L["Colophon"] = "版權頁"
L["Without an area"] = "無地區"
L["%d quests in the log or without an area"] = "任務日誌中或沒有區域的任務 %d 個"
L["Quest trace, last %d lines:"] = "任務記錄，最後 %d 行："
L["Performance measuring is off: /wfd perf on"] = "效能測量已關閉：/wfd perf on"
L["Performance measuring is on, read it with /wfd perf"] = "效能測量中，用 /wfd perf 查看"
L["Measured for %.0f s"] = "測量了 %.0f 秒"
L["Memory %.0f KB"] = "記憶體 %.0f KB"
L["Saved:"] = "已儲存："
L["No target"] = "沒有目標"
L["No model scene actor"] = "沒有模型角色"
L["Kill trace on"] = "擊殺記錄開啟"
L["Kill trace off"] = "擊殺記錄關閉"
L["The seven books and their parts, with their leaves"] = "七卷書及其各部分，附頁數"
L["I went into %d {dungeon|dungeons}."] = "我進過 %d 座地城。"
L["I went into the same dungeon %d times."] = "我進過同一座地城 %d 次。"
L["{2} {2:visit|visits} since {5}, {1} in all. Here {3} {3:kill|kills}, {4} {4:quest|quests}, {6} {6:acquaintance|acquaintances}, {7} {7:rest|rests} and {8} {8:death|deaths}."] = "自 {5} 起來訪 {2} 次，共 {1}。在此擊殺 {3}、任務 {4}、熟人 {6}、休息 {7}、死亡 {8}。"
L["{1} inside: {2} {2:kill|kills}, {3} {3:boss|bosses} and {4} fallen."] = "在內 {1}：擊殺 {2}、首領 {3}、陣亡 {4}。"
L["It killed me {1} {1:time|times}, last on {4} in {3}. I slew it {2} {2:time|times}."] = "它殺了我 {1} 次，最近一次在 {4}，{3}。我擊殺它 {2} 次。"
L["{2} {2:level|levels} in {1}, {3} per level on average."] = "{1} 內升了 {2} 級，平均每級 {3}。"
L["{1} {1:day|days} with {2} {2:kill|kills} and {3} {3:quest|quests}, {4} km on foot, {5} earned and {6} {6:death|deaths}."] = "{1} 天：擊殺 {2}、任務 {3}、步行 {4} 公里、收入 {5}、死亡 {6}。"
L["{1} {1:creature|creatures} slain, {2} {2:quest|quests}, {3} {3:level|levels}, {4} km, {5} new {5:place|places} and {6} {6:death|deaths}."] = "擊殺 {1}、任務 {2}、升級 {3}、{4} 公里、新地點 {5}、死亡 {6}。"
L["{1} {1:dungeon|dungeons}, {2} {2:boss|bosses} slain, {3} inside in all."] = "地城 {1} 座，擊敗首領 {2} 個，共待了 {3}。"
L["{1} {1:visit|visits} to {2} {2:dungeon|dungeons}, {3} {3:boss|bosses} slain, {4} inside in all."] = "{2} 座地城共去了 {1} 次，擊敗首領 {3} 個，共待了 {4}。"
L["{1} came in, {2} went out, {3} on balance."] = "收入 {1}，支出 {2}，結餘 {3}。"
L["{1} {1:mount|mounts}, {2} {2:ride|rides}, the first on {3}."] = "坐騎 {1}，騎乘 {2} 次，第一次：{3}。"
L["{2} of them {2:sees|see} me as %s or better."] = "其中 {2} 個視我為%s或更高。"
L["since %s"] = "自 %s 起"
L["{2} of them {2:waits|wait} to be read later."] = "其中 {2} 本等著以後再讀。"
L["I died in {2} {2:place|places}, the last time on {4}."] = "我在 {2} 個地方死過，最近一次在 {4}。"
L["I gave up {3} {3:quest|quests} and lost {4} from sight."] = "放棄了 {3} 個任務，{4} 個不見了。"
L["I gave up {3} {3:quest|quests}."] = "放棄了 {3} 個任務。"
L["I know {3} {3:kind|kinds} well, {4} rare ones and bosses, and {5} still to discover."] = "熟悉 {3} 種，稀有與首領 {4}，還有 {5} 待發現。"
L["Level %d to %d!"] = "等級 %d 到 %d！"
L["Pictures"] = "圖畫"
L["{1} {1:kill|kills}, {2} {2:quest|quests}, {3} on foot and {4} today."] = "擊殺 {1}、任務 {2}、步行 {3}，今天 {4}。"
L["{1} {1:week|weeks} and {2} {2:month|months} done."] = "完成 {1} 週與 {2} 個月。"
L["{3} {3:cast|casts}, and {4} still to discover."] = "拋竿 {3} 次，還有 {4} 待發現。"
L["{3} {3:task|tasks} done, {1} perfect {1:day|days}, the longest run {2} {2:day|days}."] = "完成 {3} 項任務，完美的日子 {1} 天，最長連續 {2} 天。"
L["Sorted:"] = "排序："
L["See also:"] = "另見："
L["Showing:"] = "顯示："
L["Begun in %s on %s"] = "始於%s，%s"
L["Slain {1} {1:time|times}, {2} of %d kinds, and it killed me {3} {3:time|times}."] = "擊殺{1}次，%d種中的{2}，牠殺了我{3}次。"
L["Caught {1} {1:time|times}, {2} of all catches, in {3} {3:water|waters}."] = "釣到{1}次，佔全部漁獲的{2}，在{3}處水域。"
L["{1} {1:cast|casts} in all, {2} of them with a lure."] = "共拋竿{1}次，其中{2}次用了魚餌。"
L["{1} {1:trade|trades}, {2} received and {3} given."] = "交易{1}次，收到{2}，給出{3}。"
L["In a group {1} {1:time|times}, {2} {2:kill|kills} on {3} {3:day|days} together."] = "組隊{1}次，在{3}天裡一起擊殺{2}個。"
L["{1} {1:ride|rides}, the first on {2}."] = "騎乘{1}次，第一次在{2}。"
L["{1} {1:conversation|conversations} and {2} {2:quest|quests}, first met on {3}."] = "交談{1}次，任務{2}個，初識於{3}。"
L["Found {1} {1:time|times} on {2} {2:day|days}."] = "在{2}天裡找到{1}次。"
L["Minimap, tooltips, notes"] = "小地圖、提示、通知"
L["Size, place, keys, companion"] = "大小、位置、按鍵、小幫手"
L["Goals"] = "目標"
L["World"] = "世界"
L["How to use this book"] = "如何使用這本書"
L["This book is your diary. It writes itself while you play: every day, every place, every foe."] = "這本書是你的日記。它會在你遊戲時自己寫下:每一天、每個地方、每個敵人。"
L["Turn the leaves with the dog's ears at the lower corners or the arrow keys. The tabs at the right edge open the seven books; under the mouse they show their names."] = "用下方角落的折角或方向鍵翻頁。右側邊緣的書籤打開七本書;滑鼠移上去時會顯示名稱。"
L["What can be clicked is written in gold and underlined. Choices stand side by side, the chosen one underlined. A circle with a tick switches something on or off."] = "可以點擊的內容以金色書寫並加底線。選項並排列出,選中的有底線。打勾的圓圈用來開啟或關閉功能。"
L["Binding in the colours of my faction"] = "我陣營顏色的封面"
L["Sounds of the book"] = "書本音效"
L["Best sale: {1} for {2}."] = "最好的一筆：{1}，賣得{2}。"
L["Every sale and purchase is noted here once I open its letter at the mailbox."] = "在郵箱打開拍賣信件後，每筆買賣都會記在這裡。"
L["sold to %s"] = "買家：%s"
L["bought from %s"] = "賣家：%s"
L["Wardrobe"] = "紙娃娃"
L["What I wore, and since when"] = "穿過什麼，從何時開始"
L["Loot from %s."] = "%s的掉落物。"
L["Loot."] = "掉落物。"
L["Quest reward: %s."] = "任務獎勵：%s。"
L["Bought at the auction house from %s for %s."] = "在拍賣場向%s以%s買下。"
L["Bought at the auction house for %s."] = "在拍賣場以%s買下。"
L["Bought from %s."] = "向%s購買。"
L["Bought from a vendor."] = "向商人購買。"
L["Made by my own hands."] = "親手製作。"
L["Where it came from is not known."] = "不知道從哪裡來的。"
L["Worn by day %d at the latest, level %d."] = "最晚從第%d天起穿著，等級%d。"
L["Since day %d, level %d."] = "從第%d天起，等級%d。"
L["Drag to turn."] = "拖曳以旋轉。"
L["Before this"] = "這裡以前是什麼"
L["Today: level %d, day %d"] = "今天：等級%d，第%d天"
L["Level %d, day %d"] = "等級%d，第%d天"
L["Drag the figure to turn it. A click on a slot tells its story."] = "拖曳人物即可旋轉。點擊欄位可看它的故事。"
L["Empty"] = "空"
L["Nothing worn in this place yet."] = "這個位置還沒有穿任何東西。"
L["Nothing changed here yet: the first piece in this place."] = "這裡還沒有更換過：這是此位置的第一件。"
L["‹ earlier"] = "‹ 較早"
L["later ›"] = "較晚 ›"
L["Spells and talents"] = "法術與天賦"
L["What I learned, level by level"] = "每一級學到的東西"
L["Nothing learned since the diary began. New spells and talent points show here with day, level and price."] = "日記開始以來沒有學到新東西。新的法術和天賦點數會連同日期、等級和價格出現在這裡。"
L["Talent"] = "天賦"
L["from %s, %s"] = "向%s學習，%s"
L[" and %d more."] = "，還有%d個。"
L["Spent at trainers: %s"] = "花在訓練師身上：%s"
L["Hide the older ones"] = "隱藏較早的"
L["Known before: %d spells"] = "早已會的法術：%d個"
L["Talents, %d points"] = "天賦，%d點"
L["Tree %d"] = "第%d系"
L["%s, %d points"] = "%s，%d點"
L["No point set in this tree yet."] = "這一系還沒有投入任何點數。"
L["Set by day %d at the latest, level %d."] = "最遲在第%d天投入，等級%d。"
L["Rank %d on day %d, level %d."] = "第%d級，第%d天，等級%d。"
L["Every spell and talent, with day and price"] = "每個法術與天賦，連同日期和價格"
L["What the diary did not see"] = "日記沒看到的"
L["What the game still knows"] = "遊戲還記得的"
L["Ask the game"] = "問問遊戲"
L["Prologue, in my own words"] = "序章，用我自己的話"
L["The diary began with me at level 1 in %s. Some things still happened while it was closed."] = "日記在%s開始，那時我才1級。但日記闔上時，還是發生了一些事。"
L["The diary began with me at level 1. Some things still happened while it was closed."] = "日記開始時我才1級。但日記闔上時，還是發生了一些事。"
L["When the diary began on %s, I was already level %d. What came before, only the game still knows."] = "日記在%s開始時，我已經%d級了。之前的事，只有遊戲還記得。"
L["played, says the game"] = "遊戲說的遊玩時間"
L["of it in the diary"] = "其中記在日記裡"
L["without the diary"] = "沒有日記時"
L["played without the diary"] = "沒有日記時的遊玩時間"
L["quests done before day 1"] = "第1天前完成的任務"
L["at the first look into the diary"] = "第一次翻開日記時"
L["Time played as the game told it on day %d."] = "第%d天時遊戲所說的遊玩時間。"
L["The game tells the time played when asked (in the chat)."] = "問了遊戲才會說出遊玩時間（在聊天視窗）。"
L["Quests without the diary, %d"] = "沒有日記時的任務，%d個"
L["Quests before the diary, %d"] = "日記之前的任務，%d個"
L["The game knows no quest the diary did not see."] = "遊戲不知道有日記沒看到的任務。"
L["The game is still looking up the names ..."] = "遊戲還在查名稱……"
L["and %d more. When they were done, the game does not say."] = "還有%d個。何時完成，遊戲沒說。"
L["When they were done, the game does not say."] = "何時完成，遊戲沒說。"
L["Already there when I began:"] = "開始時就已經有的："
L["%d spells"] = "%d個法術"
L["%d pieces worn"] = "%d件穿過的裝備"
L["Who was I before these pages began? Where did I come from, what drove me out? What stands here is mine alone."] = "在這些頁面開始之前，我是誰？從哪裡來，是什麼讓我出發？寫在這裡的只屬於我。"
L["Kept as you write. It stands before day 1 in the export."] = "邊寫邊儲存。匯出時放在第1天之前。"
L["What came before the first page"] = "第一頁之前的事"
L["%s hrs"] = "%s小時"
L["Quest taken: %s"] = "接受任務：%s"
L["Quest done: %s"] = "完成任務：%s"
L["Learned: %s"] = "學會：%s"
L["Put on: %s"] = "穿上：%s"
L["Fell, slain by %s"] = "倒下，死於%s之手"
L["Fell"] = "倒下"
L["%s came into the world in %s and lived %d days."] = "%s誕生於%s，活了%d天。"
L["%s began this diary at level %d and kept it for %d days."] = "%s在%d級時開始這本日記，寫了%d天。"
L["The road led through %d areas, the longest stay was in %s."] = "走過%d個地區，停留最久的是%s。"
L["Level %d came on day %d."] = "第%d級在第%d天到來。"
L["The last thing learned was %s."] = "最後學會的是%s。"
L["Most often in company with %s, %d times."] = "最常與%s同行，共%d次。"
L["%s was worn from day %d to the end."] = "%s，從第%d天穿到最後。"
L["%d creatures slain, %d quests completed."] = "擊殺%d個生物，完成%d個任務。"
L["On day %d, %s fell%s in %s, slain by %s."] = "第%d天，%s%s倒在%s，死於%s之手。"
L["On day %d, %s fell%s in %s."] = "第%d天，%s%s倒在%s。"
L["No foe was near."] = "附近沒有敵人。"
L["%s in the diary"] = "日記中的%s"
L["Inscription, in my own words"] = "墓誌銘，用我自己的話"
L["A line for the stone ..."] = "刻在石上的一行字 ..."
L["A life"] = "一生"
L["The last hour"] = "最後一小時"
L["Remembered by"] = "懷念者"
L["%s, %d times together"] = "%s，同行%d次"
L["Read the last day"] = "閱讀最後一天"
L["Here my diary ends."] = "我的日記到此為止。"
L["%d lots sold"] = "賣出%d件"
L["%d lots bought"] = "買入%d件"
L["%s a day on average"] = "平均每天%s"
L["A click on a line opens the day."] = "點擊一行即可打開那一天。"
L["Bottom line: %s"] = "總結：%s"
L["In the purse on day %d"] = "第%d天的錢袋"
L["Savings goal %s: %d %%"] = "儲蓄目標%s：%d %%"
L["Savings goal in gold (0 removes it):"] = "儲蓄目標（金幣，0為移除）："
L["Savings goal of %s reached"] = "已達成儲蓄目標%s"
L["Sum"] = "合計"
L["Where from and where to"] = "從何而來，往何處去"
L["best"] = "最佳"
L["kept as fees"] = "作為手續費"
L["worst"] = "最差"
L["The stable is still empty"] = "馬廄還是空的"
L["Every mount I ride gets a page here: the day and the place of the first ride and how often it carried me."] = "我騎過的每一匹坐騎都會在這裡有一頁：第一次騎乘的日子和地點，以及牠載過我幾次。"
L["The diary notices a ride by itself as soon as I sit in the saddle. Flights with the flight master do not count."] = "只要我一坐上鞍，日記就會自己記下這次騎乘。飛行管理員的飛行不算在內。"
L["Nobody has traded with me yet"] = "還沒有人和我交易過"
L["Everyone I trade with gets a line here: how often we traded, the gold that changed hands and where it was last."] = "每個和我交易過的人都會在這裡有一行：我們交易了幾次、經手的金幣，以及最後一次在哪裡。"
L["The diary notes it by itself as soon as the trade window opens."] = "交易視窗一打開，日記就會自己記下。"
L["Nobody has walked beside me yet"] = "還沒有人走在我身旁"
L["Everyone I group with gets a page here: the day we met, how often we went together and how many foes fell at our side."] = "每個和我組過隊的人都會在這裡有一頁：我們相識的那天、一起同行了幾次，以及在我們身旁倒下了多少敵人。"
L["The diary notes it by itself as soon as someone joins my group."] = "只要有人加入我的隊伍，日記就會自己記下。"
L["{1} {1:person|people}, {2} {2:regular|regulars} and {3} {3:conversation|conversations}."] = "人物 {1}，常客 {2}，對話 {3}。"
L["{1} {1:fellow adventurer|fellow adventurers}, {2} {2:kill|kills} together and {3} {3:trading partner|trading partners}."] = "同伴 {1}，共同擊殺 {2}，交易夥伴 {3}。"
L["Copy of a plaque"] = "石碑抄本"
L["My shelf"] = "我的書架"
L["The thickest is {1} with {2} {2:page|pages}."] = "最厚的是{1}，共{2}頁。"
L["A spine shows its book, a click opens it."] = "書脊會顯示它的書，點一下即可翻開。"
L["%d more {stands|stand} in the list on the left."] = "還有 %d 本在左邊的清單裡。"
L["%d {page|pages}"] = "%d 頁"
