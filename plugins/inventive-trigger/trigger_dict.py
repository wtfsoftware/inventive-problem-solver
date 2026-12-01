# Collect trigger-word frequencies from project *.md to tune inventive-trigger regexes.
import os
import re
import json
import sys

sys.stdout.reconfigure(encoding="utf-8")

ROOT = sys.argv[1] if len(sys.argv) > 1 else os.environ.get("TRIGGER_CORPUS", "")
SKIP_DIRS = {".git", "node_modules", "dist", "build", "target", "__pycache__",
             ".venv", "venv", ".next", ".nuget", "bin", "obj", ".cache"}
# The skills' own text is a deliberate echo of the regex - exclude from counts.
SKIP_PATH_PARTS = ("inventive-problem-solving", "demand-validation")

# (label, regex, rule) - existing tokens plus wider candidates.
CANDIDATES = [
    # rule 1: inventive-problem-solving
    ("триз", r"триз", 1),
    ("три э и з", r"три\s+э\s+и\s+з", 1),
    ("альтшуллер/altshuller", r"альтшуллер|altshuller", 1),
    ("противоречие*", r"противоречи", 1),
    ("И KR (bounded)", r"(?<![а-яё])икр(?![а-яё])", 1),
    ("матрица противоречий", r"матрица\s+противоречий|contradiction\s+matrix", 1),
    ("ideal final result", r"ideal\s+final\s+result", 1),
    ("веполь", r"веполь", 1),
    ("вещественно-полевой", r"вещественно-полев|substance-?field", 1),
    ("без ухудшени*", r"без\s+ухудшени\w*", 1),
    ("не ухудшая", r"не\s+ухудшая", 1),
    ("не жертвуя", r"не\s+жертвуя", 1),
    ("без потери/потерь качества", r"без\s+потер\w*\s+качеств\w*", 1),
    ("without worsening/sacrificing", r"without\s+(worsening|sacrificing)", 1),
    ("блокер", r"(?<![а-яё])блокер\w*(?![а-яё])", 1),
    ("блокатор", r"(?<![а-яё])блокатор\w*(?![а-яё])", 1),
    ("blocker", r"\bblocker\b", 1),
    ("blocked/blocking", r"\bblocked?\b|\bblocking\b", 1),
    ("блокирует/блокировка", r"блокирует\w*|блокировк\w*", 1),
    ("paywall", r"pay\s?wall", 1),
    ("стена оплаты", r"стена\s+оплат\w*", 1),
    ("нет денег/средств/времени/ресурсов", r"нет\s+(денег|средств|времени|ресурсов|бюджет\w*)", 1),
    ("не хватает денег/времени/...", r"не\s+хватает\s+(денег|средств|времени|ресурсов|бюджет\w*|люд\w*)", 1),
    ("no money/time/resources", r"no\s+(money|time|resources|budget)", 1),
    ("бюджет ограничен/нет бюджета", r"бюджет\s+ограничен|ограничен\w*\s+бюджет", 1),
    ("метрики зелё*", r"метрики?\s+зел\w*", 1),
    ("metrics green", r"metrics?\s+(is|are)\s+green|\bgreen\s+metrics\b", 1),
    ("тупик", r"(?<![а-яё])тупик\w*(?![а-яё])", 1),
    ("заколдованный круг", r"заколдованн\w*\s+круг", 1),
    ("замкнутый круг", r"замкнут\w*\s+круг", 1),
    ("компромисс между", r"компромисс\s+между", 1),
    ("компромисс (any)", r"(?<![а-яё])компромисс\w*(?![а-яё])", 1),
    ("двух зол", r"двух\s+зол", 1),
    ("выбора нет / нечего выбирать", r"выбора\s+нет|нечего\s+выбирать", 1),
    ("deadlock", r"\bdeadlock\b|взаимная\s+блокировка", 1),
    ("хуже не стало/становится", r"хуже\s+(не\s+)?(стало|становится|не\s+gets)", 1),
    ("улучшить без...", r"(улучшить|ускорить|усилить|увеличить)\s+\w+\s+(и|но)\s+не", 1),
    ("приходится мириться", r"приходится\s+мириться", 1),
    ("паллиатив/костыль/костыли", r"костыль\w*|костыл\w*|паллиатив\w*", 1),
    ("обходной путь/решение", r"обходн\w*\s+(путь|решени\w*)|workaround", 1),
    # rule 2: demand-validation
    ("примут ли", r"примут\s+ли", 1),
    ("будет ли спрос / есть ли спрос", r"(будет|есть)\s+ли\s+спрос", 2),
    ("проверка спроса", r"проверк\w*\s+спрос\w*|спрос\w*\s+не\s+провер", 2),
    ("будут ли пользоваться", r"будут\s+ли\s+пользов", 2),
    ("будут ли платить", r"будут\s+ли\s+плат", 2),
    ("готовы ли платить", r"готов\w*\s+ли\s+плат", 2),
    ("хотят ли (этого/это)", r"хотят\s+ли\s+(этого|это|эту)", 2),
    ("стоит ли запуск/делать/внедрять", r"стоит\s+ли\s+(запуск|дел|внедр|разрабат)", 2),
    ("запускать ли / внедрять ли", r"(запускать|внедрять)\s+ли", 2),
    ("запускать или нет", r"(запуск|внедрени\w*|решени\w*)\w*\s+или\s+нет", 2),
    ("окупится/окупаемость", r"окупится|окупаемост", 2),
    ("нужно ли это", r"нужно\s+ли\s+это", 2),
    ("приёмка", r"(?<![а-яё])приёмк\w*(?![а-яё])", 2),
    ("demand validation / validate demand", r"demand\s+validation|validate\s+demand", 2),
    ("will they/customers use/pay/adopt", r"will\s+(they|customers|users)\s+(use|pay|adopt)", 2),
    ("product-market fit", r"product-?market\s+fit|\bpmf\b", 2),
    ("market validation", r"market\s+validation|validat\w+\s+market", 2),
    ("пилот(ирование)", r"(?<![а-яё])пилот\w*(?![а-яё])|\bpilot\b", 2),
    ("adoption/внедрение принято", r"\badoption\b", 2),
    ("аналитика использования", r"аналитик\w*\s+использован", 2),
    ("retention/удержание", r"\bretention\b|удержани\w*\s+(пользоват|клиент)", 2),
    ("conversions/конверсия", r"\bconversion\w*\b|конверси\w*", 2),
    ("MVP", r"(?<![a-zа-я])mvp(?![a-zа-я])", 2),
]

comp = [(label, re.compile(rx, re.IGNORECASE), rule) for label, rx, rule in CANDIDATES]

files = []
for dirpath, dirnames, filenames in os.walk(ROOT):
    dirnames[:] = [d for d in dirnames if d not in SKIP_DIRS]
    if any(p in dirpath for p in SKIP_PATH_PARTS):
        continue
    for fn in filenames:
        if fn.lower().endswith(".md"):
            files.append(os.path.join(dirpath, fn))

counts = {label: 0 for label, _, _ in CANDIDATES}
rule_counts = {1: 0, 2: 0}
hits_per_file = {}
examples = {label: [] for label, _, _ in CANDIDATES}

for path in files:
    try:
        text = open(path, encoding="utf-8", errors="ignore").read()
    except OSError:
        continue
    rel = os.path.relpath(path, ROOT)
    for label, rx, rule in comp:
        ms = list(rx.finditer(text))
        if not ms:
            continue
        counts[label] += len(ms)
        rule_counts[rule] += len(ms)
        hits_per_file[rel] = hits_per_file.get(rel, 0) + len(ms)
        if len(examples[label]) < 3:
            for m in ms[:1]:
                s = max(0, m.start() - 40)
                e = min(len(text), m.end() + 40)
                snip = " ".join(text[s:e].split())
                examples[label].append((rel, snip))

report = {
    "files_scanned": len(files),
    "total_rule1": rule_counts[1],
    "total_rule2": rule_counts[2],
    "candidates": [
        {"label": label, "rule": rule, "count": counts[label],
         "examples": examples[label]}
        for label, _, rule in CANDIDATES
    ],
    "top_files": sorted(hits_per_file.items(), key=lambda kv: -kv[1])[:25],
}
out = sys.argv[2] if len(sys.argv) > 2 else os.path.join(os.environ.get("TEMP", "."), "trigger_dict.json")
with open(out, "w", encoding="utf-8") as f:
    json.dump(report, f, ensure_ascii=False, indent=1)
print("files:", len(files), "-> ", out)
