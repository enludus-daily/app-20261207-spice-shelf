# 調味料の棚（7 段 × 7 つ = 49）。段は系統。色は瓶の中身の色、kind は入れ物の形。
FAMILIES = [
    ("salty", "塩", "Salty", "#5E7FA3"),
    ("sweet", "甘", "Sweet", "#D98BA0"),
    ("sour", "酸", "Sour", "#D9B23A"),
    ("hot", "辛", "Hot", "#C9452E"),
    ("aroma", "香味", "Aromatics", "#6E9C4B"),
    ("spice", "スパイス", "Spices", "#B9783A"),
    ("umami", "うま味", "Umami", "#8A6A4F"),
]

# id, 系統, 日本語, 英語, 短い日本語（瓶の札）, 短い英語, 中身の色, 入れ物（jar/bottle/tin/bag/fresh）
SEASONINGS = [
    ("salt", "salty", "塩", "Salt", "塩", "Salt", "#F3F1EA", "tin"),
    ("soy", "salty", "しょうゆ", "Soy sauce", "しょうゆ", "Soy", "#3A2116", "bottle"),
    ("miso", "salty", "味噌", "Miso", "味噌", "Miso", "#B98A4E", "jar"),
    ("doenjang", "salty", "テンジャン", "Doenjang", "テンジャン", "Doenjang", "#7A5530", "jar"),
    ("fishsauce", "salty", "ナンプラー", "Fish sauce", "ナンプラー", "Fish s.", "#B5651D", "bottle"),
    ("anchovy", "salty", "アンチョビ", "Anchovy", "アンチョビ", "Anchovy", "#8C5A4A", "tin"),
    ("olive", "salty", "オリーブ", "Olives", "オリーブ", "Olives", "#5B6B2E", "jar"),

    ("sugar", "sweet", "砂糖", "Sugar", "砂糖", "Sugar", "#FBF7F0", "jar"),
    ("mirin", "sweet", "みりん", "Mirin", "みりん", "Mirin", "#E8C77E", "bottle"),
    ("honey", "sweet", "はちみつ", "Honey", "はちみつ", "Honey", "#E9A626", "jar"),
    ("palmsugar", "sweet", "パームシュガー", "Palm sugar", "ヤシ糖", "Palm sug.", "#A8743D", "bag"),
    ("sweetbean", "sweet", "甜麺醤", "Sweet bean sauce", "甜麺醤", "Sw. bean", "#4A2A1E", "jar"),
    ("ketchup", "sweet", "ケチャップ", "Ketchup", "ケチャップ", "Ketchup", "#C7261C", "bottle"),
    ("coconut", "sweet", "ココナッツミルク", "Coconut milk", "ココナツ", "Coconut", "#F7F2E6", "tin"),

    ("ricevinegar", "sour", "米酢", "Rice vinegar", "米酢", "Rice vin.", "#F1E7C8", "bottle"),
    ("lemon", "sour", "レモン", "Lemon", "レモン", "Lemon", "#F2D33B", "fresh"),
    ("lime", "sour", "ライム", "Lime", "ライム", "Lime", "#7DB240", "fresh"),
    ("tamarind", "sour", "タマリンド", "Tamarind", "タマリンド", "Tamarind", "#6B3B22", "bag"),
    ("tomato", "sour", "トマト", "Tomato", "トマト", "Tomato", "#D9402B", "tin"),
    ("winevinegar", "sour", "ワインビネガー", "Wine vinegar", "ワイン酢", "Wine vin.", "#8E2C3C", "bottle"),
    ("yogurt", "sour", "ヨーグルト", "Yogurt", "ヨーグルト", "Yogurt", "#FAF6EE", "jar"),

    ("chili", "hot", "唐辛子", "Chili", "唐辛子", "Chili", "#D3301E", "jar"),
    ("doubanjiang", "hot", "豆板醤", "Chili bean paste", "豆板醤", "Chili bean", "#A8321F", "jar"),
    ("gochujang", "hot", "コチュジャン", "Gochujang", "コチュジャン", "Gochujang", "#B0281F", "jar"),
    ("pepper", "hot", "黒こしょう", "Black pepper", "こしょう", "Pepper", "#3B3330", "tin"),
    ("sichuan", "hot", "花椒", "Sichuan pepper", "花椒", "Sichuan", "#8E3B2A", "bag"),
    ("wasabi", "hot", "わさび", "Wasabi", "わさび", "Wasabi", "#9CC36A", "fresh"),
    ("chipotle", "hot", "チポトレ", "Chipotle", "チポトレ", "Chipotle", "#6E2A1C", "tin"),

    ("garlic", "aroma", "にんにく", "Garlic", "にんにく", "Garlic", "#F2EBDD", "fresh"),
    ("ginger", "aroma", "しょうが", "Ginger", "しょうが", "Ginger", "#E2B866", "fresh"),
    ("scallion", "aroma", "ねぎ", "Scallion", "ねぎ", "Scallion", "#7FB45A", "fresh"),
    ("cilantro", "aroma", "パクチー", "Cilantro", "パクチー", "Cilantro", "#4F9A3E", "fresh"),
    ("basil", "aroma", "バジル", "Basil", "バジル", "Basil", "#3F8A3A", "fresh"),
    ("lemongrass", "aroma", "レモングラス", "Lemongrass", "レモン草", "Lemongr.", "#B9CF6E", "fresh"),
    ("mint", "aroma", "ミント", "Mint", "ミント", "Mint", "#5DBE8A", "fresh"),

    ("cumin", "spice", "クミン", "Cumin", "クミン", "Cumin", "#9A6B32", "jar"),
    ("coriander", "spice", "コリアンダー", "Coriander seed", "コリアンダー", "Coriander", "#B79A5B", "jar"),
    ("cinnamon", "spice", "シナモン", "Cinnamon", "シナモン", "Cinnamon", "#8B4A22", "jar"),
    ("turmeric", "spice", "ターメリック", "Turmeric", "ターメリック", "Turmeric", "#E3A21A", "jar"),
    ("staranise", "spice", "八角", "Star anise", "八角", "Star anise", "#5A2E1C", "jar"),
    ("paprika", "spice", "パプリカ", "Paprika", "パプリカ", "Paprika", "#C8412A", "tin"),
    ("oregano", "spice", "オレガノ", "Oregano", "オレガノ", "Oregano", "#6F7D3A", "jar"),

    ("katsuobushi", "umami", "かつお節", "Bonito flakes", "かつお節", "Bonito", "#D7A57A", "bag"),
    ("kombu", "umami", "昆布", "Kombu", "昆布", "Kombu", "#2F3A2A", "bag"),
    ("oyster", "umami", "オイスターソース", "Oyster sauce", "オイスター", "Oyster", "#3E2A20", "bottle"),
    ("chickenstock", "umami", "鶏がら", "Chicken stock", "鶏がら", "Stock", "#E9CF8E", "tin"),
    ("parmesan", "umami", "パルメザン", "Parmesan", "パルメザン", "Parmesan", "#F1DC9A", "jar"),
    ("butter", "umami", "バター", "Butter", "バター", "Butter", "#F6E08A", "fresh"),
    ("sesameoil", "umami", "ごま油", "Sesame oil", "ごま油", "Sesame oil", "#C08A2E", "bottle"),
]
