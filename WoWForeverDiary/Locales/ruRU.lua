-- Russian translation (English phrases are the keys).
-- Phrased without gendered past tense, so it fits male and female characters alike.
local ADDON, WFD = ...
local L, loc = WFD:NewLocale("ruRU")

local T = {
    -- chat / log
    ["Diary"] = "Дневник",
    ["Travel diary active. Today is |cffffd100day %d|r. |cffffd100/wfd|r opens the diary."] =
        "Дневник путешествий активен. Сегодня |cffffd100день %d|r. |cffffd100/wfd|r открывает дневник.",
    ["%d creatures slain in total"] = "Всего убито существ: %d",
    ["First victory over the boss %s!"] = "Первая победа над боссом: %s!",
    ["Rare creature slain: %s"] = "Убито редкое существо: %s",
    ["Boss %s defeated again (%dx)"] = "Босс %s снова повержен (%dx)",
    ["Died to %s in %s"] = "Гибель: %s (%s)",
    ["Died in %s"] = "Гибель (%s)",
    ["Met %s (%s)"] = "Знакомство: %s (%s)",
    ["Hearthstone bound to %s"] = "Камень возвращения привязан: %s",
    ["Quest accepted: %s"] = "Задание принято: %s",
    ["Quest abandoned: %s"] = "Задание отменено: %s",
    ["Quest completed: %s"] = "Задание выполнено: %s",
    ["First quest completed: %s"] = "Первое выполненное задание: %s",
    ["%d quests completed"] = "Выполнено заданий: %d",
    ["Took a flight to %s"] = "Полет: %s",
    ["Wealth reached: %s"] = "Достигнуто состояние: %s",
    ["Found %s"] = "Найдено: %s",
    ["Epic find: %s"] = "Эпическая находка: %s",
    ["Rare find: %s"] = "Редкая находка: %s",
    ["Discovered a new land: %s"] = "Открыт новый край: %s",
    ["Entered %s"] = "Прибытие: %s",
    ["Discovered: %s (%s)"] = "Открыто: %s (%s)",
    ["First visit to the dungeon %s"] = "Первое посещение подземелья: %s",
    ["Entered the dungeon %s"] = "Вход в подземелье: %s",
    ["Level %d reached!"] = "Достигнут уровень %d!",
    ["%s increased to %d"] = "%s: повышено до %d",
    ["%s mastered up to %d"] = "%s: освоено до %d",
    ["Used the hearthstone"] = "Использован камень возвращения",
    ["%dh %02dm"] = "%d ч %02d мин",
    ["%dm"] = "%d мин",

    -- window
    ["Travel Diary of %s"] = "Дневник путешествий: %s",
    ["Day %d"] = "День %d",
    ["Level %d"] = "Уровень %d",
    ["Level %s"] = "Уровень %s",
    ["online"] = "в игре",
    ["Screenshot:"] = "Снимок экрана:",
    ["Click to read this day."] = "Нажмите, чтобы прочитать этот день.",
    ["Click to open the diary."] = "Нажмите, чтобы открыть дневник.",
    ["%d kills today"] = "Убийств сегодня: %d",
    ["%d quests today"] = "Заданий сегодня: %d",
    ["DEMO MODE: invented data"] = "ДЕМО-РЕЖИМ: вымышленные данные",

    -- tabs
    ["Bestiary"] = "Бестиарий",
    ["People"] = "Персонажи",
    ["Quest Book"] = "Книга заданий",

    -- journal
    ["Today"] = "Сегодня",
    ["Chronicle"] = "Хроника",
    ["Enemies slain"] = "Убито врагов",
    ["Quests completed"] = "Выполнено заданий",
    ["People spoken to"] = "Собеседники",
    ["Distance travelled"] = "Пройденный путь",
    ["Time online"] = "Время в игре",
    ["Deaths"] = "Смерти",
    ["Income"] = "Доходы",
    ["Expenses"] = "Расходы",
    ["Net"] = "Итог",
    ["Fallen foes"] = "Павшие враги",
    ["Loot"] = "Добыча",

    -- map
    ["Kills"] = "Убийства",
    ["Quests"] = "Задания",
    ["No map art available for this area."] = "Для этой области нет карты.",
    ["Play"] = "Воспроизвести",
    ["Spoken to %d times"] = "Разговоров: %d",
    ["I died here"] = "Здесь я погиб",
    ["Killed by %s"] = "Убийца: %s",
    ["No travels recorded yet."] = "Путешествия пока не записаны.",

    -- bestiary
    ["Boss"] = "Босс",
    ["Rare"] = "Редкий",
    ["Elite"] = "Элита",
    ["Normal"] = "Обычный",
    ["No portrait"] = "Нет портрета",

    -- people
    ["First met"] = "Знакомство",
    ["No quests recorded."] = "Задания не записаны.",
    ["All"] = "Все",
    ["I have not talked to anyone yet."] = "Пока ни одного разговора.",
    ["Conversation"] = "Разговор",
    ["Vendor"] = "Торговец",
    ["Trainer"] = "Учитель",
    ["Flight master"] = "Распорядитель полетов",
    ["Banker"] = "Банкир",
    ["Stable master"] = "Смотритель стойл",
    ["Petitions"] = "Петиции",
    ["Auctioneer"] = "Аукционист",

    -- quests
    ["No quests recorded yet."] = "Задания пока не записаны.",

    -- statistics
    ["Gold"] = "Золото",
    ["In total: %d kills  |  %d quests  |  %s online  |  %.1f km on foot  |  %d deaths  |  %d jumps"] =
        "Всего: убийств %d  |  заданий %d  |  в игре %s  |  пешком %.1f км  |  смертей %d  |  прыжков %d",

    -- money categories
    ["Quest rewards"] = "Награды за задания",
    ["Vendor sales"] = "Продажа торговцам",
    ["Mail"] = "Почта",
    ["Trading"] = "Обмен",
    ["Auction house"] = "Аукцион",
    ["Repairs"] = "Ремонт",
    ["Purchases"] = "Покупки",
    ["Training"] = "Обучение",
    ["Flights"] = "Полеты",
    ["Bank"] = "Банк",
    ["Other"] = "Прочее",

    -- export / settings
    ["Born:"] = "Рождение:",
    ["Select all"] = "Выделить все",
    ["Ctrl+C copies the selection."] = "Ctrl+C копирует выделенное.",
    ["Take a screenshot at milestones"] = "Делать снимок экрана на важных этапах",
    ["Show minimap button"] = "Показывать кнопку у миникарты",

    -- redesigned interface
    ["Travel Diary"] = "Дневник путешествий",
    ["Experience"] = "Опыт",
    ["Conversations"] = "Разговоры",
    ["On foot"] = "Пешком",
    ["Slain"] = "Убито",
    ["First kill"] = "Первое убийство",
    ["Last kill"] = "Последнее убийство",
    ["Seen in"] = "Встречается",
    ["Killed me"] = "Моих смертей",
    ["Last met"] = "Последняя встреча",
    ["Received from"] = "Выдано",
    ["Took"] = "Длительность",
    ["Came from"] = "Откуда",
    ["Went to"] = "Куда",
    ["Transcript"] = "Текст дневника",
    ["Settings"] = "Настройки",
    ["Demo"] = "Демо",
    ["Start demo mode"] = "Включить демо-режим",
    ["Leave demo mode"] = "Выйти из демо-режима",
    ["open or close the diary"] = "открыть или закрыть дневник",
    ["explore with invented data"] = "посмотреть на вымышленных данных",
    ["screenshots on or off"] = "включить или выключить снимки экрана",
    ["minimap button on or off"] = "показать или скрыть кнопку у миникарты",
}
for k, v in pairs(T) do L[k] = v end

-- dates and diary entries
loc.date = "%d.%m.%Y"
loc.decimal = ","
loc.thousands = " "
loc.listAnd = " и "
loc.dayMonth = "%d.%m"
loc.weekdays = { "Воскресенье", "Понедельник", "Вторник", "Среда", "Четверг", "Пятница", "Суббота" }
-- genitive, as used in "9 октября"
loc.months = { "января", "февраля", "марта", "апреля", "мая", "июня", "июля", "августа", "сентября", "октября", "ноября", "декабря" }
function loc.longDate(d)
    return string.format("%s, %d %s %d г.", loc.weekdays[d.wday], d.day, loc.months[d.month], d.year)
end
loc.quotes = { "«", "»" }

loc.narrator = {
    -- written without gendered past tense ("я пошёл / пошла"), since the diary does not know who writes it
    birth = {
        "День 1. %s, %s. Всё начинается здесь: %s. Что дальше? Понятия не имею.",
        "День 1. %s, %s. Отправная точка: %s. Посмотрим, куда это заведёт.",
    },
    begin = {
        "День 1. С сегодняшнего дня записываю всё, что случается в пути.",
    },
    open = {
        "День %d, %s.",
        "День %d. Сегодня на очереди: %s.",
        "День %d. Снова в пути. Главное место дня: %s.",
    },
    far = "неизвестные края",
    walk = {
        "Пешком примерно %s км%s.",
        "Ноги говорят: где-то %s км%s.",
        "Около %s км на своих двоих%s, и ноги это чувствуют.",
    },
    via = " (%s)",
    fly = " Остаток пути по воздуху.",
    kills = {
        "На моём счету сегодня %d {враг|врага|врагов}.",
        "Врагов в мире стало меньше на %d.",
    },
    top = {
        "Чаще всего попадались: %s (%d).",
        "Больше всех надоедали: %s (%d).",
    },
    special = "Запомнится: %s.",
    deaths = {
        "Сегодня умирать пришлось %d {раз|раза|раз}.%s",
        "Смертей за день: %d.%s",
    },
    deathBy = " Последний виновник: %s.",
    noDeath = {
        "Сегодня ни одной смерти.",
        "Целый день без единой смерти. Неплохо.",
    },
    questDone = {
        "{%d задание|%d задания|%d заданий} выполнено: %s.",
        "Вычеркнуто из списка: %s.",
    },
    questAcc = {
        "Зато новых добавилось: %d.",
        "И тут же ждут новые задания: %d.",
    },
    questAccOnly = {
        "Новых заданий: %d. Готового пока ничего.",
    },
    more = "и ещё несколько",
    quote = {
        "%s говорит: %s",
        "%s: %s",
    },
    quoteAnon = "Запомнилась фраза: %s",
    npcs = {
        "{Единственный собеседник: %s.|Собеседников сегодня: %d, среди них %s.}",
        "{Один разговор: %s.|Разговоров: %d, например: %s.}",
    },
    gain = {
        "Кошелёк потяжелел на %s.",
        "В итоге в кармане на %s больше.",
    },
    loss = {
        "Кошелёк полегчал на %s.",
        "В итоге день обошёлся в %s.",
    },
    src = " Основной доход: %s (%s).",
    spent = " Основные траты: %s (%s).",
    ahSold = "На аукционе продано: %s, за %s.",
    ahSoldMany = "На аукционе продано %d {лот|лота|лотов} за %s, среди них %s.",
    ahBought = "На аукционе куплено: %s, за %s.",
    ahBoughtMany = "На аукционе куплено %d {лот|лота|лотов} за %s, среди них %s.",
    wear = "Новое в снаряжении: %s.",
    learn = "Изучено: %s.",
    talent = "В талантах: %s.",
    phase = {
        night = { "Почти всё случилось ночью.", "Сегодня ночь была моей спутницей." },
        morning = { "Почти всё время в пути пришлось на утро.", "Почти всё при утреннем свете." },
        afternoon = { "Почти всё под дневным солнцем.", "Почти всё время в пути пришлось на день." },
        evening = { "Почти всё в вечерние часы.", "Почти всё время в пути пришлось на вечер." },
    },
    heroElite = {
        "В одиночку я встал против существа «%s», элиты на %d {уровень|уровня|уровней} выше меня, и взял верх.",
        "«%s», элита на %d {уровень|уровня|уровней} выше меня, пала от моей руки, а я был один.",
    },
    heroRare = {
        "В одиночку я одолел существо «%s», редкого противника выше моего уровня.",
        "«%s», редкий и сильнее меня, пал от моей руки, и я был один.",
    },
    escape = {
        "Против «%s» в конце помогло только одно: %s. Но я ушёл живым.",
        "«%s» почти настиг меня, но меня спас предмет: %s.",
    },
    escapeAnon = "В конце помогло только одно: %s. Но я ушёл живым.",
    tough = "«%s» нанёс мне ударов: %d, и всё же я устоял на ногах.",
    firstNight = "Моя первая ночь в пути.",
    at = { night = " ночью", dawn = " на рассвете", dusk = " в сумерках" },
    item = {
        "Лучшая находка: %s.",
        "Находка дня: %s.",
    },
    levels = {
        "Новый уровень: %s.",
        "Есть уровень %s!",
    },
    quiet = {
        "Тихий день. Рассказывать почти нечего.",
        "Сегодня мало что случилось.",
    },
    begun = {
        "День только начался.",
        "День ещё молод.",
        "Новый день только начинается.",
    },
    ongoing = {
        "День ещё не закончился.",
        "Продолжение следует …",
        "Посмотрим, что ещё принесёт этот день.",
    },
    close = {
        "На сегодня всё.",
        "Хватит на сегодня. Завтра продолжим.",
        "Пора передохнуть.",
        "Посмотрим, что будет завтра.",
    },
    closeLong = {
        "%s в пути. На сегодня хватит.",
        "Позади %s на ногах, сил почти не осталось.",
        "Всего %s в пути. Завтра продолжим.",
    },
    none = "Для этого дня записей нет.",
}

-- book interface
L["Begun on %s"] = "Начат: %s"
L["Bookmark"] = "Закладка"
L["Click to open today's entry."] = "Нажмите, чтобы открыть сегодняшнюю запись."
L["Click to open"] = "Нажмите, чтобы открыть"
L["Notes"] = "Заметки"
L["of"] = "летописец"

-- book pages (diary, appendix)
L["Arrival in %s"] = "Прибытие: %s"
L["Days in %s"] = "Дни странствий: %s"
L["Shadows over %s"] = "Тени над землями: %s"
L["The roads of %s"] = "Дороги: %s"
L["Under the skies of %s"] = "Под небесами: %s"
L["Awakening in %s"] = "Пробуждение: %s"
L["Return to %s"] = "Возвращение: %s"
L["Chapter"] = "Глава"
L["Level %d-%d"] = "Уровень %d-%d"
L["Days %d-%d"] = "Дни %d-%d"
L["Level %d!"] = "Уровень %d!"
L["%d kills"] = "убийств: %d"
L["%d quests"] = "заданий: %d"
L["died %dx"] = "смертей: %d"
L["Kept as a memory"] = "На память"
L["The pages are still empty. Go and live an adventure!"] = "Страницы пока пусты. Отправляйтесь навстречу приключениям!"
L["Milestones"] = "Важные вехи"
L["The great moments of a life"] = "Великие мгновения жизни"
L["No milestones yet."] = "Пока нет важных вех."
L["Maps"] = "Карты"
L["%s spent here"] = "Проведено здесь: %s"
L["Route"] = "Маршрут"
L["Kill sites"] = "Места сражений"
L["First visit"] = "Первое посещение"
L["Time spent"] = "Проведено времени"
L["Acquaintances here"] = "Знакомые здесь"
L["Slain %d times"] = "Ваших побед: %d"
L["Everyone I met on my way"] = "Все встречные на моем пути"
L["Every coin, in and out"] = "Каждая монета: приход и расход"
L["Balance"] = "Итог"
L["Day"] = "День"
L["Tasks taken and done"] = "Взятые и выполненные поручения"
L["Copy the diary as text"] = "Скопировать дневник текстом"
L["Copy the diary as JSON"] = "Скопировать дневник в формате JSON"
L["Ledger"] = "Счетная книга"

-- own notes
L["Click here to write your own notes ..."] = "Нажмите здесь, чтобы написать свои заметки …"
L["My own thoughts:"] = "Мои мысли:"
L["+ note"] = "+ заметка"
L["edit note"] = "изменить заметку"
L["Save"] = "Сохранить"
L["Cancel"] = "Отмена"

-- cards
L["Acquaintance"] = "Знакомство"
L["Click for the wanted poster."] = "Нажмите, чтобы открыть объявление о розыске."
L["Click for the portrait."] = "Нажмите, чтобы открыть портрет."

-- collector's album
L["A collector's album of every creature slain"] = "Коллекционный альбом всех поверженных существ"
L["Bronze"] = "Бронза"
L["Silver"] = "Серебро"
L["Mithril"] = "Мифрил"
L["Legend"] = "Легенда"
L["Collect %d kinds of creatures."] = "Соберите видов существ: %d."
L["Bosses"] = "Боссы"
L["%d kinds"] = "Видов: %d"
L["Lv %s"] = "Ур. %s"
L["NEW"] = "НОВОЕ"
L["not yet found"] = "еще не найдено"

-- language switch
L["German"] = "Немецкий"
L["English"] = "Английский"
L["French"] = "Французский"
L["Spanish"] = "Испанский"
L["Portuguese"] = "Португальский"
L["Russian"] = "Русский"
L["Korean"] = "Корейский"
L["Chinese (traditional)"] = "Китайский (традиционный)"
L["Language"] = "Язык"
L["Game language (%s)"] = "Язык игры (%s)"
L["The diary will reload the interface to switch the language."] = "Чтобы сменить язык, дневник перезагрузит интерфейс."
L["Korean and Chinese text needs a game client with those fonts."] = "Для корейского и китайского текста нужен игровой клиент с соответствующими шрифтами."

-- map spreads
L["Places of note"] = "Примечательные места"
L["Grave"] = "Могила"
L["Visits"] = "Посещения"
L["Deaths here"] = "Смертей здесь"
L["Most hunted here"] = "Чаще всего здесь добыча"
L["Places discovered"] = "Открытые места"

-- companions, honours, treasures, memories, obituary
L["%d days of life, %d creatures slain, %d quests completed"] = "Дней жизни: %d, убито существ: %d, выполнено заданий: %d"
L["%d days"] = "Дней: %d"
L["%d enemies fell that day."] = "Врагов пало в тот день: %d."
L["%d kills together"] = "Совместных убийств: %d"
L["%d times grouped"] = "Совместных походов: %d"
L["%d treasures collected"] = "Собрано сокровищ: %d"
L["%dx traded"] = "Сделок: %d"
L["A painted memory"] = "Нарисованное воспоминание"
L["Book of honour"] = "Книга почета"
L["Companions"] = "Спутники"
L["Copy for forum or Discord (Markdown)"] = "Скопировать для форума или Discord (Markdown)"
L["Quickest to the level"] = "Быстрее всех до уровня"
L["Fell in %s"] = "Место гибели: %s"
L["Slain by %s"] = "Убийца: %s"
L["Fellow adventurers"] = "Товарищи по приключениям"
L["Fellowship"] = "Братство"
L["Grouped with %s"] = "В группе с: %s"
L["In memoriam"] = "Вечная память"
L["No trades yet."] = "Сделок пока нет."
L["No treasures found yet."] = "Сокровищ пока не найдено."
L["Rested here"] = "Привал здесь"
L["Times rested here"] = "Привалов здесь"
L["The last moment"] = "Последнее мгновение"
L["Today, %d days ago"] = "В этот день, дн. назад: %d"
L["Trading partners"] = "Торговые партнеры"
L["Treasures"] = "Сокровища"
L["Who walked beside me"] = "Те, кто шел рядом"
L["I have not grouped with anyone yet."] = "Пока ни одной группы."
L["I was in %s."] = "Это было здесь: %s."
L["early in the morning"] = "рано утром"
L["in the morning"] = "утром"
L["around noon"] = "около полудня"
L["in the afternoon"] = "днем"
L["in the evening"] = "вечером"
L["late at night"] = "поздно ночью"
L["earned"] = "получено"
L["first met %s"] = "знакомство: %s"

-- honours
L["Slayer"] = "Истребитель"
L["Specialist"] = "Специалист"
L["Naturalist"] = "Натуралист"
L["Rare Hunter"] = "Охотник за редкостями"
L["Giant Slayer"] = "Убийца великанов"
L["Into the Depths"] = "В глубины"
L["Hunter"] = "Охотник"
L["Helping Hand"] = "Рука помощи"
L["Explorer"] = "Исследователь"
L["Wanderer"] = "Странник"
L["Pathfinder"] = "Первопроходец"
L["Frequent Flyer"] = "Завсегдатай небес"
L["Thrifty"] = "Бережливый"
L["Seasoned"] = "Бывалый"
L["Untouchable"] = "Неуязвимый"
L["Faithful Chronicler"] = "Верный летописец"
L["Sociable"] = "Общительный"
L["Bouncy"] = "Попрыгун"
L["Treasure Hunter"] = "Кладоискатель"

-- keepsake captions
L["Level up"] = "Уровень"
L["Epic find"] = "Эпическая находка"
L["Rare find"] = "Редкая находка"
L["Death"] = "Смерть"
L["New land"] = "Новые земли"
L["Dungeon"] = "Подземелье"
L["Quest"] = "Задание"
L["Wealth"] = "Богатство"
L["Skill"] = "Навык"
L["Hunt"] = "Охота"
L["Moment"] = "Момент"

-- honour tiers, atlas, landmarks, secrets
L["%d honour points"] = "Очков почета: %d"
L["%d of %d regions explored"] = "Исследовано регионов: %d из %d"
L["%d tiers earned"] = "Получено ступеней: %d"
L["A familiar face ..."] = "Знакомое лицо …"
L["A secret honour. Keep exploring!"] = "Тайная почесть. Исследуйте дальше!"
L["Adventure"] = "Приключения"
L["Almost there"] = "Почти у цели"
L["Atlas"] = "Атлас"
L["Bad Day"] = "Черный день"
L["Barterer"] = "Меняла"
L["Be on the road before seven in the morning."] = "Будьте в пути до семи утра."
L["Be on the road between midnight and four o'clock."] = "Будьте в пути между полуночью и четырьмя часами."
L["Bloodbath"] = "Кровавая баня"
L["Busy Bee"] = "Трудолюбивая пчелка"
L["Capital Tourist"] = "Столичный турист"
L["Capitals"] = "Столицы"
L["Click for all landmarks."] = "Нажмите, чтобы увидеть все достопримечательности."
L["Click for the map of this region."] = "Нажмите, чтобы открыть карту этого региона."
L["Click to open this part of the book."] = "Нажмите, чтобы открыть эту часть книги."
L["Collection"] = "Коллекция"
L["Combat"] = "Бой"
L["Complete %d quests in a single day."] = "Выполните заданий за один день: %d."
L["Complete %d quests."] = "Выполните заданий: %d."
L["Complete!"] = "Завершено!"
L["Curiosities"] = "Диковинки"
L["Dark places, rich rewards"] = "Темные места, богатая добыча"
L["Defeat %d bosses."] = "Победите боссов: %d."
L["Destination of the day"] = "Цель дня"
L["Devoted"] = "Преданный"
L["Die %d times and rise again."] = "Погибните и восстаньте снова (раз: %d)."
L["Die %d times in a single day."] = "Погибните за один день (раз: %d)."
L["Discover %d places."] = "Откройте мест: %d."
L["Do business with %d merchants."] = "Совершите сделки с торговцами: %d."
L["Dungeons"] = "Подземелья"
L["Eager Student"] = "Прилежный ученик"
L["Early Bird"] = "Ранняя пташка"
L["Elite Slayer"] = "Истребитель элиты"
L["Encounters"] = "Встречи"
L["Enter %d dungeons."] = "Посетите подземелий: %d."
L["Epic Fortune"] = "Эпическая удача"
L["Every journey needs a pause ..."] = "Любому путешествию нужен привал …"
L["Exploration"] = "Исследование"
L["Explored"] = "Исследовано"
L["Where I have been"] = "Где я уже побывал"
L["Famous places of Azeroth"] = "Знаменитые места Азерота"
L["Find %d epic items."] = "Найдите эпических предметов: %d."
L["Find %d landmarks."] = "Найдите достопримечательностей: %d."
L["Find %d rare items."] = "Найдите редких предметов: %d."
L["Fortune and craft"] = "Удача и ремесло"
L["Globetrotter's Day"] = "День путешественника"
L["Group with %d other adventurers."] = "Соберитесь в группу с другими искателями приключений: %d."
L["Haggler"] = "Торгаш"
L["Hoarder"] = "Скопидом"
L["Homesick"] = "Тоска по дому"
L["Honour earned: %s (%s)"] = "Получена почесть: %s (%s)"
L["Honour earned: %s"] = "Получена почесть: %s"
L["Honour points"] = "Очки почета"
L["Honour"] = "Почесть"
L["Jump %d times."] = "Прыгните %d раз."
L["Just one more quest ..."] = "Еще одно задание, и все …"
L["Keep this diary for %d days."] = "Ведите этот дневник дней: %d."
L["Landmark discovered: %s"] = "Открыта достопримечательность: %s"
L["Landmark"] = "Достопримечательность"
L["Landmarks"] = "Достопримечательности"
L["Loot %d items."] = "Добудьте предметов: %d."
L["Marathon"] = "Марафон"
L["Master of a Craft"] = "Мастер ремесла"
L["Meet %d people."] = "Познакомьтесь с персонажами: %d."
L["Mouse wheel: zoom, drag: move, right click: reset"] = "Колесо мыши: масштаб, перетаскивание: сдвиг, правый клик: сброс"
L["Next rank: %s"] = "Следующий ранг: %s"
L["Night Owl"] = "Ночная сова"
L["Not every day is a good day ..."] = "Не каждый день бывает удачным …"
L["Not yet explored"] = "Еще не исследовано"
L["Own %d gold."] = "Накопите золотых: %d."
L["Phoenix"] = "Феникс"
L["Play %d days in a row without dying."] = "Играйте дней подряд, ни разу не погибнув: %d."
L["Raids"] = "Рейды"
L["Raise a skill to %d."] = "Повысьте навык до %d."
L["Reach level %d."] = "Достигните уровня %d."
L["Regions explored"] = "Исследованные регионы"
L["Regular"] = "Завсегдатай"
L["Rest at %d places."] = "Сделайте привал в разных местах: %d."
L["Secrets"] = "Тайны"
L["Sightseer"] = "Зевака"
L["Slay %d creatures in a single day."] = "Убейте существ за один день: %d."
L["Slay %d creatures."] = "Убейте существ: %d."
L["Slay %d elite creatures."] = "Убейте элитных существ: %d."
L["Slay %d of a single kind."] = "Убейте существ одного вида: %d."
L["Slay %d rare creatures."] = "Убейте редких существ: %d."
L["So many roads, so little time ..."] = "Столько дорог, так мало времени …"
L["Some honours stay hidden until I find them."] = "Некоторые почести скрыты, пока я их не найду."
L["Spend %d hours in the world on a single day."] = "Проведите в мире за один день часов: %d."
L["Spend %d hours in the world."] = "Проведите в мире часов: %d."
L["Take %d flights."] = "Совершите полётов: %d."
L["Talk to the same person %d times."] = "Поговорите с одним и тем же персонажем (раз: %d)."
L["The early bird catches the worm ..."] = "Кто рано встает, тому Бог подает …"
L["The purse over the days"] = "Кошелек день за днем"
L["There is no place like home ..."] = "В гостях хорошо, а дома лучше …"
L["This game client knows none of the landmarks."] = "Этот игровой клиент не знает ни одной достопримечательности."
L["Towns of Kalimdor"] = "Места Калимдора"
L["Towns of the Eastern Kingdoms"] = "Места Восточных королевств"
L["Trade with %d players."] = "Совершите обмен с игроками: %d."
L["Up, up and away ..."] = "Выше, выше, в небо …"
L["Use the hearthstone %d times."] = "Использовать камень возвращения (раз: %d)."
L["Visit %d capital cities."] = "Посетите столиц: %d."
L["Visit %d regions in a single day."] = "Посетите регионов за один день: %d."
L["Visit %d regions."] = "Посетите регионов: %d."
L["Visit %d trainers."] = "Посетите учителей: %d."
L["Walk %d kilometres."] = "Пройдите пешком %d км."
L["Well Rested"] = "Отдохнувший"
L["What is left to discover"] = "Что еще предстоит открыть"
L["When the moon stands highest ..."] = "Когда луна стоит выше всего …"
L["Wings of the World"] = "Крылья мира"
L["I have not seen this place yet."] = "Этого места я ещё не видел."
L["I have seen every landmark. Remarkable!"] = "Все достопримечательности увидены. Впечатляет!"
L["days"] = "дни"
L["done"] = "выполнено"
L["given up"] = "отменено"
L["kills"] = "убийства"
L["open"] = "открыто"

-- treasure album, wanted posters
L["WANTED"] = "РАЗЫСКИВАЕТСЯ"
L["of %d kinds"] = "из %d видов"
L["Next mark: %d slain"] = "Следующая отметка: %d убито"
L["Every mark reached"] = "Все отметки достигнуты"
L["Uncommon"] = "Необычный"
L["Epic"] = "Эпический"
L["Legendary"] = "Легендарный"

-- tasks of the day, pop-ups, week in review
L["Slay %d creatures today."] = "Убейте сегодня существ: %d."
L["Complete %d quests today."] = "Выполните сегодня заданий: %d."
L["Meet %d new people."] = "Познакомьтесь с новыми персонажами: %d."
L["Discover %d new places."] = "Откройте новых мест: %d."
L["Walk %d kilometres today."] = "Пройдите сегодня пешком %d км."
L["Find an uncommon or better item."] = "Найдите необычный предмет или лучше."
L["Visit the landmark %s."] = "Посетите достопримечательность: %s."
L["Set foot in %s."] = "Побывайте в зоне: %s."
L["Task of the day done: %s"] = "Задача дня выполнена: %s"
L["All tasks of the day done! %d days in a row."] = "Все задачи дня выполнены! Дней подряд: %d."
L["All tasks of the day done!"] = "Все задачи дня выполнены!"
L["Tasks of the day"] = "Задачи дня"
L["Task of the day"] = "Задача дня"
L["Dungeon Crawler"] = "Покоритель подземелий"
L["Finish %d dungeon runs."] = "Пройдите подземелья (раз: %d)."
L["Diligent"] = "Усердный"
L["Do all tasks of the day on %d days."] = "Выполните все задачи дня (дней: %d)."
L["Dutiful"] = "Исполнительный"
L["Do all tasks of the day %d days in a row."] = "Выполняйте все задачи дня (дней подряд: %d)."
L["Open the diary"] = "Открыть дневник"
L["Close"] = "Закрыть"
L["The week in review"] = "Итоги недели"
L["Creatures slain"] = "Убито существ"
L["Levels"] = "Уровни"
L["Kilometres"] = "Километры"
L["New places"] = "Новые места"
L["New regions"] = "Новые регионы"
L["Honours"] = "Почести"
L["Best day"] = "Лучший день"
L["The book waits for new stories."] = "Книга ждет новых историй."
L["Show a note for new discoveries"] = "Сообщать о новых открытиях"
L["Weekly look back at login"] = "Итоги недели при входе"
L["Show when an item was first found in its tooltip"] = "Показывать в подсказке, когда предмет был найден впервые"
L["In the diary: first found on %s"] = "В дневнике: впервые найдено %s"
L["from %s"] = "от: %s"

-- records, level timeline, gallery, nemeses, dungeon reports
L["Records"] = "Рекорды"
L["The best and the worst of days"] = "Лучшие и худшие дни"
L["Most creatures slain in a day"] = "Больше всего убийств за день"
L["Most quests in a day"] = "Больше всего заданий за день"
L["Richest day"] = "Самый доходный день"
L["Most experience in a day"] = "Больше всего опыта за день"
L["Longest day in the world"] = "Самый долгий день в мире"
L["Longest walk in a day"] = "Самый длинный переход за день"
L["Most places discovered in a day"] = "Больше всего новых мест за день"
L["Most new faces in a day"] = "Больше всего новых лиц за день"
L["Fastest level"] = "Самый быстрый уровень"
L["Slowest level"] = "Самый медленный уровень"
L["Longest run without dying"] = "Дольше всего без смерти"
L["Darkest day"] = "Самый черный день"
L["Level timeline"] = "Хроника уровней"
L["How long each level took"] = "Сколько длился каждый уровень"
L["Played for these levels"] = "Время игры на эти уровни"
L["Per level"] = "За уровень"
L["No level-ups recorded yet."] = "Повышений уровня пока нет."
L["Still on the way."] = "Еще в пути."
L["Reached the next level on day %d."] = "Следующий уровень получен в день %d."
L["Gallery"] = "Галерея"
L["Moments, painted in the gear of their day"] = "Мгновения в снаряжении того дня"
L["The first painting waits for my first great moment."] = "Первая картина ждёт моего первого великого момента."
L["Nemeses"] = "Заклятые враги"
L["Nemesis number one"] = "Заклятый враг номер один"
L["Nobody has defeated me yet. Long may it last!"] = "Меня ещё никто не победил. Пусть так и будет!"
L["Killed me %d times"] = "Побед надо мной: %d"
L["Revenge taken"] = "Месть свершилась"
L["Score unsettled"] = "Счет не сведен"
L["I slew them %d times."] = "Моих побед над ними: %d."
L["Dungeon reports"] = "Отчеты о подземельях"
L["No dungeon visited yet. The depths are waiting."] = "Подземелья еще не посещены. Глубины ждут."
L["Duration"] = "Длительность"
L["Fallen"] = "Павшие"
L["The group"] = "Группа"
L["Me"] = "Я"
L["Nobody fell."] = "Никто не пал."

-- ledger figures, achievement pop-up, blocked functions, quotes
L["Per day"] = "В день"
L["Honour earned"] = "Получена почесть"
L["Landmark discovered"] = "Открыта достопримечательность"
L["Next tier:"] = "Следующий ранг:"
L["Every tier earned!"] = "Все ранги получены!"
L["The game blocked the function %s. Please tell the author."] = "Игра заблокировала функцию %s. Пожалуйста, сообщите автору."
L["This game client does not allow addons to take screenshots. Screenshots at milestones are now switched off."] = "Этот клиент игры не разрешает аддонам делать снимки экрана. Снимки в важные моменты отключены."
L['"Here the journey ends, but not the story."'] = '«Здесь заканчивается путь, но не история.»'

-- first times, family book, time capsule, gatherer's map, task of the week, search, the binding
L["First times"] = "Первые разы"
L["First time"] = "Впервые"
L["Click for all first times."] = "Нажмите, чтобы увидеть все первые разы."
L["First creature slain"] = "Первое убитое существо"
L["First quest completed"] = "Первое выполненное задание"
L["First level up"] = "Первый новый уровень"
L["First uncommon item"] = "Первый необычный предмет"
L["First death"] = "Первая смерть"
L["First group"] = "Первая группа"
L["First elite slain"] = "Первый убитый элитный противник"
L["First trade"] = "Первый обмен"
L["First hearthstone"] = "Первый камень возвращения"
L["First landmark"] = "Первая достопримечательность"
L["First honour"] = "Первая награда"
L["First rare item"] = "Первый редкий предмет"
L["First rare creature"] = "Первое редкое существо"
L["First flight"] = "Первый полёт"
L["First gold coin"] = "Первая золотая монета"
L["First dungeon"] = "Первое подземелье"
L["First boss"] = "Первый босс"
L["First skill at 75"] = "Первая профессия на 75"
L["First mount"] = "Первое верховое животное"
L["First epic item"] = "Первый эпический предмет"

L["Family book"] = "Семейная книга"
L["%d characters on this account"] = "Персонажей на этой учётной записи: %d"
L["me"] = "я"
L["Last seen %s"] = "В последний раз: %s"
L["Who got there first?"] = "Кто был первым?"
L["Once I log in with my other characters, they will appear here."] = "Как только я зайду другими персонажами, они появятся здесь."

L["Time capsule"] = "Капсула времени"
L["Letters to my future self"] = "Письма себе в будущее"
L["Dear me, when you read this ..."] = "Дорогой я, когда ты это прочтёшь …"
L["Seal the letter and open it ..."] = "Запечатать письмо и открыть …"
L["in a week"] = "через неделю"
L["in a month"] = "через месяц"
L["at level %d"] = "на уровне %d"
L["Until then the letter stays sealed. Not even I can read it."] = "До тех пор письмо запечатано. Даже мне его не прочесть."
L["No letters yet."] = "Писем пока нет."
L["Written on day %d, at level %d"] = "Написано в день %d, на уровне %d"
L["Opened on %s"] = "Открыто: %s"
L["Sealed, opens on day %d"] = "Запечатано, откроется в день %d"
L["Sealed, opens at level %d"] = "Запечатано, откроется на уровне %d"
L["in %d days"] = "дней осталось: %d"
L["A letter for later was sealed."] = "Письмо на будущее запечатано."
L["A letter from the past has opened."] = "Открылось письмо из прошлого."
L["Click to read the letter."] = "Нажмите, чтобы прочитать письмо."

L["Gatherer's map"] = "Карта собирателя"
L["Herbalism"] = "Травничество"
L["Mining"] = "Горное дело"
L["Skinning"] = "Снятие шкур"
L["Fishing"] = "Рыбная ловля"

L["Task of the week"] = "Задача недели"
L["Task of the week done: %s"] = "Задача недели выполнена: %s"
L["Click for the next goals."] = "Нажмите, чтобы увидеть следующие цели."
L["Slay %d creatures this week."] = "Убейте существ за эту неделю: %d."
L["Complete %d quests this week."] = "Выполните заданий за эту неделю: %d."
L["Walk %d kilometres this week."] = "Пройдите пешком %d км за эту неделю."
L["Meet %d new people this week."] = "Познакомьтесь за эту неделю с новыми персонажами: %d."
L["Visit %d different regions this week."] = "Посетите за эту неделю разных регионов: %d."
L["Earn %d honour tiers this week."] = "Получите за эту неделю ступеней наград: %d."
L["Finish a dungeon run this week."] = "Пройдите на этой неделе подземелье."
L["Find %d new landmarks this week."] = "Найдите за эту неделю новых достопримечательностей: %d."
L["Week by Week"] = "Неделя за неделей"
L["Complete %d tasks of the week."] = "Выполните задачи недели (раз: %d)."

L["Search the diary"] = "Поиск по дневнику"
L["%d more results, type a little more"] = "Ещё результатов: %d, уточните запрос"

L["The binding"] = "Переплёт"
L["Corner studs"] = "Уголки"
L["none yet"] = "пока нет"
L["Next metal at %d honour points (now %d)."] = "Следующий металл: %d очков почета (сейчас %d)."
L["Gems"] = "Самоцветы"
L["One gem for every ten honour tiers (now %d)."] = "Один самоцвет за каждые десять ступеней наград (сейчас %d)."
L["Gold marks on the spine"] = "Золотые знаки на корешке"
L["One for every ten levels."] = "Один за каждые десять уровней."

-- the bookplate on the endpaper
L["FROM THE LIBRARY OF"] = "ИЗ БИБЛИОТЕКИ"

-- sayings of the day (start page)
L["SAYING OF THE DAY"] = "МЫСЛЬ ДНЯ"
L["Whoever wanders, gathers stories."] = "Кто странствует, тот собирает истории."
L["Every road starts at your own door."] = "Любая дорога начинается у собственного порога."
L["A full pack is light when the heart is lighter."] = "Полный мешок лёгок, когда на сердце ещё легче."
L["Maps show the way, but only feet know it."] = "Карта показывает путь, но знают его только ноги."
L["The longest journey is the one you never write down."] = "Дольше всего длится то путешествие, которое так и не записано."
L["Ink fades slower than memory."] = "Чернила выцветают медленнее, чем память."
L["A good campfire turns strangers into companions."] = "Хороший костёр превращает чужих в спутников."
L["The mountain does not care how tired you are. Just keep going."] = "Горе нет дела до твоей усталости. Главное, не останавливаться."
L["Today's detour is tomorrow's best story."] = "Сегодняшний крюк станет лучшей историей завтрашнего дня."
L["Gold comes and goes, the story stays."] = "Золото приходит и уходит, а история остаётся."
L["Count the days by friends, not by miles."] = "Считай дни друзьями, а не вёрстами."
L["Even the smallest kobold guards a candle for someone."] = "Даже самый маленький кобольд бережёт для кого-то свечу."
L["Resting is part of the road."] = "Отдых тоже часть пути."
L["Fear is a map with too many blank spots."] = "Страх похож на карту, на которой слишком много белых пятен."
L["Every scar has a page in this book."] = "У каждого шрама есть своя страница в этой книге."
L["Look back now and then. The view is part of the journey."] = "Иногда оглядывайся: вид тоже часть путешествия."
L["The wise traveller asks the innkeeper first."] = "Мудрый путник сперва расспрашивает трактирщика."
L["Rain on the road, sunshine in the story."] = "Дождь в дороге, солнце в рассказе."
L["Whoever never falls never learns to get up."] = "Кто никогда не падает, тот не научится вставать."
L["A quest half done is still a step forward."] = "Задание, выполненное наполовину, всё равно шаг вперёд."
L["The horizon travels with you, which is why it never gets dull."] = "Горизонт путешествует вместе с тобой, потому и не скучно."
L["Write it down, or it never happened."] = "Запиши, иначе этого не было."
L["Old boots know more than new maps."] = "Старые сапоги знают больше новых карт."
L["Courage is being afraid and saddling up anyway."] = "Быть храбрым значит бояться и всё равно седлать коня."
L["Tomorrow the road will still be there. Tonight the fire is warm."] = "Завтра дорога никуда не денется. А сегодня у костра тепло."
L["A traveller's purse is light, a traveller's diary is heavy."] = "Кошель у путника лёгок, а дневник тяжёл."
L["The best places are on no map."] = "Лучших мест нет ни на одной карте."
L["Every hero once did not know the way."] = "Каждый герой когда-то не знал дороги."
L["Share your bread, and the road shares its secrets."] = "Поделись хлебом, и дорога поделится тайнами."
L["The story is not over while a page is still blank."] = "История не кончена, пока есть пустая страница."

-- covered cards in the bestiary: kinds your other characters know
L["Not yet discovered"] = "Ещё не обнаружено"
L["Known to %s"] = "Уже знакомо персонажу: %s"
L["%d to discover"] = "Ещё не найдено: %d"
L["in the east"] = "на востоке"
L["in the south-east"] = "на юго-востоке"
L["in the south"] = "на юге"
L["in the south-west"] = "на юго-западе"
L["in the west"] = "на западе"
L["in the north-west"] = "на северо-западе"
L["in the north"] = "на севере"
L["in the north-east"] = "на северо-востоке"
L["in the middle"] = "в центре"
L["Screenshots at milestones: on"] = "Снимки на важных этапах: вкл."
L["Screenshots at milestones: off"] = "Снимки на важных этапах: выкл."
L["Demo mode is off."] = "Демо-режим выключен."
L["Demo mode is on. Nothing you do now is written into your diary. Type /wfd demo again to leave."] = "Демо-режим включён. Всё, что вы сейчас делаете, не попадает в дневник. Введите /wfd demo ещё раз, чтобы выйти."
L["I have died, but who did it slipped past the diary."] = "Смерти уже были, но кто в них виноват, дневник не заметил."
L["Angler"] = "Рыболов"
L["Raise Fishing to %d."] = "Поднимите навык рыбной ловли до %d."
L["Big Catch"] = "Богатый улов"
L["Catch %d fish."] = "Поймайте рыбу %d раз."
L["Field Medic"] = "Полевой лекарь"
L["Raise First Aid to %d."] = "Поднимите навык первой помощи до %d."
L["Camp Cook"] = "Походный повар"
L["Raise Cooking to %d."] = "Поднимите навык кулинарии до %d."
L["Sighted, not yet slain"] = "Замечен, но ещё не побеждён"
L["perhaps %s"] = "возможно, %s"
L["I have been %s of this area least of all. Something may still be waiting there."] = "Реже всего я бывал в этой местности %s. Возможно, там ещё что-то ждёт."
L["Defeat a boss."] = "Победите босса."
L["Slay a rare creature."] = "Убейте редкое существо."
L["Slay an elite creature."] = "Убейте элитное существо."
L["Visit a capital city."] = "Посетите столицу."
L["Enter a dungeon."] = "Войдите в подземелье."
L["Take a flight."] = "Совершите полёт."
L["Group with another adventurer."] = "Вступите в группу с другим искателем приключений."
L["Visit a trainer."] = "Посетите наставника."
L["Trade with another player."] = "Обменяйтесь с другим игроком."
L["Complete a quest."] = "Выполните задание."
L["Die once and rise again."] = "Погибните и вернитесь к жизни."
L["Finish a dungeon run."] = "Пройдите подземелье."
L["Do all tasks of the day on one day."] = "Выполните все задания дня за один день."
L["Complete a task of the week."] = "Выполните задание недели."
L["Find a rare item."] = "Найдите редкий предмет."
L["Find an epic item."] = "Найдите эпический предмет."
L["Dear me, if you are reading this, you made it through the first week. Did you ever find out who was stealing the candles in the mine?"] = "Дорогой я, если ты читаешь это, значит, первая неделя позади. Ты так и не узнал, кто воровал свечи в шахте?"
L["Marker set on the map: %s (%d, %d)"] = "Метка на карте: %s (%d, %d)"
L["No marker can be set on this map."] = "На этой карте нельзя поставить метку."
L["Click to set a marker on the map."] = "Щёлкните, чтобы поставить метку на карте."
L["Right-click for the map of this region."] = "Щёлкните правой кнопкой, чтобы открыть карту области."
L["1 kind"] = "Видов: 1"
L["Discover a new place."] = "Откройте новое место."
L["Walk one kilometre today."] = "Пройдите сегодня пешком один километр."
L["Just play, I'll write along. Every day you play becomes a page in this book."] = "Просто играйте, а я буду записывать. Каждый игровой день станет страницей этой книги."
L["Discover %d flight paths."] = "Откройте точки полёта: %d."
L["A sketch: %d more and it is in colour."] = "Набросок: ещё %d, и он станет цветным."
L["%d more and I am a connoisseur."] = "Ещё %d, и я стану знатоком."
L["Connoisseur of this kind"] = "Знаток этого вида"
L["First slain on day %d"] = "Впервые убит в день %d"
L["Best loot"] = "Лучшая добыча"
L["Got me once."] = "Однажды одолел меня."
L["Got me %d times."] = "Одолел меня %d {раз|раза|раз}."
L["CONNOISSEUR"] = "ЗНАТОК"
L["Connoisseur"] = "Знаток"
L["Right-click to close."] = "Правый щелчок закрывает."
L["bookmark"] = "закладка"
L["Goals and honour"] = "Цели и почёт"
L["The world"] = "Мир"
L["Hunt and loot"] = "Охота и добыча"
L["People and money"] = "Люди и деньги"
L["Keepsakes"] = "На память"
L["Best find for every slot"] = "Лучшая находка для каждой ячейки"
L["worn right now"] = "надето сейчас"
L["Click to show only these."] = "Щёлкните, чтобы показать только эти."
L["Click to show all again."] = "Щёлкните, чтобы снова показать всё."
L["Ctrl-click to set or remove a bookmark here."] = "Ctrl-щелчок ставит или убирает здесь закладку."
L["Click to open, right-click to remove."] = "Щелчок открывает, правый щелчок убирает."
L["I am here."] = "Я здесь."
L["Click for the hunting grounds of this area."] = "Щёлкните, чтобы открыть охотничьи угодья этой области."
L["%d more, then in colour"] = "ещё %d, и в цвете"
L["%d more, then a connoisseur"] = "ещё %d, и вы знаток"
L["%d kinds, %d slain"] = "%d {вид|вида|видов}, убито: %d"
L["Hunting grounds"] = "Охотничьи угодья"
L["Versatile Hunter"] = "Разносторонний охотник"
L["Slay creatures of %d different types."] = "Убейте существ %d разных типов."
L["Slay 50 of each of %d kinds."] = "Убейте по 50 существ %d видов."
L["Slay 50 of one kind."] = "Убейте 50 существ одного вида."
L["Quick on its feet, but it never looks back."] = "Быстр на ногу, но никогда не оглядывается."
L["Its pelt would fetch a fair price in town."] = "Его шкура неплохо продалась бы в городе."
L["Talks big, fights small."] = "Много болтает, мало умеет."
L["Carried more coins than sense."] = "Денег при себе больше, чем ума."
L["Smells worse than it fights."] = "Воняет сильнее, чем сражается."
L["Dead once already. Twice is a habit."] = "Уже умирал однажды. Дважды уже привычка."
L["Burning eyes, burning temper."] = "Горящие глаза, горячий нрав."
L["Whoever summoned this one owes me an apology."] = "Тот, кто его призвал, должен мне извинения."
L["Not alive, not dead, simply angry."] = "Ни жив ни мёртв, просто зол."
L["Left nothing behind but a puddle of fury."] = "Оставил после себя лишь лужу ярости."
L["Scales like armour. Mind the tail."] = "Чешуя как доспех. Берегись хвоста."
L["One day I will face its big brothers."] = "Однажды я встречусь с его старшими братьями."
L["The ground shook long after it fell."] = "Земля дрожала ещё долго после его падения."
L["Big enough to have its own weather."] = "Настолько велик, что у него своя погода."
L["Gnomish work, no doubt. Loud and leaky."] = "Гномья работа, без сомнения. Шумная и протекает."
L["It sparked, it whirred, it stopped."] = "Искрило, жужжало и остановилось."
L["It never stood a chance."] = "У него не было ни единого шанса."
L["Small, harmless and now a footnote."] = "Маленький, безобидный, а теперь просто сноска."
L["A strange creature. I made a note, just in case."] = "Странное существо. Я на всякий случай записал."
L["Worth remembering, or at least worth writing down."] = "Стоит запомнить или хотя бы записать."
L["Back"] = "Назад"
L["Size: %d%%"] = "Размер: %d%%"
L["Next"] = "Далее"
L["Keys"] = "Клавиши"
L["Notifications"] = "Уведомления"
L["Important only"] = "Только важное"
L["Quiet"] = "Тихо"
L["Important: levels, bosses, rare creatures and finds, dungeons, honours and letters."] = "Важное: уровни, боссы, редкие существа и находки, подземелья, почести и письма."
L["Home"] = "Home"
L["End"] = "End"
L["today's entry"] = "сегодняшняя запись"
L["Backspace"] = "Backspace"
L["back"] = "назад"
L["Ctrl + mouse wheel"] = "Ctrl + колёсико"
L["Ctrl + F"] = "Ctrl + F"
L["A key to open the book can be set in the game's key bindings, under AddOns."] = "Клавишу для открытия книги можно назначить в настройках клавиш игры, в разделе «Модификации»."
L["Right-click to go to a page."] = "Щёлкните правой кнопкой, чтобы перейти к странице."
L["%d new since I last read"] = "Нового с последнего прочтения: %d"
L["Right-click for the settings."] = "Щёлкните правой кнопкой, чтобы открыть настройки."
L["Drag to move this button."] = "Перетащите, чтобы переместить кнопку."
L["Click to open."] = "Нажмите, чтобы открыть."
L["Moving code"] = "Код переноса"
L["This code holds the whole diary of this character. Copy it with Ctrl+C and keep it somewhere safe, for example in a text file. On the other computer, open the same window with \"Read a moving code\" and paste it there."] = "Этот код содержит весь дневник персонажа. Скопируйте его клавишами Ctrl+C и сохраните в надёжном месте, например в текстовом файле. На другом компьютере откройте окно «Прочитать код переноса» и вставьте его туда."
L["The code could not be made."] = "Не удалось создать код."
L["%d days, %d characters. Now press Ctrl+C."] = "Дней: %d, символов: %d. Теперь нажмите Ctrl+C."
L["Read a moving code"] = "Прочитать код переноса"
L["Paste the moving code of this character with Ctrl+V. The diary written on this computer is then replaced by the one from the code, and the interface is reloaded."] = "Вставьте код переноса этого персонажа клавишами Ctrl+V. Дневник на этом компьютере будет заменён дневником из кода, а интерфейс перезагрузится."
L["Waiting for a code ..."] = "Ожидание кода …"
L["Replace the diary and reload"] = "Заменить дневник и перезагрузить"
L["This is not a moving code of the diary."] = "Это не код переноса дневника."
L["The code is damaged or incomplete. Copy it again, all of it."] = "Код повреждён или неполон. Скопируйте его ещё раз целиком."
L["Diary of %s (%s), %d days, %d kinds of creatures, %d people."] = "Дневник %s (%s): дней %d, видов существ %d, людей %d."
L["Careful: this code belongs to %s, but you are playing %s."] = "Осторожно: этот код принадлежит %s, а вы играете за %s."
L["The diary of this character on this computer will be replaced."] = "Дневник этого персонажа на этом компьютере будет заменён."
L["Leave demo mode first."] = "Сначала выйдите из демо-режима."
L["moving code of this character"] = "код переноса этого персонажа"
L["read a moving code"] = "прочитать код переноса"
L["Moving to another computer"] = "Перенос на другой компьютер"
L["Make a moving code"] = "Создать код переноса"
L["Or simply take the WTF folder of the game with you: it holds the diaries of all characters."] = "Или просто возьмите с собой папку WTF из папки игры: в ней дневники всех персонажей."
L["A small window with today's figures, the tasks and the honours closest to their next tier. Drag it by its title, fold it with the minus."] = "Небольшое окно с цифрами за сегодня, заданиями и почестями, ближе всего к следующей ступени. Перетаскивайте за заголовок, сворачивайте минусом."
L["Appearance"] = "Внешний вид"
L["Click to open the diary there."] = "Нажмите, чтобы открыть дневник на этом месте."
L["Fold in or out"] = "Свернуть или развернуть"
L["Leather and gold"] = "Кожа и золото"
L["Modern"] = "Современный"
L["Next honours"] = "Ближайшие почести"
L["Online"] = "В игре"
L["Show the companion beside the game"] = "Показывать окно-спутник рядом с игрой"
L["Size of the writing"] = "Размер шрифта"
L["Strong contrast"] = "Высокий контраст"
L["Style of the book"] = "Стиль книги"
L["The companion can be shown again in the settings or with /wfd companion."] = "Окно-спутник можно снова показать в настройках или командой /wfd companion."
L["km"] = "км"
L["show or hide the companion"] = "показать или скрыть окно-спутник"
L["The diary found here belonged to an earlier character of the same name. It has been put aside and a new diary has been started for you. |cffffd100/wfd restore|r brings it back."] = "Найденный дневник принадлежал прежнему персонажу с тем же именем. Он отложен в сторону, а для вас начат новый дневник. |cffffd100/wfd restore|r вернёт его."
L["bring back the diary put aside"] = "вернуть отложенный дневник"
L["No diary has been put aside."] = "Отложенного дневника нет."
L["The diary put aside is back. The interface is reloaded."] = "Отложенный дневник возвращён. Интерфейс перезагружается."

-- Angler's log
L["Angler's log"] = "Журнал рыболова"
L["A collector's album of everything the line brought up"] = "Коллекционный альбом всего, что вытащила леска"
L["Land %d different catches."] = "Вытащите %d разных уловов."
L["Casts"] = "Забросы"
L["Fish"] = "Рыба"
L["Treasure"] = "Сокровище"
L["Junk"] = "Хлам"
L["Odds and ends"] = "Всякая всячина"
L["Nothing has bitten yet."] = "Пока ничего не клюнуло."
L["Waters and tackle"] = "Водоёмы и снасти"
L["Where it bites, and what I fished with"] = "Где клюёт и чем я ловил"
L["Waters"] = "Водоёмы"
L["%d caught in %d casts"] = "Поймано %d за %d {заброс|заброса|забросов}"
L["Tackle"] = "Снасти"
L["%d casts"] = "Забросов: %d"
L["No fishing pole seen yet."] = "Удочка пока не встречалась."
L["Casts with a lure"] = "Забросы с наживкой"
L["Casts in all"] = "Всего забросов"
L["CAUGHT"] = "ПОЙМАНО"
L["Caught"] = "Поймано"
L["Of all catches"] = "От всех уловов"
L["First catch"] = "Первый улов"
L["Last catch"] = "Последний улов"
L["On a lure"] = "На наживку"
L["WHERE IT BIT"] = "ГДЕ КЛЮНУЛО"
L["Next mark: %d caught"] = "Следующая отметка: поймано %d"
L["New catch: %s"] = "Новый улов: %s"
L["Catch"] = "Улов"
L["Fish Lore"] = "Знаток рыб"
L["Fishing pole"] = "Удочка"
L["Lure"] = "Наживка"
L["Fishing gear"] = "Одежда рыболова"

-- 0.1.11: the today page, group pages, dog-ears, search filters, the companion's offer
L["Click to go to a page."] = "Щёлкните, чтобы перейти на страницу."
L["Right-click for the contents."] = "Щёлкните правой кнопкой, чтобы открыть оглавление."
L["Click to set a bookmark here."] = "Щёлкните, чтобы положить сюда закладку."
L["Click to remove the bookmark."] = "Щёлкните, чтобы убрать закладку."
L["All %d bookmarks are in use. Remove one first."] = "Все закладки (%d) заняты. Сначала удалите одну."
L["Before the diary"] = "До дневника"
L["open a part: today, bestiary, honour, ledger, atlas, settings ... or a day number"] = "открыть раздел: today, bestiary, honour, ledger, atlas, settings … или номер дня"
L["Parchment"] = "Пергамент"
L["Parchment is bright, like old quest paper."] = "Пергамент светлый, как бумага заданий."
L["General"] = "Общие"
L["Tasks"] = "Задачи"
L["Day, week and month"] = "День, неделя и месяц"
L["Perfect days"] = "Идеальные дни"
L["Longest run"] = "Лучшая серия"
L["Tasks done"] = "Выполнено задач"
L["Weeks done"] = "Недель выполнено"
L["Months done"] = "Месяцев выполнено"
L["Task of the month"] = "Задача месяца"
L["Task of the month done: %s"] = "Задача месяца выполнена: %s"
L["Slay %d creatures this month."] = "Убейте существ за этот месяц: %d."
L["Complete %d quests this month."] = "Выполните заданий за этот месяц: %d."
L["Walk %d kilometres this month."] = "Пройдите пешком %d км за этот месяц."
L["Meet %d new people this month."] = "Познакомьтесь за этот месяц с новыми персонажами: %d."
L["Visit %d different regions this month."] = "Посетите за этот месяц разных регионов: %d."
L["Earn %d honour tiers this month."] = "Получите за этот месяц ступеней наград: %d."
L["Finish %d dungeon runs this month."] = "Пройдите в этом месяце подземелий: %d."
L["Find %d new landmarks this month."] = "Найдите за этот месяц новых достопримечательностей: %d."
L["Waypoint set: %s"] = "Метка поставлена: %s"
L["Map controls"] = "Управление картой"
L["Mouse wheel: zoom"] = "Колесо мыши: масштаб"
L["Drag: move the map"] = "Перетаскивание: сдвиг карты"
L["Right click: reset"] = "Правый клик: сброс"
L["New since I last read"] = "Новое с прошлого чтения"
L["Nothing new since I last read."] = "С прошлого чтения ничего нового."
L["Fills as soon as there is something to tell."] = "Заполнится, как только появится что рассказать."
L["%d new moments"] = "Новых моментов: %d"
L["Names from the game (places, creatures, items) stay in the language of the game client."] = "Названия из игры (места, существа, предметы) остаются на языке игрового клиента."

L["%d days, %d kills, %d quests"] = "Дней: %d, убийств: %d, заданий: %d"

-- memories and anniversaries
L["A memory"] = "Воспоминание"
L["Read that day (day %d)"] = "Прочитать тот день (день %d)"
L["The diary's birthday"] = "День рождения дневника"
L["%d hours in the world"] = "%d часов в этом мире"
L["Anniversary"] = "Годовщина"
L["Nothing from earlier days to remember today."] = "На сегодня воспоминаний о прошлых днях нет."
L["A memory as a note at login"] = "Воспоминание-заметка при входе"
L["show today's memory again"] = "снова показать воспоминание дня"
-- 1 год, 2 года, 5 лет: "{one|few|many}" in the diary templates
function loc.plural(n)
    local a, b = n % 10, n % 100
    if a == 1 and b ~= 11 then return 1 end
    if a >= 2 and a <= 4 and (b < 12 or b > 14) then return 2 end
    return 3
end
loc.narrator.memory = {
    years = "{Ровно год назад|Ровно %d года назад|Ровно %d лет назад}",
    days = "%d дней назад",
    intro = {
        "%s. Главное место дня: %s.",
        "%s. Путь лежал по краю под названием %s.",
    },
    first = "И кое-что впервые: %s.",
}
loc.narrator.jubilee = {
    born = "{Прошёл год|Прошло %d года|Прошло %d лет} с тех пор, как была написана первая страница этого дневника.",
    hours = "%d часов в этом мире. Немало дорог пройдено.",
    level = "{Прошёл год|Прошло %d года|Прошло %d лет} с тех пор, как был достигнут уровень %d.",
}

-- fate: every death
L["Fate"] = "Судьба"
L["Every fall on the way"] = "Каждое падение в пути"
L["Places of death"] = "Места гибели"
L["Last death"] = "Последняя смерть"
L["Every death"] = "Все смерти"
L["Cause unknown"] = "Причина неизвестна"
L["Group: %d"] = "Группа: %d"
L["Stubborn"] = "Упорство"
L["Defeat a foe that has defeated me three times."] = "Победить противника, который трижды побеждал меня."

-- the journey replayed on the atlas
L["My journey, day by day"] = "Моё путешествие, день за днём"
L["Day by day, from the first step to today."] = "День за днём, от первого шага до сегодня."
L["Pause"] = "Пауза"
L["Keep the picture"] = "Сохранить картинку"
L["Drag to go to a day."] = "Перетащите, чтобы перейти к дню."
L["Esc ends the replay."] = "Esc завершает показ."
L["This game client does not allow addons to take screenshots."] = "Этот игровой клиент не разрешает аддонам делать снимки экрана."
L["kill"] = "убийство"
L["day"] = "день"
L["Nothing slain here yet."] = "Здесь пока никого не убито."
L["No places discovered here yet."] = "Здесь пока не открыто ни одного места."
L["Every first, with its day and place"] = "Каждый первый раз с днём и местом"
L["Leather and gold is the classic book. Modern is flat and calm, strong contrast makes all writing brighter."] = "Кожа и золото: классический вид книги. Современный стиль строгий и спокойный, высокий контраст делает весь текст ярче."
L["Still to come"] = "Ещё впереди"
L["%d still to find"] = "Осталось найти: %d"
L["No nemesis yet: nobody has defeated me so far."] = "Заклятого врага пока нет: до сих пор меня никто не победил."
L["Data"] = "Данные"
L["Library"] = "Библиотека"
L["Books I read along the way"] = "Книги, прочитанные в пути"
L["Book"] = "Книга"
L["Note"] = "Записка"
L["Plaque"] = "Табличка"
L["%d books on the shelf"] = "Книг на полке: %d"
L["To read later"] = "Прочесть позже"
L["The shelf is empty. Every book, note and plaque I read will stand here."] = "Полка пуста. Каждая книга, записка и табличка, которые я прочту, встанут здесь."
L["Pages are missing: read the rest to complete this book."] = "Не хватает страниц: прочтите остальное, чтобы дополнить книгу."
L["Read by %s on %s"] = "Прочитано: %s, %s"
L["Read later"] = "Прочесть позже"
L["Bookworm"] = "Книжный червь"
L["Read %d books, notes and plaques."] = "Прочтите книг, записок и табличек: %d."
L["Read a book, a note or a plaque."] = "Прочтите книгу, записку или табличку."
L["Scholar"] = "Учёный"
L["Read %d books to the last page."] = "Дочитайте до последней страницы книг: %d."
L["Read a book to the last page."] = "Дочитайте книгу до последней страницы."
L["My title"] = "Моё звание"
L["In the showcase"] = "В витрине"
L["Showcase"] = "Витрина"
L["Click to make this my title."] = "Нажмите, чтобы сделать это моим званием."
L["Click to give up this title."] = "Нажмите, чтобы отказаться от этого звания."
L["Right-click to put it in the showcase."] = "Правый щелчок: поставить в витрину."
L["Right-click to take it out of the showcase."] = "Правый щелчок: убрать из витрины."
L["Steel sharpened, name written down."] = "Сталь заточена, имя записано."
L["The road is longer, and so is the map."] = "Дорога длиннее, и карта тоже."
L["Strangers become faces in the book."] = "Незнакомцы становятся лицами в книге."
L["Another line in the story of this life."] = "Ещё одна строка в истории этой жизни."
L["Not every treasure shines at first."] = "Не каждое сокровище сразу блестит."
L["Some pages only open for the curious."] = "Иные страницы открываются только любопытным."
L["Hall of fame"] = "Зал славы"
L["Goal reached"] = "Цель достигнута"
L["Savings goal"] = "Цель накопления"
L["Set a savings goal"] = "Задать цель накопления"
L["Click to change the goal."] = "Щёлкните, чтобы изменить цель."
L["Right-click to take the goal away."] = "Щёлкните правой кнопкой, чтобы убрать цель."
L["My own goals"] = "Мои собственные цели"
L["Remove this goal"] = "Убрать эту цель"
L["What I want to do next goes here, ticked off when it is done."] = "Что я хочу сделать дальше, записывается здесь и отмечается, когда сделано."
L["Add a goal"] = "Добавить цель"
L["What do I want to do next?"] = "Что я хочу сделать дальше?"
L["%d days with entries"] = "Дней с записями: %d"
L["%d levels gained"] = "Получено уровней: %d"
L["A year of travel in figures"] = "Год путешествий в цифрах"
L["Best month: %s with %d kills"] = "Лучший месяц: %s, убийств: %d"
L["Busiest day: %s with %d kills"] = "Самый насыщенный день: %s, убийств: %d"
L["Days"] = "Дни"
L["Month by month"] = "Месяц за месяцем"
L["The first year is still being written."] = "Первый год ещё пишется."
L["Time online: %s"] = "Время в игре: %s"
L["Year %d"] = "Год %d"
L["Year book"] = "Ежегодник"
L["If you enjoy the diary, you can support its development:"] = "Если вам нравится дневник, вы можете поддержать его разработку:"
L["Support"] = "Поддержка"
L["%d mounts"] = "верховых животных: %d"
L["%d rides"] = "поездок: %d"
L["%d factions"] = "фракций: %d"
L["%d years ago today, %s brought me down in %s."] = "Лет назад: %d. В этот день меня сразил %s. Место: %s."
L["%d years ago today I fell in %s."] = "Лет назад: %d. В этот день я пал. Место: %s."
L["First ridden on day %d"] = "Впервые оседлан в день %d"
L["Into the chat"] = "В чат"
L["Most days were: %s (%d)"] = "Чаще всего дни были такими: %s (%d)"
L["Mounts"] = "Верховые животные"
L["My week: %d kills, %d quests, %s km, %d levels, %d new places."] = "Моя неделя: убийств %d, заданий %d, %s км, уровней %d, новых мест %d."
L["Narrow down the days: z:region  lv:20-30  d:30 (the last 30 days)"] = "Отобрать дни: z:регион  lv:20-30  d:30 (последние 30 дней)"
L["Reputation"] = "Репутация"
L["Reputation steps up: %d"] = "Повышений репутации: %d"
L["Seen on day %d as %s"] = "Замечена в день %d как %s"
L["The copy from before the update to version %s is back. The interface is reloaded."] = "Копия, сделанная перед обновлением до версии %s, возвращена. Интерфейс перезагружается."
L["The first ride is still to come."] = "Первая поездка верхом ещё впереди."
L["There is no copy from before an update."] = "Копии, сделанной перед обновлением, нет."
L["A day of battle"] = "День битвы"
L["A day on the road"] = "День в пути"
L["A day of quests"] = "День заданий"
L["A day of fortune"] = "День удачи"
L["A quiet day"] = "Тихий день"
L["A day of mourning"] = "День скорби"
L["Every mount, and the day it was first ridden"] = "Каждое верховое животное и день первой поездки"
L["How the factions came to see me"] = "Как фракции узнавали меня"
L["bring back the copy from before the last update"] = "вернуть копию, сделанную перед последним обновлением"
L["Drag to move."] = "Перетащите, чтобы переместить."
L["The notes are back at the top of the screen."] = "Заметки снова вверху экрана."
L["put the notes back at the top of the screen"] = "вернуть заметки в верхнюю часть экрана"
L["Show a note to move it"] = "Показать заметку, чтобы её переместить"
L["Put the notes back at the top"] = "Вернуть заметки наверх"
L["Pop-up notes"] = "Всплывающие заметки"
L["Mouse wheel changes the size."] = "Колесо мыши меняет размер."
L["A memory on Start"] = "Воспоминание на стартовой странице"
L["All landmarks"] = "Все достопримечательности"
L["All tasks and own goals"] = "Все задачи и свои цели"
L["Bookmarks"] = "Закладки"
L["Change the language?"] = "Сменить язык?"
L["Collections"] = "Коллекции"
L["Commands"] = "Команды"
L["Continue reading: %s"] = "Читать дальше: %s"
L["Corner at the bottom right"] = "Правый нижний угол"
L["Ctrl + mouse wheel changes the size of everything."] = "Ctrl + колёсико меняет размер всего."
L["Drag to change the size of the window."] = "Потяните, чтобы изменить размер окна."
L["Escape"] = "Escape"
L["Every honour is at its highest tier."] = "Все почести на высшей ступени."
L["Every landmark seen"] = "Все достопримечательности увидены"
L["Gold today"] = "Золото за сегодня"
L["Help"] = "Помощь"
L["It can no longer be moved or resized by mistake."] = "Тогда его нельзя случайно сдвинуть или изменить размер."
L["Keys while the mouse is over the window"] = "Клавиши, пока мышь над окном"
L["Keys, mouse and commands"] = "Клавиши, мышь и команды"
L["Language, export, moving, demo"] = "Язык, экспорт, переезд, демо"
L["Lock the window"] = "Закрепить окно"
L["Mouse"] = "Мышь"
L["No tasks today."] = "Сегодня задач нет."
L["Nothing to remember on this day yet. In a year, this card tells what happened today."] = "Воспоминаний об этом дне пока нет. Через год здесь будет рассказано, что случилось сегодня."
L["Open the settings"] = "Открыть настройки"
L["Read today's entry"] = "Читать сегодняшнюю запись"
L["Reload now"] = "Перезагрузить сейчас"
L["Reset the position and size"] = "Сбросить положение и размер"
L["Right-click a bookmark in the register"] = "Правый клик по закладке в оглавлении"
L["Set a waypoint"] = "Поставить путевую точку"
L["Show all keys and commands"] = "Показать все клавиши и команды"
L["Size of the window"] = "Размер окна"
L["Start"] = "Старт"
L["Style, size of the writing, language and data are in the settings of the diary."] = "Стиль, размер шрифта, язык и данные находятся в настройках дневника."
L["The window"] = "Окно"
L["closes what lies on top, then the window"] = "закрывает то, что сверху, потом окно"
L["drag to change the size of the window"] = "потянуть, чтобы изменить размер окна"
L["drag to move the window"] = "потянуть, чтобы сдвинуть окно"
L["list the commands in the chat"] = "список команд в чате"
L["on foot"] = "пешком"
L["size of the window"] = "размер окна"
L["By area"] = "По местности"
L["By kind"] = "По виду"
L["By water"] = "По водоёмам"
L["Closest to the next card"] = "Ближе к следующей карточке"
L["Connoisseurs"] = "Знатоки"
L["Filter by name"] = "Фильтр по имени"
L["Kinds"] = "Виды"
L["Last slain"] = "Последние убитые"
L["Most caught"] = "Чаще всего поймано"
L["Most slain"] = "Чаще всего убито"
L["Newest first"] = "Сначала новые"
L["Nothing here yet."] = "Здесь пока ничего нет."
L["Nothing matches this choice."] = "Ничего не подходит под этот выбор."
L["Previous"] = "Предыдущая"
L["Rare and bosses"] = "Редкие и боссы"
L["Sketches"] = "Наброски"
L["Still to find"] = "Ещё найти"
L["To discover"] = "Неизвестно"
L["Where the line was cast, and with what"] = "Где забрасывали удочку и чем"
L["A to Z"] = "От А до Я"
L["Done"] = "Выполнены"
L["Flight masters"] = "Распорядители полётов"
L["Given up"] = "Брошены"
L["Merchants"] = "Торговцы"
L["Met last"] = "Встречены недавно"
L["Most spoken to"] = "Чаще всего говорил"
L["Open"] = "Открыты"
L["Quest givers"] = "Дающие задания"
L["Regulars"] = "Завсегдатаи"
L["Trainers"] = "Учителя"
L["Best first"] = "Сначала лучшие"
L["Best per slot"] = "Лучшее для каждого места"
L["By category"] = "По категориям"
L["By slot"] = "По месту"
L["Closest to the next tier"] = "Ближе к следующей ступени"
L["Earned"] = "Получены"
L["In progress"] = "В процессе"
L["Secret"] = "Тайные"
L["Tiers"] = "Ступени"
L["Title"] = "Звание"
L["Worn now"] = "Надето сейчас"
L["%d goals at most: tick one off or remove it first."] = "Не больше %d целей: сначала отметьте или удалите одну."
L["%d new"] = "Новое: %d"
L["%d parts"] = "Частей: %d"
L["Reload the interface"] = "Перезагрузить интерфейс"
L["Type /reload to finish."] = "Введите /reload, чтобы закончить."
L["%d bosses"] = "боссов: %d"
L["%d fallen"] = "павших: %d"
L["By dungeon"] = "По подземельям"
L["By foe"] = "По врагам"
L["By level"] = "По уровню"
L["Creatures"] = "Существа"
L["Dungeons, cities and other places of their own"] = "Подземелья, города и другие места со своей картой"
L["Fastest first"] = "Сначала быстрые"
L["Finds"] = "Находки"
L["First ridden"] = "По первой поездке"
L["First ride"] = "Первая поездка"
L["Graves"] = "Могилы"
L["Highest standing"] = "Сначала высокая репутация"
L["Most kills"] = "Больше всего убийств"
L["Most rides"] = "Больше всего поездок"
L["Most together"] = "Чаще всего вместе"
L["Nobody fell"] = "Никто не пал"
L["Other places"] = "Другие места"
L["Remove"] = "Убрать"
L["Resting places"] = "Места отдыха"
L["Rides"] = "Поездки"
L["Show all %d days"] = "Показать все дни (%d)"
L["Show fewer"] = "Показать меньше"
L["Show on the world map"] = "Показать на карте мира"
L["With fallen"] = "С павшими"
L["World map"] = "Карта мира"
L["Chapters"] = "Главы"
L["Day %d of %d"] = "День %d из %d"
L["Day after"] = "Следующий день"
L["Day before"] = "Предыдущий день"
L["Go to day"] = "Перейти к дню"
L["Remove the bookmark"] = "Убрать закладку"
L["Set a bookmark"] = "Поставить закладку"
L["Bosses and rares"] = "Боссы и редкие"
L["Experienced"] = "Пережито"
L["Oldest first"] = "Сначала старые"
L["Places"] = "Места"
L["Books"] = "Книги"
L["Found"] = "Найдено"
L["Pages are missing"] = "Не хватает страниц"
L["Plaques"] = "Таблички"
L["Button below a day"] = "Кнопка под днём"
L["search the diary"] = "поиск по дневнику"
L["Change the letter"] = "Изменить письмо"
L["Write a letter"] = "Написать письмо"
L["Click to read the week."] = "Нажмите, чтобы прочитать неделю."
L["Click to see them all on Start."] = "Нажмите, чтобы увидеть всё на Главной."
L["Week after"] = "Следующая неделя"
L["Week before"] = "Предыдущая неделя"
L["%d companions removed."] = "Удалено спутников: %d."
L["%d companions would be removed (strangers from battlegrounds): %s"] = "Будет удалено спутников (незнакомцы с полей боя): %d: %s"
L["Choose a style that suits you"] = "Выбрать подходящий стиль"
L["Click for Start."] = "Нажмите, чтобы открыть Главную."
L["First steps"] = "Первые шаги"
L["Lock the companion in place"] = "Закрепить спутника"
L["Lock the minimap button"] = "Закрепить кнопку у миникарты"
L["No companions to remove."] = "Нет спутников для удаления."
L["Put the card away"] = "Убрать карточку"
L["Read a day in the diary"] = "Прочитать день в дневнике"
L["Search the diary (Ctrl + F)"] = "Поиск по дневнику (Ctrl + F)"
L["Set a bookmark below a day"] = "Поставить закладку под днём"
L["The mouse wheel over its title changes its size."] = "Колесо мыши над заголовком меняет размер."
L["Type /wfd cleanup yes to remove them."] = "Введите /wfd cleanup yes, чтобы удалить их."
L["find strangers from battlegrounds among the companions"] = "найти незнакомцев с полей боя среди спутников"
L["list what the game blocked"] = "показать, что заблокировала игра"
L["open the look back at the week"] = "открыть обзор недели"
L["Change the goal"] = "Изменить цель"
L["A week of travel in figures"] = "Неделя путешествий в цифрах"
L["In this place the game keeps secret what the creatures look like."] = "Здесь игра скрывает, как выглядят существа."
L["Place discovered"] = "Место открыто"
L["%s already found this place."] = "%s уже нашёл это место."
L["Parts"] = "Разделы"
L["Nothing found under %s."] = "В разделе «%s» ничего не найдено."
L["Search everywhere (%d)"] = "Искать везде (%d)"
L["No day fits these filters."] = "Ни один день не подходит под эти фильтры."
L["Nothing found. Try a shorter word, or a name the way the diary writes it."] = "Ничего не найдено. Попробуйте слово покороче или имя так, как его пишет дневник."
L["Undo"] = "Отменить"
L["Bookmark removed: %s"] = "Закладка удалена: %s"
L["Bookmark set: %s"] = "Закладка добавлена: %s"
L["The diary does not know \"%s\"."] = "Дневник не знает «%s»."
L["Left / right arrow"] = "Стрелка влево / вправо"
L["Up / down arrow, Page up / down"] = "Стрелка вверх / вниз, Page Up / Down"
L["scroll the open page"] = "прокрутка открытой страницы"
L["Alt + left / right arrow"] = "Alt + стрелка влево / вправо"
L["back and forward"] = "назад и вперёд"
L["Mouse buttons 4 and 5"] = "Кнопки мыши 4 и 5"
L["removes it (the note at the foot can undo it)"] = "удаляет (заметка внизу может отменить)"
L["Mouse wheel on the companion"] = "Колесо мыши на спутнике"
L["size of the companion"] = "размер спутника"
L["Mouse wheel on a note"] = "Колесо мыши на заметке"
L["size of the notes"] = "размер заметок"
L["Right-click a note"] = "Правый клик по заметке"
L["closes it without opening the diary"] = "закрывает её, не открывая дневник"
L["Reset filter"] = "Сбросить фильтр"
L["No first time yet. They come by themselves while I play."] = "Пока ни одного первого раза. Они появятся сами, пока я играю."
L["When the window opens"] = "При открытии окна"
L["Start after logging in"] = "Начало после входа"
L["Where I left it"] = "Там, где я остановился"
L["Back always leads to where the window was left, also after /reload."] = "«Назад» всегда ведёт туда, где окно было закрыто, даже после /reload."
L["The cover"] = "Обложка"
L["Never"] = "Никогда"
L["Only the very first time"] = "Только в самый первый раз"
L["After every login"] = "После каждого входа"
L["Switched off, no note comes at all; the diary still writes everything down."] = "Если выключено, заметок нет совсем; дневник всё равно всё записывает."
L["Place of the notes"] = "Место заметок"
L["Style and writing"] = "Стиль и шрифт"
L["Place and size"] = "Место и размер"
L["The companion"] = "Спутник"
L["Backups and tidying up"] = "Копии и уборка"
L["Bring back the diary put aside"] = "Вернуть отложенный дневник"
L["Bring back the copy from before the update"] = "Вернуть копию до обновления"
L["Remove strangers from battlegrounds"] = "Убрать незнакомцев с полей боя"
L["A diary is put aside when another character's diary was found here; a copy is kept for 30 days when an update changes how the diary is stored."] = "Дневник откладывается, если здесь найден дневник другого персонажа; копия хранится 30 дней, если обновление меняет способ хранения дневника."
L["Bring back"] = "Вернуть"
L["The diary written now is put aside in its place. The interface is reloaded."] = "Текущий дневник будет отложен вместо него. Интерфейс перезагрузится."
L["%d more"] = "ещё %d"
L["Accepted"] = "Взято"
L["Click for the calling card."] = "Щёлкните, чтобы увидеть визитку."
L["Click: the report. Right-click: the day."] = "Щелчок: отчёт. Правый щелчок: день."
L["Days together"] = "Дни вместе"
L["Given"] = "Отдано"
L["Grouped"] = "В группе"
L["Handed in"] = "Сдано"
L["Handed in to"] = "Сдано кому"
L["It is written down by itself the first time it happens."] = "Записывается само, когда это случается впервые."
L["Last trade"] = "Последний обмен"
L["Received"] = "Получено"
L["Reward"] = "Награда"
L["Steps"] = "Ступени"
L["Trades"] = "Обмены"
L["All %d quests"] = "Все задания: %d"
L["Click to read the first day of this month."] = "Щёлкните, чтобы прочитать первый день этого месяца."
L["Click: the report."] = "Щелчок: отчёт."
L["Click to edit."] = "Щёлкните, чтобы изменить."
L["Click: %s"] = "Щелчок: %s"
L["Edit the goal"] = "Изменить цель"
L["Goal removed: %s"] = "Цель удалена: %s"
L["The tasks of the day on Start"] = "Задания дня на начальной странице"
L["Tick off"] = "Отметить"
L["%d still to come"] = "Ещё предстоит: %d"
L["A faction is noted as soon as my standing with it changes, and its steps appear here."] = "Фракция записывается, как только меняется моя репутация у неё, и её ступени появляются здесь."
L["Every quest I take is written down here: who gave it, where, and what it brought."] = "Каждое взятое мной задание записывается здесь: кто его дал, где и что оно принесло."
L["Click to show them one by one."] = "Щёлкните, чтобы показать по одному."
L["Every coin I earn or spend is drawn here, day by day."] = "Каждая монета, что я заработал или потратил, рисуется здесь, день за днём."
L["Every creature I slay gets its card here: where it lives, how often it fell, what it left behind."] = "Каждое существо, что я убиваю, получает здесь свою карточку: где живёт, сколько раз пало, что оставило."
L["Every find of uncommon quality or better is kept here, with its day and who dropped it."] = "Каждая находка необычного качества или лучше хранится здесь, с днём и тем, кто её выронил."
L["Every visit to a dungeon gets its report: the group, the bosses, the loot, who fell."] = "Каждое посещение подземелья получает отчёт: группа, боссы, добыча, кто пал."
L["Fish with a rod anywhere: every new catch gets its card here."] = "Рыбачьте удочкой где угодно: каждый новый улов получает здесь карточку."
L["No boss fell this time."] = "На этот раз ни один босс не пал."
L["Not set yet"] = "Пока нет"
L["Nothing worth keeping this time."] = "На этот раз ничего ценного."
L["Everyone I speak to gets a calling card here: merchants, trainers, quest givers."] = "Каждый, с кем я говорю, получает здесь визитку: торговцы, наставники, те, кто даёт задания."
L["The diary writes itself while I play: every day gets its page, told as a story."] = "Дневник пишется сам, пока я играю: каждый день получает свою страницу, рассказанную как история."
L["Filter"] = "Фильтр"
L["No longer read later"] = "Больше не читать позже"
L["Size of the notes"] = "Размер заметок"
L["Turn the leaves visibly"] = "Показывать перелистывание"
L["Notebook"] = "Блокнот"
L["New page"] = "Новая страница"
L["Untitled"] = "Без названия"
L["Remove this page"] = "Удалить эту страницу"
L["Page removed."] = "Страница удалена."
L["Changed %s"] = "Изменено %s"
L["Write here ..."] = "Пиши здесь ..."
L["Pages"] = "Страницы"
L["So far I have slain %d {creature|creatures} of %d {kind|kinds}. I met %s most often."] = "Пока я одолел %d {существо|существа|существ} %d {вида|видов|видов}. Чаще всего встречалось: %s."
L["%d {fish|fish} of %d {kind|kinds} have gone onto my hook so far."] = "Пока на мой крючок попалось %d {рыба|рыбы|рыб} %d {вида|видов|видов}."
L["I have met %d {person|people} on my way. I talked to %s most often."] = "В пути я встретил %d {человека|человек|человек}. Чаще всего разговор шёл с: %s."
L["I have finished %d {quest|quests} so far, and %d {is|are} still waiting."] = "Пока выполнено %d {задание|задания|заданий}, ещё ждут: %d."
L["My diary holds %d {milestone|milestones} from %d {day|days}."] = "В моём дневнике %d {веха|вехи|вех} за %d {день|дня|дней}."
L["%d of %d first times are behind me."] = "Позади %d из %d первых раз."
L["%d great {moment hangs|moments hang} in my gallery."] = "В моей галерее %d {великий момент|великих момента|великих моментов}."
L["I have found %d of %d landmarks."] = "Найдено достопримечательностей: %d из %d."
L["%d {book, note or plaque stands|books, notes and plaques stand} on my shelf."] = "На моей полке %d {книга, записка или табличка|книги, записки и таблички|книг, записок и табличек}."
L["I have travelled with %d {companion|companions}."] = "Я странствовал вместе с %d {спутником|спутниками|спутниками}."
L["%d {mount has|mounts have} carried me so far."] = "Пока меня носило %d {ездовое животное|ездовых животных|ездовых животных}."
L["%d {faction knows|factions know} my name."] = "Моё имя знают %d {фракция|фракции|фракций}."
L["I went into dungeons %d {time|times}, into %d different {one|ones}."] = "Я ходил в подземелья %d {раз|раза|раз}, в %d {разное|разных|разных}."
L["I have died %d {time|times}. %s got me most often."] = "Я погибал %d {раз|раза|раз}. Чаще всего меня настигал: %s."
L["%d {treasure has|treasures have} found {its|their} way into my bags."] = "В мои сумки попало %d {сокровище|сокровища|сокровищ}."
L["I have earned %d of %d tiers of honour."] = "Получено ступеней почёта: %d из %d."
L["%d of %d"] = "%d из %d"
L["Order and search"] = "Порядок и поиск"
L["All characters"] = "Все персонажи"
L["Slain by my characters"] = "Убито моими персонажами"
L["Caught by my characters"] = "Поймано моими персонажами"
L["My other characters count once they have been logged in with this version."] = "Другие мои персонажи учитываются, как только хоть раз войдут в игру с этой версией."
L["My own card"] = "Моя карточка"
L["At a glance"] = "Коротко"
L["The road ahead"] = "Дорога впереди"
L["My way: %s"] = "Мой путь: %s"

-- 0.4.1: errors noted quietly, the creature tooltip, the menu of the minimap button
L["Something went wrong and was noted. /wfd errors shows it."] = "Что-то пошло не так, это записано. /wfd errors покажет."
L["The list of errors is empty again."] = "Список ошибок снова пуст."
L["No errors noted."] = "Ошибок не записано."
L["Show in a creature's tooltip how often it fell"] = "Показывать в подсказке существа, сколько раз оно пало"
L["A note for today"] = "Заметка на сегодня"
L["Right-click for a menu."] = "Правый клик: меню."
L["Click to open. Right-click: its parts."] = "Щелчок - открыть. Правый щелчок - его разделы."
L["The whole book grows or shrinks: with Ctrl + mouse wheel, or drag its corner at the bottom right."] = "Вся книга увеличивается или уменьшается: Ctrl + колесо мыши или перетаскивание ее правого нижнего угла."
L["(continued)"] = "(продолж.)"
L["THE TRAVEL DIARY OF"] = "ПУТЕВОЙ ДНЕВНИК"
L["To the contents"] = "К содержанию"
L["In seven books"] = "В семи книгах"
L["%s on the road"] = "%s в пути"
L["Every time"] = "Каждый раз"
L["Space between the lines"] = "Межстрочный интервал"
L["Tight"] = "Узкий"
L["Wide"] = "Широкий"
L["For the diary and the reports: more space makes long text easier to follow."] = "Для дневника и отчётов: больше места облегчает чтение длинных текстов."
L["Plain headings"] = "Простые заголовки"
L["Headings in the clear text font instead of the old book letters. Always so in Modern and strong contrast."] = "Заголовки чётким шрифтом текста вместо старых книжных букв. В стиле «Современный» и при высоком контрасте всегда так."
L["Close the book in a fight"] = "Закрывать книгу в бою"
L["Afterwards it opens again on the same page."] = "После боя она откроется на той же странице."
L["COLOPHON"] = "КОЛОФОН"
L["Here ends for now"] = "Здесь пока заканчивается"
L["Here ends"] = "Здесь заканчивается"
L["the travel diary of"] = "дорожный дневник"
L["begun on %s"] = "начат %s"
L["in %s,"] = "в %s,"
L["who fell on %s in %s at level %d."] = "пал %s в %s на уровне %d."
L["who reached level %d on %s."] = "достиг %d-го уровня %s."
L["who reached level %d."] = "достиг %d-го уровня."
L["To be continued."] = "Продолжение следует."
L["Set and kept by WoW Forever Diary"] = "Набрано и сохранено WoW Forever Diary"
L["Pressed and pasted in"] = "Засушено и вклеено"
L["Pressed on the day it was first picked."] = "Засушено в день, когда сорвано впервые."
L["Pasted in: the first of its kind."] = "Вклеено: первое в своём роде."
L["Lost from sight"] = "Потеряно из виду"
L["lost from sight"] = "потеряно из виду"
L["Back to the list"] = "Назад к списку"
L["turn the leaf"] = "перелистнуть"
L["Dog's ears at the lower corners"] = "Загнутые уголки внизу"
L["Mouse wheel on the pages"] = "Колесо мыши на страницах"
L["Links at the foot of a page"] = "Ссылки внизу страницы"
L["to the entry before or after"] = "к предыдущей или следующей записи"
L["Reading ribbon at the head of the book"] = "Ляссе вверху книги"
L["back to the list or the place before"] = "назад к списку или к прежнему месту"
L["Running head of a part"] = "Колонтитул раздела"
L["back to its list"] = "назад к его списку"
L["Running head of a book"] = "Колонтитул книги"
L["Clasp"] = "Застёжка"
L["closes the book"] = "закрывает книгу"
L["Leather of the binding"] = "Кожа переплёта"
L["Screenshot - click to open."] = "Снимок экрана - нажмите, чтобы открыть"
L["Click: its parts."] = "Щелчок: его части."
L["its overview; in Liber I the menu of its parts"] = "его обзор; в Liber I - меню его частей"
L["Back to %s"] = "Назад: %s"
L["Contents"] = "Содержание"
L["by %s, %s"] = "%s, %s"
L["Pages of my own, for all my characters"] = "Мои страницы, для всех моих персонажей"
L["Appendix"] = "Приложение"
L["Colophon"] = "Колофон"
L["Without an area"] = "Без области"
L["%d quests in the log or without an area"] = "Заданий в журнале или без зоны: %d"
L["Quest trace, last %d lines:"] = "Журнал заданий, последние строки: %d"
L["Performance measuring is off: /wfd perf on"] = "Замер производительности выключен: /wfd perf on"
L["Performance measuring is on, read it with /wfd perf"] = "Замер производительности включён, смотрите /wfd perf"
L["Measured for %.0f s"] = "Замер за %.0f с"
L["Memory %.0f KB"] = "Память %.0f КБ"
L["Saved:"] = "Сохранено:"
L["No target"] = "Нет цели"
L["No model scene actor"] = "Нет актёра модели"
L["Kill trace on"] = "Журнал убийств включён"
L["Kill trace off"] = "Журнал убийств выключен"
L["The seven books and their parts, with their leaves"] = "Семь книг и их части, с листами"
L["I went into %d {dungeon|dungeons}."] = "Я побывал в подземельях: %d."
L["I went into the same dungeon %d times."] = "Я %d раз заходил в одно и то же подземелье."
L["{2} {2:visit|visits} since {5}, {1} in all. Here {3} {3:kill|kills}, {4} {4:quest|quests}, {6} {6:acquaintance|acquaintances}, {7} {7:rest|rests} and {8} {8:death|deaths}."] = "{2} {2:визит|визита|визитов}, первый: {5}, всего {1}. Здесь {3} {3:убийство|убийства|убийств}, {4} {4:задание|задания|заданий}, {6} {6:знакомый|знакомых|знакомых}, {7} {7:отдых|отдыха|отдыхов} и {8} {8:смерть|смерти|смертей}."
L["{1} inside: {2} {2:kill|kills}, {3} {3:boss|bosses} and {4} fallen."] = "{1} внутри: {2} {2:убийство|убийства|убийств}, {3} {3:босс|босса|боссов} и {4} {4:павший|павших|павших}."
L["It killed me {1} {1:time|times}, last on {4} in {3}. I slew it {2} {2:time|times}."] = "Убил меня {1} {1:раз|раза|раз}, последний: {4}, {3}. Я убил его {2} {2:раз|раза|раз}."
L["{2} {2:level|levels} in {1}, {3} per level on average."] = "{2} {2:уровень|уровня|уровней} за {1}, в среднем {3} на уровень."
L["{1} {1:day|days} with entries, {2} {2:kill|kills} and {3} {3:quest|quests}, {4} km on foot, {5} earned and {6} {6:death|deaths}."] = "{1} {1:день|дня|дней} с записями: {2} {2:убийство|убийства|убийств}, {3} {3:задание|задания|заданий}, {4} км пешком, заработано {5} и {6} {6:смерть|смерти|смертей}."
L["{1} {1:creature|creatures} slain, {2} {2:quest|quests}, {3} {3:level|levels}, {4} km, {5} new {5:place|places} and {6} {6:death|deaths}."] = "{1} {1:существо убито|существа убито|существ убито}, {2} {2:задание|задания|заданий}, {3} {3:уровень|уровня|уровней}, {4} км, {5} {5:новое место|новых места|новых мест} и {6} {6:смерть|смерти|смертей}."
L["{1} {1:dungeon|dungeons}, {2} {2:boss|bosses} slain, {3} inside in all."] = "{1} {1:подземелье|подземелья|подземелий}, {2} {2:босс повержен|босса повержено|боссов повержено}, всего {3} внутри."
L["{1} {1:visit|visits} to {2} {2:dungeon|dungeons}, {3} {3:boss|bosses} slain, {4} inside in all."] = "{1} {1:визит|визита|визитов} в {2} {2:подземелье|подземелья|подземелий}, {3} {3:босс повержен|босса повержено|боссов повержено}, всего {4} внутри."
L["{1} came in, {2} went out, {3} on balance."] = "Доход {1}, расходы {2}, итого {3}."
L["{1} {1:mount|mounts}, {2} {2:ride|rides}, the first on {3}."] = "{1} {1:ездовое животное|ездовых животных|ездовых животных}, {2} {2:поездка|поездки|поездок}, первая: {3}."
L["{2} of them {2:sees|see} me as %s or better."] = "{2} из них {2:считает|считают|считают} меня как минимум: %s."
L["since %s"] = "с %s"
L["{2} of them {2:waits|wait} to be read later."] = "{2} из них {2:ждёт|ждут|ждут}, чтобы их прочли позже."
L["I died in {2} {2:place|places}, the last time on {4}."] = "Я умирал в {2} {2:месте|местах|местах}, последний раз: {4}."
L["I gave up {3} {3:quest|quests} and lost {4} from sight."] = "Я бросил {3} {3:задание|задания|заданий} и потерял из виду {4}."
L["I gave up {3} {3:quest|quests}."] = "Я бросил {3} {3:задание|задания|заданий}."
L["I know {3} {3:kind|kinds} well, {4} rare ones and bosses, and {5} still to discover."] = "Я хорошо знаю {3} {3:вид|вида|видов}, {4} редких и боссов, ещё {5} предстоит открыть."
L["Level %d to %d!"] = "Уровни %d-%d!"
L["Pictures"] = "Картины"
L["{1} {1:kill|kills}, {2} {2:quest|quests}, {3} on foot and {4} today."] = "{1} {1:убийство|убийства|убийств}, {2} {2:задание|задания|заданий}, {3} пешком и {4} сегодня."
L["{1} {1:week|weeks} and {2} {2:month|months} done."] = "{1} {1:неделя|недели|недель} и {2} {2:месяц|месяца|месяцев} выполнено."
L["{3} {3:cast|casts}, and {4} still to discover."] = "{3} {3:заброс|заброса|забросов}, ещё {4} предстоит открыть."
L["{3} {3:task|tasks} done, {1} perfect {1:day|days}, the longest run {2} {2:day|days}."] = "{3} {3:задача|задачи|задач} выполнено, {1} {1:идеальный день|идеальных дня|идеальных дней}, самая длинная серия {2} {2:день|дня|дней}."
L["Sorted:"] = "Порядок:"
L["See also:"] = "См. также:"
L["Showing:"] = "Показать:"
L["Slain {1} {1:time|times}, {2} of %d kinds, and it killed me {3} {3:time|times}."] = "Убит {1} {1:раз|раза|раз}, {2} из %d видов, убил меня {3} {3:раз|раза|раз}."
L["Caught {1} {1:time|times}, {2} of all catches, in {3} {3:water|waters}."] = "Пойман {1} {1:раз|раза|раз}, {2} всего улова, в {3} {3:водоёме|водоёмах|водоёмах}."
L["{1} {1:cast|casts} in all, {2} of them with a lure."] = "{1} {1:заброс|заброса|забросов} всего, из них {2} с приманкой."
L["{1} {1:trade|trades}, {2} received and {3} given."] = "{1} {1:обмен|обмена|обменов}, получено {2}, отдано {3}."
L["In a group {1} {1:time|times}, {2} {2:kill|kills} on {3} {3:day|days} together."] = "В группе {1} {1:раз|раза|раз}, {2} {2:убийство|убийства|убийств} за {3} {3:день|дня|дней} вместе."
L["{1} {1:ride|rides}, the first on {2}."] = "{1} {1:поездка|поездки|поездок}, первая: {2}."
L["{1} {1:conversation|conversations} and {2} {2:quest|quests}, first met on {3}."] = "{1} {1:разговор|разговора|разговоров} и {2} {2:задание|задания|заданий}, знакомство: {3}."
L["Found {1} {1:time|times} on {2} {2:day|days}."] = "Найдено {1} {1:раз|раза|раз} за {2} {2:день|дня|дней}."
L["Minimap, tooltips, notes"] = "Миникарта, подсказки, заметки"
L["Size, place, keys, companion"] = "Размер, место, клавиши, спутник"
L["Goals"] = "Цели"
L["World"] = "Мир"
L["How to use this book"] = "Как пользоваться этой книгой"
L["This book is your diary. It writes itself while you play: every day, every place, every foe."] = "Эта книга - твой дневник. Она пишется сама, пока ты играешь: каждый день, каждое место, каждый враг."
L["Turn the leaves with the dog's ears at the lower corners or the arrow keys. The tabs at the right edge open the seven books; under the mouse they show their names."] = "Листай загнутыми уголками внизу страниц или стрелками. Закладки у правого края открывают семь книг; под курсором они показывают своё название."
L["Links are written in gold and underlined; a line that leads somewhere turns gold under the mouse. Choices stand side by side, the chosen one underlined, or one below the other with a dot before the chosen one. A circle with a tick switches something on or off; a diamond marks a task still open."] = "Ссылки написаны золотом и подчёркнуты; строка, которая куда-то ведёт, золотится под мышью. Варианты стоят рядом, выбранный подчёркнут, или друг под другом с точкой перед выбранным. Кружок с галочкой включает или выключает что-то; ромб отмечает ещё открытую задачу."
L["Binding in the colours of my faction"] = "Переплёт в цветах моей фракции"
L["Sounds of the book"] = "Звуки книги"
L["Best sale: {1} for {2}."] = "Лучшая продажа: {1} за {2}."
L["Every sale and purchase is noted here once I open its letter at the mailbox."] = "Каждая продажа и покупка появляется здесь, как только письмо о ней открыто в почтовом ящике."
L["sold to %s"] = "покупатель: %s"
L["bought from %s"] = "продавец: %s"
L["Wardrobe"] = "Манекен"
L["What I wore, and since when"] = "Что было надето и с какого дня"
L["Loot from %s."] = "Добыча с: %s."
L["Loot."] = "Добыча."
L["Quest reward: %s."] = "Награда за задание: %s."
L["Bought at the auction house from %s for %s."] = "Куплено на аукционе у %s за %s."
L["Bought at the auction house for %s."] = "Куплено на аукционе за %s."
L["Bought from %s."] = "Куплено у: %s."
L["Bought from a vendor."] = "Куплено у торговца."
L["Made by my own hands."] = "Сделано своими руками."
L["Where it came from is not known."] = "Откуда это, неизвестно."
L["Worn by day %d at the latest, level %d."] = "Надето не позже дня %d, уровень %d."
L["Since day %d, level %d."] = "С дня %d, уровень %d."
L["Drag to turn."] = "Перетащите, чтобы повернуть."
L["Before this"] = "Что было здесь раньше"
L["Today: level %d, day %d"] = "Сегодня: уровень %d, день %d"
L["Level %d, day %d"] = "Уровень %d, день %d"
L["Drag the figure to turn it. A click on a slot tells its story."] = "Фигуру можно поворачивать мышью. Щелчок по ячейке рассказывает её историю."
L["Empty"] = "Пусто"
L["Nothing worn in this place yet."] = "В этой ячейке пока ничего нет."
L["Nothing changed here yet: the first piece in this place."] = "Здесь ещё ничего не менялось: первая вещь в этой ячейке."
L["‹ earlier"] = "‹ раньше"
L["later ›"] = "позже ›"
L["Spells and talents"] = "Заклинания и таланты"
L["What I learned, level by level"] = "Что я выучил, уровень за уровнем"
L["Nothing learned since the diary began. New spells and talent points show here with day, level and price."] = "С начала дневника ничего нового не выучено. Новые заклинания и очки талантов появятся здесь с днём, уровнем и ценой."
L["Talent"] = "Талант"
L["from %s, %s"] = "у %s, %s"
L[" and %d more."] = " и ещё %d."
L["Spent at trainers: %s"] = "Потрачено у учителей: %s"
L["Hide the older ones"] = "Скрыть прежние"
L["Known before: %d spells"] = "Уже известно заклинаний: %d"
L["Talents, %d points"] = "Таланты, очков: %d"
L["Tree %d"] = "Ветка %d"
L["%s, %d points"] = "%s, очков: %d"
L["No point set in this tree yet."] = "В эту ветку ещё не вложено ни одного очка."
L["Set by day %d at the latest, level %d."] = "Вложено не позже дня %d, уровень %d."
L["Rank %d on day %d, level %d."] = "Ранг %d в день %d, уровень %d."
L["Every spell and talent, with day and price"] = "Каждое заклинание и талант, с днём и ценой"
L["What the diary did not see"] = "Чего дневник не видел"
L["What the game still knows"] = "Что ещё помнит игра"
L["Ask the game"] = "Спросить игру"
L["Prologue, in my own words"] = "Пролог, своими словами"
L["The diary began with me at level 1 in %s. Some things still happened while it was closed."] = "Дневник начался на 1-м уровне, место: %s. И всё же кое-что случилось, пока он был закрыт."
L["The diary began with me at level 1. Some things still happened while it was closed."] = "Дневник начался на 1-м уровне. И всё же кое-что случилось, пока он был закрыт."
L["When the diary began on %s, I was already level %d. What came before, only the game still knows."] = "Когда дневник начался (%s), уровень был уже %d. Что было раньше, помнит только игра."
L["Time played as the game told it on day %d."] = "Время в игре, как игра назвала его в день %d."
L["The game tells the time played when asked (in the chat)."] = "Игра называет время в игре, если спросить (в чате)."
L["Quests without the diary, %d"] = "Задания без дневника: %d"
L["Quests before the diary, %d"] = "Задания до дневника: %d"
L["The game knows no quest the diary did not see."] = "Игра не знает заданий, которых не видел дневник."
L["The game is still looking up the names ..."] = "Игра ещё ищет названия ..."
L["and %d more. When they were done, the game does not say."] = "и ещё %d. Когда они выполнены, игра не говорит."
L["When they were done, the game does not say."] = "Когда они выполнены, игра не говорит."
L["Already there when I began:"] = "Уже было, когда всё началось:"
L["%d spells"] = "Заклинаний: %d"
L["%d pieces worn"] = "Надетых вещей: %d"
L["Who was I before these pages began? Where did I come from, what drove me out? What stands here is mine alone."] = "Что было со мной до этих страниц? Откуда начался путь, что позвало в дорогу? То, что здесь написано, принадлежит только мне."
L["Kept as you write. It stands before day 1 in the export."] = "Сохраняется по мере письма. В экспорте стоит перед 1-м днём."
L["What came before the first page"] = "Что было до первой страницы"
L["%s hrs"] = "%s ч"
L["Quest taken: %s"] = "Задание взято: %s"
L["Quest done: %s"] = "Задание выполнено: %s"
L["Learned: %s"] = "Изучено: %s"
L["Put on: %s"] = "Надето: %s"
L["Fell, slain by %s"] = "Гибель, убийца: %s"
L["Fell"] = "Гибель"
L["%s came into the world in %s and lived %d days."] = "%s: место рождения - %s, дней жизни: %d."
L["%s began this diary at level %d and kept it for %d days."] = "%s: дневник начат на уровне %d, дней в дневнике: %d."
L["The road led through %d areas, the longest stay was in %s."] = "Пройдено областей: %d, дольше всего - %s."
L["Level %d came on day %d."] = "Уровень %d - на день %d."
L["The last thing learned was %s."] = "Последнее изученное: %s."
L["Most often in company with %s, %d times."] = "Чаще всего в компании: %s (раз: %d)."
L["%s was worn from day %d to the end."] = "%s - с дня %d и до конца."
L["%d creatures slain, %d quests completed."] = "Убито существ: %d, выполнено заданий: %d."
L["On day %d, %s fell%s in %s, slain by %s."] = "День %d: гибель персонажа %s%s, место: %s, убийца: %s."
L["On day %d, %s fell%s in %s."] = "День %d: гибель персонажа %s%s, место: %s."
L["No foe was near."] = "Врагов рядом не было."
L["%s in the diary"] = "В дневнике: %s"
L["Inscription, in my own words"] = "Надпись, своими словами"
L["A line for the stone ..."] = "Строка для камня ..."
L["A life"] = "Жизнь"
L["The last hour"] = "Последний час"
L["Remembered by"] = "Помнят"
L["%s, %d times together"] = "%s, вместе раз: %d"
L["Read the last day"] = "Прочитать последний день"
L["Here my diary ends."] = "Здесь мой дневник заканчивается."
L["%d lots sold"] = "Продано лотов: %d"
L["%d lots bought"] = "Куплено лотов: %d"
L["%s a day on average"] = "В среднем %s в день"
L["A click on a line opens the day."] = "Щелчок по строке открывает день."
L["Bottom line: %s"] = "Итог: %s"
L["In the purse on day %d"] = "В кошельке, день %d"
L["Savings goal %s: %d %%"] = "Цель накоплений %s: %d %%"
L["Savings goal in gold (0 removes it):"] = "Цель накоплений в золоте (0 - убрать):"
L["Savings goal of %s reached"] = "Цель накоплений %s достигнута"
L["Sum"] = "Сумма"
L["Where from and where to"] = "Откуда и куда"
L["best"] = "лучший"
L["kept as fees"] = "ушло на комиссию"
L["worst"] = "худший"
L["The stable is still empty"] = "Конюшня пока пуста"
L["Every mount I ride gets a page here: the day and the place of the first ride and how often it carried me."] = "Каждый мой скакун получит здесь страницу: день и место первой поездки и сколько раз он меня нёс."
L["The diary notices a ride by itself as soon as I sit in the saddle. Flights with the flight master do not count."] = "Дневник сам замечает поездку, как только я сажусь в седло. Полёты у распорядителя полётов не считаются."
L["Nobody has traded with me yet"] = "Со мной ещё никто не торговал"
L["Everyone I trade with gets a line here: how often we traded, the gold that changed hands and where it was last."] = "Каждый, с кем я торгую, получит здесь строку: сколько раз мы торговали, сколько золота перешло из рук в руки и где это было в последний раз."
L["The diary notes it by itself as soon as the trade window opens."] = "Дневник сам отмечает это, как только открывается окно обмена."
L["Nobody has walked beside me yet"] = "Рядом со мной ещё никто не шёл"
L["Everyone I group with gets a page here: the day we met, how often we went together and how many foes fell at our side."] = "Каждый, с кем я состою в группе, получит здесь страницу: день нашей встречи, сколько раз мы шли вместе и сколько врагов пало рядом с нами."
L["The diary notes it by itself as soon as someone joins my group."] = "Дневник сам отмечает это, как только кто-то вступает в мою группу."
L["{1} {1:person|people}, {2} {2:regular|regulars} and {3} {3:conversation|conversations}."] = "{1} {1:человек|человека|человек}, {2} {2:завсегдатай|завсегдатая|завсегдатаев} и {3} {3:разговор|разговора|разговоров}."
L["{1} {1:fellow adventurer|fellow adventurers}, {2} {2:kill|kills} together and {3} {3:trading partner|trading partners}."] = "{1} {1:спутник|спутника|спутников}, {2} {2:совместное убийство|совместных убийства|совместных убийств} и {3} {3:торговый партнёр|торговых партнёра|торговых партнёров}."
L["Copy of a plaque"] = "Копия таблички"
L["My shelf"] = "Моя полка"
L["The thickest is {1} with {2} {2:page|pages}."] = "Самая толстая книга - {1}, {2} {2:страница|страницы|страниц}."
L["%d more {stands|stand} in the list on the left."] = "Ещё %d - в списке слева."
L["%d {page|pages}"] = "%d {страница|страницы|страниц}"
L["Copies"] = "Копии"
L["Hover over a spine; a click takes the book out."] = "Наведите на корешок; щелчок достаёт книгу."
L["Put the book back"] = "Поставить книгу на место"
L["The shelf stands on the page again."] = "Полка снова на странице."
L["Put back"] = "Поставить на место"
L["A click on the ribbon."] = "Щелчок по ленточке."
L["Marked to read later. A click on the ribbon takes it out."] = "Отмечено на потом. Щелчок по ленточке снимает отметку."
L["A click on the ribbon marks it to read later."] = "Щелчок по ленточке отмечает на потом."
L["My first milestone"] = "Моя первая важная веха"
L["Fastest through"] = "Самое быстрое прохождение"
L["My best find"] = "Моя лучшая находка"
L["Next tier soon"] = "Скоро следующая ступень"
L["Most recent"] = "Самая новая"
L["Click: back to %s"] = "Щелчок: назад к разделу «%s»"
L["Right-click: all its parts"] = "Правый щелчок: все разделы"
L["Leaf %d of %d"] = "Лист %d из %d"
L["Search"] = "Поиск"
L["This week"] = "Эта неделя"
L["Last week"] = "Прошлая неделя"
L["%d weeks ago"] = "%d нед. назад"
L["Right-click a line to read its day."] = "Правый щелчок по строке откроет её день."
L["All %d hits in the register"] = "Все результаты в указателе: %d"
L["Back to where I was"] = "Вернуться, где я был"
L["%d hits for \"%s\""] = "Результатов: %d по запросу «%s»"
L["%d creatures"] = "существ: %d"
L["Volume I, begun on %s"] = "Том I, начат %s"
L["Volume I"] = "Том I"
L["From the diary"] = "Из дневника"
L["Open day %d"] = "Открыть день %d"
L["Click anywhere to close."] = "Щелкните в любом месте, чтобы закрыть."
L["Click: enlarge. Right-click: the day."] = "Щелчок: увеличить. Правый щелчок: этот день."
L["{1} {1:person|people} and {2} {2:conversation|conversations}."] = "{1} {1:человек|человека|человек} и {2} {2:разговор|разговора|разговоров}."
L["Since day %d"] = "С дня %d"
L["Further in the book"] = "Дальше в книге"
L["So far I have slain %d {creature|creatures} of %d {kind|kinds}."] = "Пока я одолел %d {существо|существа|существ} %d {вида|видов|видов}."
L["{5} {5:kind still waits|kinds still wait} for me."] = "Меня ещё ждут видов: {5}."
L["Read it over both pages"] = "Читать на обеих страницах"
L["Back to the shelf"] = "Назад к полке"
L["Level %d: not in the diary."] = "Уровень %d: нет в дневнике."
L["Levels %d to %d: not in the diary."] = "Уровни с %d по %d: нет в дневнике."
L["Days with entries"] = "Дни с записями"
L["The game says I have played {1}, {2} of it in the diary and {3} without it."] = "Игра говорит, что я играл {1}: из них {2} с дневником и {3} без него."
L["Without the diary I played {1} and did {2} {2:quest|quests}; at my first look into it I was level {3}."] = "Без дневника я играл {1} и выполнил {2} {2:задание|задания|заданий}; когда впервые открыл его, был {3} уровня."
L["%s more to %s"] = "ещё %s до «%s»"
L["Regular customers"] = "Постоянные покупатели"
L["%dx bought from me"] = "покупок у меня: %d"
L["{1} {1:purchase|purchases} from me, {2} for me in all."] = "{1} {1:покупка|покупки|покупок} у меня, всего {2} для меня."
L["Bought from me"] = "Куплено у меня"
L["No regular customers yet"] = "Постоянных покупателей пока нет"
L["Whoever buys my auctions more than once gets a line here: how often, what and for how much."] = "Кто покупает мои лоты больше одного раза, получает здесь строку: сколько раз, что и за сколько."
L["Explored to the last of %d places."] = "Исследованы все места: %d."
L["Explored to the last place: the last of the %d places came on day %d."] = "Исследовано полностью: последнее место (всего %d) найдено в день %d."
L["Saying of the day"] = "Изречение дня"
L["Begun in %s"] = "Начато: %s"
L["on %s"] = "%s"
L["last in %s"] = "в последний раз: %s"
L["A hearthstone takes you home, but the road made you who you are."] = "Камень возвращения приведёт тебя домой, но сделала тебя дорога."
L["Every map of Azeroth was drawn by someone who got lost first."] = "Каждую карту Азерота нарисовал тот, кто сначала заблудился."
L["The innkeeper knows more of the world than any king."] = "Хозяин таверны знает о мире больше любого короля."
L["Read the quest twice and walk the road once."] = "Прочти задание дважды, а путь пройди один раз."
L["The spirit healer is not the end of the journey, only a long walk back."] = "Целитель душ - не конец пути, а лишь долгая дорога назад."
L["Bags fill up, coins vanish, stories remain."] = "Сумки наполняются, монеты исчезают, истории остаются."
L["Ask the flight master where to go. Ask your heart where to stay."] = "Куда лететь, спроси распорядителя полётов. Где остаться, спроси сердце."
L["The sea between the continents is only one voyage wide."] = "Море между материками шириной всего в одно плавание."
L["Every dungeon has two doors: in, and wiser."] = "У каждого подземелья две двери: внутрь и мудрее."
L["The murloc does not care about your plans."] = "Мурлоку нет дела до твоих планов."
L["Every level is a hill. The view gets better."] = "Каждый уровень - это холм. Вид становится лучше."
L["Whoever rests at an inn wakes up wiser."] = "Кто отдыхает в таверне, просыпается мудрее."
L["When the ship comes in, every journey begins anew."] = "Когда приходит корабль, каждое путешествие начинается заново."
L["A full quest log is a promise to the world."] = "Полный журнал заданий - это обещание миру."
L["Rare finds come to those who wait, and to those who walk."] = "Редкое приходит к тем, кто ждёт, и к тем, кто идёт."
L["A good trade feeds you, a good road teaches you."] = "Хорошее ремесло кормит, хорошая дорога учит."
L["The first steps in %s are the ones you remember longest."] = "Первые шаги в краю «%s» запоминаются дольше всего."
L["The gates of %s stand open for all who come home."] = "Врата города «%s» открыты для всех, кто возвращается домой."
L["In %s the forge never sleeps, and neither does wanderlust."] = "В городе «%s» горн никогда не спит, как и тяга к странствиям."
L["From %s to the peaks of %s: one world, many roads."] = "От края «%s» до вершин края «%s»: один мир, много дорог."
L["A gryphon knows the way, but not the stories below."] = "Грифон знает путь, но не истории внизу."
L["In %s every field tells of those who stayed."] = "В краю «%s» каждое поле рассказывает о тех, кто остался."
L["In %s the sun is harsh, in %s the fires are warm."] = "В краю «%s» солнце палит, в городе «%s» греют костры."
L["On the heights of %s you see far and dream farther."] = "С высот города «%s» видно далеко, а мечтается ещё дальше."
L["Even in %s someone keeps a lantern for the lost."] = "Даже в городе «%s» кто-то держит фонарь для заблудших."
L["The way through %s is long, but every road ends somewhere."] = "Путь через край «%s» долог, но каждая дорога где-то кончается."
L["A wind rider knows the way, but not the stories below."] = "Ветрокрыл знает путь, но не истории внизу."
L["Whoever rides the zeppelin learns that the world is round and the purse is empty."] = "Кто летал на дирижабле, знает: мир круглый, а кошелёк пуст."
L["Heroic deeds"] = "Подвиги"
L["Narrow escapes"] = "Спасения в последний миг"
L["Narrow escape"] = "Спасение в последний миг"
L["Heroic deed"] = "Подвиг"
L["What I stood alone, and where I got away"] = "С чем я справился в одиночку и откуда ушёл живым"
L["%d {heroic deed|heroic deeds} and %d narrow {escape|escapes}."] = "%d {подвиг|подвига|подвигов} и %d {спасение|спасения|спасений} в последний миг."
L["Elite, level ??"] = "Элита, уровень ??"
L["Rare elite"] = "Редкая элита"
L["Foe"] = "Противник"
L["Fight"] = "Бой"
L["Blows"] = "Удары"
L["Cast"] = "Применено"
L["What saved me"] = "Что меня спасло"
L["Potion"] = "Зелье"
L["none"] = "нет"
L["%d {blow|blows} taken"] = "получено ударов: %d"
L["%d critical"] = "%d {критический|критических|критических}"
L["%d dodged"] = "%d {уклонение|уклонения|уклонений}"
L["No deed yet. An elite well above me, a rare foe, a potion at the last moment: they come by themselves."] = "Подвигов пока нет. Элита, намного сильнее меня, редкий противник, зелье в последний миг: всё придёт само."
L["The last seconds"] = "Последние секунды"
L["-%d s"] = "-%d с"
L["%s hit me %d {time|times}."] = "«%s» ударил меня %d {раз|раза|раз}."
L["I was hit %d {time|times}."] = "Меня ударили %d {раз|раза|раз}."
L["Then a critical blow."] = "Затем критический удар."
L["I dodged %d {blow|blows}."] = "Я уклонился от %d {удара|ударов|ударов}."
L["I was healed."] = "Меня исцелили."
L["I cast %s %d times."] = "Я применил %s %d {раз|раза|раз}."
L["I cast %s."] = "Я применил %s."
L["I used %s."] = "Я использовал %s."
L["Then everything went dark."] = "Потом всё погрузилось во тьму."
L["With a Whole Skin"] = "Целым и невредимым"
L["Escape by a hair %d times."] = "Спаситесь в последний миг. Число спасений: %d."
L["Above My Level"] = "Выше моего уровня"
L["Slay %d elites alone that were two levels or more above me."] = "Убейте в одиночку элитных существ, которые были как минимум на два уровня выше меня: %d."
L["David and Goliath"] = "Давид и Голиаф"
L["Slay an elite alone that was three levels or more above me."] = "Убейте в одиночку элитное существо, которое было как минимум на три уровня выше меня."
L["Slay an elite alone that was two levels or more above me."] = "Убейте в одиночку элитное существо, которое было как минимум на два уровня выше меня."
L["Rare, level ??"] = "Редкий, уровень ??"
L["%d warded off"] = "отражено: %d"
L["I warded off %d {blow|blows}."] = "Я отразил %d {удар|удара|ударов}."
L["Quest stories"] = "Истории заданий"
L["Quests that hung together, told as one"] = "Задания, связанные в одну историю"
L["%d {story|stories} told in %d quests."] = "%d {история|истории|историй}, всего заданий: %d."
L["The longest: %s, %d parts."] = "Самая длинная: %s, частей: %d."
L["%s to %s"] = "с %s по %s"
L["Finished"] = "Завершённые"
L["Not finished yet"] = "Ещё не завершена"
L["Quest story"] = "История заданий"
L["The way"] = "Путь"
L["Click for the quest."] = "Нажмите, чтобы открыть задание."
L["No story yet. When one quest leads to the next and the next, the chronicle tells them as one."] = "Историй пока нет. Когда одно задание ведёт к следующему и ещё к одному, летопись расскажет их как одну историю."
