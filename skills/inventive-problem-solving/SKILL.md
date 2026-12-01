---
name: inventive-problem-solving
description: "Use when solving inventive/optimization problems where every obvious fix makes something else worse - technical, software, organizational/business design conflicts, 'improve X without worsening Y', stuck at compromise or trial-and-error brainstorm, resource constraints ('without new hardware/staff/money'), approval workflows, rules vs speed, or the user mentions TRIZ, ТРИЗ, Altshuller, Альтшуллер, contradiction matrix, таблица противоречий, ideal final result, ИКР, 40 principles, приёмы Альтшуллера, вепольный анализ, substance-field analysis. Also use for raw unstructured human complaints that contain no formulated task yet: 'everything is on fire, everyone runs around', 'figure out why nothing works', 'we have to buy/install X' (imposed means), vague 'make it work' requests - the intake pack turns them into a TRIZ problem statement."
---

# ТРИЗ — решение противоречий: ядро + роутер + паки (база — Г.С. Альтшуллер)

Source: Г.С. Альтшуллер «Творчество как точная наука» (1979), «Алгоритм изобретения» (1973),
www.altshuller.ru (официальный Фонд), www.inventech.ru/lib/triz/. Modern layer: FORK.md.

**Core principle:** an inventive problem is solved by RESOLVING a contradiction, never by
compromise. The kernel (8 steps below) is domain-independent — proven on technical, software,
organizational and impossible tasks. Domain TOOLS (matrix, substance-field, effects, business
bridge) are packs selected by the router, not a compulsory sequence. Layers: [К] canonical
(immutable, hash-pinned), [Н] ours (verified by cases or textbook science) — rules in FORK.md.

## Router — шаг 0, объявить первой строкой ответа

**Формат входа**: если текст сырой (нарратив, эмоции, навязанное средство, нет зоны вреда
и буквальных запретов) — первым грузим `intake.md`: он даёт «паспорт задачи», которым
штатно работает шаг 1; в первой строке объявляем «вход сырой → применён intake».
Если вход уже сформулирован — объявить это в одну строку (пропуск = объявление).

**Класс противоречия** (что конфликтует):
- **tech** (вещество/энергия/поле) — полный набор: `matrix.md` + `principles-40.md` +
  веполь (шаг 6) + `effects.md`.
- **soft** (код/данные/API) — `principles-40.md` + `effects.md` + `bridge-org.md` (маппинг
  софт-параметров на ближайшие из 39; матрица опциональна).
- **org** (документы, правила, люди, бизнес) — **матрицу и веполь пропустить, объявив в одну
  строку «не применимы: нет честного физического параметра/поля»** — натягивать decorative
  запрещает evidence (CASE-5: 39 параметров вещево-энергетические, легитимность/ответственность
  в них не отображаются). Работают: ядро + 40 приёмов напрямую + transfer gate + `bridge-org.md`.
  Воля людей и нормы — ограничения физической силы: читать буквально на шаге 8; валидация
  ответа — приёмкой/ревизией, не измерением.

**Уровень задачи** (по Альтшуллеру):
- **1-2** — известный аналог существует: зафиксировать противоречие и взять аналог; полную
  цепочку не раздувать, сказать «ТРИЗ здесь не нужен» (см. Common mistakes, RED-кейс).
  Форма ответа уровня 2: «аналог есть — модуль X уже делает эту функцию; решение =
  делегирование/слияние дубля; дальнейшее улучшение за границей — handoff с числовым критерием».
- **3-4** — полная цепочка ядра + инструменты паков.
- **5** — нужна новая физика: `effects.md`; если известного эффекта, дающего функцию, нет —
  честно очертить научную границу. Это часть ответа, не провал.

Правило: класс + уровень + какие паки грузим/пропускаем — одной строкой в начале решения.

## The algorithm (do the steps IN ORDER, write each one out)

### 1. Оперативная формулировка (operative formulation)

Strip domain jargon (terms lock psychological inertia). Replace "improve the system" with a
concrete failure: WHERE (зона) and WHEN (время) the harm occurs. Pick the MINIMAL task: keep
the system as-is, remove only the defect. Separate what is FORBIDDEN to change from what is
free. State the constraints explicitly — every later step must respect them.

### 2. ИКР (Ideal Final Result)

Formula (canonical): **the element that performs the harmful/excess action eliminates it
itself, while continuing its main useful action** — "даром", without adding any new device.

> ИКР: [элемент] сам(а) [устраняет вредное действие], сохраняя [полезное действие].

For harm tied to an OPERATION (checking, issuing, measuring, controlling) read ИКР the other
canonical way: **the operation performs itself — on the object itself or by the consumer of
the result** ("идеальный способ"). Any operation has a carrier; ИКР asks who ELSE can carry it
for free before anyone optimizes the current carrier.

Levels: ideal machine (no machine, function runs), ideal method (no time/energy spent,
self-regulating), ideal substance (no substance, its function performed). Write ИКР-1; if it
dead-ends, step down one level of "magic" (still no NEW means — use what already exists).

### 3. Техническое противоречие (ТП)

"If I improve A, then B worsens." Choose the direction that preserves the MAIN useful action.
A correct ТП kills all compromise variants instantly. Tech class: map to matrix parameters
(`matrix.md`, 39 params), read recommended principles from the cell (A = improving, B =
worsening) — try 1-2 principles there; an EMPTY cell is not a defect: it means "no known
principle, go to ФП". Other classes: map per `bridge-org.md` or skip the cell (router) —
often the strong solution needs the deeper step 4 anyway.

### 4. Физическое противоречие (ФП) — the key step

Name the ONE part of the system where the clash sits (конфликтующая пара: изделие vs
инструмент) and state it in absolute form:

> [Часть] должна быть <X>, чтобы <+>, и <анти-X>, чтобы <->.

"Absurd" is correct — this is where strong solutions live. Resolution (приёмы разделения,
canonical four + one):

1. **Разделение во времени** — X in one phase, anti-X in another (periods, pulses, pauses).
2. **Разделение в пространстве** — one part/zone X, another anti-X; give "empty" space its
   own structural role.
3. **Разделение по условию** — X under condition A, anti-X under condition B (phase
   transition, environment switch).
4. **Разделение на системном уровне** — the part stays anti-X while micro-structure or the
   super-system does X.
5. **Одновременное сосуществование** — transitional states giving both properties at once
   (лёд с абразивом: hard AND lets cooling water through — altshuller's classic).

### 5. Приёмы, матрица и эффекты

`principles-40.md` [К] — all 40 с named Альтшуллер examples. `matrix.md` [К] — the 1973 table:
improving param (row) × worsening param (column) → 3-4 recommended principles. `effects.md`
[Н] — эффект-пак: когда приём сам по себе слаб, к нему подбирается физический эффект —
«слабый приём + конкретный эффект» бьёт «сильный приём» в одиночку. Rules:

- Take principles from the matrix cell; if none fits, try the ФП separation first, then
  re-derive — the matrix is a navigator, not a straitjacket.
- **Function-transfer gate (before optimizing a human operation, name its carrier).** If the
  harm is tied to someone performing an operation or control, first check the transfer
  cluster: 25 self-service, 6 universality (an existing object does it as a sideline),
  10 preliminary action, 24 mediator, 26 copying + 32/35 (the object "speaks of itself":
  mark, label, tag), 23 feedback, 28. Declare transfer impossible ONLY against a named
  constraint from step 1 — otherwise reorganizing the human's work is a compromise.
- Cell principles gave nothing at ИКР strength — sweep ALL 40 against the ФП (ARIZ 4.3),
  one candidate per principle, then pick; the right principle often sits outside the cell.
- Combine 2-3 principles; a weak principle + a concrete physical effect beats a "strong"
  principle alone (`effects.md` links effects to principles).
- If two principles contradict, that is a sign you are near a strong (level 4-5) solution.

### 6. Вепольный анализ + стандарты (только tech-класс, задача «вещество/поле»)

Router dropped веполь for this class? Say "не применим" in one line and go to step 7 — do
NOT perform it for a checkbox. Otherwise: a complete thing-field (веполь): S1—S2—field F.
Diagnostic: one element given → complete the веполь (add S2 and/or a controllable field).
Harmful field → interpose S3 (a modification of an existing substance!), shield or neutralize.
Weak action → strengthen field, add ferromagnetic particles + magnetic field (standard 4).
"No additives allowed" → standard 10's 7 workarounds (field instead of substance, outside
instead of inside, micro-dose, temporary, use a part of the object already in a special
state, copy/model, chemical carrier). Key standards: `reference.md`.

### 7. Ресурсы (before inventing anything new, ask "what is already here for free")

Substance and fields already in the conflict zone, waste (energy, substance, time — the pauses
between actions!), the object's own motion/phase change, copying (cheap copy of the object,
dim copies are fine), broken/idle objects, information the system already emits. Ideal = the
function is done by something that already exists or does not exist at all.

### 8. Проверка ответа (mandatory)

- Respects every constraint from step 1? (The baseline failure mode: "solutions" that quietly
  buy new hardware / hire people / rewrite everything.) Check constraints LITERALLY: "no new
  staff" is not "no devices"; "no devices" is not "no re-marking of what already exists".
- Gain WITHOUT the loss (ТП снят, не скомпрометирован)?
- Closest to ИКР among candidates — prefer the answer with the least NEW elements; deletion
  beats addition.
- Transfer check passed out loud: is it stated WHY the operation's function cannot be moved
  to another carrier (the object itself, its consumer, an existing super-system element)?
  The classic blind spot: "optimized" a human operation that could have been self-service or
  automation on resources that already exist.
- Отбой от возражений (ARIZ 9): attack your own answer — find the first real objection and
  break it. A hole found = NOT a final answer: loop back to steps 3-5 with a changed carrier,
  zone or level (ARIZ 6). One linear pass is not the algorithm; the pass ends only when the
  answer survives the attack.
- **Реестр минусов (mandatory in the final report).** List every minus and limitation the
  chosen solution ITSELF creates: new failure modes, new dependencies, cost, uncovered edge
  cases, the residual/next contradiction. There are no costless solutions — an answer whose
  price is not written out is incomplete, and the ledger is the seed of the next cycle.
  Every "carry to next cycle" entry carries its cheapest empirical check (pilot hour,
  back-of-envelope count, one probe) — a deferred item without a check is a forgotten item.
- **Неразрешимо в данных рамках (Impossibility ledger).** If steps 3-7 leave no candidate —
  every separation operator and the whole transfer cluster blocked by NAMED constraints, zero
  free variables — do NOT fabricate a pseudo-solution violating a ban. Deliver a proof of
  impossibility (bottleneck arithmetic: demand vs capacity, e.g. 60×30s > 600s) plus a ledger:
  each constraint and EXACTLY how far it must be relaxed (×k, +N, ≥t) for solvability to
  appear. Naming the boundary is a correct ARIZ outcome, not a failure.
- Which separation/principle was actually used — name it.

## Форма итогового ответа (компоновка уже обязательных частей, без новых правил)

1. Строка роутера: вход (сырой → применён intake / сформулирован) + класс + уровень + паки
   (что грузим, что пропущено — с объявленной причиной).
2. Цепочка шагов 1-7 — сжато; на уровнях 1-2 сразу форма уровня 2, цепочку не раздувать.
3. Ответ: названный оператор разделения/приём и КАК он снимает ФП (компромисс — не ответ).
4. «Экономика чисел» — если ответ утверждает экономику; реестр минусов — каждый минус самого
   решения, у перенесённых пунктов самая дешёвая проверка.
5. Handoff — только при выходе за границу: метод / вопрос / фальсифицируемый критерий.

## Границы применимости ядра (честная область, не провал)

Ядро покрывает классы tech/soft/org (доказано кейсами), но НЕ является полным ответом на:
- **уровень 5**: нужное физическое явление ещё не открыто — ядро даёт навигацию и честно
  очерчивает границу науки, но не создаёт знание;
- **оптимизация без второй стороны** (один критерий, нет анти-критерия) — это математика/ML,
  раздувать до противоречия нельзя (см. RED-кейс);
- **игровой конфликт**: responsive opponent перестраивается на каждое твоё решение — ядро
  даёт форму решения, исход определяет теория игр/переговоры; называть это вслух;
- **проверка нужности** (demand/приёмка): ядро генерирует форму решения, но не доказывает,
  что оно нужно владельцу/рынку; воля людей и приёмка — вне генерации, внутри — проверок шага 8;
- чистое творчество без противоречия.
Формулировка «не хватает» означает «ещё не покрыто ядром», не «методология не при чём»:
внешние методы подключаются как продолжение, их места перечислены выше.

**Передача за границу (handoff) — обязательна при выходе за любую границу.** Вместо
«это не ТРИЗ» передаётся с адресом, тремя строками: (1) метод за границей; (2) конкретный
вопрос, который ядро ему задаёт; (3) критерий прохождения — фальсифицируемый, с числами
где возможно. Пример: «mechanism design: есть ли у какой-либо из сторон выигрыш от
одностороннего отступления от „остаться на рельсах“; проход: нет на числах пилота».
Передача без
критерия не считается: решение на этой части не принято, а повешено. Каждое число критерия —
со способом измерения (числитель/знаменатель) и baseline; если baseline по истории неизмерим
(прошлое не размечало нужное событие) — параллельная контрольная рука, не «раньше было».
Вердикт маппится на каждое число отдельно (провал → допущение), а не «всё не принято» одним
словом. Если число можно «держать», реже совершая меряемое действие (90% исполнения обещаний
редкими обещаниями) — критерий включает монитор частоты этого действия (проверено раундом 2
цепочки, tests/RESULTS.md). Для приёмки/спроса вопрос передаётся скиллу `demand-validation`.
**Строка-требование «экономика чисел»:** если ответ утверждает «закроет дыру / окупится /
потянет / хватит» — это арифметика, а не прилагательное: формула, ≤3 числовых входа,
каждый помечен факт / измерение / допущение. Утверждение без арифметики — надежда: оно
уходит в реестр минусов с самой дешёвой проверкой, а не в решение.

**Современные параметры противоречия** (латентность, фантомная метрика, форма обещания,
устойчивость правила к обходу) — стартовые связки в `modern-overlay.md` [Н]: после redir
bridge-org, до «40 напрямую»; связка сужает поиск, не заменяет ФП.

## Несколько сцепленных ТП в одной системе

Полный цикл шагов 1-8 проходит только ГЛАВНОЕ ТП — то, которое ограничивает главное полезное
действие системы. Вторичные ТП обычно рождаются из компромиссных попыток вокруг главного и
сжимаются или растворяются после его разрешения (проверь это первым). Каждый оставшийся ТП
оформляется явно: либо своя короткая цепочка ФП/разделение, либо «отложить» с самой дешёвой
эмпирической проверкой (шаг 8). Решение, требующее выйти за границу системы, — не разрешение
противоречия, а смена системы достаточной полноты: это другой цикл, не этот.

## Mini-example (classic «горячая линия»)

Lines dozens, one operator, caller who waits hangs up; forbid: new staff, new devices.
ТП: отвечая одному (A=время оператора), теряем остальных (B=потерянные звонки).
ФП: оператор должен одновременно отвечать всем и не должен отвечать никому из них.
ИКР: звонок "обслуживается сам", оператор тратит время только на суть.
Разделение во времени + приём 24 «посредник» + приём 13 «наоборот»: звонящие выстраиваются в
живую очередь (переключение линий по времени), оператор отвечает на один звонок, всех остальных
"ведёт" то, что уже есть на линии — ожидание превращается в очередь, звонок не сброшен, новой
техники нет. (Level-3 answer; stronger variants keep the same chain: ИКР → ФП → разделение.)
Реестр минусов: очередь слышна звонящему (раньше — молчание); дисциплина очереди держится
правилом, а не техникой; следующая задача — досрочный сброс в начале очереди.

## Common mistakes

| Mistake | What TRIZ requires |
|---|---|
| Brainstorm a list of ideas | Follow the ordered chain: ИКР → ТП → ФП → операторы |
| "Balanced compromise" as the best answer | Resolve the contradiction; a compromise pays with the worsening side |
| Solutions that break the stated constraints | Step 1 constraints are absolute; verify in step 8 |
| Stopping at the first working idea | Check distance to ИКР; the strongest answers have ~zero new elements |
| Skipping ФП because it looks absurd | Absurdity of ФП is the sign of a real inventive level; that's the work |
| Applying principles by association | Take them from the matrix cell or from the ФП separation, and name which one worked |
| Optimizing a human operation without checking transfer | Step 5 transfer gate: who else can carry the function (self-service, the object "speaks of itself", existing super-system) — only then the human |
| Treating "no new staff" as "no automation" | Constraints are read literally (step 8); the ban names its object |
| One linear pass as final | Failed attack in step 8 → second pass over steps 3-5 with changed carrier/zone/level |
| Presenting the answer as pure gain | Step 8 ledger: name every minus/limitation the decision itself causes; the unsaid price = an incomplete answer |
| Force-fitting the matrix onto org/business contradictions | Router шаг 0: org class — declare matrix/веполь not applicable, work 40 directly (CASE-5) |
| Performing a skipped tool "for completeness" | A skipped pack is announced in one line ("не применим, шаг 7"), never faked |

## Каталог антипаттернов (чек-лист атаки шага 8 — пройтись по имени)

| Имя | Что это | Где лечится |
|---|---|---|
| Компромисс под видом разрешения | «чуть-чуть и того, и другого», обе ветки ТП остаются ухудшенными | шаг 3: ТП убивает компромисс формулировкой |
| Рояль в шкафу | решение уже существует у носителя, но не извлечено (объявить и отдельная процедура) | шаг 7 ресурсы, ИКР-носитель |
| Автоматизация неисполняемого | план/инструмент покупается или строится, хотя текущий план никто не выполняет (урок CASE-4) | transfer gate шага 5 |
| Оптимизация носителя без переноса | «натренируем/усилим текущего исполнителя» вместо проверки, кто ещё может нести функцию | transfer gate шага 5 |
| Фантомная метрика | отклик/рейтинг, откалиброванный по самому дефекту (завыщенное ETA -> «жалоб нет», CASE-14) | шаг 8: чем измерено, кто калибровал |
| Надежда под видом арифметики | «закроет/окупится/потянет» без формулы и маркировки входов | строка-требование «экономика чисел» |

## Files (паки)

- `SKILL.md` — ядро + роутер (этот файл)
- `principles-40.md` [К] — 40 приёмов (полный список, с примерами Альтшуллера)
- `matrix.md` [К] — таблица 39×39 + 39 параметров (эталон `tests/matrix-canonical.txt`)
- `reference.md` — ИКР-уровни, законы развития ТС, веполь, стандарты, ресурсы, АРИЗ-скелет, источники
- `effects.md` [Н] — эффект-пак: эффект → что даёт → связанные приёмы (шаг 5, уровень 4-5)
- `bridge-org.md` [Н] — орг/бизнес/софт-пак: маппинг параметров + деловая переработка приёмов
- `modern-overlay.md` [Н] — современные параметры противоречий: связки только из доказанных кейсов
- `intake.md` [Н] — входной пакет: сырой человеческий текст → паспорт задачи (шаг 0 роутера)
- `FORK.md` — модель наслоения [К]/[Н], источники современного слоя, лицензионные границы
- `check.ps1` + `check-matrix.ps1` + `tests/` — цикл самосовершенствования: детерминированный
  гейт, офлайн-сверка матрицы с локальным эталоном (повторные скачивания сайта запрещены без
  явного решения), поведенческие кейсы с рубриками, журнал результатов (протокол: красный
  тест первым, контаминация кейсов)
