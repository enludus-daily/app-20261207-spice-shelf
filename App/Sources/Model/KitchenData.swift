// このファイルは scripts/kitchen/gen_swift.py が作る。手で直さない（dishes.py・seasonings.py を直して作り直す）。

enum KitchenData {
    static let seasonings: [Seasoning] = [
        Seasoning(id: "salt", family: .salty, ja: "塩", en: "Salt", shortJa: "塩", shortEn: "Salt", color: 0xF3F1EA, kind: .tin),
        Seasoning(id: "soy", family: .salty, ja: "しょうゆ", en: "Soy sauce", shortJa: "しょうゆ", shortEn: "Soy", color: 0x3A2116, kind: .bottle),
        Seasoning(id: "miso", family: .salty, ja: "味噌", en: "Miso", shortJa: "味噌", shortEn: "Miso", color: 0xB98A4E, kind: .jar),
        Seasoning(id: "doenjang", family: .salty, ja: "テンジャン", en: "Doenjang", shortJa: "テンジャン", shortEn: "Doenjang", color: 0x7A5530, kind: .jar),
        Seasoning(id: "fishsauce", family: .salty, ja: "ナンプラー", en: "Fish sauce", shortJa: "ナンプラー", shortEn: "Fish s.", color: 0xB5651D, kind: .bottle),
        Seasoning(id: "anchovy", family: .salty, ja: "アンチョビ", en: "Anchovy", shortJa: "アンチョビ", shortEn: "Anchovy", color: 0x8C5A4A, kind: .tin),
        Seasoning(id: "olive", family: .salty, ja: "オリーブ", en: "Olives", shortJa: "オリーブ", shortEn: "Olives", color: 0x5B6B2E, kind: .jar),
        Seasoning(id: "sugar", family: .sweet, ja: "砂糖", en: "Sugar", shortJa: "砂糖", shortEn: "Sugar", color: 0xFBF7F0, kind: .jar),
        Seasoning(id: "mirin", family: .sweet, ja: "みりん", en: "Mirin", shortJa: "みりん", shortEn: "Mirin", color: 0xE8C77E, kind: .bottle),
        Seasoning(id: "honey", family: .sweet, ja: "はちみつ", en: "Honey", shortJa: "はちみつ", shortEn: "Honey", color: 0xE9A626, kind: .jar),
        Seasoning(id: "palmsugar", family: .sweet, ja: "パームシュガー", en: "Palm sugar", shortJa: "ヤシ糖", shortEn: "Palm sug.", color: 0xA8743D, kind: .bag),
        Seasoning(id: "sweetbean", family: .sweet, ja: "甜麺醤", en: "Sweet bean sauce", shortJa: "甜麺醤", shortEn: "Sw. bean", color: 0x4A2A1E, kind: .jar),
        Seasoning(id: "ketchup", family: .sweet, ja: "ケチャップ", en: "Ketchup", shortJa: "ケチャップ", shortEn: "Ketchup", color: 0xC7261C, kind: .bottle),
        Seasoning(id: "coconut", family: .sweet, ja: "ココナッツミルク", en: "Coconut milk", shortJa: "ココナツ", shortEn: "Coconut", color: 0xF7F2E6, kind: .tin),
        Seasoning(id: "ricevinegar", family: .sour, ja: "米酢", en: "Rice vinegar", shortJa: "米酢", shortEn: "Rice vin.", color: 0xF1E7C8, kind: .bottle),
        Seasoning(id: "lemon", family: .sour, ja: "レモン", en: "Lemon", shortJa: "レモン", shortEn: "Lemon", color: 0xF2D33B, kind: .fresh),
        Seasoning(id: "lime", family: .sour, ja: "ライム", en: "Lime", shortJa: "ライム", shortEn: "Lime", color: 0x7DB240, kind: .fresh),
        Seasoning(id: "tamarind", family: .sour, ja: "タマリンド", en: "Tamarind", shortJa: "タマリンド", shortEn: "Tamarind", color: 0x6B3B22, kind: .bag),
        Seasoning(id: "tomato", family: .sour, ja: "トマト", en: "Tomato", shortJa: "トマト", shortEn: "Tomato", color: 0xD9402B, kind: .tin),
        Seasoning(id: "winevinegar", family: .sour, ja: "ワインビネガー", en: "Wine vinegar", shortJa: "ワイン酢", shortEn: "Wine vin.", color: 0x8E2C3C, kind: .bottle),
        Seasoning(id: "yogurt", family: .sour, ja: "ヨーグルト", en: "Yogurt", shortJa: "ヨーグルト", shortEn: "Yogurt", color: 0xFAF6EE, kind: .jar),
        Seasoning(id: "chili", family: .hot, ja: "唐辛子", en: "Chili", shortJa: "唐辛子", shortEn: "Chili", color: 0xD3301E, kind: .jar),
        Seasoning(id: "doubanjiang", family: .hot, ja: "豆板醤", en: "Chili bean paste", shortJa: "豆板醤", shortEn: "Chili bean", color: 0xA8321F, kind: .jar),
        Seasoning(id: "gochujang", family: .hot, ja: "コチュジャン", en: "Gochujang", shortJa: "コチュジャン", shortEn: "Gochujang", color: 0xB0281F, kind: .jar),
        Seasoning(id: "pepper", family: .hot, ja: "黒こしょう", en: "Black pepper", shortJa: "こしょう", shortEn: "Pepper", color: 0x3B3330, kind: .tin),
        Seasoning(id: "sichuan", family: .hot, ja: "花椒", en: "Sichuan pepper", shortJa: "花椒", shortEn: "Sichuan", color: 0x8E3B2A, kind: .bag),
        Seasoning(id: "wasabi", family: .hot, ja: "わさび", en: "Wasabi", shortJa: "わさび", shortEn: "Wasabi", color: 0x9CC36A, kind: .fresh),
        Seasoning(id: "chipotle", family: .hot, ja: "チポトレ", en: "Chipotle", shortJa: "チポトレ", shortEn: "Chipotle", color: 0x6E2A1C, kind: .tin),
        Seasoning(id: "garlic", family: .aroma, ja: "にんにく", en: "Garlic", shortJa: "にんにく", shortEn: "Garlic", color: 0xF2EBDD, kind: .fresh),
        Seasoning(id: "ginger", family: .aroma, ja: "しょうが", en: "Ginger", shortJa: "しょうが", shortEn: "Ginger", color: 0xE2B866, kind: .fresh),
        Seasoning(id: "scallion", family: .aroma, ja: "ねぎ", en: "Scallion", shortJa: "ねぎ", shortEn: "Scallion", color: 0x7FB45A, kind: .fresh),
        Seasoning(id: "cilantro", family: .aroma, ja: "パクチー", en: "Cilantro", shortJa: "パクチー", shortEn: "Cilantro", color: 0x4F9A3E, kind: .fresh),
        Seasoning(id: "basil", family: .aroma, ja: "バジル", en: "Basil", shortJa: "バジル", shortEn: "Basil", color: 0x3F8A3A, kind: .fresh),
        Seasoning(id: "lemongrass", family: .aroma, ja: "レモングラス", en: "Lemongrass", shortJa: "レモン草", shortEn: "Lemongr.", color: 0xB9CF6E, kind: .fresh),
        Seasoning(id: "mint", family: .aroma, ja: "ミント", en: "Mint", shortJa: "ミント", shortEn: "Mint", color: 0x5DBE8A, kind: .fresh),
        Seasoning(id: "cumin", family: .spice, ja: "クミン", en: "Cumin", shortJa: "クミン", shortEn: "Cumin", color: 0x9A6B32, kind: .jar),
        Seasoning(id: "coriander", family: .spice, ja: "コリアンダー", en: "Coriander seed", shortJa: "コリアンダー", shortEn: "Coriander", color: 0xB79A5B, kind: .jar),
        Seasoning(id: "cinnamon", family: .spice, ja: "シナモン", en: "Cinnamon", shortJa: "シナモン", shortEn: "Cinnamon", color: 0x8B4A22, kind: .jar),
        Seasoning(id: "turmeric", family: .spice, ja: "ターメリック", en: "Turmeric", shortJa: "ターメリック", shortEn: "Turmeric", color: 0xE3A21A, kind: .jar),
        Seasoning(id: "staranise", family: .spice, ja: "八角", en: "Star anise", shortJa: "八角", shortEn: "Star anise", color: 0x5A2E1C, kind: .jar),
        Seasoning(id: "paprika", family: .spice, ja: "パプリカ", en: "Paprika", shortJa: "パプリカ", shortEn: "Paprika", color: 0xC8412A, kind: .tin),
        Seasoning(id: "oregano", family: .spice, ja: "オレガノ", en: "Oregano", shortJa: "オレガノ", shortEn: "Oregano", color: 0x6F7D3A, kind: .jar),
        Seasoning(id: "katsuobushi", family: .umami, ja: "かつお節", en: "Bonito flakes", shortJa: "かつお節", shortEn: "Bonito", color: 0xD7A57A, kind: .bag),
        Seasoning(id: "kombu", family: .umami, ja: "昆布", en: "Kombu", shortJa: "昆布", shortEn: "Kombu", color: 0x2F3A2A, kind: .bag),
        Seasoning(id: "oyster", family: .umami, ja: "オイスターソース", en: "Oyster sauce", shortJa: "オイスター", shortEn: "Oyster", color: 0x3E2A20, kind: .bottle),
        Seasoning(id: "chickenstock", family: .umami, ja: "鶏がら", en: "Chicken stock", shortJa: "鶏がら", shortEn: "Stock", color: 0xE9CF8E, kind: .tin),
        Seasoning(id: "parmesan", family: .umami, ja: "パルメザン", en: "Parmesan", shortJa: "パルメザン", shortEn: "Parmesan", color: 0xF1DC9A, kind: .jar),
        Seasoning(id: "butter", family: .umami, ja: "バター", en: "Butter", shortJa: "バター", shortEn: "Butter", color: 0xF6E08A, kind: .fresh),
        Seasoning(id: "sesameoil", family: .umami, ja: "ごま油", en: "Sesame oil", shortJa: "ごま油", shortEn: "Sesame oil", color: 0xC08A2E, kind: .bottle),
    ]

    static let dishes: [Dish] = [
        Dish(id: "nikujaga", region: .japan, ja: "肉じゃが", en: "Nikujaga", answer: ["katsuobushi", "soy", "mirin", "sugar", "sesameoil"], look: DishLook(vessel: .bowl, food: 0xD9A65B, sauce: 0x9C6A3A, garnish: 0x7FB45A, topping: .cubes), blurbJa: "だしで煮て、しょうゆ・みりん・砂糖の甘辛に。最初にごま油で炒めると香ばしい。", blurbEn: "Simmered in dashi, then sweet-salty with soy, mirin and sugar. A splash of sesame oil at the start adds depth.", hard: false),
        Dish(id: "teriyaki", region: .japan, ja: "鶏の照り焼き", en: "Chicken Teriyaki", answer: ["soy", "mirin", "sugar", "ginger", "garlic"], look: DishLook(vessel: .plate, food: 0xB86B2E, sauce: 0x5A2E14, garnish: 0x7FB45A, topping: .slices), blurbJa: "しょうゆ・みりん・砂糖を煮つめて照りを出す。しょうがとにんにくは少しだけ。", blurbEn: "Soy, mirin and sugar reduced to a glossy glaze, with a little ginger and garlic.", hard: false),
        Dish(id: "misosoup", region: .japan, ja: "味噌汁", en: "Miso Soup", answer: ["miso", "katsuobushi", "kombu", "scallion", "soy"], look: DishLook(vessel: .cup, food: 0xC99A5E, sauce: 0xE2C08A, garnish: 0x7FB45A, topping: .cubes), blurbJa: "かつお節と昆布のだしに味噌を溶く。しょうゆはほんの数滴で香りづけ。", blurbEn: "Miso dissolved in bonito-and-kombu dashi. A few drops of soy for aroma.", hard: false),
        Dish(id: "sushi", region: .japan, ja: "にぎり寿司", en: "Nigiri Sushi", answer: ["ricevinegar", "sugar", "salt", "kombu", "wasabi"], look: DishLook(vessel: .plate, food: 0xFAF6EE, sauce: 0xE8735A, garnish: 0x9CC36A, topping: .slices), blurbJa: "すし飯は米酢・砂糖・塩。炊くときに昆布を入れ、ネタの下にわさび。", blurbEn: "Sushi rice is rice vinegar, sugar and salt, cooked with kombu. Wasabi hides under the fish.", hard: false),
        Dish(id: "zarusoba", region: .japan, ja: "ざるそば", en: "Zaru Soba", answer: ["katsuobushi", "soy", "mirin", "scallion", "wasabi"], look: DishLook(vessel: .plate, food: 0x8E7A5E, sauce: 0x3A2116, garnish: 0x7FB45A, topping: .noodles), blurbJa: "つゆはかつおだし・しょうゆ・みりん。薬味のねぎとわさびでさっぱり。", blurbEn: "The dip is bonito dashi, soy and mirin. Scallion and wasabi on the side keep it bright.", hard: false),
        Dish(id: "shogayaki", region: .japan, ja: "豚のしょうが焼き", en: "Ginger Pork", answer: ["soy", "mirin", "ginger", "sugar", "garlic"], look: DishLook(vessel: .plate, food: 0xC88A4E, sauce: 0x7A4A26, garnish: 0x8DBB5E, topping: .slices), blurbJa: "主役はすりおろしたしょうが。しょうゆとみりんで、ごはんが進む味に。", blurbEn: "Grated ginger is the star; soy and mirin make it a rice-loving glaze.", hard: false),
        Dish(id: "sabamiso", region: .japan, ja: "さばの味噌煮", en: "Mackerel in Miso", answer: ["miso", "sugar", "mirin", "ginger", "soy"], look: DishLook(vessel: .plate, food: 0x8C7A66, sauce: 0xB98A4E, garnish: 0xE2B866, topping: .slices), blurbJa: "味噌と砂糖で甘く煮て、しょうがで青魚のくせを消す。", blurbEn: "Braised sweet with miso and sugar; ginger tames the fish.", hard: false),
        Dish(id: "oyakodon", region: .japan, ja: "親子丼", en: "Oyakodon", answer: ["katsuobushi", "mirin", "soy", "sugar", "scallion"], look: DishLook(vessel: .bowl, food: 0xF2C94C, sauce: 0xC99A5E, garnish: 0x7FB45A, topping: .rice), blurbJa: "鶏と卵をだし・みりん・しょうゆで煮てごはんにのせる。親子丼はみりん多め。", blurbEn: "Chicken and egg simmered in dashi, mirin and soy over rice. Mirin leads here.", hard: false),
        Dish(id: "mapo", region: .china, ja: "麻婆豆腐", en: "Mapo Tofu", answer: ["doubanjiang", "sweetbean", "garlic", "sesameoil", "sichuan"], look: DishLook(vessel: .pot, food: 0xC8442B, sauce: 0xF4E3C3, garnish: 0x5C9A3A, topping: .cubes), blurbJa: "四川の家庭料理。豆板醤の辛さと甜麺醤のこく、仕上げの花椒でしびれる。", blurbEn: "A Sichuan home dish: chili bean heat, sweet bean depth, and a numbing finish of Sichuan pepper.", hard: false),
        Dish(id: "subuta", region: .china, ja: "酢豚", en: "Sweet & Sour Pork", answer: ["ketchup", "ricevinegar", "sugar", "soy", "ginger"], look: DishLook(vessel: .plate, food: 0xD4572E, sauce: 0xE0803A, garnish: 0x7DB240, topping: .cubes), blurbJa: "甘酢あんはケチャップ・米酢・砂糖。日本の中華ではケチャップが主役。", blurbEn: "The glaze is ketchup, vinegar and sugar — ketchup leads in this Japanese-Chinese classic.", hard: false),
        Dish(id: "huiguorou", region: .china, ja: "回鍋肉", en: "Twice-Cooked Pork", answer: ["sweetbean", "doubanjiang", "soy", "garlic", "sugar"], look: DishLook(vessel: .skillet, food: 0xB6563A, sauce: 0x6E2A1C, garnish: 0x7FB45A, topping: .slices), blurbJa: "ゆでた豚をもう一度炒めるので「回鍋」。甜麺醤の甘みが先に来る。", blurbEn: "Boiled pork returned to the wok — sweet bean sauce first, then chili bean.", hard: false),
        Dish(id: "qingjiao", region: .china, ja: "青椒肉絲", en: "Pepper Steak Strips", answer: ["oyster", "soy", "sugar", "garlic", "sesameoil"], look: DishLook(vessel: .plate, food: 0x6E9C4B, sauce: 0x4A2A1E, garnish: 0xC88A4E, topping: .slices), blurbJa: "細切りの牛とピーマンをオイスターソースでまとめる。", blurbEn: "Thin beef and green pepper bound with oyster sauce.", hard: false),
        Dish(id: "ebichili", region: .china, ja: "エビチリ", en: "Chili Shrimp", answer: ["ketchup", "chickenstock", "doubanjiang", "garlic", "ginger"], look: DishLook(vessel: .plate, food: 0xE06B4A, sauce: 0xD9402B, garnish: 0x7FB45A, topping: .dots), blurbJa: "ケチャップと鶏がらのソースに豆板醤。日本の町中華の定番。", blurbEn: "Ketchup and stock with chili bean paste — a Japanese-Chinese favorite.", hard: false),
        Dish(id: "dandan", region: .china, ja: "担々麺", en: "Dan Dan Noodles", answer: ["chickenstock", "sesameoil", "soy", "chili", "sichuan"], look: DishLook(vessel: .bowl, food: 0xD98A4E, sauce: 0xC8442B, garnish: 0x5C9A3A, topping: .noodles), blurbJa: "ごまのこくと辣油の辛さ。花椒のしびれで後を引く。", blurbEn: "Nutty sesame, chili oil heat, and a lingering Sichuan tingle.", hard: false),
        Dish(id: "charsiu", region: .china, ja: "叉焼", en: "Char Siu", answer: ["honey", "soy", "sweetbean", "garlic", "staranise"], look: DishLook(vessel: .plate, food: 0xB8402E, sauce: 0x7A1E14, garnish: 0x7FB45A, topping: .slices), blurbJa: "はちみつで照りを出す広東の焼き豚。八角がふわっと香る。", blurbEn: "Cantonese roast pork glazed with honey, with a whiff of star anise.", hard: false),
        Dish(id: "hongshao", region: .china, ja: "紅焼肉", en: "Red-Braised Pork", answer: ["soy", "sugar", "ginger", "staranise", "cinnamon"], look: DishLook(vessel: .pot, food: 0x7A2E1C, sauce: 0x4A1A10, garnish: 0x7FB45A, topping: .cubes), blurbJa: "砂糖を焦がして色をつけ、しょうゆと八角・シナモンでとろとろに煮る。", blurbEn: "Caramelized sugar and soy, slow-braised with star anise and cinnamon.", hard: false),
        Dish(id: "bibimbap", region: .korea, ja: "ビビンバ", en: "Bibimbap", answer: ["gochujang", "sesameoil", "soy", "garlic", "sugar"], look: DishLook(vessel: .bowl, food: 0xE07A3A, sauce: 0xB0281F, garnish: 0x4F9A3E, topping: .rice), blurbJa: "ナムルとごはんをコチュジャンとごま油で混ぜる。", blurbEn: "Rice and vegetables mixed with gochujang and sesame oil.", hard: false),
        Dish(id: "bulgogi", region: .korea, ja: "プルコギ", en: "Bulgogi", answer: ["soy", "sugar", "sesameoil", "garlic", "scallion"], look: DishLook(vessel: .skillet, food: 0x8E4A2A, sauce: 0x4A2A1E, garnish: 0x7FB45A, topping: .slices), blurbJa: "しょうゆと砂糖の甘いたれに漬けた牛肉。辛くない韓国料理の代表。", blurbEn: "Beef in a sweet soy marinade — Korea's famous non-spicy dish.", hard: false),
        Dish(id: "doenjangjjigae", region: .korea, ja: "テンジャンチゲ", en: "Doenjang Stew", answer: ["doenjang", "anchovy", "garlic", "chili", "scallion"], look: DishLook(vessel: .pot, food: 0x9A7040, sauce: 0x7A5530, garnish: 0x7FB45A, topping: .cubes), blurbJa: "煮干しのだしにテンジャン。日本の味噌汁よりずっと濃い。", blurbEn: "Doenjang in dried-anchovy broth — far bolder than miso soup.", hard: false),
        Dish(id: "tteokbokki", region: .korea, ja: "トッポッキ", en: "Tteokbokki", answer: ["gochujang", "sugar", "chili", "soy", "scallion"], look: DishLook(vessel: .skillet, food: 0xD8442E, sauce: 0xB0281F, garnish: 0x7FB45A, topping: .wedge), blurbJa: "もちをコチュジャンと砂糖で甘辛く煮る屋台の味。", blurbEn: "Rice cakes simmered sweet and spicy in gochujang — street food classic.", hard: false),
        Dish(id: "japchae", region: .korea, ja: "チャプチェ", en: "Japchae", answer: ["soy", "sugar", "sesameoil", "garlic", "pepper"], look: DishLook(vessel: .plate, food: 0xA07A52, sauce: 0x4A2A1E, garnish: 0xE07A3A, topping: .noodles), blurbJa: "春雨と野菜をしょうゆ・砂糖・ごま油で。仕上げに黒こしょう。", blurbEn: "Glass noodles with soy, sugar and sesame oil, finished with pepper.", hard: false),
        Dish(id: "yangnyeom", region: .korea, ja: "ヤンニョムチキン", en: "Yangnyeom Chicken", answer: ["gochujang", "honey", "ketchup", "garlic", "soy"], look: DishLook(vessel: .plate, food: 0xC8442B, sauce: 0x8E1E14, garnish: 0xF2EBDD, topping: .dots), blurbJa: "揚げた鶏にコチュジャン・はちみつ・ケチャップのたれ。", blurbEn: "Fried chicken tossed in gochujang, honey and ketchup.", hard: false),
        Dish(id: "kimchijjigae", region: .korea, ja: "キムチチゲ", en: "Kimchi Stew", answer: ["chili", "garlic", "gochujang", "soy", "sesameoil"], look: DishLook(vessel: .pot, food: 0xD04A2E, sauce: 0xB0281F, garnish: 0x7FB45A, topping: .cubes), blurbJa: "酸っぱくなったキムチを唐辛子とにんにくで煮る。古漬けほどおいしい。", blurbEn: "Sour kimchi stewed with chili and garlic — older kimchi is better.", hard: false),
        Dish(id: "greencurry", region: .thai, ja: "グリーンカレー", en: "Green Curry", answer: ["coconut", "fishsauce", "lemongrass", "palmsugar", "basil"], look: DishLook(vessel: .bowl, food: 0xB6C98A, sauce: 0x8FB060, garnish: 0x3F8A3A, topping: .leaves), blurbJa: "ココナッツミルクに青唐辛子のペースト。ナンプラーとヤシ糖で整える。", blurbEn: "Coconut milk and green chili paste, balanced with fish sauce and palm sugar.", hard: false),
        Dish(id: "tomyum", region: .thai, ja: "トムヤムクン", en: "Tom Yum Goong", answer: ["lime", "fishsauce", "lemongrass", "chili", "cilantro"], look: DishLook(vessel: .bowl, food: 0xE8823A, sauce: 0xD9603A, garnish: 0x4F9A3E, topping: .dots), blurbJa: "酸っぱい・辛い・香るのスープ。ライムが一番多い。", blurbEn: "Sour, spicy, fragrant soup — lime leads.", hard: false),
        Dish(id: "padthai", region: .thai, ja: "パッタイ", en: "Pad Thai", answer: ["tamarind", "fishsauce", "palmsugar", "garlic", "chili"], look: DishLook(vessel: .plate, food: 0xD9A65B, sauce: 0xA8743D, garnish: 0x7DB240, topping: .noodles), blurbJa: "米の麺をタマリンドの酸味とヤシ糖の甘みで炒める。", blurbEn: "Rice noodles fried with tangy tamarind and palm sugar.", hard: false),
        Dish(id: "gapao", region: .thai, ja: "ガパオ", en: "Holy Basil Stir-Fry", answer: ["oyster", "fishsauce", "garlic", "chili", "basil"], look: DishLook(vessel: .plate, food: 0x8E5A3A, sauce: 0x4A2A1E, garnish: 0x3F8A3A, topping: .rice), blurbJa: "ひき肉をバジルと唐辛子で炒め、目玉焼きをのせる。", blurbEn: "Minced meat stir-fried with basil and chili, topped with a fried egg.", hard: false),
        Dish(id: "somtam", region: .thai, ja: "ソムタム", en: "Green Papaya Salad", answer: ["lime", "fishsauce", "palmsugar", "chili", "garlic"], look: DishLook(vessel: .plate, food: 0xC9D98A, sauce: 0xE8C77E, garnish: 0xD3301E, topping: .slices), blurbJa: "青いパパイヤを臼でたたく。ライム・ナンプラー・ヤシ糖が三本柱。", blurbEn: "Pounded green papaya with lime, fish sauce and palm sugar.", hard: false),
        Dish(id: "massaman", region: .thai, ja: "マッサマンカレー", en: "Massaman Curry", answer: ["coconut", "palmsugar", "tamarind", "fishsauce", "cinnamon"], look: DishLook(vessel: .pot, food: 0xC88A4E, sauce: 0xA8743D, garnish: 0xF2EBDD, topping: .cubes), blurbJa: "ペルシャから来た香辛料を使う、甘めのカレー。シナモンが鍵。", blurbEn: "A sweet curry with Persian roots — cinnamon is the key.", hard: false),
        Dish(id: "larb", region: .thai, ja: "ラープ", en: "Larb", answer: ["lime", "fishsauce", "mint", "chili", "scallion"], look: DishLook(vessel: .plate, food: 0xB88A5E, sauce: 0x8E6A40, garnish: 0x5DBE8A, topping: .leaves), blurbJa: "ひき肉をライムとナンプラーであえ、ミントをたっぷり。", blurbEn: "Minced meat dressed with lime and fish sauce, lots of mint.", hard: false),
        Dish(id: "pho", region: .vietnam, ja: "フォー", en: "Pho", answer: ["chickenstock", "fishsauce", "ginger", "staranise", "cinnamon"], look: DishLook(vessel: .bowl, food: 0xF1E2B8, sauce: 0xE9CF8E, garnish: 0x4F9A3E, topping: .noodles), blurbJa: "澄んだスープに八角とシナモンがそっと香る米の麺。", blurbEn: "Rice noodles in clear broth, gently scented with star anise and cinnamon.", hard: false),
        Dish(id: "goicuon", region: .vietnam, ja: "生春巻き", en: "Fresh Spring Rolls", answer: ["fishsauce", "lime", "sugar", "garlic", "chili"], look: DishLook(vessel: .plate, food: 0xF4EEE0, sauce: 0xE8823A, garnish: 0x5DBE8A, topping: .slices), blurbJa: "つけだれはナンプラー・ライム・砂糖。にんにくと唐辛子を浮かべる。", blurbEn: "The dip: fish sauce, lime and sugar with floating garlic and chili.", hard: false),
        Dish(id: "banhmi", region: .vietnam, ja: "バインミー", en: "Banh Mi", answer: ["ricevinegar", "sugar", "fishsauce", "cilantro", "chili"], look: DishLook(vessel: .flat, food: 0xE0B070, sauce: 0xC88A4E, garnish: 0x4F9A3E, topping: .slices), blurbJa: "米酢と砂糖の大根とにんじんの甘酢漬けがはさまる。", blurbEn: "Pickled daikon and carrot in vinegar and sugar fill the baguette.", hard: false),
        Dish(id: "cakho", region: .vietnam, ja: "魚のキャラメル煮", en: "Caramel Fish", answer: ["fishsauce", "sugar", "pepper", "garlic", "scallion"], look: DishLook(vessel: .pot, food: 0x8E4A22, sauce: 0x5A2E14, garnish: 0x7FB45A, topping: .slices), blurbJa: "砂糖を焦がしてナンプラーで煮る。黒こしょうをきかせる土鍋の料理。", blurbEn: "Caramelized sugar and fish sauce in a clay pot, with lots of black pepper.", hard: false),
        Dish(id: "nasigoreng", region: .sea, ja: "ナシゴレン", en: "Nasi Goreng", answer: ["soy", "palmsugar", "garlic", "chili", "scallion"], look: DishLook(vessel: .plate, food: 0xB8743A, sauce: 0x8E4A22, garnish: 0xF2C94C, topping: .rice), blurbJa: "甘いしょうゆ（ケチャップマニス）で炒めるインドネシアの焼き飯。", blurbEn: "Indonesian fried rice with sweet soy sauce.", hard: false),
        Dish(id: "satay", region: .sea, ja: "サテ", en: "Satay", answer: ["turmeric", "coriander", "palmsugar", "soy", "lemongrass"], look: DishLook(vessel: .plate, food: 0xC8862E, sauce: 0xA8743D, garnish: 0x7FB45A, topping: .skewer), blurbJa: "ターメリックとコリアンダーで黄色く漬けた串焼き。", blurbEn: "Skewers marinated yellow with turmeric and coriander.", hard: false),
        Dish(id: "adobo", region: .sea, ja: "アドボ", en: "Adobo", answer: ["ricevinegar", "soy", "garlic", "pepper", "sugar"], look: DishLook(vessel: .pot, food: 0x7A4A26, sauce: 0x4A2A1E, garnish: 0xF2EBDD, topping: .cubes), blurbJa: "フィリピンの煮込み。酢としょうゆで煮るので日持ちする。", blurbEn: "The Philippine braise — vinegar and soy keep it for days.", hard: false),
        Dish(id: "laksa", region: .sea, ja: "ラクサ", en: "Laksa", answer: ["coconut", "chili", "lemongrass", "turmeric", "fishsauce"], look: DishLook(vessel: .bowl, food: 0xE8A04A, sauce: 0xD9603A, garnish: 0x4F9A3E, topping: .noodles), blurbJa: "ココナッツと唐辛子のスープ麺。マレーシアとシンガポールの朝ごはん。", blurbEn: "Coconut-chili noodle soup, a breakfast in Malaysia and Singapore.", hard: false),
        Dish(id: "rendang", region: .sea, ja: "ルンダン", en: "Rendang", answer: ["coconut", "chili", "ginger", "lemongrass", "turmeric"], look: DishLook(vessel: .pot, food: 0x6E3A1E, sauce: 0x4A2A1E, garnish: 0x7FB45A, topping: .cubes), blurbJa: "ココナッツミルクが無くなるまで何時間も煮つめる牛肉。", blurbEn: "Beef simmered for hours until the coconut milk is gone.", hard: false),
        Dish(id: "butterchicken", region: .india, ja: "バターチキン", en: "Butter Chicken", answer: ["tomato", "yogurt", "butter", "ginger", "paprika"], look: DishLook(vessel: .bowl, food: 0xE0703A, sauce: 0xD9402B, garnish: 0xF6E08A, topping: .swirl), blurbJa: "ヨーグルトに漬けた鶏をトマトとバターのソースで。色はパプリカ。", blurbEn: "Yogurt-marinated chicken in tomato-butter sauce; paprika gives the color.", hard: false),
        Dish(id: "dal", region: .india, ja: "ダール", en: "Dal", answer: ["tomato", "garlic", "ginger", "cumin", "turmeric"], look: DishLook(vessel: .bowl, food: 0xE8B34A, sauce: 0xE3A21A, garnish: 0x4F9A3E, topping: .swirl), blurbJa: "豆をターメリックで煮て、クミンを油で香らせて仕上げる。", blurbEn: "Lentils cooked with turmeric, finished with cumin sizzled in oil.", hard: false),
        Dish(id: "tikka", region: .india, ja: "チキンティッカ", en: "Chicken Tikka", answer: ["yogurt", "lemon", "garlic", "paprika", "cumin"], look: DishLook(vessel: .plate, food: 0xD8603A, sauce: 0xC8412A, garnish: 0xF2D33B, topping: .skewer), blurbJa: "ヨーグルトとレモンに漬けて窯で焼く。", blurbEn: "Marinated in yogurt and lemon, then roasted in a clay oven.", hard: false),
        Dish(id: "biryani", region: .india, ja: "ビリヤニ", en: "Biryani", answer: ["yogurt", "ginger", "mint", "cilantro", "cinnamon"], look: DishLook(vessel: .pot, food: 0xE8C070, sauce: 0xE3A21A, garnish: 0x5DBE8A, topping: .rice), blurbJa: "米と肉を重ねて炊く。ミントとパクチーの香りが層になる。", blurbEn: "Rice and meat layered and steamed; mint and cilantro scent each layer.", hard: false),
        Dish(id: "saag", region: .india, ja: "サグ", en: "Saag", answer: ["butter", "garlic", "ginger", "cumin", "coriander"], look: DishLook(vessel: .bowl, food: 0x4E7A3A, sauce: 0x3F6A2E, garnish: 0xFAF6EE, topping: .cubes), blurbJa: "青菜をバターで煮つめた緑のカレー。チーズを入れるとサグパニール。", blurbEn: "Greens cooked down with butter — add cheese for saag paneer.", hard: false),
        Dish(id: "chana", region: .india, ja: "チャナマサラ", en: "Chana Masala", answer: ["tomato", "ginger", "cumin", "coriander", "chili"], look: DishLook(vessel: .bowl, food: 0xC8742E, sauce: 0xA8521F, garnish: 0x4F9A3E, topping: .dots), blurbJa: "ひよこ豆をトマトと香辛料で。北インドの屋台の定番。", blurbEn: "Chickpeas in spiced tomato — North Indian street staple.", hard: false),
        Dish(id: "raita", region: .india, ja: "ライタ", en: "Raita", answer: ["yogurt", "mint", "cumin", "salt", "cilantro"], look: DishLook(vessel: .cup, food: 0xF7F2E6, sauce: 0xE9F0DA, garnish: 0x5DBE8A, topping: .leaves), blurbJa: "カレーの辛さをしずめるヨーグルトのサラダ。", blurbEn: "A cooling yogurt side to calm the curry.", hard: false),
        Dish(id: "hummus", region: .mideast, ja: "フムス", en: "Hummus", answer: ["lemon", "garlic", "salt", "cumin", "paprika"], look: DishLook(vessel: .plate, food: 0xE8D4A0, sauce: 0xC8A060, garnish: 0xC8412A, topping: .swirl), blurbJa: "ひよこ豆とごまのペースト。上にパプリカをふる。", blurbEn: "Chickpea and sesame purée, dusted with paprika.", hard: false),
        Dish(id: "shakshuka", region: .mideast, ja: "シャクシュカ", en: "Shakshuka", answer: ["tomato", "paprika", "garlic", "cumin", "cilantro"], look: DishLook(vessel: .skillet, food: 0xD9402B, sauce: 0xC8412A, garnish: 0xF2C94C, topping: .dots), blurbJa: "トマトの煮込みに卵を落とす北アフリカの朝ごはん。", blurbEn: "Eggs poached in spiced tomato — a North African breakfast.", hard: false),
        Dish(id: "falafel", region: .mideast, ja: "ファラフェル", en: "Falafel", answer: ["garlic", "cilantro", "cumin", "coriander", "salt"], look: DishLook(vessel: .plate, food: 0x9A7040, sauce: 0x6E4A2A, garnish: 0x4F9A3E, topping: .dots), blurbJa: "つぶした豆に香草と香辛料を混ぜて揚げる。", blurbEn: "Mashed beans with herbs and spices, fried golden.", hard: false),
        Dish(id: "tabbouleh", region: .mideast, ja: "タブレ", en: "Tabbouleh", answer: ["lemon", "mint", "scallion", "salt", "pepper"], look: DishLook(vessel: .plate, food: 0x8DBB5E, sauce: 0xB9CF6E, garnish: 0xD9402B, topping: .leaves), blurbJa: "香草が主役のサラダ。レモンをたっぷり。", blurbEn: "An herb-first salad with plenty of lemon.", hard: false),
        Dish(id: "shawarma", region: .mideast, ja: "シャワルマ", en: "Shawarma", answer: ["yogurt", "lemon", "garlic", "cumin", "cinnamon"], look: DishLook(vessel: .flat, food: 0xC88A4E, sauce: 0xE0C090, garnish: 0x7FB45A, topping: .slices), blurbJa: "回る串で焼いた肉をそいで包む。シナモンがほのかに。", blurbEn: "Meat shaved from a turning spit, with a hint of cinnamon.", hard: false),
        Dish(id: "kofta", region: .mideast, ja: "コフタ", en: "Kofta", answer: ["scallion", "garlic", "cumin", "cinnamon", "mint"], look: DishLook(vessel: .plate, food: 0x8E4A2A, sauce: 0x6E3A1E, garnish: 0x5DBE8A, topping: .skewer), blurbJa: "ひき肉を玉ねぎと香辛料で練った串焼き。", blurbEn: "Minced meat kneaded with onion and spice, grilled on skewers.", hard: false),
        Dish(id: "tagine", region: .mideast, ja: "タジン", en: "Tagine", answer: ["olive", "lemon", "ginger", "turmeric", "cinnamon"], look: DishLook(vessel: .pot, food: 0xD8A040, sauce: 0xB87A2E, garnish: 0x5B6B2E, topping: .wedge), blurbJa: "とんがり帽子の鍋で煮る。塩漬けレモンとオリーブがモロッコの味。", blurbEn: "Cooked under a cone lid; preserved lemon and olives taste of Morocco.", hard: false),
        Dish(id: "margherita", region: .italy, ja: "マルゲリータ", en: "Margherita Pizza", answer: ["tomato", "basil", "oregano", "salt", "garlic"], look: DishLook(vessel: .flat, food: 0xF2D9A0, sauce: 0xD9402B, garnish: 0x3F8A3A, topping: .leaves), blurbJa: "トマト・チーズ・バジルでイタリアの旗の色。", blurbEn: "Tomato, cheese and basil — the colors of the Italian flag.", hard: false),
        Dish(id: "genovese", region: .italy, ja: "ジェノベーゼ", en: "Pesto Pasta", answer: ["basil", "parmesan", "garlic", "salt", "lemon"], look: DishLook(vessel: .plate, food: 0x7FA04A, sauce: 0x5C8A3A, garnish: 0xF1DC9A, topping: .noodles), blurbJa: "バジルとチーズをすりつぶすジェノヴァのソース。", blurbEn: "Genoa's sauce of pounded basil and cheese.", hard: false),
        Dish(id: "puttanesca", region: .italy, ja: "プッタネスカ", en: "Puttanesca", answer: ["tomato", "olive", "anchovy", "garlic", "chili"], look: DishLook(vessel: .plate, food: 0xC8442B, sauce: 0xA8321F, garnish: 0x5B6B2E, topping: .noodles), blurbJa: "棚にあるものですぐ作れるナポリのパスタ。アンチョビとオリーブが決め手。", blurbEn: "Naples' pantry pasta — anchovy and olives make it.", hard: false),
        Dish(id: "bolognese", region: .italy, ja: "ボロネーゼ", en: "Bolognese", answer: ["tomato", "garlic", "parmesan", "oregano", "pepper"], look: DishLook(vessel: .plate, food: 0xB8562E, sauce: 0x8E3A1E, garnish: 0xF1DC9A, topping: .noodles), blurbJa: "ひき肉をトマトでじっくり煮るボローニャのソース。", blurbEn: "Bologna's slow-simmered meat and tomato sauce.", hard: false),
        Dish(id: "carbonara", region: .italy, ja: "カルボナーラ", en: "Carbonara", answer: ["parmesan", "pepper", "salt", "butter", "garlic"], look: DishLook(vessel: .plate, food: 0xF2D9A0, sauce: 0xF1DC9A, garnish: 0x3B3330, topping: .noodles), blurbJa: "卵とチーズのソース。黒こしょうを炭（カルボーネ）に見立てた名前。", blurbEn: "Egg and cheese sauce; the pepper flecks look like charcoal — carbone.", hard: false),
        Dish(id: "bagnacauda", region: .italy, ja: "バーニャカウダ", en: "Bagna Cauda", answer: ["garlic", "anchovy", "butter", "lemon", "pepper"], look: DishLook(vessel: .pot, food: 0xC8A060, sauce: 0x8C5A4A, garnish: 0x7FB45A, topping: .wedge), blurbJa: "にんにくとアンチョビの温かいソースに野菜をひたす。", blurbEn: "Vegetables dipped in a warm sauce of garlic and anchovy.", hard: false),
        Dish(id: "meuniere", region: .france, ja: "ムニエル", en: "Sole Meunière", answer: ["butter", "lemon", "salt", "pepper", "garlic"], look: DishLook(vessel: .plate, food: 0xE8C88A, sauce: 0xF6E08A, garnish: 0x4F9A3E, topping: .slices), blurbJa: "粉をはたいた魚をバターで焼き、レモンをしぼる。", blurbEn: "Floured fish browned in butter with a squeeze of lemon.", hard: false),
        Dish(id: "ratatouille", region: .france, ja: "ラタトゥイユ", en: "Ratatouille", answer: ["tomato", "garlic", "salt", "basil", "oregano"], look: DishLook(vessel: .skillet, food: 0xC8562E, sauce: 0xD9402B, garnish: 0x3F8A3A, topping: .slices), blurbJa: "南仏の夏野菜の煮込み。ハーブはたっぷり。", blurbEn: "A Provençal stew of summer vegetables, with plenty of herbs.", hard: false),
        Dish(id: "nicoise", region: .france, ja: "ニース風サラダ", en: "Salade Niçoise", answer: ["olive", "anchovy", "winevinegar", "garlic", "pepper"], look: DishLook(vessel: .plate, food: 0x8DBB5E, sauce: 0xF2C94C, garnish: 0x5B6B2E, topping: .wedge), blurbJa: "オリーブとアンチョビ、ワインビネガーのドレッシング。", blurbEn: "Olives and anchovy with a red-wine vinaigrette.", hard: false),
        Dish(id: "moules", region: .france, ja: "ムール貝の白ワイン蒸し", en: "Moules Marinières", answer: ["butter", "garlic", "scallion", "salt", "pepper"], look: DishLook(vessel: .pot, food: 0x3A3448, sauce: 0xF2D9A0, garnish: 0x4F9A3E, topping: .dots), blurbJa: "貝をバターとエシャロットで蒸す港町の料理。", blurbEn: "Mussels steamed with butter and shallots — a harbor favorite.", hard: false),
        Dish(id: "paella", region: .spain, ja: "パエリア", en: "Paella", answer: ["tomato", "garlic", "paprika", "salt", "lemon"], look: DishLook(vessel: .skillet, food: 0xE8A030, sauce: 0xD98A2E, garnish: 0xF2D33B, topping: .rice), blurbJa: "平たい鍋で炊くバレンシアの米。底のおこげが一番うまい。", blurbEn: "Valencia's rice in a wide pan — the crispy bottom is the prize.", hard: false),
        Dish(id: "gazpacho", region: .spain, ja: "ガスパチョ", en: "Gazpacho", answer: ["tomato", "winevinegar", "garlic", "salt", "cumin"], look: DishLook(vessel: .cup, food: 0xD9402B, sauce: 0xE06B4A, garnish: 0x7DB240, topping: .dots), blurbJa: "火を使わない冷たいトマトのスープ。", blurbEn: "Cold tomato soup — no cooking needed.", hard: false),
        Dish(id: "ajillo", region: .spain, ja: "アヒージョ", en: "Gambas al Ajillo", answer: ["garlic", "chili", "salt", "paprika", "lemon"], look: DishLook(vessel: .skillet, food: 0xE8B070, sauce: 0xE8C060, garnish: 0xD3301E, topping: .dots), blurbJa: "たっぷりの油でにんにくとえびを煮る。パンをひたして食べる。", blurbEn: "Shrimp and garlic bubbling in oil — dip bread in it.", hard: false),
        Dish(id: "pastor", region: .latam, ja: "タコス・アル・パストール", en: "Tacos al Pastor", answer: ["chipotle", "garlic", "cumin", "oregano", "lime"], look: DishLook(vessel: .flat, food: 0xC8562E, sauce: 0x8E2C1C, garnish: 0x4F9A3E, topping: .slices), blurbJa: "回る串で焼いた豚をトルティーヤに。ライムをしぼる。", blurbEn: "Spit-roasted pork in tortillas, finished with lime.", hard: false),
        Dish(id: "guacamole", region: .latam, ja: "ワカモレ", en: "Guacamole", answer: ["lime", "cilantro", "scallion", "salt", "chili"], look: DishLook(vessel: .bowl, food: 0x8DBB5E, sauce: 0x7DB240, garnish: 0xD9402B, topping: .dots), blurbJa: "つぶしたアボカドをライムと塩で。玉ねぎとパクチーを混ぜる。", blurbEn: "Mashed avocado with lime and salt, folded with onion and cilantro.", hard: false),
        Dish(id: "salsaroja", region: .latam, ja: "サルサ・ロハ", en: "Salsa Roja", answer: ["tomato", "cilantro", "lime", "chili", "garlic"], look: DishLook(vessel: .bowl, food: 0xD9402B, sauce: 0xC8261C, garnish: 0x4F9A3E, topping: .dots), blurbJa: "焼いたトマトの赤いソース。何にでもかける。", blurbEn: "Roasted tomato salsa that goes on everything.", hard: false),
        Dish(id: "chiliconcarne", region: .latam, ja: "チリコンカン", en: "Chili con Carne", answer: ["tomato", "chili", "cumin", "garlic", "oregano"], look: DishLook(vessel: .pot, food: 0x9A3A22, sauce: 0x6E2A1C, garnish: 0xF1DC9A, topping: .dots), blurbJa: "テキサスで育った豆と肉の煮込み。クミンが香る。", blurbEn: "Texas-born beans and meat stew, fragrant with cumin.", hard: false),
        Dish(id: "mole", region: .latam, ja: "モーレ", en: "Mole", answer: ["chipotle", "sugar", "cinnamon", "garlic", "cumin"], look: DishLook(vessel: .plate, food: 0x4A2A1E, sauce: 0x3A1E14, garnish: 0xF2EBDD, topping: .swirl), blurbJa: "チョコレートと唐辛子の黒いソース。材料は 20 を超える。", blurbEn: "A dark sauce of chocolate and chili, with 20+ ingredients.", hard: false),
        Dish(id: "ceviche", region: .latam, ja: "セビーチェ", en: "Ceviche", answer: ["lime", "chili", "scallion", "cilantro", "salt"], look: DishLook(vessel: .bowl, food: 0xF4EEE0, sauce: 0xE9F0DA, garnish: 0xD3301E, topping: .cubes), blurbJa: "生の魚をライムでしめるペルーの料理。", blurbEn: "Raw fish 'cooked' in lime — the taste of Peru.", hard: false),
        Dish(id: "bbqribs", region: .america, ja: "BBQ リブ", en: "BBQ Ribs", answer: ["ketchup", "sugar", "winevinegar", "paprika", "garlic"], look: DishLook(vessel: .plate, food: 0x8E2C1C, sauce: 0x6E1E14, garnish: 0xF2C94C, topping: .slices), blurbJa: "甘くて酸っぱいソースを塗って、低い火で何時間も焼く。", blurbEn: "Low and slow, painted with sweet-tangy sauce.", hard: false),
        Dish(id: "chowder", region: .america, ja: "クラムチャウダー", en: "Clam Chowder", answer: ["chickenstock", "butter", "salt", "pepper", "oregano"], look: DishLook(vessel: .cup, food: 0xF4EEE0, sauce: 0xE8DCC0, garnish: 0x7FB45A, topping: .cubes), blurbJa: "あさりとじゃがいもの白いスープ。ボストンの名物。", blurbEn: "Creamy clam and potato soup from Boston.", hard: false),
        Dish(id: "buffalo", region: .america, ja: "バッファローウィング", en: "Buffalo Wings", answer: ["butter", "chili", "winevinegar", "garlic", "salt"], look: DishLook(vessel: .plate, food: 0xD8562E, sauce: 0xC8412A, garnish: 0xB9CF6E, topping: .dots), blurbJa: "辛いソースとバターを手羽にからめる。セロリを添えて。", blurbEn: "Wings tossed in hot sauce and butter, with celery on the side.", hard: false),
        Dish(id: "poke", region: .america, ja: "ポキ", en: "Poke", answer: ["soy", "sesameoil", "scallion", "ginger", "chili"], look: DishLook(vessel: .bowl, food: 0xD8504A, sauce: 0x8E2C2C, garnish: 0x7FB45A, topping: .cubes), blurbJa: "ハワイの漁師のまかない。生の魚をしょうゆとごま油であえる。", blurbEn: "Hawaii's fisher snack: raw fish with soy and sesame oil.", hard: false),
        Dish(id: "jerk", region: .america, ja: "ジャークチキン", en: "Jerk Chicken", answer: ["scallion", "chili", "garlic", "cinnamon", "lime"], look: DishLook(vessel: .plate, food: 0x6E2A1C, sauce: 0x4A1A10, garnish: 0x7DB240, topping: .slices), blurbJa: "ジャマイカの焼き鳥。激辛の唐辛子と甘い香りの香辛料。", blurbEn: "Jamaica's grilled chicken: fiery chili and sweet spice.", hard: false),
        Dish(id: "gumbo", region: .america, ja: "ガンボ", en: "Gumbo", answer: ["chickenstock", "paprika", "garlic", "pepper", "oregano"], look: DishLook(vessel: .bowl, food: 0x7A4A26, sauce: 0x5A2E14, garnish: 0x7FB45A, topping: .rice), blurbJa: "ルイジアナのとろみのあるスープ。小麦粉を茶色く炒めて作る。", blurbEn: "Louisiana's thick stew built on a dark roux.", hard: false),
    ]

    static let hardDishes: [Dish] = [
        Dish(id: "hotpot", region: .china, ja: "麻辣火鍋", en: "Mala Hot Pot", answer: ["chickenstock", "doubanjiang", "chili", "sichuan", "garlic", "ginger", "staranise"], look: DishLook(vessel: .pot, food: 0xB8281C, sauce: 0x8E1E14, garnish: 0xF2EBDD, topping: .dots), blurbJa: "重慶の真っ赤な鍋。しびれと辛さが何層にも重なる。", blurbEn: "Chongqing's red pot — layer upon layer of numbing heat.", hard: true),
        Dish(id: "vindaloo", region: .india, ja: "ビンダルー", en: "Vindaloo", answer: ["winevinegar", "chili", "garlic", "ginger", "cumin", "cinnamon", "turmeric"], look: DishLook(vessel: .bowl, food: 0xB8402A, sauce: 0x8E2C1C, garnish: 0x4F9A3E, topping: .cubes), blurbJa: "ゴアのとても辛いカレー。ポルトガルから来た酢が酸味のもと。", blurbEn: "Goa's fiery curry; the vinegar came from Portugal.", hard: true),
        Dish(id: "tomkha", region: .thai, ja: "トムカーガイ", en: "Tom Kha Gai", answer: ["coconut", "chickenstock", "fishsauce", "lime", "lemongrass", "palmsugar", "cilantro"], look: DishLook(vessel: .bowl, food: 0xF4EAD0, sauce: 0xE8D4A0, garnish: 0x4F9A3E, topping: .leaves), blurbJa: "ココナッツの白いスープ。トムヤムよりやさしい。", blurbEn: "White coconut soup — gentler than tom yum.", hard: true),
        Dish(id: "japancurry", region: .japan, ja: "日本のカレーライス", en: "Japanese Curry Rice", answer: ["butter", "turmeric", "cumin", "coriander", "honey", "soy", "ginger"], look: DishLook(vessel: .plate, food: 0xB87A2E, sauce: 0x8E5A1E, garnish: 0xE07A3A, topping: .rice), blurbJa: "インドからイギリスを経て来たカレー。家ごとの隠し味がある。", blurbEn: "Curry that came via Britain; every family hides a secret touch.", hard: true),
        Dish(id: "harira", region: .mideast, ja: "ハリラ", en: "Harira", answer: ["tomato", "lemon", "cilantro", "ginger", "turmeric", "cinnamon", "pepper"], look: DishLook(vessel: .bowl, food: 0xC8602E, sauce: 0xA8481F, garnish: 0x4F9A3E, topping: .dots), blurbJa: "ラマダンの日暮れに飲むモロッコの豆のスープ。", blurbEn: "Morocco's bean soup that breaks the Ramadan fast.", hard: true),
        Dish(id: "bibimnaengmyeon", region: .korea, ja: "ビビン冷麺", en: "Spicy Cold Noodles", answer: ["gochujang", "ricevinegar", "sugar", "sesameoil", "soy", "garlic", "chili"], look: DishLook(vessel: .bowl, food: 0xC8442B, sauce: 0xB0281F, garnish: 0xF2EBDD, topping: .noodles), blurbJa: "冷たい麺を甘酸っぱく辛いたれで混ぜる夏の麺。", blurbEn: "Cold noodles in a sweet, sour, fiery sauce — a summer bowl.", hard: true),
        Dish(id: "bouillabaisse", region: .france, ja: "ブイヤベース", en: "Bouillabaisse", answer: ["tomato", "garlic", "scallion", "salt", "paprika", "pepper", "oregano"], look: DishLook(vessel: .pot, food: 0xD86A2E, sauce: 0xC8562E, garnish: 0xF2D33B, topping: .slices), blurbJa: "マルセイユの漁師の魚のスープ。にんにくのソースを添える。", blurbEn: "Marseille fishermen's soup, served with garlic sauce.", hard: true),
        Dish(id: "mohinga", region: .sea, ja: "モヒンガー", en: "Mohinga", answer: ["fishsauce", "lemongrass", "ginger", "garlic", "turmeric", "chili", "lime"], look: DishLook(vessel: .bowl, food: 0xD8A04A, sauce: 0xC8862E, garnish: 0x4F9A3E, topping: .noodles), blurbJa: "ミャンマーの朝の魚のスープ麺。国の料理と呼ばれる。", blurbEn: "Myanmar's breakfast fish noodle soup — the national dish.", hard: true),
        Dish(id: "doro", region: .mideast, ja: "ドロワット", en: "Doro Wat", answer: ["scallion", "paprika", "butter", "garlic", "ginger", "chili", "cinnamon"], look: DishLook(vessel: .pot, food: 0x8E2C1C, sauce: 0x6E1E14, garnish: 0xF2EBDD, topping: .wedge), blurbJa: "エチオピアの鶏の煮込み。玉ねぎを何時間も炒める。", blurbEn: "Ethiopia's chicken stew — onions cooked for hours.", hard: true),
        Dish(id: "jambalaya", region: .america, ja: "ジャンバラヤ", en: "Jambalaya", answer: ["tomato", "chickenstock", "paprika", "garlic", "chili", "oregano", "pepper"], look: DishLook(vessel: .skillet, food: 0xC8562E, sauce: 0xA8481F, garnish: 0x7FB45A, topping: .rice), blurbJa: "ニューオーリンズの炊き込みごはん。パエリアの遠い親戚。", blurbEn: "New Orleans rice — a distant cousin of paella.", hard: true),
    ]

}

extension Family {
    var nameJa: String {
        switch self {
        case .salty: "塩"
        case .sweet: "甘"
        case .sour: "酸"
        case .hot: "辛"
        case .aroma: "香味"
        case .spice: "スパイス"
        case .umami: "うま味"
        }
    }
    var nameEn: String {
        switch self {
        case .salty: "Salty"
        case .sweet: "Sweet"
        case .sour: "Sour"
        case .hot: "Hot"
        case .aroma: "Aromatics"
        case .spice: "Spices"
        case .umami: "Umami"
        }
    }
    var tint: UInt32 {
        switch self {
        case .salty: 0x5E7FA3
        case .sweet: 0xD98BA0
        case .sour: 0xD9B23A
        case .hot: 0xC9452E
        case .aroma: 0x6E9C4B
        case .spice: 0xB9783A
        case .umami: 0x8A6A4F
        }
    }
}

extension Region {
    var nameJa: String {
        switch self {
        case .japan: "日本"
        case .china: "中国"
        case .korea: "韓国"
        case .thai: "タイ"
        case .vietnam: "ベトナム"
        case .sea: "東南アジアの島々"
        case .india: "インド"
        case .mideast: "中東・北アフリカ"
        case .italy: "イタリア"
        case .france: "フランス"
        case .spain: "スペイン"
        case .latam: "中南米"
        case .america: "アメリカ・カリブ"
        }
    }
    var nameEn: String {
        switch self {
        case .japan: "Japan"
        case .china: "China"
        case .korea: "Korea"
        case .thai: "Thailand"
        case .vietnam: "Vietnam"
        case .sea: "Island Southeast Asia"
        case .india: "India"
        case .mideast: "Middle East & N. Africa"
        case .italy: "Italy"
        case .france: "France"
        case .spain: "Spain"
        case .latam: "Latin America"
        case .america: "Americas & Caribbean"
        }
    }
}

enum Family: String, CaseIterable, Codable, Sendable { case salty, sweet, sour, hot, aroma, spice, umami }
enum Region: String, CaseIterable, Codable, Sendable { case japan, china, korea, thai, vietnam, sea, india, mideast, italy, france, spain, latam, america }
