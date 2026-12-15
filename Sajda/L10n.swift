import Foundation

enum L10n {
    static let uz: [String: String] = [
        "tab_home": "Bosh sahifa", "tab_read": "Qur’on", "tab_dhikr": "Zikr", "tab_qibla": "Qibla", "tab_settings": "Sozlamalar",
        "p0": "Bomdod", "p1": "Quyosh", "p2": "Peshin", "p3": "Asr", "p4": "Shom", "p5": "Xufton",
        "greeting": "Assalomu alaykum",
        "next_prayer": "Keyingi namoz", "remaining": "qoldi",
        "today": "Bugungi namozlar", "prayed_today": "Bugun o‘qilgan", "streak": "Ketma-ket kunlar",
        "source_official": "Rasmiy jadval (O‘zbekiston musulmonlari idorasi)",
        "source_calc": "Hisoblangan vaqtlar (internetsiz)",
        "block_title": "Ilovalarni bloklash haqida",
        "block_body": "iPhone’da boshqa ilovalarni bloklashni Apple faqat maxsus ruxsat bilan beradi. Buning o‘rniga: Sozlamalar → Ekran vaqti → «Tinch vaqt» bo‘limida namoz vaqtlariga jadval qo‘ying.",
        "quran": "Qur’on", "hadith": "Hadis", "search": "Qidirish", "translation": "Tarjima", "ayahs": "oyat",
        "meccan": "Makkiy", "medinan": "Madaniy", "font": "Shrift",
        "nawawi": "Imom Navaviy — 40 hadis", "bukhari": "Sahihi Buxoriy", "muslim": "Sahihi Muslim",
        "hadith_note": "Hadislar rus tilida (o‘zbekcha ochiq manba topilmadi).",
        "tasbih": "Tasbeh", "reset": "Nolga", "target": "Maqsad", "today_total": "Bugun jami", "duas": "Qur’oniy duolar",
        "tap_hint": "Sanash uchun doirani bosing",
        "qibla_title": "Qibla yo‘nalishi", "qibla_hint": "Telefonni tekis ushlang. Oltin strelka Ka’ba tomonni ko‘rsatadi.",
        "qibla_from_north": "Shimoldan", "qibla_facing": "Qibla tomonga qaradingiz",
        "no_compass": "Kompas topilmadi",
        "lang": "Til", "city": "Shahar", "use_gps": "Mening joylashuvim (GPS)", "gps_city": "GPS bo‘yicha",
        "online": "Rasmiy vaqtlar (internetdan)", "online_sub": "namoz-vaqti.uz jadvali, oflayn saqlanadi",
        "sync_now": "Hozir yangilash", "syncing": "Yuklanmoqda…", "synced_at": "Oxirgi yangilanish", "never": "Hali yuklanmagan",
        "sync_ok": "Vaqtlar yangilandi", "sync_fail": "Yangilab bo‘lmadi. Internetni tekshiring.",
        "notify": "Eslatmalar", "notify_adhan": "Namoz vaqti kirganda xabar", "remind_before": "Oldindan eslatish",
        "off": "O‘chiq", "min": "daq", "notify_denied": "Bildirishnomalarga ruxsat berilmagan. iPhone Sozlamalaridan yoqing.",
        "calc": "Hisoblash", "hanafi": "Asr — Hanafiy mazhabi",
        "about": "Ilova haqida", "about_body": "Sajda — bepul, reklamasiz. Barcha imkoniyatlar ochiq.",
        "time_of": "%@ vaqti kirdi", "notify_body": "Namozga shoshiling", "remind_body": "%@ namoziga %d daqiqa qoldi",
        "mark": "O‘qidim", "done": "Tayyor", "close": "Yopish",
    ]

    static let ru: [String: String] = [
        "tab_home": "Главная", "tab_read": "Коран", "tab_dhikr": "Зикр", "tab_qibla": "Кибла", "tab_settings": "Настройки",
        "p0": "Фаджр", "p1": "Восход", "p2": "Зухр", "p3": "Аср", "p4": "Магриб", "p5": "Иша",
        "greeting": "Ассаляму алейкум",
        "next_prayer": "Следующий намаз", "remaining": "осталось",
        "today": "Намазы сегодня", "prayed_today": "Совершено сегодня", "streak": "Дней подряд",
        "source_official": "Официальное расписание (Управление мусульман Узбекистана)",
        "source_calc": "Рассчитанное время (без интернета)",
        "block_title": "О блокировке приложений",
        "block_body": "На iPhone Apple разрешает блокировать другие приложения только со специальным разрешением. Вместо этого: Настройки → Экранное время → «В покое» — задайте расписание на время намаза.",
        "quran": "Коран", "hadith": "Хадисы", "search": "Поиск", "translation": "Перевод", "ayahs": "аятов",
        "meccan": "Мекканская", "medinan": "Мединская", "font": "Шрифт",
        "nawawi": "Ан-Навави — 40 хадисов", "bukhari": "Сахих аль-Бухари", "muslim": "Сахих Муслим",
        "hadith_note": "Хадисы на русском языке.",
        "tasbih": "Тасбих", "reset": "Сброс", "target": "Цель", "today_total": "Всего сегодня", "duas": "Дуа из Корана",
        "tap_hint": "Нажимайте на круг для счёта",
        "qibla_title": "Направление киблы", "qibla_hint": "Держите телефон горизонтально. Золотая стрелка указывает на Каабу.",
        "qibla_from_north": "От севера", "qibla_facing": "Вы смотрите на киблу",
        "no_compass": "Компас недоступен",
        "lang": "Язык", "city": "Город", "use_gps": "Моё местоположение (GPS)", "gps_city": "По GPS",
        "online": "Официальное время (из интернета)", "online_sub": "таблица namoz-vaqti.uz, хранится офлайн",
        "sync_now": "Обновить сейчас", "syncing": "Загрузка…", "synced_at": "Последнее обновление", "never": "Ещё не загружено",
        "sync_ok": "Время обновлено", "sync_fail": "Не удалось обновить. Проверьте интернет.",
        "notify": "Уведомления", "notify_adhan": "Уведомлять о времени намаза", "remind_before": "Напоминать заранее",
        "off": "Выкл", "min": "мин", "notify_denied": "Уведомления запрещены. Включите их в настройках iPhone.",
        "calc": "Расчёт", "hanafi": "Аср — ханафитский мазхаб",
        "about": "О приложении", "about_body": "Sajda — бесплатно, без рекламы. Все функции открыты.",
        "time_of": "Наступило время: %@", "notify_body": "Поспешите к намазу", "remind_body": "До намаза %@ осталось %d мин",
        "mark": "Совершил", "done": "Готово", "close": "Закрыть",
    ]

    static let months: [String: [String]] = [
        "uz": ["yanvar", "fevral", "mart", "aprel", "may", "iyun", "iyul", "avgust", "sentabr", "oktabr", "noyabr", "dekabr"],
        "ru": ["января", "февраля", "марта", "апреля", "мая", "июня", "июля", "августа", "сентября", "октября", "ноября", "декабря"],
    ]
    static let weekdays: [String: [String]] = [
        "uz": ["Yakshanba", "Dushanba", "Seshanba", "Chorshanba", "Payshanba", "Juma", "Shanba"],
        "ru": ["Воскресенье", "Понедельник", "Вторник", "Среда", "Четверг", "Пятница", "Суббота"],
    ]
    static let hijri: [String: [String]] = [
        "uz": ["Muharram", "Safar", "Rabiul avval", "Rabiul oxir", "Jumodul avval", "Jumodul oxir", "Rajab", "Sha’bon", "Ramazon", "Shavvol", "Zulqa’da", "Zulhijja"],
        "ru": ["Мухаррам", "Сафар", "Раби аль-авваль", "Раби ас-сани", "Джумада аль-уля", "Джумада ас-сания", "Раджаб", "Шаабан", "Рамадан", "Шавваль", "Зуль-када", "Зуль-хиджа"],
    ]
    static let cities: [String: [String]] = [
        "uz": ["Toshkent", "Andijon", "Buxoro", "Farg‘ona", "Guliston", "Jizzax", "Namangan", "Navoiy", "Nukus", "Qarshi", "Qo‘qon", "Samarqand", "Termiz", "Urganch", "Xiva", "Nurafshon", "Marg‘ilon", "Shahrisabz"],
        "ru": ["Ташкент", "Андижан", "Бухара", "Фергана", "Гулистан", "Джизак", "Наманган", "Навои", "Нукус", "Карши", "Коканд", "Самарканд", "Термез", "Ургенч", "Хива", "Нурафшан", "Маргилан", "Шахрисабз"],
    ]
    static let dhikr: [(arabic: String, uz: String, ru: String)] = [
        ("سُبْحَانَ ٱللَّٰهِ", "Subhanalloh", "Субханаллах"),
        ("ٱلْحَمْدُ لِلَّٰهِ", "Alhamdulillah", "Альхамдулиллях"),
        ("ٱللَّٰهُ أَكْبَرُ", "Allohu akbar", "Аллаху акбар"),
        ("لَا إِلَٰهَ إِلَّا ٱللَّٰهُ", "La ilaha illalloh", "Ля иляха илляллах"),
        ("أَسْتَغْفِرُ ٱللَّٰهَ", "Astag‘firulloh", "Астагфируллах"),
        ("ٱللَّٰهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ", "Allohumma solli ’alaa Muhammad", "Аллахумма салли аля Мухаммад"),
    ]
}
