// Unit gate for inventive-trigger RULES (persisted from TEMP where the 2026-11-25 run
// lived and died). Phrases mirror TRIGGER-DICT.md: every "в regex" row gets a positive
// sample, every rejected-noise row gets a negative control. Positives deliberately use
// inflected Cyrillic: JS \b/\w are ASCII-only and the pre-fix regex silently never
// matched them (TRIGGER-DICT.md "Ловушка JS-регекспов").
import test from "node:test";
import assert from "node:assert/strict";
import { RULES } from "../index.js";

const re = (skill) => RULES.find((r) => r.skill === skill)?.re;
const inv = re("inventive-problem-solving");
const dem = re("demand-validation");

test("rules shape", () => {
  assert.equal(RULES.length, 2);
  assert.ok(inv instanceof RegExp);
  assert.ok(dem instanceof RegExp);
});

const INV_POS = [
  "НАХОДКА (blocker): нет фикса апстрима",
  "это блокер и блокатор процесса",
  "противоречие между сроками и качеством",
  "прежние противоречия не учтены",
  "ИКР: узел сам гасит пульсацию",
  "приёмы Альтшуллера не подходят",
  "вепольный анализ не применим",
  "substance-field analysis не соберёшь",
  "contradiction matrix пуста в этой клетке",
  "ideal final result по Альтшуллеру",
  "улучшить без ухудшения цены",
  "не ухудшая пропускной способности",
  "не жертвуя надёжностью",
  "без потерь качества",
  "without worsening latency",
  "замкнутый круг согласований",
  "заколдованный круг виз",
  "компромисс между скоростью и приёмкой",
  "нет денег на новых людей",
  "не хватает времени на разбор",
  "метрики зелёные, а протечки растут",
  "мы в тупике",
  "paywall на источнике",
  "стена оплаты в справочнике",
  "задача про три э и з",
];

const DEM_POS = [
  "примут ли оператора это решение",
  "будет ли спрос на сервис",
  "будут ли пользоваться функцией",
  "будут ли платить за модуль",
  "хотят ли клиенты доплатить",
  "готовы ли платить за ранний доступ",
  "проверка спроса на фичу",
  "нужна проверка спроса перед релизом",
  "есть ли спрос на пилот",
  "стоит ли запускать пилот",
  "стоит ли внедрять регламент",
  "стоит ли разрабатывать модуль",
  "запускать ли сейчас",
  "внедрять ли сразу",
  "окупится ли замена",
  "нужно ли это сегменту",
  "приёмка решения руководителем",
  "без приёмки регламента",
  "demand validation для функции",
  "validate demand before rollout",
  "will customers pay for this",
  "product-market fit вопрос",
];

for (const s of INV_POS) {
  test(`inventive matches: ${s}`, () => assert.match(s, inv));
}
for (const s of DEM_POS) {
  test(`demand matches: ${s}`, () => assert.match(s, dem));
}

// Noise documented as rejected in TRIGGER-DICT.md: must match NEITHER rule,
// otherwise every doc page mentioning them pays tokens for a needless skill body.
const NEG_BOTH = [
  "задача в статусе BLOCKED",
  "блокировка лимита API",
  "deadlock на Expect-100-continue",
  "обходной путь (workaround) для бага",
  "оптимальный компромисс (рекомендуется)",
  "конверсия лендинга выросла",
  "retention и удержание данных в бэкапе",
  "MVP собран за неделю",
  "аналитика использования не собрана",
  "икра в холодильнике",
  "обычный прогресс по плану",
];

for (const s of NEG_BOTH) {
  test(`noise rejected by both: ${s}`, () => {
    assert.doesNotMatch(s, inv);
    assert.doesNotMatch(s, dem);
  });
}
