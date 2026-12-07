#!/usr/bin/env python3
"""料理と調味料のデータ（dishes.py・seasonings.py）から App/Sources/Model/KitchenData.swift を作る。
使い方: python3 scripts/kitchen/gen_swift.py [--check]"""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from seasonings import FAMILIES, SEASONINGS
from dishes import REGIONS, DISHES, HARD

def q(s): return '"' + s.replace('\\', '\\\\').replace('"', '\\"') + '"'
def hx(c): return '0x' + c.lstrip('#').upper()

def main(argv):
    ids = {s[0] for s in SEASONINGS}
    seen = set()
    for d in DISHES + HARD:
        assert d['id'] not in seen, d['id']; seen.add(d['id'])
        assert all(a in ids for a in d['answer']), d['id']
        assert len(set(d['answer'])) == len(d['answer']), d['id']
    out = ['// このファイルは scripts/kitchen/gen_swift.py が作る。手で直さない（dishes.py・seasonings.py を直して作り直す）。', '',
           'enum KitchenData {']
    out.append('    static let seasonings: [Seasoning] = [')
    for (sid, fam, ja, en, sja, sen, color, kind) in SEASONINGS:
        out.append(f'        Seasoning(id: {q(sid)}, family: .{fam}, ja: {q(ja)}, en: {q(en)}, shortJa: {q(sja)}, shortEn: {q(sen)}, color: {hx(color)}, kind: .{kind}),')
    out.append('    ]')
    out.append('')
    for name, lst, hard in (('dishes', DISHES, 'false'), ('hardDishes', HARD, 'true')):
        out.append(f'    static let {name}: [Dish] = [')
        for d in lst:
            ans = ', '.join(q(a) for a in d['answer'])
            out.append(f'        Dish(id: {q(d["id"])}, region: .{d["region"]}, ja: {q(d["ja"])}, en: {q(d["en"])}, answer: [{ans}], '
                       f'look: DishLook(vessel: .{d["vessel"]}, food: {hx(d["food"])}, sauce: {hx(d["sauce"])}, garnish: {hx(d["garnish"])}, topping: .{d["top"]}), '
                       f'blurbJa: {q(d["blurbJa"])}, blurbEn: {q(d["blurbEn"])}, hard: {hard}),')
        out.append('    ]')
        out.append('')
    out.append('}')
    out.append('')
    out.append('extension Family {')
    out.append('    var nameJa: String {')
    out.append('        switch self {')
    for f in FAMILIES: out.append(f'        case .{f[0]}: {q(f[1])}')
    out.append('        }\n    }')
    out.append('    var nameEn: String {')
    out.append('        switch self {')
    for f in FAMILIES: out.append(f'        case .{f[0]}: {q(f[2])}')
    out.append('        }\n    }')
    out.append('    var tint: UInt32 {')
    out.append('        switch self {')
    for f in FAMILIES: out.append(f'        case .{f[0]}: {hx(f[3])}')
    out.append('        }\n    }')
    out.append('}')
    out.append('')
    out.append('extension Region {')
    out.append('    var nameJa: String {')
    out.append('        switch self {')
    for r in REGIONS: out.append(f'        case .{r[0]}: {q(r[1])}')
    out.append('        }\n    }')
    out.append('    var nameEn: String {')
    out.append('        switch self {')
    for r in REGIONS: out.append(f'        case .{r[0]}: {q(r[2])}')
    out.append('        }\n    }')
    out.append('}')
    out.append('')
    out.append('enum Family: String, CaseIterable, Codable, Sendable { case ' + ', '.join(f[0] for f in FAMILIES) + ' }')
    out.append('enum Region: String, CaseIterable, Codable, Sendable { case ' + ', '.join(r[0] for r in REGIONS) + ' }')
    text = '\n'.join(out) + '\n'
    path = Path(__file__).resolve().parents[2] / 'App/Sources/Model/KitchenData.swift'
    if '--check' in argv:
        ok = path.exists() and path.read_text(encoding='utf-8') == text
        print('ok' if ok else 'KitchenData.swift が最新ではありません'); return 0 if ok else 1
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding='utf-8')
    print(f'書き出しました: 調味料 {len(SEASONINGS)}・皿 {len(DISHES)}＋むずかしい皿 {len(HARD)}')
    return 0

if __name__ == '__main__':
    sys.exit(main(sys.argv))
