-- Korean translation (English phrases are the keys)
local ADDON, WFD = ...
local L, loc = WFD:NewLocale("koKR")

local T = {
    -- chat / log
    ["Diary"] = "일기",
    ["Travel diary active. Today is |cffffd100day %d|r. |cffffd100/wfd|r opens the diary."] =
        "여행 일기 활성화. 오늘은 |cffffd100%d일째|r입니다. |cffffd100/wfd|r 명령어로 일기를 엽니다.",
    ["%d creatures slain in total"] = "총 %d마리 처치",
    ["First victory over the boss %s!"] = "우두머리 %s 첫 처치!",
    ["Rare creature slain: %s"] = "희귀 몬스터 처치: %s",
    ["Boss %s defeated again (%dx)"] = "우두머리 %s 재처치 (%dx)",
    ["Died to %s in %s"] = "사망: %s (%s)",
    ["Died in %s"] = "사망 (%s)",
    ["Met %s (%s)"] = "만남: %s (%s)",
    ["Hearthstone bound to %s"] = "귀환석 귀속: %s",
    ["Quest accepted: %s"] = "퀘스트 수락: %s",
    ["Quest abandoned: %s"] = "퀘스트 포기: %s",
    ["Quest completed: %s"] = "퀘스트 완료: %s",
    ["First quest completed: %s"] = "첫 퀘스트 완료: %s",
    ["%d quests completed"] = "퀘스트 %d개 완료",
    ["Took a flight to %s"] = "비행: %s",
    ["Wealth reached: %s"] = "재산 달성: %s",
    ["Found %s"] = "획득: %s",
    ["Epic find: %s"] = "영웅 등급 발견: %s",
    ["Rare find: %s"] = "희귀 등급 발견: %s",
    ["Discovered a new land: %s"] = "새로운 지역 발견: %s",
    ["Entered %s"] = "도착: %s",
    ["Discovered: %s (%s)"] = "발견: %s (%s)",
    ["First visit to the dungeon %s"] = "던전 첫 방문: %s",
    ["Entered the dungeon %s"] = "던전 입장: %s",
    ["Level %d reached!"] = "%d 레벨 달성!",
    ["%s increased to %d"] = "%s 숙련도 %d 달성",
    ["%s mastered up to %d"] = "%s 숙련도 최대 %d",
    ["Used the hearthstone"] = "귀환석 사용",
    ["%dh %02dm"] = "%d시간 %02d분",
    ["%dm"] = "%d분",

    -- window
    ["Travel Diary of %s"] = "%s의 여행 일기",
    ["Day %d"] = "%d일째",
    ["Level %d"] = "%d 레벨",
    ["Level %s"] = "%s 레벨",
    ["online"] = "접속",
    ["Screenshot:"] = "스크린샷:",
    ["Click to read this day."] = "클릭하면 이 날의 기록을 봅니다.",
    ["Click to open the diary."] = "클릭하면 일기를 엽니다.",
    ["%d kills today"] = "오늘 %d마리 처치",
    ["%d quests today"] = "오늘 퀘스트 %d개",
    ["DEMO MODE: invented data"] = "데모 모드: 가상 데이터",

    -- tabs
    ["Bestiary"] = "몬스터 도감",
    ["People"] = "인물",
    ["Quest Book"] = "퀘스트 책",

    -- journal
    ["Today"] = "오늘",
    ["Chronicle"] = "연대기",
    ["Enemies slain"] = "처치한 적",
    ["Quests completed"] = "완료한 퀘스트",
    ["People spoken to"] = "대화한 인물",
    ["Distance travelled"] = "이동 거리",
    ["Time online"] = "접속 시간",
    ["Deaths"] = "사망",
    ["Income"] = "수입",
    ["Expenses"] = "지출",
    ["Net"] = "순이익",
    ["Fallen foes"] = "쓰러뜨린 적",
    ["Loot"] = "전리품",

    -- map
    ["Kills"] = "처치",
    ["Quests"] = "퀘스트",
    ["No map art available for this area."] = "이 지역의 지도 이미지가 없습니다.",
    ["Play"] = "재생",
    ["Spoken to %d times"] = "대화 %d회",
    ["I died here"] = "여기서 내가 쓰러졌다",
    ["Killed by %s"] = "사망 원인: %s",
    ["No travels recorded yet."] = "아직 여행 기록이 없습니다.",

    -- bestiary
    ["Boss"] = "우두머리",
    ["Rare"] = "희귀",
    ["Elite"] = "정예",
    ["Normal"] = "일반",
    ["No portrait"] = "초상화 없음",

    -- people
    ["First met"] = "첫 만남",
    ["No quests recorded."] = "기록된 퀘스트가 없습니다.",
    ["All"] = "전체",
    ["I have not talked to anyone yet."] = "아직 아무와도 대화하지 않았다.",
    ["Conversation"] = "대화",
    ["Vendor"] = "상인",
    ["Trainer"] = "상급자",
    ["Flight master"] = "비행 조련사",
    ["Banker"] = "은행원",
    ["Stable master"] = "야수 관리인",
    ["Petitions"] = "길드 청원",
    ["Auctioneer"] = "경매인",

    -- quests
    ["No quests recorded yet."] = "아직 기록된 퀘스트가 없습니다.",

    -- statistics
    ["Gold"] = "골드",
    ["In total: %d kills  |  %d quests  |  %s online  |  %.1f km on foot  |  %d deaths  |  %d jumps"] =
        "총계: 처치 %d  |  퀘스트 %d  |  접속 %s  |  도보 %.1fkm  |  사망 %d  |  점프 %d",

    -- money categories
    ["Quest rewards"] = "퀘스트 보상",
    ["Vendor sales"] = "상점 판매",
    ["Mail"] = "우편",
    ["Trading"] = "거래",
    ["Auction house"] = "경매장",
    ["Repairs"] = "수리",
    ["Purchases"] = "구매",
    ["Training"] = "기술 훈련",
    ["Flights"] = "비행",
    ["Bank"] = "은행",
    ["Other"] = "기타",

    -- export / settings
    ["Born:"] = "탄생:",
    ["Select all"] = "모두 선택",
    ["Ctrl+C copies the selection."] = "Ctrl+C로 선택한 내용을 복사합니다.",
    ["Take a screenshot at milestones"] = "중요한 순간에 스크린샷 찍기",
    ["Show minimap button"] = "미니맵 버튼 표시",

    -- redesigned interface
    ["Travel Diary"] = "여행 일기",
    ["Experience"] = "경험치",
    ["Conversations"] = "대화",
    ["On foot"] = "도보",
    ["Slain"] = "처치",
    ["First kill"] = "첫 처치",
    ["Last kill"] = "마지막 처치",
    ["Seen in"] = "출현 지역",
    ["Killed me"] = "나를 죽인 횟수",
    ["Last met"] = "마지막 만남",
    ["Received from"] = "의뢰인",
    ["Took"] = "소요 시간",
    ["Came from"] = "수입원",
    ["Went to"] = "지출처",
    ["Transcript"] = "기록 사본",
    ["Settings"] = "설정",
    ["Demo"] = "데모",
    ["Start demo mode"] = "데모 모드 시작",
    ["Leave demo mode"] = "데모 모드 종료",
    ["open or close the diary"] = "일기 열기/닫기",
    ["explore with invented data"] = "가상 데이터로 둘러보기",
    ["screenshots on or off"] = "스크린샷 켜기/끄기",
    ["minimap button on or off"] = "미니맵 버튼 켜기/끄기",
}
for k, v in pairs(T) do L[k] = v end

-- dates and diary entries
loc.date = "%Y. %m. %d."
loc.dayMonth = "%m. %d."
loc.weekdays = { "일요일", "월요일", "화요일", "수요일", "목요일", "금요일", "토요일" }
loc.months = { "1월", "2월", "3월", "4월", "5월", "6월", "7월", "8월", "9월", "10월", "11월", "12월" }
function loc.longDate(d)
    return string.format("%d년 %d월 %d일 %s", d.year, d.month, d.day, loc.weekdays[d.wday])
end

loc.narrator = {
    birth = {
        "1일째. 나는 %s %s. 오늘 %s에서 눈을 떴다. 앞으로 무슨 일이 있을지는 나도 모르겠다.",
        "1일째. %s %s, 막 %s에 도착. 어디로 흘러갈지 두고 보자.",
    },
    begin = {
        "1일째. 오늘부터 여행하면서 있었던 일을 적어 보기로 했다.",
    },
    open = {
        "%d일째, %s.",
        "%d일째. 오늘은 주로 %s에 있었다.",
        "%d일째. 다시 길을 나섰다. 이번엔 %s 쪽이다.",
    },
    far = "낯선 곳",
    walk = {
        "오늘 걸은 거리는 약 %s킬로미터%s.",
        "발이 말해 준다. 대략 %s킬로미터%s.",
        "걸어서 %s킬로미터쯤%s. 다리가 뻐근하다.",
    },
    via = " (%s)",
    fly = " 나머지 길은 날아서 갔다.",
    kills = {
        "오늘 적 %d명을 쓰러뜨렸다.",
        "몬스터 %d마리를 처치했다.",
        "세상에서 적이 %d마리 줄었다.",
    },
    top = {
        "제일 많이 잡은 건 %s (%d마리).",
        "가장 자주 마주친 상대는 %s (%d번).",
    },
    special = "기억해 둘 것: %s.",
    deaths = {
        "오늘 %d번 죽었다.%s",
        "바닥에 %d번 드러누웠다.%s",
    },
    deathBy = " 마지막엔 %s에게 당했다.",
    noDeath = {
        "오늘은 한 번도 안 죽었다.",
        "사망 0회. 나쁘지 않다.",
    },
    questDone = {
        "퀘스트 %d개 완료: %s.",
        "목록에서 지운 것: %s.",
    },
    questAcc = {
        "대신 새 퀘스트가 %d개 생겼다.",
        "그리고 벌써 새 퀘스트 %d개가 기다린다.",
    },
    questAccOnly = {
        "새 퀘스트 %d개를 받았는데, 아직 끝낸 건 없다.",
    },
    more = "외",
    quote = {
        "%s의 말: %s",
        "%s 왈: %s",
    },
    quoteAnon = "기억에 남은 한마디: %s",
    npcs = {
        "%d명과 이야기했다. %s 등.",
        "대화 %d번. 예를 들면 %s.",
    },
    gain = {
        "주머니가 %s 두둑해졌다.",
        "결국 %s 더 벌었다.",
    },
    loss = {
        "주머니가 %s 가벼워졌다.",
        "결국 오늘 %s 썼다.",
    },
    src = " 수입은 대부분 %s (%s).",
    spent = " 지출은 대부분 %s (%s).",
    ahSold = "경매장에서 %s을(를) %s에 팔았다.",
    ahSoldMany = "경매장에서 %d건을 %s에 팔았다. 그중에는 %s도 있었다.",
    ahBought = "경매장에서 %s을(를) %s에 샀다.",
    ahBoughtMany = "경매장에서 %d건을 %s에 샀다. 그중에는 %s도 있었다.",
    wear = "새로 걸친 장비: %s.",
    learn = "새로 배운 주문: %s.",
    talent = "특성: %s.",
    phase = {
        night = { "대부분 밤에 일어난 일이다.", "오늘은 밤이 내 길동무였다." },
        morning = { "주로 아침에 돌아다녔다.", "대부분 아침 햇살 아래였다." },
        afternoon = { "대부분 오후의 햇볕 아래였다.", "주로 오후에 돌아다녔다." },
        evening = { "대부분 저녁 무렵이었다.", "주로 저녁에 돌아다녔다." },
    },
    firstNight = "세상에서 보낸 나의 첫 밤.",
    at = { night = " (밤에)", dawn = " (해 뜰 무렵)", dusk = " (해 질 무렵)" },
    item = {
        "오늘의 수확: %s.",
        "제일 괜찮은 득템: %s.",
    },
    levels = {
        "레벨 %s 달성.",
        "드디어 %s 레벨!",
    },
    quiet = {
        "조용한 하루. 별로 쓸 게 없다.",
        "오늘은 별일 없었다.",
    },
    begun = {
        "하루가 이제 막 시작되었다.",
        "아직 이른 하루다.",
        "새로운 하루가 막 시작되는 참이다.",
    },
    ongoing = {
        "아직 하루가 끝나지 않았다.",
        "다음에 계속 …",
        "오늘이 또 무엇을 가져다줄지 지켜보자.",
    },
    close = {
        "오늘은 여기까지.",
        "이만하면 됐다. 내일 또 가자.",
        "일단 좀 쉬자.",
        "내일은 또 뭐가 있을까.",
    },
    closeLong = {
        "%s 동안 돌아다녔다. 오늘은 이걸로 충분.",
        "%s 동안 움직였더니 완전 녹초다.",
    },
    none = "이 날의 기록은 없다.",
}

-- book interface
L["Begun on %s"] = "시작일: %s"
L["Bookmark"] = "책갈피"
L["Click to open today's entry."] = "클릭하면 오늘의 기록을 엽니다."
L["Click to open"] = "클릭하여 열기"
L["Notes"] = "메모"
L["of"] = "기록자"

-- book pages (diary, appendix)
L["Arrival in %s"] = "%s 도착"
L["Days in %s"] = "%s에서의 나날"
L["Shadows over %s"] = "%s에 드리운 그림자"
L["The roads of %s"] = "%s의 길"
L["Under the skies of %s"] = "%s의 하늘 아래"
L["Awakening in %s"] = "%s에서 눈뜨다"
L["Return to %s"] = "%s 귀환"
L["Chapter"] = "챕터"
L["Level %d-%d"] = "%d-%d 레벨"
L["Days %d-%d"] = "%d-%d일째"
L["Level %d!"] = "%d 레벨!"
L["%d kills"] = "%d마리 처치"
L["%d quests"] = "퀘스트 %d개"
L["died %dx"] = "%d번 사망"
L["Kept as a memory"] = "추억으로 간직"
L["The pages are still empty. Go and live an adventure!"] = "아직 페이지가 비어 있습니다. 모험을 떠나 보세요!"
L["Milestones"] = "이정표"
L["The great moments of a life"] = "한 생애의 위대한 순간들"
L["No milestones yet."] = "아직 이정표가 없습니다."
L["Maps"] = "지도"
L["%s spent here"] = "여기서 보낸 시간: %s"
L["Route"] = "경로"
L["Kill sites"] = "전투 장소"
L["First visit"] = "첫 방문"
L["Time spent"] = "머문 시간"
L["Acquaintances here"] = "여기서 만난 사람들"
L["Slain %d times"] = "%d번 처치"
L["Everyone I met on my way"] = "길 위에서 만난 모든 이들"
L["Every coin, in and out"] = "들어오고 나간 모든 동전"
L["Balance"] = "차액"
L["Day"] = "날짜"
L["Tasks taken and done"] = "받은 임무와 완수한 임무"
L["Copy the diary as text"] = "일기를 텍스트로 복사"
L["Copy the diary as JSON"] = "일기를 JSON으로 복사"
L["Ledger"] = "회계 장부"

-- own notes
L["Click here to write your own notes ..."] = "여기를 클릭해 나만의 메모를 작성하세요 …"
L["My own thoughts:"] = "나의 생각:"
L["+ note"] = "+ 메모"
L["edit note"] = "메모 편집"
L["Save"] = "저장"
L["Cancel"] = "취소"

-- cards
L["Acquaintance"] = "아는 사람"
L["Click for the wanted poster."] = "클릭하면 현상수배 전단을 봅니다."
L["Click for the portrait."] = "클릭하면 초상화를 봅니다."

-- collector's album
L["A collector's album of every creature slain"] = "처치한 모든 몬스터의 수집 앨범"
L["Bronze"] = "브론즈"
L["Silver"] = "실버"
L["Mithril"] = "미스릴"
L["Legend"] = "전설"
L["Collect %d kinds of creatures."] = "몬스터 %d종을 수집하세요."
L["Bosses"] = "우두머리"
L["%d kinds"] = "%d종"
L["Lv %s"] = "Lv %s"
L["NEW"] = "신규"
L["not yet found"] = "아직 발견하지 못함"

-- language switch
L["German"] = "독일어"
L["English"] = "영어"
L["French"] = "프랑스어"
L["Spanish"] = "스페인어"
L["Portuguese"] = "포르투갈어"
L["Russian"] = "러시아어"
L["Korean"] = "한국어"
L["Chinese (traditional)"] = "중국어(번체)"
L["Language"] = "언어"
L["Game language (%s)"] = "게임 언어 (%s)"
L["The diary will reload the interface to switch the language."] = "언어를 변경하기 위해 UI를 다시 불러옵니다."
L["Korean and Chinese text needs a game client with those fonts."] = "한국어와 중국어는 해당 글꼴이 있는 게임 클라이언트가 필요합니다."

-- map spreads
L["Places of note"] = "주목할 만한 장소"
L["Grave"] = "무덤"
L["Visits"] = "방문 횟수"
L["Deaths here"] = "이곳에서 사망"
L["Most hunted here"] = "이곳에서 가장 많이 사냥한 대상"
L["Places discovered"] = "발견한 장소"

-- companions, honours, treasures, memories, obituary
L["%d days of life, %d creatures slain, %d quests completed"] = "생애 %d일, 몬스터 %d마리 처치, 퀘스트 %d개 완료"
L["%d days"] = "%d일"
L["%d enemies fell that day."] = "그날 적 %d명이 쓰러졌다."
L["%d kills together"] = "함께 %d마리 처치"
L["%d times grouped"] = "%d번 함께함"
L["%d treasures collected"] = "보물 %d개 수집"
L["%dx traded"] = "%d번 거래"
L["A painted memory"] = "그림으로 남긴 추억"
L["Book of honour"] = "명예의 책"
L["Companions"] = "동료"
L["Copy for forum or Discord (Markdown)"] = "포럼 또는 Discord용으로 복사 (Markdown)"
L["Quickest to the level"] = "가장 빨리 도달한 레벨"
L["Fell in %s"] = "%s에서 쓰러짐"
L["Slain by %s"] = "%s에게 살해당함"
L["Fellow adventurers"] = "함께한 모험가들"
L["Fellowship"] = "동료애"
L["Grouped with %s"] = "파티: %s"
L["In memoriam"] = "추모"
L["No trades yet."] = "아직 거래가 없습니다."
L["No treasures found yet."] = "아직 찾은 보물이 없습니다."
L["Rested here"] = "여기서 휴식"
L["Times rested here"] = "이곳에서 휴식한 횟수"
L["The last moment"] = "마지막 순간"
L["Today, %d days ago"] = "%d일 전 오늘"
L["Trading partners"] = "거래 상대"
L["Treasures"] = "보물"
L["Who walked beside me"] = "내 곁을 걸은 이들"
L["I have not grouped with anyone yet."] = "아직 누구와도 파티를 맺지 않았다."
L["I was in %s."] = "나는 %s에 있었다."
L["early in the morning"] = "이른 아침"
L["in the morning"] = "오전"
L["around noon"] = "정오 무렵"
L["in the afternoon"] = "오후"
L["in the evening"] = "저녁"
L["late at night"] = "늦은 밤"
L["earned"] = "획득"
L["first met %s"] = "첫 만남 %s"

-- honours
L["Slayer"] = "학살자"
L["Specialist"] = "전문가"
L["Naturalist"] = "박물학자"
L["Rare Hunter"] = "희귀 사냥꾼"
L["Giant Slayer"] = "거인 학살자"
L["Into the Depths"] = "심연 속으로"
L["Hunter"] = "사냥꾼"
L["Helping Hand"] = "도움의 손길"
L["Explorer"] = "탐험가"
L["Wanderer"] = "방랑자"
L["Pathfinder"] = "개척자"
L["Frequent Flyer"] = "단골 비행객"
L["Thrifty"] = "알뜰한 자"
L["Seasoned"] = "숙련자"
L["Untouchable"] = "불사신"
L["Faithful Chronicler"] = "충실한 기록자"
L["Sociable"] = "사교가"
L["Bouncy"] = "점프왕"
L["Treasure Hunter"] = "보물 사냥꾼"

-- keepsake captions
L["Level up"] = "레벨 업"
L["Epic find"] = "영웅 발견"
L["Rare find"] = "희귀 발견"
L["Death"] = "죽음"
L["New land"] = "새로운 땅"
L["Dungeon"] = "던전"
L["Quest"] = "퀘스트"
L["Wealth"] = "재산"
L["Skill"] = "기술"
L["Hunt"] = "사냥"
L["Moment"] = "순간"

-- honour tiers, atlas, landmarks, secrets
L["%d honour points"] = "명예 점수 %d"
L["%d of %d regions explored"] = "지역 %d / %d곳 탐험"
L["%d tiers earned"] = "%d단계 달성"
L["A familiar face ..."] = "낯익은 얼굴 …"
L["A secret honour. Keep exploring!"] = "비밀 명예입니다. 계속 탐험하세요!"
L["Adventure"] = "모험"
L["Almost there"] = "거의 다 왔습니다"
L["Atlas"] = "지도첩"
L["Bad Day"] = "최악의 날"
L["Barterer"] = "물물교환꾼"
L["Be on the road before seven in the morning."] = "아침 7시 전에 길을 나서세요."
L["Be on the road between midnight and four o'clock."] = "자정부터 새벽 4시 사이에 길을 나서세요."
L["Bloodbath"] = "피바다"
L["Busy Bee"] = "부지런한 꿀벌"
L["Capital Tourist"] = "수도 관광객"
L["Capitals"] = "수도"
L["Click for all landmarks."] = "클릭하면 모든 명소를 봅니다."
L["Click for the map of this region."] = "클릭하면 이 지역의 지도를 봅니다."
L["Click to open this part of the book."] = "클릭하면 책의 이 부분을 엽니다."
L["Collection"] = "수집"
L["Combat"] = "전투"
L["Complete %d quests in a single day."] = "하루에 퀘스트 %d개를 완료하세요."
L["Complete %d quests."] = "퀘스트 %d개를 완료하세요."
L["Complete!"] = "완성!"
L["Curiosities"] = "진기한 기록"
L["Dark places, rich rewards"] = "어두운 곳, 풍성한 보상"
L["Defeat %d bosses."] = "우두머리 %d명을 물리치세요."
L["Destination of the day"] = "오늘의 목적지"
L["Devoted"] = "헌신적인 자"
L["Die %d times and rise again."] = "%d번 죽고 다시 일어서세요."
L["Die %d times in a single day."] = "하루에 %d번 죽으세요."
L["Discover %d places."] = "장소 %d곳을 발견하세요."
L["Do business with %d merchants."] = "상인 %d명과 거래하세요."
L["Dungeons"] = "던전"
L["Eager Student"] = "열성적인 학생"
L["Early Bird"] = "아침형 인간"
L["Elite Slayer"] = "정예 학살자"
L["Encounters"] = "만남"
L["Enter %d dungeons."] = "던전 %d곳에 입장하세요."
L["Epic Fortune"] = "영웅급 행운"
L["Every journey needs a pause ..."] = "모든 여행에는 쉼표가 필요하다 …"
L["Exploration"] = "탐험"
L["Explored"] = "탐험함"
L["Where I have been"] = "내가 가 본 곳"
L["Famous places of Azeroth"] = "아제로스의 명소"
L["Find %d epic items."] = "영웅 등급 아이템 %d개를 찾으세요."
L["Find %d landmarks."] = "명소 %d곳을 찾으세요."
L["Find %d rare items."] = "희귀 아이템 %d개를 찾으세요."
L["Fortune and craft"] = "행운과 기술"
L["Globetrotter's Day"] = "세계 여행자의 하루"
L["Group with %d other adventurers."] = "다른 모험가 %d명과 파티를 맺으세요."
L["Haggler"] = "흥정꾼"
L["Hoarder"] = "수집광"
L["Homesick"] = "향수병"
L["Honour earned: %s (%s)"] = "명예 획득: %s (%s)"
L["Honour earned: %s"] = "명예 획득: %s"
L["Honour points"] = "명예 점수"
L["Honour"] = "명예"
L["Jump %d times."] = "%d번 점프하세요."
L["Just one more quest ..."] = "딱 하나만 더 …"
L["Keep this diary for %d days."] = "이 일기를 %d일 동안 기록하세요."
L["Landmark discovered: %s"] = "명소 발견: %s"
L["Landmark"] = "명소"
L["Landmarks"] = "명소"
L["Loot %d items."] = "아이템 %d개를 획득하세요."
L["Marathon"] = "마라톤"
L["Master of a Craft"] = "기술의 달인"
L["Meet %d people."] = "%d명을 만나세요."
L["Mouse wheel: zoom, drag: move, right click: reset"] = "마우스 휠: 확대/축소, 드래그: 이동, 오른쪽 클릭: 초기화"
L["Next rank: %s"] = "다음 등급: %s"
L["Night Owl"] = "올빼미"
L["Not every day is a good day ..."] = "매일이 좋은 날일 수는 없다 …"
L["Not yet explored"] = "아직 탐험하지 않음"
L["Own %d gold."] = "%d골드를 보유하세요."
L["Phoenix"] = "불사조"
L["Play %d days in a row without dying."] = "죽지 않고 %d일 연속 플레이하세요."
L["Raids"] = "공격대"
L["Raise a skill to %d."] = "전문 기술 하나를 %d까지 올리세요."
L["Reach level %d."] = "%d 레벨에 도달하세요."
L["Regions explored"] = "탐험한 지역"
L["Regular"] = "단골"
L["Rest at %d places."] = "%d곳에서 휴식하세요."
L["Secrets"] = "비밀"
L["Sightseer"] = "구경꾼"
L["Slay %d creatures in a single day."] = "하루에 몬스터 %d마리를 처치하세요."
L["Slay %d creatures."] = "몬스터 %d마리를 처치하세요."
L["Slay %d elite creatures."] = "정예 몬스터 %d마리를 처치하세요."
L["Slay %d of a single kind."] = "같은 종류의 몬스터 %d마리를 처치하세요."
L["Slay %d rare creatures."] = "희귀 몬스터 %d마리를 처치하세요."
L["So many roads, so little time ..."] = "갈 길은 많은데 시간은 없다 …"
L["Some honours stay hidden until I find them."] = "일부 명예는 내가 찾기 전까지 숨겨져 있다."
L["Spend %d hours in the world on a single day."] = "하루에 %d시간 동안 세상을 누비세요."
L["Spend %d hours in the world."] = "%d시간 동안 세상을 누비세요."
L["Take %d flights."] = "비행을 %d번 이용하세요."
L["Talk to the same person %d times."] = "같은 사람과 %d번 대화하세요."
L["The early bird catches the worm ..."] = "일찍 일어나는 새가 벌레를 잡는다 …"
L["The purse over the days"] = "날마다의 지갑"
L["There is no place like home ..."] = "집만 한 곳이 없다 …"
L["This game client knows none of the landmarks."] = "이 게임 클라이언트는 명소를 하나도 알지 못합니다."
L["Towns of Kalimdor"] = "칼림도어의 장소"
L["Towns of the Eastern Kingdoms"] = "동부 왕국의 장소"
L["Trade with %d players."] = "플레이어 %d명과 거래하세요."
L["Up, up and away ..."] = "높이, 더 높이 …"
L["Use the hearthstone %d times."] = "귀환석을 %d번 사용하기."
L["Visit %d capital cities."] = "수도 %d곳을 방문하세요."
L["Visit %d regions in a single day."] = "하루에 지역 %d곳을 방문하세요."
L["Visit %d regions."] = "지역 %d곳을 방문하세요."
L["Visit %d trainers."] = "상급자 %d명을 방문하세요."
L["Walk %d kilometres."] = "도보로 %d킬로미터를 이동하세요."
L["Well Rested"] = "푹 쉰 자"
L["What is left to discover"] = "아직 발견할 것들"
L["When the moon stands highest ..."] = "달이 가장 높이 뜰 때 …"
L["Wings of the World"] = "세상의 날개"
L["I have not seen this place yet."] = "아직 이곳을 보지 못했다."
L["I have seen every landmark. Remarkable!"] = "모든 명소를 보았다. 대단하다!"
L["days"] = "일"
L["done"] = "완료"
L["given up"] = "포기"
L["kills"] = "처치"
L["open"] = "진행 중"

-- treasure album, wanted posters
L["WANTED"] = "현상수배"
L["of %d kinds"] = "/ %d종"
L["Next mark: %d slain"] = "다음 목표: %d마리 처치"
L["Every mark reached"] = "모든 목표 달성"
L["Uncommon"] = "고급"
L["Epic"] = "영웅"
L["Legendary"] = "전설"

-- tasks of the day, pop-ups, week in review
L["Slay %d creatures today."] = "오늘 몬스터 %d마리를 처치하세요."
L["Complete %d quests today."] = "오늘 퀘스트 %d개를 완료하세요."
L["Meet %d new people."] = "새로운 사람 %d명을 만나세요."
L["Discover %d new places."] = "새로운 장소 %d곳을 발견하세요."
L["Walk %d kilometres today."] = "오늘 도보로 %d킬로미터를 이동하세요."
L["Find an uncommon or better item."] = "고급 이상 등급의 아이템을 찾으세요."
L["Visit the landmark %s."] = "명소를 방문하세요: %s."
L["Set foot in %s."] = "%s 지역에 발을 들이세요."
L["Task of the day done: %s"] = "오늘의 과제 완료: %s"
L["All tasks of the day done! %d days in a row."] = "오늘의 과제를 모두 완료했습니다! %d일 연속."
L["All tasks of the day done!"] = "오늘의 과제를 모두 완료했습니다!"
L["Tasks of the day"] = "오늘의 과제"
L["Task of the day"] = "오늘의 과제"
L["Dungeon Crawler"] = "던전 탐험가"
L["Finish %d dungeon runs."] = "던전 공략을 %d번 마치세요."
L["Diligent"] = "성실한 자"
L["Do all tasks of the day on %d days."] = "%d일 동안 오늘의 과제를 모두 완료하세요."
L["Dutiful"] = "책임감 있는 자"
L["Do all tasks of the day %d days in a row."] = "%d일 연속으로 오늘의 과제를 모두 완료하세요."
L["Open the diary"] = "일기 펼치기"
L["Close"] = "닫기"
L["The week in review"] = "주간 회고"
L["Creatures slain"] = "처치한 몬스터"
L["Levels"] = "레벨"
L["Kilometres"] = "킬로미터"
L["New places"] = "새로운 장소"
L["New regions"] = "새로운 지역"
L["Honours"] = "명예"
L["Best day"] = "최고의 날"
L["The book waits for new stories."] = "책이 새로운 이야기를 기다립니다."
L["Show a note for new discoveries"] = "새로운 발견 알림 표시"
L["Weekly look back at login"] = "접속 시 주간 회고 표시"
L["Show when an item was first found in its tooltip"] = "아이템 툴팁에 처음 발견한 날 표시"
L["In the diary: first found on %s"] = "일기: %s에 처음 발견"
L["from %s"] = "%s에게서"

-- records, level timeline, gallery, nemeses, dungeon reports
L["Records"] = "기록"
L["The best and the worst of days"] = "최고의 날과 최악의 날"
L["Most creatures slain in a day"] = "하루 최다 처치"
L["Most quests in a day"] = "하루 최다 퀘스트"
L["Richest day"] = "가장 수입이 많은 날"
L["Most experience in a day"] = "하루 최다 경험치"
L["Longest day in the world"] = "가장 오래 머문 날"
L["Longest walk in a day"] = "하루 최장 도보 이동"
L["Most places discovered in a day"] = "하루 최다 장소 발견"
L["Most new faces in a day"] = "하루 최다 새 얼굴"
L["Fastest level"] = "가장 빠른 레벨"
L["Slowest level"] = "가장 느린 레벨"
L["Longest run without dying"] = "최장 무사망 기간"
L["Darkest day"] = "가장 암울한 날"
L["Level timeline"] = "레벨 연대기"
L["How long each level took"] = "레벨별 소요 시간"
L["Played for these levels"] = "이 레벨들의 플레이 시간"
L["Per level"] = "레벨당"
L["No level-ups recorded yet."] = "아직 기록된 레벨 업이 없습니다."
L["Still on the way."] = "아직 진행 중."
L["Reached the next level on day %d."] = "%d일째에 다음 레벨 달성."
L["Gallery"] = "화랑"
L["Moments, painted in the gear of their day"] = "그날의 장비로 그린 순간들"
L["The first painting waits for my first great moment."] = "첫 그림이 나의 첫 위대한 순간을 기다린다."
L["Nemeses"] = "숙적"
L["Nemesis number one"] = "제1의 숙적"
L["Nobody has defeated me yet. Long may it last!"] = "아직 아무도 나를 쓰러뜨리지 못했다. 계속 그러길!"
L["Killed me %d times"] = "나를 %d번 죽임"
L["Revenge taken"] = "복수 완료"
L["Score unsettled"] = "갚아야 할 빚"
L["I slew them %d times."] = "내가 그들을 %d번 처치했다."
L["Dungeon reports"] = "던전 보고서"
L["No dungeon visited yet. The depths are waiting."] = "아직 방문한 던전이 없습니다. 깊은 곳이 기다립니다."
L["Duration"] = "소요 시간"
L["Fallen"] = "쓰러짐"
L["The group"] = "파티"
L["Me"] = "나"
L["Nobody fell."] = "아무도 쓰러지지 않았습니다."

-- ledger figures, achievement pop-up, blocked functions, quotes
L["Per day"] = "하루 평균"
L["Honour earned"] = "명예 획득"
L["Landmark discovered"] = "명소 발견"
L["Next tier:"] = "다음 등급:"
L["Every tier earned!"] = "모든 등급 획득!"
L["The game blocked the function %s. Please tell the author."] = "게임이 %s 기능을 차단했습니다. 제작자에게 알려 주세요."
L["This game client does not allow addons to take screenshots. Screenshots at milestones are now switched off."] = "이 게임 클라이언트는 애드온의 스크린샷을 허용하지 않습니다. 중요한 순간의 스크린샷이 꺼졌습니다."
L['"Here the journey ends, but not the story."'] = '"여정은 여기서 끝나지만, 이야기는 끝나지 않는다."'

-- first times, family book, time capsule, gatherer's map, task of the week, search, the binding
L["First times"] = "처음 해 본 일들"
L["First time"] = "처음"
L["Click for all first times."] = "클릭하면 모든 '처음'을 봅니다."
L["First creature slain"] = "첫 처치"
L["First quest completed"] = "첫 퀘스트 완료"
L["First level up"] = "첫 레벨 업"
L["First uncommon item"] = "첫 고급 아이템"
L["First death"] = "첫 죽음"
L["First group"] = "첫 파티"
L["First elite slain"] = "첫 정예 처치"
L["First trade"] = "첫 거래"
L["First hearthstone"] = "첫 귀환석"
L["First landmark"] = "첫 명소"
L["First honour"] = "첫 명예"
L["First rare item"] = "첫 희귀 아이템"
L["First rare creature"] = "첫 희귀 몬스터"
L["First flight"] = "첫 비행"
L["First gold coin"] = "첫 금화"
L["First dungeon"] = "첫 던전"
L["First boss"] = "첫 우두머리"
L["First skill at 75"] = "첫 숙련도 75"
L["First mount"] = "첫 탈것"
L["First epic item"] = "첫 영웅 아이템"

L["Family book"] = "가족의 책"
L["%d characters on this account"] = "이 계정의 캐릭터 %d명"
L["me"] = "나"
L["Last seen %s"] = "마지막 접속: %s"
L["Who got there first?"] = "누가 먼저 해냈을까?"
L["Once I log in with my other characters, they will appear here."] = "다른 캐릭터로 한 번 접속하면 여기에 나타난다."

L["Time capsule"] = "타임캡슐"
L["Letters to my future self"] = "미래의 나에게 쓰는 편지"
L["Dear me, when you read this ..."] = "이 편지를 읽을 나에게 …"
L["Seal the letter and open it ..."] = "편지를 봉인하고 열 때는 …"
L["in a week"] = "일주일 뒤"
L["in a month"] = "한 달 뒤"
L["at level %d"] = "%d 레벨에"
L["Until then the letter stays sealed. Not even I can read it."] = "그때까지 편지는 봉인된다. 나도 읽을 수 없다."
L["No letters yet."] = "아직 편지가 없습니다."
L["Written on day %d, at level %d"] = "%d일째, %d 레벨에 씀"
L["Opened on %s"] = "%s에 열림"
L["Sealed, opens on day %d"] = "봉인됨, %d일째에 열림"
L["Sealed, opens at level %d"] = "봉인됨, %d 레벨에 열림"
L["in %d days"] = "%d일 남음"
L["A letter for later was sealed."] = "나중을 위한 편지를 봉인했다."
L["A letter from the past has opened."] = "과거에서 온 편지가 열렸습니다."
L["Click to read the letter."] = "클릭하면 편지를 읽습니다."

L["Gatherer's map"] = "채집 지도"
L["Herbalism"] = "약초 채집"
L["Mining"] = "채광"
L["Skinning"] = "무두질"
L["Fishing"] = "낚시"

L["Task of the week"] = "이번 주 과제"
L["Task of the week done: %s"] = "이번 주 과제 완료: %s"
L["Click for the next goals."] = "클릭하면 다음 목표를 봅니다."
L["Slay %d creatures this week."] = "이번 주에 몬스터 %d마리를 처치하세요."
L["Complete %d quests this week."] = "이번 주에 퀘스트 %d개를 완료하세요."
L["Walk %d kilometres this week."] = "이번 주에 %d킬로미터를 걸으세요."
L["Meet %d new people this week."] = "이번 주에 새로운 사람 %d명을 만나세요."
L["Visit %d different regions this week."] = "이번 주에 서로 다른 지역 %d곳을 방문하세요."
L["Earn %d honour tiers this week."] = "이번 주에 명예 단계 %d개를 달성하세요."
L["Finish a dungeon run this week."] = "이번 주에 던전을 한 번 공략하세요."
L["Find %d new landmarks this week."] = "이번 주에 새로운 명소 %d곳을 찾으세요."
L["Week by Week"] = "한 주 한 주"
L["Complete %d tasks of the week."] = "이번 주 과제를 %d번 완료하세요."

L["Search the diary"] = "일기 검색"
L["%d more results, type a little more"] = "결과 %d개 더, 조금 더 입력하세요"

L["The binding"] = "표지"
L["Corner studs"] = "모서리 장식"
L["none yet"] = "아직 없음"
L["Next metal at %d honour points (now %d)."] = "다음 금속: 명예 점수 %d (현재 %d)."
L["Gems"] = "보석"
L["One gem for every ten honour tiers (now %d)."] = "명예 단계 10개마다 보석 하나 (현재 %d)."
L["Gold marks on the spine"] = "책등의 금박"
L["One for every ten levels."] = "10레벨마다 하나."

-- the bookplate on the endpaper
L["FROM THE LIBRARY OF"] = "서재의 주인"

-- sayings of the day (start page)
L["SAYING OF THE DAY"] = "오늘의 한마디"
L["Whoever wanders, gathers stories."] = "떠도는 자는 이야기를 모은다."
L["Every road starts at your own door."] = "모든 길은 내 집 문 앞에서 시작된다."
L["A full pack is light when the heart is lighter."] = "마음이 가벼우면 가득 찬 배낭도 가볍다."
L["Maps show the way, but only feet know it."] = "지도는 길을 보여 주지만, 길을 아는 건 발뿐이다."
L["The longest journey is the one you never write down."] = "가장 긴 여행은 끝내 적지 않은 여행이다."
L["Ink fades slower than memory."] = "잉크는 기억보다 천천히 바랜다."
L["A good campfire turns strangers into companions."] = "좋은 모닥불은 낯선 이를 동료로 만든다."
L["The mountain does not care how tired you are. Just keep going."] = "산은 네가 얼마나 지쳤는지 신경 쓰지 않는다. 계속 걸으면 그만이다."
L["Today's detour is tomorrow's best story."] = "오늘 돌아간 길이 내일의 가장 좋은 이야기가 된다."
L["Gold comes and goes, the story stays."] = "금화는 오고 가지만 이야기는 남는다."
L["Count the days by friends, not by miles."] = "날들은 거리로 세지 말고 친구로 세어라."
L["Even the smallest kobold guards a candle for someone."] = "가장 작은 코볼트도 누군가를 위해 양초를 지킨다."
L["Resting is part of the road."] = "쉬는 것도 여정의 일부다."
L["Fear is a map with too many blank spots."] = "두려움은 빈칸이 너무 많은 지도다."
L["Every scar has a page in this book."] = "모든 흉터는 이 책에 한 페이지씩 있다."
L["Look back now and then. The view is part of the journey."] = "가끔은 뒤를 돌아보라. 그 풍경도 여행의 일부다."
L["The wise traveller asks the innkeeper first."] = "현명한 여행자는 여관 주인에게 먼저 묻는다."
L["Rain on the road, sunshine in the story."] = "길 위엔 비, 이야기 속엔 햇살."
L["Whoever never falls never learns to get up."] = "넘어져 보지 않은 자는 일어서는 법을 배우지 못한다."
L["A quest half done is still a step forward."] = "절반만 끝낸 퀘스트도 한 걸음 나아간 것이다."
L["The horizon travels with you, which is why it never gets dull."] = "지평선은 나와 함께 여행한다. 그래서 지루할 틈이 없다."
L["Write it down, or it never happened."] = "적어 두지 않으면 일어나지 않은 일이다."
L["Old boots know more than new maps."] = "낡은 장화가 새 지도보다 많이 안다."
L["Courage is being afraid and saddling up anyway."] = "용기란 두려워하면서도 안장을 얹는 것이다."
L["Tomorrow the road will still be there. Tonight the fire is warm."] = "내일도 길은 그대로 있다. 오늘 밤은 모닥불이 따뜻하다."
L["A traveller's purse is light, a traveller's diary is heavy."] = "여행자의 주머니는 가볍고 일기장은 무겁다."
L["The best places are on no map."] = "가장 좋은 곳들은 어느 지도에도 없다."
L["Every hero once did not know the way."] = "모든 영웅도 한때는 길을 몰랐다."
L["Share your bread, and the road shares its secrets."] = "빵을 나누면 길도 비밀을 나눠 준다."
L["The story is not over while a page is still blank."] = "빈 페이지가 남아 있는 한 이야기는 끝나지 않았다."

-- covered cards in the bestiary: kinds your other characters know
L["Not yet discovered"] = "아직 발견하지 못함"
L["Known to %s"] = "이미 아는 캐릭터: %s"
L["%d to discover"] = "%d종 미발견"
L["in the east"] = "동쪽"
L["in the south-east"] = "남동쪽"
L["in the south"] = "남쪽"
L["in the south-west"] = "남서쪽"
L["in the west"] = "서쪽"
L["in the north-west"] = "북서쪽"
L["in the north"] = "북쪽"
L["in the north-east"] = "북동쪽"
L["in the middle"] = "가운데"
L["Screenshots at milestones: on"] = "중요한 순간 스크린샷: 켜짐"
L["Screenshots at milestones: off"] = "중요한 순간 스크린샷: 꺼짐"
L["Demo mode is off."] = "데모 모드가 꺼졌습니다."
L["Demo mode is on. Nothing you do now is written into your diary. Type /wfd demo again to leave."] = "데모 모드가 켜졌습니다. 지금 하는 일은 일기에 기록되지 않습니다. 나가려면 /wfd demo를 다시 입력하세요."
L["I have died, but who did it slipped past the diary."] = "이미 쓰러진 적이 있지만, 누구의 짓인지는 일기가 놓쳤다."
L["Angler"] = "낚시꾼"
L["Raise Fishing to %d."] = "낚시 숙련도를 %d까지 올리세요."
L["Big Catch"] = "대어"
L["Catch %d fish."] = "물고기를 %d마리 낚으세요."
L["Field Medic"] = "야전 의무병"
L["Raise First Aid to %d."] = "응급치료 숙련도를 %d까지 올리세요."
L["Camp Cook"] = "야영 요리사"
L["Raise Cooking to %d."] = "요리 숙련도를 %d까지 올리세요."
L["Sighted, not yet slain"] = "목격했지만 아직 처치하지 못함"
L["perhaps %s"] = "아마 %s"
L["I have been %s of this area least of all. Something may still be waiting there."] = "이 지역에서 내가 가장 덜 가 본 곳은 %s이다. 그곳에 아직 무언가가 기다릴지도 모른다."
L["Defeat a boss."] = "우두머리를 처치하세요."
L["Slay a rare creature."] = "희귀 몬스터를 처치하세요."
L["Slay an elite creature."] = "정예 몬스터를 처치하세요."
L["Visit a capital city."] = "수도를 방문하세요."
L["Enter a dungeon."] = "던전에 들어가세요."
L["Take a flight."] = "비행을 이용하세요."
L["Group with another adventurer."] = "다른 모험가와 파티를 맺으세요."
L["Visit a trainer."] = "훈련사를 찾아가세요."
L["Trade with another player."] = "다른 플레이어와 거래하세요."
L["Complete a quest."] = "퀘스트를 완료하세요."
L["Die once and rise again."] = "한 번 죽었다가 다시 일어나세요."
L["Finish a dungeon run."] = "던전 공략을 한 번 마치세요."
L["Do all tasks of the day on one day."] = "하루 동안 그날의 과제를 모두 완료하세요."
L["Complete a task of the week."] = "주간 과제를 완료하세요."
L["Find a rare item."] = "희귀 아이템을 찾으세요."
L["Find an epic item."] = "영웅 아이템을 찾으세요."
L["Dear me, if you are reading this, you made it through the first week. Did you ever find out who was stealing the candles in the mine?"] = "나에게. 이 글을 읽고 있다면 첫 주를 무사히 넘긴 거야. 광산에서 양초를 훔쳐 가던 게 누군지 알아냈니?"
L["Marker set on the map: %s (%d, %d)"] = "지도에 표시를 남겼습니다: %s (%d, %d)"
L["No marker can be set on this map."] = "이 지도에는 표시를 남길 수 없습니다."
L["Click to set a marker on the map."] = "클릭하면 지도에 표시를 남깁니다."
L["Right-click for the map of this region."] = "오른쪽 클릭: 이 지역의 지도"
L["1 kind"] = "1종"
L["Discover a new place."] = "새로운 장소를 하나 발견하세요."
L["Walk one kilometre today."] = "오늘 1킬로미터를 걸으세요."
L["Just play, I'll write along. Every day you play becomes a page in this book."] = "그냥 플레이하세요. 제가 함께 기록할게요. 플레이한 하루하루가 이 책의 한 페이지가 됩니다."
L["Discover %d flight paths."] = "비행 경로를 %d개 발견하세요."
L["A sketch: %d more and it is in colour."] = "스케치: %d마리 더 처치하면 색이 입혀집니다."
L["%d more and I am a connoisseur."] = "%d마리 더 처치하면 전문가가 된다."
L["Connoisseur of this kind"] = "이 종의 전문가"
L["First slain on day %d"] = "%d일째에 처음 처치"
L["Best loot"] = "최고의 전리품"
L["Got me once."] = "나를 한 번 쓰러뜨렸다."
L["Got me %d times."] = "나를 %d번 쓰러뜨렸다."
L["CONNOISSEUR"] = "전문가"
L["Connoisseur"] = "전문가"
L["Right-click to close."] = "오른쪽 클릭하면 닫힙니다."
L["bookmark"] = "책갈피"
L["Goals and honour"] = "목표와 명예"
L["The world"] = "세계"
L["Hunt and loot"] = "사냥과 전리품"
L["People and money"] = "사람과 돈"
L["Keepsakes"] = "기념품"
L["Best find for every slot"] = "부위별 최고의 발견"
L["worn right now"] = "지금 착용 중"
L["Click to show only these."] = "클릭하면 이것만 보입니다."
L["Click to show all again."] = "클릭하면 다시 모두 보입니다."
L["Ctrl-click to set or remove a bookmark here."] = "Ctrl-클릭으로 여기에 책갈피를 꽂거나 뺍니다."
L["Click to open, right-click to remove."] = "클릭하면 펼치고, 오른쪽 클릭하면 뺍니다."
L["I am here."] = "내가 있는 곳"
L["Click for the hunting grounds of this area."] = "클릭하면 이 지역의 사냥터를 봅니다."
L["%d more, then in colour"] = "%d마리 더 잡으면 컬러"
L["%d more, then a connoisseur"] = "%d마리 더 잡으면 전문가"
L["%d kinds, %d slain"] = "%d종, %d마리 처치"
L["Hunting grounds"] = "사냥터"
L["Versatile Hunter"] = "다재다능한 사냥꾼"
L["Slay creatures of %d different types."] = "서로 다른 %d가지 유형의 생물을 처치하세요."
L["Slay 50 of each of %d kinds."] = "%d종을 각각 50마리씩 처치하세요."
L["Slay 50 of one kind."] = "한 종을 50마리 처치하세요."
L["Quick on its feet, but it never looks back."] = "발은 빠르지만 절대 뒤를 돌아보지 않는다."
L["Its pelt would fetch a fair price in town."] = "가죽은 마을에서 꽤 값이 나가겠다."
L["Talks big, fights small."] = "말만 거창하고 싸움은 시시하다."
L["Carried more coins than sense."] = "지혜보다 동전을 더 많이 지니고 있었다."
L["Smells worse than it fights."] = "싸움보다 냄새가 더 지독하다."
L["Dead once already. Twice is a habit."] = "이미 한 번 죽었다. 두 번이면 습관이다."
L["Burning eyes, burning temper."] = "불타는 눈, 불타는 성미."
L["Whoever summoned this one owes me an apology."] = "이걸 소환한 자는 내게 사과해야 한다."
L["Not alive, not dead, simply angry."] = "살아 있지도 죽지도 않았다. 그냥 화가 나 있다."
L["Left nothing behind but a puddle of fury."] = "분노의 웅덩이 말고는 아무것도 남기지 않았다."
L["Scales like armour. Mind the tail."] = "갑옷 같은 비늘. 꼬리를 조심할 것."
L["One day I will face its big brothers."] = "언젠가 그 큰형들과 맞서게 되겠지."
L["The ground shook long after it fell."] = "쓰러진 뒤에도 한참 동안 땅이 흔들렸다."
L["Big enough to have its own weather."] = "자기만의 날씨가 있을 만큼 거대하다."
L["Gnomish work, no doubt. Loud and leaky."] = "노움의 작품이 분명하다. 시끄럽고 줄줄 샌다."
L["It sparked, it whirred, it stopped."] = "불꽃이 튀고, 윙윙거리더니, 멈췄다."
L["It never stood a chance."] = "애초에 승산이 없었다."
L["Small, harmless and now a footnote."] = "작고, 무해하며, 이제는 각주가 되었다."
L["A strange creature. I made a note, just in case."] = "이상한 생물이다. 혹시 몰라 적어 두었다."
L["Worth remembering, or at least worth writing down."] = "기억할 만하다. 적어도 적어 둘 만은 하다."
L["Back"] = "뒤로"
L["Size: %d%%"] = "크기: %d%%"
L["Next"] = "다음"
L["Keys"] = "단축키"
L["Notifications"] = "알림"
L["Important only"] = "중요한 것만"
L["Quiet"] = "조용히"
L["Important: levels, bosses, rare creatures and finds, dungeons, honours and letters."] = "중요한 것: 레벨, 우두머리, 희귀 생물과 발견물, 던전, 명예, 편지."
L["Home"] = "Home"
L["End"] = "End"
L["today's entry"] = "오늘의 기록"
L["Backspace"] = "백스페이스"
L["back"] = "뒤로"
L["Ctrl + mouse wheel"] = "Ctrl + 마우스 휠"
L["Ctrl + F"] = "Ctrl + F"
L["A key to open the book can be set in the game's key bindings, under AddOns."] = "게임의 단축키 설정에서 애드온 항목에 책을 여는 키를 지정할 수 있습니다."
L["Right-click to go to a page."] = "오른쪽 클릭으로 페이지로 이동합니다."
L["%d new since I last read"] = "마지막으로 읽은 뒤 새 항목 %d개"
L["Right-click for the settings."] = "오른쪽 클릭으로 설정을 엽니다."
L["Drag to move this button."] = "끌어서 이 버튼을 옮깁니다."
L["Click to open."] = "클릭하여 엽니다."
L["Moving code"] = "이전 코드"
L["This code holds the whole diary of this character. Copy it with Ctrl+C and keep it somewhere safe, for example in a text file. On the other computer, open the same window with \"Read a moving code\" and paste it there."] = "이 코드에는 이 캐릭터의 일지 전체가 담겨 있습니다. Ctrl+C로 복사해 텍스트 파일 등 안전한 곳에 보관하세요. 다른 컴퓨터에서 \"이전 코드 읽기\"로 창을 열고 붙여 넣으면 됩니다."
L["The code could not be made."] = "코드를 만들 수 없습니다."
L["%d days, %d characters. Now press Ctrl+C."] = "%d일, %d자. 이제 Ctrl+C를 누르세요."
L["Read a moving code"] = "이전 코드 읽기"
L["Paste the moving code of this character with Ctrl+V. The diary written on this computer is then replaced by the one from the code, and the interface is reloaded."] = "Ctrl+V로 이 캐릭터의 이전 코드를 붙여 넣으세요. 이 컴퓨터의 일지는 코드의 일지로 바뀌고 인터페이스가 다시 불러와집니다."
L["Waiting for a code ..."] = "코드를 기다리는 중 …"
L["Replace the diary and reload"] = "일지를 교체하고 다시 불러오기"
L["This is not a moving code of the diary."] = "일지의 이전 코드가 아닙니다."
L["The code is damaged or incomplete. Copy it again, all of it."] = "코드가 손상되었거나 불완전합니다. 전체를 다시 복사하세요."
L["Diary of %s (%s), %d days, %d kinds of creatures, %d people."] = "%s (%s)의 일지, %d일, 생물 %d종, 인물 %d명."
L["Careful: this code belongs to %s, but you are playing %s."] = "주의: 이 코드는 %s의 것이지만 지금은 %s(으)로 플레이 중입니다."
L["The diary of this character on this computer will be replaced."] = "이 컴퓨터에 있는 이 캐릭터의 일지가 교체됩니다."
L["Leave demo mode first."] = "먼저 데모 모드를 끝내세요."
L["moving code of this character"] = "이 캐릭터의 이전 코드"
L["read a moving code"] = "이전 코드 읽기"
L["Moving to another computer"] = "다른 컴퓨터로 옮기기"
L["Make a moving code"] = "이전 코드 만들기"
L["Or simply take the WTF folder of the game with you: it holds the diaries of all characters."] = "또는 게임 폴더의 WTF 폴더를 그대로 가져가세요. 모든 캐릭터의 일지가 들어 있습니다."
L["A small window with today's figures, the tasks and the honours closest to their next tier. Drag it by its title, fold it with the minus."] = "오늘의 수치, 과제, 다음 단계에 가장 가까운 명예를 보여 주는 작은 창입니다. 제목을 끌어 옮기고 빼기로 접을 수 있습니다."
L["Appearance"] = "모양"
L["Click to open the diary there."] = "클릭하면 일지의 해당 부분이 열립니다."
L["Fold in or out"] = "접기 또는 펼치기"
L["Leather and gold"] = "가죽과 금장"
L["Modern"] = "모던"
L["Next honours"] = "다음 명예"
L["Online"] = "접속"
L["Show the companion beside the game"] = "게임 옆에 동반 창 표시"
L["Size of the writing"] = "글자 크기"
L["Strong contrast"] = "높은 대비"
L["Style of the book"] = "책 스타일"
L["The companion can be shown again in the settings or with /wfd companion."] = "동반 창은 설정이나 /wfd companion으로 다시 표시할 수 있습니다."
L["km"] = "km"
L["show or hide the companion"] = "동반 창 표시 또는 숨기기"
L["The diary found here belonged to an earlier character of the same name. It has been put aside and a new diary has been started for you. |cffffd100/wfd restore|r brings it back."] = "이곳에 있던 일기는 같은 이름을 가진 이전 캐릭터의 것이었습니다. 그 일기는 따로 보관하고 새 일기를 시작했습니다. |cffffd100/wfd restore|r로 되돌릴 수 있습니다."
L["bring back the diary put aside"] = "따로 보관한 일기 되돌리기"
L["No diary has been put aside."] = "따로 보관한 일기가 없습니다."
L["The diary put aside is back. The interface is reloaded."] = "따로 보관한 일기를 되돌렸습니다. 인터페이스를 다시 불러옵니다."

-- Angler's log
L["Angler's log"] = "낚시 일지"
L["A collector's album of everything the line brought up"] = "낚싯줄이 건져 올린 모든 것의 수집 앨범"
L["Land %d different catches."] = "서로 다른 어획물 %d종을 낚으세요."
L["Casts"] = "던진 횟수"
L["Fish"] = "물고기"
L["Treasure"] = "보물"
L["Junk"] = "잡동사니"
L["Odds and ends"] = "기타"
L["Nothing has bitten yet."] = "아직 아무것도 물지 않았습니다."
L["Waters and tackle"] = "낚시터와 낚시 도구"
L["Where it bites, and what I fished with"] = "입질이 오는 곳과 내가 사용한 도구"
L["Waters"] = "낚시터"
L["%d caught in %d casts"] = "%d번 던져 %d마리 낚음"
L["Tackle"] = "낚시 도구"
L["%d casts"] = "%d회 던짐"
L["No fishing pole seen yet."] = "아직 낚싯대를 본 적이 없습니다."
L["Casts with a lure"] = "미끼를 쓴 횟수"
L["Casts in all"] = "총 던진 횟수"
L["CAUGHT"] = "낚음"
L["Caught"] = "낚음"
L["Of all catches"] = "전체 어획 중"
L["First catch"] = "첫 어획"
L["Last catch"] = "마지막 어획"
L["On a lure"] = "미끼 사용"
L["WHERE IT BIT"] = "입질한 곳"
L["Next mark: %d caught"] = "다음 목표: %d개 낚기"
L["New catch: %s"] = "새로운 어획: %s"
L["Catch"] = "어획"
L["Fish Lore"] = "물고기 박사"
L["Fishing pole"] = "낚싯대"
L["Lure"] = "미끼"
L["Fishing gear"] = "낚시 장비"

-- 0.1.11: the today page, group pages, dog-ears, search filters, the companion's offer
L["Click to go to a page."] = "클릭하면 원하는 페이지로 이동합니다."
L["Right-click for the contents."] = "오른쪽 클릭하면 목차로 갑니다."
L["Click to set a bookmark here."] = "클릭하면 여기에 책갈피를 꽂습니다."
L["Click to remove the bookmark."] = "클릭하면 책갈피를 뺍니다."
L["All %d bookmarks are in use. Remove one first."] = "책갈피 %d개를 모두 사용 중입니다. 먼저 하나를 지우세요."
L["Before the diary"] = "일기 이전"
L["open a part: today, bestiary, honour, ledger, atlas, settings ... or a day number"] = "항목 열기: today, bestiary, honour, ledger, atlas, settings … 또는 일 번호"
L["Parchment"] = "양피지"
L["Parchment is bright, like old quest paper."] = "양피지는 퀘스트 종이처럼 밝습니다."
L["General"] = "일반"
L["Tasks"] = "과제"
L["Day, week and month"] = "일, 주, 월"
L["Perfect days"] = "완벽한 날"
L["Longest run"] = "최장 연속"
L["Tasks done"] = "완료한 과제"
L["Weeks done"] = "완료한 주"
L["Months done"] = "완료한 달"
L["Task of the month"] = "이번 달 과제"
L["Task of the month done: %s"] = "이번 달 과제 완료: %s"
L["Slay %d creatures this month."] = "이번 달에 몬스터 %d마리를 처치하세요."
L["Complete %d quests this month."] = "이번 달에 퀘스트 %d개를 완료하세요."
L["Walk %d kilometres this month."] = "이번 달에 %d킬로미터를 걸으세요."
L["Meet %d new people this month."] = "이번 달에 새로운 사람 %d명을 만나세요."
L["Visit %d different regions this month."] = "이번 달에 서로 다른 지역 %d곳을 방문하세요."
L["Earn %d honour tiers this month."] = "이번 달에 명예 단계 %d개를 달성하세요."
L["Finish %d dungeon runs this month."] = "이번 달에 던전을 %d번 공략하세요."
L["Find %d new landmarks this month."] = "이번 달에 새로운 명소 %d곳을 찾으세요."
L["Waypoint set: %s"] = "경로 지점 지정됨: %s"
L["Map controls"] = "지도 조작"
L["Mouse wheel: zoom"] = "마우스 휠: 확대/축소"
L["Drag: move the map"] = "드래그: 지도 이동"
L["Right click: reset"] = "오른쪽 클릭: 초기화"
L["New since I last read"] = "마지막으로 읽은 뒤 새로 생긴 것"
L["Nothing new since I last read."] = "마지막으로 읽은 뒤 새로운 것이 없습니다."
L["Fills as soon as there is something to tell."] = "들려줄 이야기가 생기면 채워집니다."
L["%d new moments"] = "새로운 순간 %d개"
L["Names from the game (places, creatures, items) stay in the language of the game client."] = "게임에서 오는 이름(장소, 몬스터, 아이템)은 게임 클라이언트의 언어로 남습니다."

L["%d days, %d kills, %d quests"] = "%d일, %d마리 처치, 퀘스트 %d개"

-- memories and anniversaries
L["A memory"] = "추억"
L["Read that day (day %d)"] = "그날 읽기 (%d일째)"
L["The diary's birthday"] = "일기의 생일"
L["%d hours in the world"] = "이 세상에서 %d시간"
L["Anniversary"] = "기념일"
L["Nothing from earlier days to remember today."] = "오늘 떠올릴 지난날의 기록이 없습니다."
L["A memory as a note at login"] = "접속 시 추억 알림 표시"
L["show today's memory again"] = "오늘의 추억 다시 보기"
loc.narrator.memory = {
    years = "%d년 전 오늘",
    days = "%d일 전",
    intro = {
        "%s, 나는 %s에 있었다.",
        "%s, 나는 %s 쪽을 걷고 있었다.",
    },
    first = "그리고 처음 해 본 일: %s.",
}
loc.narrator.jubilee = {
    born = "이 일기의 첫 장을 쓴 지 벌써 %d년이 지났다.",
    hours = "이 세상에서 보낸 시간이 벌써 %d시간이다. 꽤 먼 길을 왔다.",
    level = "%d년 전 이맘때 %d레벨에 도달했다.",
}

-- fate: every death
L["Fate"] = "운명"
L["Every fall on the way"] = "길 위의 모든 쓰러짐"
L["Places of death"] = "죽은 장소"
L["Last death"] = "마지막 죽음"
L["Every death"] = "모든 죽음"
L["Cause unknown"] = "원인 불명"
L["Group: %d"] = "파티: %d명"
L["Stubborn"] = "끈기"
L["Defeat a foe that has defeated me three times."] = "나를 세 번 쓰러뜨린 적을 처치하기."

-- the journey replayed on the atlas
L["My journey, day by day"] = "나의 여정, 하루하루"
L["Day by day, from the first step to today."] = "첫걸음부터 오늘까지, 하루하루."
L["Pause"] = "일시정지"
L["Keep the picture"] = "그림 남기기"
L["Drag to go to a day."] = "끌어서 원하는 날로 이동합니다."
L["Esc ends the replay."] = "Esc를 누르면 재생이 끝납니다."
L["This game client does not allow addons to take screenshots."] = "이 게임 클라이언트는 애드온의 스크린샷을 허용하지 않습니다."
L["kill"] = "처치"
L["day"] = "일"
L["Nothing slain here yet."] = "아직 여기서 처치한 것이 없다."
L["No places discovered here yet."] = "아직 여기서 발견한 장소가 없다."
L["Every first, with its day and place"] = "모든 처음, 그날과 장소와 함께"
L["Leather and gold is the classic book. Modern is flat and calm, strong contrast makes all writing brighter."] = "가죽과 금장은 고전적인 책입니다. 모던은 단순하고 차분하며, 높은 대비는 모든 글자를 더 밝게 합니다."
L["Still to come"] = "아직 남음"
L["%d still to find"] = "%d곳 더 발견하기"
L["No nemesis yet: nobody has defeated me so far."] = "아직 숙적이 없다. 지금까지 나를 쓰러뜨린 자는 없다."
L["Data"] = "데이터"
L["Library"] = "서재"
L["Books I read along the way"] = "길 위에서 읽은 책들"
L["Book"] = "책"
L["Note"] = "쪽지"
L["Plaque"] = "명판"
L["%d books on the shelf"] = "책장에 책 %d권"
L["To read later"] = "나중에 읽기"
L["The shelf is empty. Every book, note and plaque I read will stand here."] = "책장이 비어 있다. 내가 읽는 모든 책, 쪽지, 명판이 여기에 꽂힌다."
L["Pages are missing: read the rest to complete this book."] = "빠진 쪽이 있습니다. 나머지를 읽으면 책이 완성됩니다."
L["Read by %s on %s"] = "%s이(가) %s에 읽음"
L["Read later"] = "나중에 읽기"
L["Bookworm"] = "책벌레"
L["Read %d books, notes and plaques."] = "책, 쪽지, 명판을 %d개 읽으세요."
L["Read a book, a note or a plaque."] = "책, 쪽지, 명판 중 하나를 읽으세요."
L["Scholar"] = "학자"
L["Read %d books to the last page."] = "책 %d권을 마지막 쪽까지 읽으세요."
L["Read a book to the last page."] = "책 한 권을 마지막 쪽까지 읽으세요."
L["My title"] = "나의 칭호"
L["In the showcase"] = "진열장에 있음"
L["Showcase"] = "진열장"
L["Click to make this my title."] = "클릭하여 이것을 나의 칭호로 정한다."
L["Click to give up this title."] = "클릭하여 이 칭호를 내려놓습니다."
L["Right-click to put it in the showcase."] = "오른쪽 클릭으로 진열장에 올립니다."
L["Right-click to take it out of the showcase."] = "오른쪽 클릭으로 진열장에서 내립니다."
L["Steel sharpened, name written down."] = "강철은 날카롭고 이름은 기록되었다."
L["The road is longer, and so is the map."] = "길은 길어지고 지도도 넓어진다."
L["Strangers become faces in the book."] = "낯선 이들이 책 속의 얼굴이 된다."
L["Another line in the story of this life."] = "이 삶의 이야기에 한 줄이 더해졌다."
L["Not every treasure shines at first."] = "모든 보물이 처음부터 빛나는 것은 아니다."
L["Some pages only open for the curious."] = "어떤 쪽은 호기심 많은 이에게만 열린다."
L["Hall of fame"] = "명예의 전당"
L["Goal reached"] = "목표 달성"
L["Savings goal"] = "저축 목표"
L["Set a savings goal"] = "저축 목표 정하기"
L["Click to change the goal."] = "클릭하여 목표를 바꿉니다."
L["Right-click to take the goal away."] = "오른쪽 클릭으로 목표를 없앱니다."
L["My own goals"] = "나만의 목표"
L["Remove this goal"] = "이 목표 지우기"
L["What I want to do next goes here, ticked off when it is done."] = "다음에 하고 싶은 일을 여기에 적고, 끝나면 체크한다."
L["Add a goal"] = "목표 추가"
L["What do I want to do next?"] = "다음에 무엇을 할까?"
L["%d days with entries"] = "기록이 있는 날 %d일"
L["%d levels gained"] = "얻은 레벨 %d"
L["A year of travel in figures"] = "숫자로 보는 여행의 한 해"
L["Best month: %s with %d kills"] = "가장 좋은 달: %s (처치 %d)"
L["Busiest day: %s with %d kills"] = "가장 바쁜 날: %s (처치 %d)"
L["Days"] = "일수"
L["Month by month"] = "월별"
L["The first year is still being written."] = "첫 해는 아직 쓰이는 중입니다."
L["Time online: %s"] = "접속 시간: %s"
L["Year %d"] = "%d년"
L["Year book"] = "연감"
L["If you enjoy the diary, you can support its development:"] = "일기가 마음에 드신다면 개발을 후원해 주세요:"
L["Support"] = "후원"
L["%d mounts"] = "탈것 %d종"
L["%d rides"] = "탑승 %d회"
L["%d factions"] = "진영 %d개"
L["%d years ago today, %s brought me down in %s."] = "%d년 전 오늘, %s에게 %s에서 쓰러졌다."
L["%d years ago today I fell in %s."] = "%d년 전 오늘, %s에서 쓰러졌다."
L["First ridden on day %d"] = "%d일째에 처음 탑승"
L["Into the chat"] = "대화창으로"
L["Most days were: %s (%d)"] = "가장 많았던 날: %s (%d)"
L["Mounts"] = "탈것"
L["My week: %d kills, %d quests, %s km, %d levels, %d new places."] = "나의 한 주: 처치 %d, 퀘스트 %d, %s km, 레벨 %d, 새로운 장소 %d."
L["Narrow down the days: z:region  lv:20-30  d:30 (the last 30 days)"] = "날짜 좁히기: z:지역  lv:20-30  d:30 (최근 30일)"
L["Reputation"] = "평판"
L["Reputation steps up: %d"] = "오른 평판 단계: %d"
L["Seen on day %d as %s"] = "%d일째에 %s 상태로 확인"
L["The copy from before the update to version %s is back. The interface is reloaded."] = "버전 %s 업데이트 전의 사본이 돌아왔습니다. 인터페이스를 다시 불러옵니다."
L["The first ride is still to come."] = "첫 탑승은 아직 오지 않았다."
L["There is no copy from before an update."] = "업데이트 전의 사본이 없습니다."
L["A day of battle"] = "전투의 날"
L["A day on the road"] = "길 위의 날"
L["A day of quests"] = "퀘스트의 날"
L["A day of fortune"] = "행운의 날"
L["A quiet day"] = "조용한 날"
L["A day of mourning"] = "애도의 날"
L["Every mount, and the day it was first ridden"] = "모든 탈것과 처음 탄 날"
L["How the factions came to see me"] = "진영들이 나를 알게 된 과정"
L["bring back the copy from before the last update"] = "마지막 업데이트 전의 사본 되돌리기"
L["Drag to move."] = "드래그하여 이동합니다."
L["The notes are back at the top of the screen."] = "알림이 다시 화면 위쪽에 표시됩니다."
L["put the notes back at the top of the screen"] = "알림을 화면 위쪽으로 되돌리기"
L["Show a note to move it"] = "알림을 띄워 옮기기"
L["Put the notes back at the top"] = "알림을 위쪽으로 되돌리기"
L["Pop-up notes"] = "팝업 알림"
L["Mouse wheel changes the size."] = "마우스 휠로 크기를 바꿉니다."
L["A memory on Start"] = "시작 화면의 추억"
L["All landmarks"] = "모든 명소"
L["All tasks and own goals"] = "모든 과제와 나만의 목표"
L["Bookmarks"] = "책갈피"
L["Change the language?"] = "언어를 바꿀까요?"
L["Collections"] = "수집"
L["Commands"] = "명령어"
L["Continue reading: %s"] = "이어 읽기: %s"
L["Corner at the bottom right"] = "오른쪽 아래 모서리"
L["Ctrl + mouse wheel changes the size of everything."] = "Ctrl + 마우스 휠로 전체 크기를 바꿉니다."
L["Drag to change the size of the window."] = "끌어서 창 크기를 바꿉니다."
L["Escape"] = "Esc"
L["Every honour is at its highest tier."] = "모든 명예가 최고 단계입니다."
L["Every landmark seen"] = "모든 명소를 보았습니다"
L["Gold today"] = "오늘의 골드"
L["Help"] = "도움말"
L["It can no longer be moved or resized by mistake."] = "실수로 옮기거나 크기를 바꿀 수 없게 됩니다."
L["Keys while the mouse is over the window"] = "마우스가 창 위에 있을 때의 단축키"
L["Keys, mouse and commands"] = "단축키, 마우스, 명령어"
L["Language, export, moving, demo"] = "언어, 내보내기, 이사, 데모"
L["Lock the window"] = "창 잠그기"
L["Mouse"] = "마우스"
L["No tasks today."] = "오늘은 과제가 없습니다."
L["Nothing to remember on this day yet. In a year, this card tells what happened today."] = "이 날의 추억은 아직 없습니다. 1년 뒤에는 오늘 있었던 일을 여기서 보여 줍니다."
L["Open the settings"] = "설정 열기"
L["Read today's entry"] = "오늘의 일기 읽기"
L["Reload now"] = "지금 다시 불러오기"
L["Reset the position and size"] = "위치와 크기 초기화"
L["Right-click a bookmark in the register"] = "목차의 책갈피를 오른쪽 클릭"
L["Set a waypoint"] = "웨이포인트 설정"
L["Show all keys and commands"] = "모든 단축키와 명령어 보기"
L["Size of the window"] = "창 크기"
L["Start"] = "시작"
L["Style, size of the writing, language and data are in the settings of the diary."] = "스타일, 글자 크기, 언어, 데이터는 일기의 설정에 있습니다."
L["The window"] = "창"
L["closes what lies on top, then the window"] = "맨 위의 것을 닫고, 그다음 창을 닫습니다"
L["drag to change the size of the window"] = "끌어서 창 크기 바꾸기"
L["drag to move the window"] = "끌어서 창 옮기기"
L["list the commands in the chat"] = "채팅에 명령어 목록 보기"
L["on foot"] = "도보"
L["size of the window"] = "창 크기"
L["By area"] = "지역별"
L["By kind"] = "종류별"
L["By water"] = "물가별"
L["Closest to the next card"] = "다음 카드가 가까운 순"
L["Connoisseurs"] = "전문가"
L["Filter by name"] = "이름으로 거르기"
L["Kinds"] = "종류"
L["Last slain"] = "최근 처치 순"
L["Most caught"] = "많이 낚은 순"
L["Most slain"] = "많이 처치한 순"
L["Newest first"] = "최신 순"
L["Nothing here yet."] = "아직 아무것도 없습니다."
L["Nothing matches this choice."] = "이 선택에 맞는 것이 없습니다."
L["Previous"] = "이전"
L["Rare and bosses"] = "희귀와 우두머리"
L["Sketches"] = "스케치"
L["Still to find"] = "아직 찾을 것"
L["To discover"] = "발견할 것"
L["Where the line was cast, and with what"] = "낚싯줄을 던진 곳과 도구"
L["A to Z"] = "가나다순"
L["Done"] = "완료"
L["Flight masters"] = "비행 조련사"
L["Given up"] = "포기"
L["Merchants"] = "상인"
L["Met last"] = "최근에 만난 순"
L["Most spoken to"] = "가장 많이 대화한 순"
L["Open"] = "진행 중"
L["Quest givers"] = "퀘스트 제공자"
L["Regulars"] = "단골"
L["Trainers"] = "전문 기술자"
L["Best first"] = "좋은 것부터"
L["Best per slot"] = "부위별 최고"
L["By category"] = "분류별"
L["By slot"] = "부위별"
L["Closest to the next tier"] = "다음 단계가 가까운 순"
L["Earned"] = "획득"
L["In progress"] = "진행 중"
L["Secret"] = "비밀"
L["Tiers"] = "단계"
L["Title"] = "칭호"
L["Worn now"] = "지금 착용 중"
L["%d goals at most: tick one off or remove it first."] = "목표는 최대 %d개입니다. 먼저 하나를 완료하거나 지우세요."
L["%d new"] = "새 항목 %d개"
L["%d parts"] = "%d개 부분"
L["Reload the interface"] = "인터페이스 다시 불러오기"
L["Type /reload to finish."] = "마무리하려면 /reload를 입력하세요."
L["%d bosses"] = "우두머리 %d"
L["%d fallen"] = "쓰러짐 %d"
L["By dungeon"] = "던전별"
L["By foe"] = "적별"
L["By level"] = "레벨별"
L["Creatures"] = "몬스터"
L["Dungeons, cities and other places of their own"] = "던전, 도시 및 고유 지도가 있는 장소"
L["Fastest first"] = "빠른 순"
L["Finds"] = "채집물"
L["First ridden"] = "처음 탄 순"
L["First ride"] = "첫 탑승"
L["Graves"] = "무덤"
L["Highest standing"] = "높은 평판 순"
L["Most kills"] = "처치 많은 순"
L["Most rides"] = "탑승 많은 순"
L["Most together"] = "함께한 순"
L["Nobody fell"] = "아무도 쓰러지지 않음"
L["Other places"] = "기타 장소"
L["Remove"] = "삭제"
L["Resting places"] = "휴식 장소"
L["Rides"] = "탑승"
L["Show all %d days"] = "%d일 모두 보기"
L["Show fewer"] = "간단히 보기"
L["Show on the world map"] = "세계 지도에서 보기"
L["With fallen"] = "쓰러진 자 있음"
L["World map"] = "세계 지도"
L["Chapters"] = "장"
L["Day %d of %d"] = "%d일 / %d일"
L["Day after"] = "다음 날"
L["Day before"] = "전날"
L["Go to day"] = "날짜로 이동"
L["Remove the bookmark"] = "책갈피 제거"
L["Set a bookmark"] = "책갈피 꽂기"
L["Bosses and rares"] = "우두머리와 희귀"
L["Experienced"] = "경험함"
L["Oldest first"] = "오래된 순"
L["Places"] = "장소"
L["Books"] = "책"
L["Found"] = "발견함"
L["Pages are missing"] = "빠진 페이지"
L["Plaques"] = "명판"
L["Button below a day"] = "날짜 아래 버튼"
L["search the diary"] = "일지 검색"
L["Change the letter"] = "편지 고치기"
L["Write a letter"] = "편지 쓰기"
L["Click to read the week."] = "클릭하여 한 주를 읽기."
L["Click to see them all on Start."] = "클릭하여 시작 화면에서 모두 보기."
L["Week after"] = "다음 주"
L["Week before"] = "지난주"
L["%d companions removed."] = "동료 %d명을 제거했습니다."
L["%d companions would be removed (strangers from battlegrounds): %s"] = "동료 %d명이 제거됩니다 (전장에서 만난 낯선 이): %s"
L["Choose a style that suits you"] = "마음에 드는 스타일 고르기"
L["Click for Start."] = "클릭하면 시작 화면."
L["First steps"] = "첫걸음"
L["Lock the companion in place"] = "동반 창 고정"
L["Lock the minimap button"] = "미니맵 버튼 고정"
L["No companions to remove."] = "제거할 동료가 없습니다."
L["Put the card away"] = "카드 치우기"
L["Read a day in the diary"] = "일지에서 하루 읽기"
L["Search the diary (Ctrl + F)"] = "일지 검색 (Ctrl + F)"
L["Set a bookmark below a day"] = "하루 아래에 책갈피 꽂기"
L["The mouse wheel over its title changes its size."] = "제목 위에서 마우스 휠로 크기를 바꿉니다."
L["Type /wfd cleanup yes to remove them."] = "/wfd cleanup yes 로 제거합니다."
L["find strangers from battlegrounds among the companions"] = "동료 중 전장의 낯선 이 찾기"
L["list what the game blocked"] = "게임이 차단한 항목 보기"
L["open the look back at the week"] = "주간 회고 열기"
L["Change the goal"] = "목표 바꾸기"
L["A week of travel in figures"] = "숫자로 보는 여행의 한 주"
L["In this place the game keeps secret what the creatures look like."] = "이곳에서는 게임이 생물의 모습을 비밀로 합니다."
L["Place discovered"] = "장소 발견"
L["%s already found this place."] = "%s 님이 이미 이곳을 찾았습니다."
L["Parts"] = "항목"
L["Nothing found under %s."] = "%s에서 찾은 것이 없습니다."
L["Search everywhere (%d)"] = "전체에서 찾기 (%d)"
L["No day fits these filters."] = "이 필터에 맞는 날이 없습니다."
L["Nothing found. Try a shorter word, or a name the way the diary writes it."] = "찾은 것이 없습니다. 더 짧은 단어나 일기에 적힌 그대로의 이름을 입력해 보세요."
L["Undo"] = "되돌리기"
L["Bookmark removed: %s"] = "책갈피 제거: %s"
L["Bookmark set: %s"] = "책갈피 추가: %s"
L["The diary does not know \"%s\"."] = "일기가 \"%s\"을(를) 알지 못합니다."
L["Left / right arrow"] = "왼쪽 / 오른쪽 화살표"
L["Up / down arrow, Page up / down"] = "위 / 아래 화살표, Page Up / Down"
L["scroll the open page"] = "열린 페이지 스크롤"
L["Alt + left / right arrow"] = "Alt + 왼쪽 / 오른쪽 화살표"
L["back and forward"] = "뒤로 및 앞으로"
L["Mouse buttons 4 and 5"] = "마우스 버튼 4와 5"
L["removes it (the note at the foot can undo it)"] = "제거합니다 (아래 알림에서 되돌릴 수 있음)"
L["Mouse wheel on the companion"] = "동반자 위에서 마우스 휠"
L["size of the companion"] = "동반자 크기"
L["Mouse wheel on a note"] = "알림 위에서 마우스 휠"
L["size of the notes"] = "알림 크기"
L["Right-click a note"] = "알림 오른쪽 클릭"
L["closes it without opening the diary"] = "일기를 열지 않고 닫습니다"
L["Reset filter"] = "필터 초기화"
L["No first time yet. They come by themselves while I play."] = "아직 처음 해 본 일이 없습니다. 플레이하다 보면 저절로 생깁니다."
L["When the window opens"] = "창을 열 때"
L["Start after logging in"] = "접속 후에는 시작"
L["Where I left it"] = "마지막으로 본 곳"
L["Back always leads to where the window was left, also after /reload."] = "뒤로는 /reload 후에도 항상 창을 닫았던 곳으로 이동합니다."
L["The cover"] = "표지"
L["Never"] = "안 함"
L["Only the very first time"] = "맨 처음 한 번만"
L["After every login"] = "접속할 때마다"
L["Switched off, no note comes at all; the diary still writes everything down."] = "끄면 알림이 전혀 나오지 않습니다. 일기는 그래도 모든 것을 기록합니다."
L["Place of the notes"] = "알림 위치"
L["Style and writing"] = "스타일과 글자"
L["Place and size"] = "위치와 크기"
L["The companion"] = "동반자"
L["Backups and tidying up"] = "백업과 정리"
L["Bring back the diary put aside"] = "보관된 일기 되돌리기"
L["Bring back the copy from before the update"] = "업데이트 전 사본 되돌리기"
L["Remove strangers from battlegrounds"] = "전장의 낯선 이 제거"
L["A diary is put aside when another character's diary was found here; a copy is kept for 30 days when an update changes how the diary is stored."] = "여기서 다른 캐릭터의 일기가 발견되면 일기를 보관합니다. 업데이트로 일기 저장 방식이 바뀌면 사본을 30일 동안 보관합니다."
L["Bring back"] = "되돌리기"
L["The diary written now is put aside in its place. The interface is reloaded."] = "지금 쓰는 일기는 그 자리에 보관됩니다. 인터페이스를 다시 불러옵니다."
L["%d more"] = "%d개 더"
L["Accepted"] = "수락"
L["Click for the calling card."] = "클릭하면 명함을 봅니다."
L["Click: the report. Right-click: the day."] = "클릭: 보고서. 오른쪽 클릭: 그날."
L["Days together"] = "함께한 날"
L["Given"] = "준 것"
L["Grouped"] = "파티"
L["Handed in"] = "완료 보고"
L["Handed in to"] = "완료 보고 대상"
L["It is written down by itself the first time it happens."] = "처음 일어날 때 저절로 기록됩니다."
L["Last trade"] = "마지막 거래"
L["Received"] = "받은 것"
L["Reward"] = "보상"
L["Steps"] = "단계"
L["Trades"] = "거래"
L["All %d quests"] = "퀘스트 %d개 모두"
L["Click to read the first day of this month."] = "클릭하면 이 달의 첫날을 읽습니다."
L["Click: the report."] = "클릭: 보고서."
L["Click to edit."] = "클릭하여 수정합니다."
L["Click: %s"] = "클릭: %s"
L["Edit the goal"] = "목표 수정"
L["Goal removed: %s"] = "목표 제거: %s"
L["The tasks of the day on Start"] = "시작 화면의 오늘의 과제"
L["Tick off"] = "완료 표시"
L["%d still to come"] = "경험할 것 %d개"
L["A faction is noted as soon as my standing with it changes, and its steps appear here."] = "내 평판이 바뀌는 순간 진영이 기록되고, 그 단계가 여기에 나타난다."
L["Every quest I take is written down here: who gave it, where, and what it brought."] = "내가 수락한 모든 퀘스트가 여기에 기록된다. 누가 주었는지, 어디서, 무엇을 얻었는지."
L["Click to show them one by one."] = "클릭하면 하나씩 보여줍니다."
L["Every coin I earn or spend is drawn here, day by day."] = "내가 벌거나 쓴 모든 동전이 여기에 날마다 그려진다."
L["Every creature I slay gets its card here: where it lives, how often it fell, what it left behind."] = "내가 처치한 모든 생물이 여기에 카드를 받는다. 사는 곳, 쓰러진 횟수, 남긴 것."
L["Every find of uncommon quality or better is kept here, with its day and who dropped it."] = "고급 이상의 모든 발견물이 그날과 떨어뜨린 대상과 함께 여기에 보관됩니다."
L["Every visit to a dungeon gets its report: the group, the bosses, the loot, who fell."] = "던전 방문마다 보고서가 생깁니다. 파티, 우두머리, 전리품, 쓰러진 이."
L["Fish with a rod anywhere: every new catch gets its card here."] = "어디서든 낚싯대로 낚시하세요. 새로운 수확마다 여기에 카드가 생깁니다."
L["No boss fell this time."] = "이번에는 우두머리가 쓰러지지 않았습니다."
L["Not set yet"] = "아직 없음"
L["Nothing worth keeping this time."] = "이번에는 간직할 만한 것이 없습니다."
L["Everyone I speak to gets a calling card here: merchants, trainers, quest givers."] = "내가 대화한 모든 이가 여기에 명함을 받는다. 상인, 훈련사, 퀘스트를 주는 이."
L["The diary writes itself while I play: every day gets its page, told as a story."] = "일기는 플레이하는 동안 저절로 쓰입니다. 날마다 이야기로 된 한 페이지가 생깁니다."
L["Filter"] = "필터"
L["No longer read later"] = "나중에 읽기 해제"
L["Size of the notes"] = "알림 크기"
L["Turn the leaves visibly"] = "페이지 넘김 보이기"
L["Notebook"] = "공책"
L["New page"] = "새 페이지"
L["Untitled"] = "제목 없음"
L["Remove this page"] = "이 페이지 삭제"
L["Page removed."] = "페이지를 삭제했습니다."
L["Changed %s"] = "%s 수정됨"
L["Write here ..."] = "여기에 적어 보세요 ..."
L["Pages"] = "페이지"
L["So far I have slain %d {creature|creatures} of %d {kind|kinds}. I met %s most often."] = "지금까지 생물 %d마리, %d종을 처치했다. 가장 자주 만난 것은 %s이다."
L["%d {fish|fish} of %d {kind|kinds} have gone onto my hook so far."] = "지금까지 물고기 %d마리, %d종이 내 낚싯바늘에 걸렸다."
L["I have met %d {person|people} on my way. I talked to %s most often."] = "길에서 %d명을 만났다. 가장 많이 이야기한 사람은 %s이다."
L["I have finished %d {quest|quests} so far, and %d {is|are} still waiting."] = "지금까지 퀘스트 %d개를 마쳤고, %d개가 아직 기다린다."
L["My diary holds %d {milestone|milestones} from %d {day|days}."] = "내 일기에는 이정표 %d개가 %d일에 걸쳐 담겨 있다."
L["%d of %d first times are behind me."] = "처음 해 본 일을 %d개 겪었다. 전체는 %d개다."
L["%d great {moment hangs|moments hang} in my gallery."] = "내 갤러리에는 위대한 순간 %d개가 걸려 있다."
L["I have found %d of %d landmarks."] = "명소를 %d곳 찾았다. 전체는 %d곳이다."
L["%d {book, note or plaque stands|books, notes and plaques stand} on my shelf."] = "내 책장에는 책, 쪽지, 명판이 %d개 꽂혀 있다."
L["I have travelled with %d {companion|companions}."] = "동료 %d명과 함께 여행했다."
L["%d {mount has|mounts have} carried me so far."] = "지금까지 탈것 %d마리가 나를 태웠다."
L["%d {faction knows|factions know} my name."] = "%d개 진영이 내 이름을 안다."
L["I went into dungeons %d {time|times}, into %d different {one|ones}."] = "던전에 %d번 들어갔고, 서로 다른 곳은 %d곳이다."
L["I have died %d {time|times}. %s got me most often."] = "나는 %d번 쓰러졌다. 가장 자주 나를 쓰러뜨린 것은 %s이다."
L["%d {treasure has|treasures have} found {its|their} way into my bags."] = "보물 %d개가 내 가방에 들어왔다."
L["I have earned %d of %d tiers of honour."] = "명예 단계를 %d개 얻었다. 전체는 %d개다."
L["%d of %d"] = "%d / %d"
L["Order and search"] = "정렬과 검색"
L["All characters"] = "모든 캐릭터"
L["Slain by my characters"] = "내 캐릭터들이 처치함"
L["Caught by my characters"] = "내 캐릭터들이 낚음"
L["My other characters count once they have been logged in with this version."] = "다른 캐릭터는 이 버전으로 한 번 접속하면 함께 집계된다."
L["My own card"] = "내 카드"
L["At a glance"] = "한눈에 보기"
L["The road ahead"] = "앞으로의 길"
L["My way: %s"] = "나의 길: %s"

-- 0.4.1: errors noted quietly, the creature tooltip, the menu of the minimap button
L["Something went wrong and was noted. /wfd errors shows it."] = "문제가 발생하여 기록했습니다. /wfd errors 로 볼 수 있습니다."
L["The list of errors is empty again."] = "오류 목록을 비웠습니다."
L["No errors noted."] = "기록된 오류가 없습니다."
L["Show in a creature's tooltip how often it fell"] = "생물 툴팁에 처치한 횟수 표시"
L["A note for today"] = "오늘의 메모"
L["Right-click for a menu."] = "오른쪽 클릭: 메뉴"
L["Click to open. Right-click: its parts."] = "클릭하여 열기. 오른쪽 클릭: 하위 항목."
L["The whole book grows or shrinks: with Ctrl + mouse wheel, or drag its corner at the bottom right."] = "책 전체가 커지거나 작아집니다: Ctrl + 마우스 휠, 또는 오른쪽 아래 모서리를 끌어서."
L["(continued)"] = "(계속)"
L["THE TRAVEL DIARY OF"] = "여행 일지"
L["To the contents"] = "목차로"
L["In seven books"] = "일곱 권의 책"
L["%s on the road"] = "%s 동안 여행 중"
L["Every time"] = "매번"
L["Space between the lines"] = "줄 간격"
L["Tight"] = "좁게"
L["Wide"] = "넓게"
L["For the diary and the reports: more space makes long text easier to follow."] = "일지와 보고서용: 간격이 넓으면 긴 글을 읽기 쉽습니다."
L["Plain headings"] = "단순한 제목"
L["Headings in the clear text font instead of the old book letters. Always so in Modern and strong contrast."] = "옛 책 글꼴 대신 또렷한 본문 글꼴로 제목을 씁니다. 모던과 고대비에서는 항상 이렇게 표시됩니다."
L["Close the book in a fight"] = "전투 중 책 닫기"
L["Afterwards it opens again on the same page."] = "전투가 끝나면 같은 쪽이 다시 열립니다."
L["COLOPHON"] = "간기"
L["Here ends for now"] = "여기서 잠시 끝나는"
L["Here ends"] = "여기서 끝나는"
L["the travel diary of"] = "여행 일기의 주인"
L["begun on %s"] = "%s 시작"
L["in %s,"] = "%s에서,"
L["who fell on %s in %s at level %d."] = "%s, %s에서 %d레벨로 쓰러짐."
L["who reached level %d on %s."] = "%d레벨 달성: %s."
L["who reached level %d."] = "%d레벨 달성."
L["To be continued."] = "다음에 계속."
L["Set and kept by WoW Forever Diary"] = "WoW Forever Diary가 엮고 보관함"
L["Pressed and pasted in"] = "말리고 붙여 둔 것"
L["Pressed on the day it was first picked."] = "처음 채집한 날 눌러 말림."
L["Pasted in: the first of its kind."] = "붙여 둠: 이런 것으로는 처음."
L["Lost from sight"] = "시야에서 사라짐"
L["lost from sight"] = "시야에서 사라짐"
L["Back to the list"] = "목록으로 돌아가기"
L["turn the leaf"] = "책장 넘기기"
L["Dog's ears at the lower corners"] = "아래 모서리의 접힌 귀퉁이"
L["Mouse wheel on the pages"] = "페이지 위에서 마우스 휠"
L["Links at the foot of a page"] = "페이지 아래의 링크"
L["to the entry before or after"] = "이전 또는 다음 항목으로"
L["Reading ribbon at the head of the book"] = "책 위쪽의 가름끈"
L["back to the list or the place before"] = "목록 또는 이전 장소로 돌아가기"
L["Running head of a part"] = "부분의 머리글"
L["back to its list"] = "해당 목록으로 돌아가기"
L["Running head of a book"] = "책의 머리글"
L["Clasp"] = "걸쇠"
L["closes the book"] = "책을 닫습니다"
L["Leather of the binding"] = "표지 가죽"
L["Screenshot - click to open."] = "스크린샷 - 클릭하여 열기"
L["Click: its parts."] = "클릭: 그 부분들."
L["its overview; in Liber I the menu of its parts"] = "책의 개요; 리베르 I에서는 부분 메뉴"
L["Back to %s"] = "%s(으)로 돌아가기"
L["Contents"] = "목차"
L["by %s, %s"] = "%s, %s"
L["Pages of my own, for all my characters"] = "모든 캐릭터를 위한 나만의 페이지"
L["Appendix"] = "부록"
L["Colophon"] = "간기"
L["Without an area"] = "지역 없음"
L["%d quests in the log or without an area"] = "퀘스트 목록에 있거나 지역이 없는 퀘스트 %d개"
L["Quest trace, last %d lines:"] = "퀘스트 기록, 마지막 %d줄:"
L["Performance measuring is off: /wfd perf on"] = "성능 측정 꺼짐: /wfd perf on"
L["Performance measuring is on, read it with /wfd perf"] = "성능 측정 중, /wfd perf 로 확인"
L["Measured for %.0f s"] = "%.0f초 동안 측정"
L["Memory %.0f KB"] = "메모리 %.0f KB"
L["Saved:"] = "저장됨:"
L["No target"] = "대상 없음"
L["No model scene actor"] = "모델 액터 없음"
L["Kill trace on"] = "처치 기록 켜짐"
L["Kill trace off"] = "처치 기록 꺼짐"
L["The seven books and their parts, with their leaves"] = "일곱 권의 책과 그 부분, 장 수와 함께"
L["I went into %d {dungeon|dungeons}."] = "던전 %d곳에 들어갔다."
L["I went into the same dungeon %d times."] = "같은 던전에 %d번 들어갔다."
L["{2} {2:visit|visits} since {5}, {1} in all. Here {3} {3:kill|kills}, {4} {4:quest|quests}, {6} {6:acquaintance|acquaintances}, {7} {7:rest|rests} and {8} {8:death|deaths}."] = "{5}부터 {2}회 방문, 총 {1}. 이곳에서 처치 {3}, 퀘스트 {4}, 지인 {6}, 휴식 {7}, 죽음 {8}."
L["{1} inside: {2} {2:kill|kills}, {3} {3:boss|bosses} and {4} fallen."] = "던전 안에서 {1}: 처치 {2}, 우두머리 {3}, 쓰러짐 {4}."
L["It killed me {1} {1:time|times}, last on {4} in {3}. I slew it {2} {2:time|times}."] = "나를 {1}번 죽였다. 마지막은 {4}, {3}. 나는 {2}번 쓰러뜨렸다."
L["{2} {2:level|levels} in {1}, {3} per level on average."] = "{1} 동안 {2}레벨, 레벨당 평균 {3}."
L["{1} {1:day|days} with {2} {2:kill|kills} and {3} {3:quest|quests}, {4} km on foot, {5} earned and {6} {6:death|deaths}."] = "{1}일 동안 처치 {2}, 퀘스트 {3}, 도보 {4} km, 수입 {5}, 죽음 {6}."
L["{1} {1:creature|creatures} slain, {2} {2:quest|quests}, {3} {3:level|levels}, {4} km, {5} new {5:place|places} and {6} {6:death|deaths}."] = "처치 {1}, 퀘스트 {2}, 레벨 {3}, {4} km, 새 장소 {5}, 죽음 {6}."
L["{1} {1:dungeon|dungeons}, {2} {2:boss|bosses} slain, {3} inside in all."] = "던전 {1}곳, 우두머리 {2} 처치, 총 {3}."
L["{1} {1:visit|visits} to {2} {2:dungeon|dungeons}, {3} {3:boss|bosses} slain, {4} inside in all."] = "던전 {2}곳에 {1}회 방문, 우두머리 {3} 처치, 총 {4}."
L["{1} came in, {2} went out, {3} on balance."] = "수입 {1}, 지출 {2}, 잔액 {3}."
L["{1} {1:mount|mounts}, {2} {2:ride|rides}, the first on {3}."] = "탈것 {1}, 탑승 {2}, 첫 탑승: {3}."
L["{2} of them {2:sees|see} me as %s or better."] = "그중 {2}곳이 나를 %s 이상으로 본다."
L["since %s"] = "%s부터"
L["{2} of them {2:waits|wait} to be read later."] = "그중 {2}개는 나중에 읽으려고 남겨 두었다."
L["I died in {2} {2:place|places}, the last time on {4}."] = "{2}곳에서 죽었고, 마지막은 {4}."
L["I gave up {3} {3:quest|quests} and lost {4} from sight."] = "퀘스트 {3}개를 포기했고 {4}개를 놓쳤다."
L["I gave up {3} {3:quest|quests}."] = "퀘스트 {3}개를 포기했다."
L["I know {3} {3:kind|kinds} well, {4} rare ones and bosses, and {5} still to discover."] = "잘 아는 종류 {3}, 희귀와 우두머리 {4}, 아직 발견할 것 {5}."
L["Level %d to %d!"] = "레벨 %d~%d!"
L["Pictures"] = "그림"
L["{1} {1:kill|kills}, {2} {2:quest|quests}, {3} on foot and {4} today."] = "처치 {1}, 퀘스트 {2}, 도보 {3}, 오늘 {4}."
L["{1} {1:week|weeks} and {2} {2:month|months} done."] = "주간 {1}회, 월간 {2}회 달성."
L["{3} {3:cast|casts}, and {4} still to discover."] = "던지기 {3}회, 아직 발견할 것 {4}."
L["{3} {3:task|tasks} done, {1} perfect {1:day|days}, the longest run {2} {2:day|days}."] = "과제 {3}개 완료, 완벽한 날 {1}일, 최장 연속 {2}일."
L["Sorted:"] = "정렬:"
L["See also:"] = "함께 보기:"
L["Showing:"] = "보기:"
L["Begun in %s on %s"] = "%s에서 시작, %s"
L["Slain {1} {1:time|times}, {2} of %d kinds, and it killed me {3} {3:time|times}."] = "{1}번 처치, %d종 중 {2}, 나를 {3}번 죽였다."
L["Caught {1} {1:time|times}, {2} of all catches, in {3} {3:water|waters}."] = "{1}번 낚음, 전체 낚시의 {2}, {3}곳의 물가에서."
L["{1} {1:cast|casts} in all, {2} of them with a lure."] = "모두 {1}번 던짐, 그중 {2}번은 미끼와 함께."
L["{1} {1:trade|trades}, {2} received and {3} given."] = "거래 {1}번, {2} 받고 {3} 줌."
L["In a group {1} {1:time|times}, {2} {2:kill|kills} on {3} {3:day|days} together."] = "파티 {1}번, {3}일 동안 함께 {2}마리 처치."
L["{1} {1:ride|rides}, the first on {2}."] = "{1}번 탑승, 처음은 {2}."
L["{1} {1:conversation|conversations} and {2} {2:quest|quests}, first met on {3}."] = "대화 {1}번, 퀘스트 {2}개, 처음 만난 날 {3}."
L["Found {1} {1:time|times} on {2} {2:day|days}."] = "{2}일 동안 {1}번 발견."
L["Minimap, tooltips, notes"] = "미니맵, 툴팁, 알림"
L["Size, place, keys, companion"] = "크기, 위치, 키, 동반자"
L["Goals"] = "목표"
L["World"] = "세계"
L["How to use this book"] = "이 책을 쓰는 법"
L["This book is your diary. It writes itself while you play: every day, every place, every foe."] = "이 책은 당신의 일지입니다. 플레이하는 동안 스스로 기록됩니다: 매일, 모든 장소, 모든 적."
L["Turn the leaves with the dog's ears at the lower corners or the arrow keys. The tabs at the right edge open the seven books; under the mouse they show their names."] = "아래 모서리의 접힌 귀나 화살표 키로 책장을 넘깁니다. 오른쪽 가장자리의 책갈피는 일곱 권의 책을 엽니다. 마우스를 올리면 이름이 보입니다."
L["Links are written in gold and underlined; a line that leads somewhere turns gold under the mouse. Choices stand side by side, the chosen one underlined, or one below the other with a dot before the chosen one. A circle with a tick switches something on or off; a diamond marks a task still open."] = "링크는 금색에 밑줄이 있습니다. 어딘가로 이어지는 줄은 마우스를 올리면 금색이 됩니다. 선택지는 나란히 있고 고른 것에 밑줄이 있거나, 위아래로 있고 고른 것 앞에 점이 있습니다. 체크 표시가 있는 원은 무언가를 켜거나 끄고, 마름모는 아직 열린 과제를 표시합니다."
L["Binding in the colours of my faction"] = "내 진영 색의 표지"
L["Sounds of the book"] = "책 소리"
L["Best sale: {1} for {2}."] = "최고의 판매: {1}, {2}."
L["Every sale and purchase is noted here once I open its letter at the mailbox."] = "우편함에서 편지를 열면 모든 판매와 구매가 여기에 기록된다."
L["sold to %s"] = "구매자: %s"
L["bought from %s"] = "판매자: %s"
L["Wardrobe"] = "옷차림"
L["What I wore, and since when"] = "무엇을 언제부터 입었는지"
L["Loot from %s."] = "%s의 전리품."
L["Loot."] = "전리품."
L["Quest reward: %s."] = "퀘스트 보상: %s."
L["Bought at the auction house from %s for %s."] = "경매장에서 %s에게 %s에 샀다."
L["Bought at the auction house for %s."] = "경매장에서 %s에 샀다."
L["Bought from %s."] = "%s에게서 샀다."
L["Bought from a vendor."] = "상인에게서 샀다."
L["Made by my own hands."] = "내 손으로 만들었다."
L["Where it came from is not known."] = "어디서 났는지 모른다."
L["Worn by day %d at the latest, level %d."] = "늦어도 %d일째부터 착용, %d레벨."
L["Since day %d, level %d."] = "%d일째부터, %d레벨."
L["Drag to turn."] = "끌어서 돌리기."
L["Before this"] = "이전에 있던 것"
L["Today: level %d, day %d"] = "오늘: %d레벨, %d일째"
L["Level %d, day %d"] = "%d레벨, %d일째"
L["Drag the figure to turn it. A click on a slot tells its story."] = "인물을 끌어서 돌릴 수 있다. 칸을 클릭하면 그 이야기를 들려준다."
L["Empty"] = "비어 있음"
L["Nothing worn in this place yet."] = "이 칸에는 아직 아무것도 없다."
L["Nothing changed here yet: the first piece in this place."] = "아직 바뀐 것이 없다: 이 칸의 첫 장비."
L["‹ earlier"] = "‹ 이전"
L["later ›"] = "이후 ›"
L["Spells and talents"] = "주문과 특성"
L["What I learned, level by level"] = "레벨마다 배운 것"
L["Nothing learned since the diary began. New spells and talent points show here with day, level and price."] = "일기를 시작한 뒤로 새로 배운 것이 없습니다. 새 주문과 특성 점수는 날짜, 레벨, 가격과 함께 여기에 나타납니다."
L["Talent"] = "특성"
L["from %s, %s"] = "%s에게서, %s"
L[" and %d more."] = " 외 %d개."
L["Spent at trainers: %s"] = "기술 전문가에게 쓴 돈: %s"
L["Hide the older ones"] = "이전 것 숨기기"
L["Known before: %d spells"] = "이미 알던 주문: %d개"
L["Talents, %d points"] = "특성, %d점"
L["Tree %d"] = "%d번째 나무"
L["%s, %d points"] = "%s, %d점"
L["No point set in this tree yet."] = "이 나무에는 아직 점수를 쓰지 않았습니다."
L["Set by day %d at the latest, level %d."] = "늦어도 %d일째에 배움, 레벨 %d."
L["Rank %d on day %d, level %d."] = "%d랭크, %d일째, 레벨 %d."
L["Every spell and talent, with day and price"] = "모든 주문과 특성, 날짜와 가격까지"
L["What the diary did not see"] = "일기가 보지 못한 것"
L["What the game still knows"] = "게임이 아직 기억하는 것"
L["Ask the game"] = "게임에 물어보기"
L["Prologue, in my own words"] = "프롤로그, 내 말로"
L["The diary began with me at level 1 in %s. Some things still happened while it was closed."] = "일기는 %s에서 레벨 1인 나와 함께 시작했다. 그래도 일기가 닫혀 있는 동안 일어난 일이 있다."
L["The diary began with me at level 1. Some things still happened while it was closed."] = "일기는 레벨 1인 나와 함께 시작했다. 그래도 일기가 닫혀 있는 동안 일어난 일이 있다."
L["When the diary began on %s, I was already level %d. What came before, only the game still knows."] = "%s에 일기를 시작했을 때 나는 이미 레벨 %d였다. 그전의 일은 게임만이 기억한다."
L["played, says the game"] = "게임이 말하는 플레이 시간"
L["of it in the diary"] = "그중 일기에 남은 시간"
L["without the diary"] = "일기 없이"
L["played without the diary"] = "일기 없이 플레이한 시간"
L["quests done before day 1"] = "1일째 전에 완료한 퀘스트"
L["at the first look into the diary"] = "처음 일기를 펼쳤을 때"
L["Time played as the game told it on day %d."] = "%d일째에 게임이 알려준 플레이 시간."
L["The game tells the time played when asked (in the chat)."] = "물어보면 게임이 플레이 시간을 알려준다 (대화창에)."
L["Quests without the diary, %d"] = "일기 없이 완료한 퀘스트, %d"
L["Quests before the diary, %d"] = "일기 전에 완료한 퀘스트, %d"
L["The game knows no quest the diary did not see."] = "일기가 보지 못한 퀘스트는 없다."
L["The game is still looking up the names ..."] = "게임이 아직 이름을 찾고 있다 ..."
L["and %d more. When they were done, the game does not say."] = "외 %d개. 언제 완료했는지는 게임이 알려주지 않는다."
L["When they were done, the game does not say."] = "언제 완료했는지는 게임이 알려주지 않는다."
L["Already there when I began:"] = "시작할 때 이미 있던 것:"
L["%d spells"] = "주문 %d개"
L["%d pieces worn"] = "착용한 장비 %d개"
L["Who was I before these pages began? Where did I come from, what drove me out? What stands here is mine alone."] = "이 페이지들이 시작되기 전 나는 누구였을까? 어디서 왔고, 무엇이 나를 밖으로 이끌었을까? 여기 쓰는 것은 나만의 것이다."
L["Kept as you write. It stands before day 1 in the export."] = "쓰는 동안 저장된다. 내보내기에서는 1일째 앞에 온다."
L["What came before the first page"] = "첫 페이지 이전의 일"
L["%s hrs"] = "%s시간"
L["Quest taken: %s"] = "퀘스트 수락: %s"
L["Quest done: %s"] = "퀘스트 완료: %s"
L["Learned: %s"] = "배움: %s"
L["Put on: %s"] = "착용: %s"
L["Fell, slain by %s"] = "쓰러짐, %s에게"
L["Fell"] = "쓰러짐"
L["%s came into the world in %s and lived %d days."] = "%s, %s에서 태어나 %d일을 살았다."
L["%s began this diary at level %d and kept it for %d days."] = "%s, %d레벨에 이 일기를 시작해 %d일 동안 썼다."
L["The road led through %d areas, the longest stay was in %s."] = "%d곳의 지역을 지났고, 가장 오래 머문 곳은 %s."
L["Level %d came on day %d."] = "%d레벨은 %d일째에 왔다."
L["The last thing learned was %s."] = "마지막으로 배운 것: %s."
L["Most often in company with %s, %d times."] = "가장 자주 함께한 이: %s, %d번."
L["%s was worn from day %d to the end."] = "%s, %d일째부터 끝까지 착용."
L["%d creatures slain, %d quests completed."] = "몬스터 %d마리 처치, 퀘스트 %d개 완료."
L["On day %d, %s fell%s in %s, slain by %s."] = "%d일째, %s%s 쓰러지다 (%s), %s에게."
L["On day %d, %s fell%s in %s."] = "%d일째, %s%s 쓰러지다 (%s)."
L["No foe was near."] = "주변에 적은 없었다."
L["%s in the diary"] = "일기 속 %s"
L["Inscription, in my own words"] = "비문, 나의 말로"
L["A line for the stone ..."] = "비석에 새길 한 줄 ..."
L["A life"] = "한 생애"
L["The last hour"] = "마지막 한 시간"
L["Remembered by"] = "기억하는 이들"
L["%s, %d times together"] = "%s, 함께한 %d번"
L["Read the last day"] = "마지막 날 읽기"
L["Here my diary ends."] = "여기서 나의 일기는 끝난다."
L["%d lots sold"] = "%d건 판매"
L["%d lots bought"] = "%d건 구매"
L["%s a day on average"] = "하루 평균 %s"
L["A click on a line opens the day."] = "줄을 클릭하면 그날이 열립니다."
L["Bottom line: %s"] = "최종 잔액: %s"
L["In the purse on day %d"] = "%d일째 지갑 속"
L["Savings goal %s: %d %%"] = "저축 목표 %s: %d %%"
L["Savings goal in gold (0 removes it):"] = "저축 목표 (골드, 0이면 삭제):"
L["Savings goal of %s reached"] = "저축 목표 %s 달성"
L["Sum"] = "합계"
L["Where from and where to"] = "어디서 와서 어디로"
L["best"] = "최고"
L["kept as fees"] = "수수료로 남음"
L["worst"] = "최저"
L["The stable is still empty"] = "마구간이 아직 비어 있습니다"
L["Every mount I ride gets a page here: the day and the place of the first ride and how often it carried me."] = "내가 타는 탈것마다 여기에 한 페이지가 생깁니다: 처음 탄 날과 장소, 그리고 몇 번이나 나를 태웠는지."
L["The diary notices a ride by itself as soon as I sit in the saddle. Flights with the flight master do not count."] = "안장에 앉는 순간 일기가 스스로 알아챕니다. 비행 조련사의 비행은 세지 않습니다."
L["Nobody has traded with me yet"] = "아직 아무도 나와 거래하지 않았습니다"
L["Everyone I trade with gets a line here: how often we traded, the gold that changed hands and where it was last."] = "나와 거래한 모든 사람은 여기에 한 줄이 생깁니다: 몇 번 거래했는지, 오간 골드, 그리고 마지막 거래 장소."
L["The diary notes it by itself as soon as the trade window opens."] = "거래 창이 열리는 순간 일기가 스스로 기록합니다."
L["Nobody has walked beside me yet"] = "아직 아무도 내 곁을 걷지 않았습니다"
L["Everyone I group with gets a page here: the day we met, how often we went together and how many foes fell at our side."] = "나와 파티를 맺은 모든 사람은 여기에 한 페이지가 생깁니다: 처음 만난 날, 함께 다닌 횟수, 그리고 우리 곁에서 쓰러진 적의 수."
L["The diary notes it by itself as soon as someone joins my group."] = "누군가 내 파티에 들어오는 순간 일기가 스스로 기록합니다."
L["{1} {1:person|people}, {2} {2:regular|regulars} and {3} {3:conversation|conversations}."] = "인물 {1}, 단골 {2}, 대화 {3}."
L["{1} {1:fellow adventurer|fellow adventurers}, {2} {2:kill|kills} together and {3} {3:trading partner|trading partners}."] = "동료 {1}, 함께 처치 {2}, 거래 상대 {3}."
L["Copy of a plaque"] = "명판 필사본"
L["My shelf"] = "내 책장"
L["The thickest is {1} with {2} {2:page|pages}."] = "가장 두꺼운 책은 {1}, {2}쪽이다."
L["A spine shows its book, a click opens it."] = "책등에 마우스를 올리면 책이 보이고, 클릭하면 펼쳐진다."
L["%d more {stands|stand} in the list on the left."] = "%d권 더 왼쪽 목록에 있다."
L["%d {page|pages}"] = "%d쪽"
L["My first milestone"] = "나의 첫 이정표"
L["Fastest through"] = "가장 빠른 공략"
L["My best find"] = "나의 최고의 발견"
L["Next tier soon"] = "곧 다음 단계"
L["Most recent"] = "가장 최근"
L["Click: back to %s"] = "클릭: %s(으)로 돌아가기"
L["Right-click: all its parts"] = "오른쪽 클릭: 모든 부분"
