import { existsSync, appendFileSync } from "node:fs";
import { fileURLToPath } from "node:url";

// Kill switch: create this file to disable the trigger without editing config.
const OFF = fileURLToPath(new URL("./OFF", import.meta.url));
// Probe: set INVENTIVE_TRIGGER_PROBE on the SERVER process to log every prompt decision.
const PROBE = process.env.INVENTIVE_TRIGGER_PROBE;

// Deterministic skill attachment on user prompts (same resolution path as an
// explicit @skill-id mention). The skills themselves still declare whether they
// apply and may honestly skip - the trigger only guarantees they are looked at.
// \b and \w are ASCII-only in JS regex: Cyrillic inflection classes use
// [а-яё]*, ambiguous tokens use lookarounds (see TRIGGER-DICT.md for the corpus).
// Exported for the unit gate in test/rules.test.mjs (plugin loads the default export).
export const RULES = [
  {
    skill: "inventive-problem-solving",
    re: /(триз|три э и з|альтшуллер|altshuller|противоречи|(?<![а-яё])икр(?![а-яё])|contradiction matrix|ideal final result|веполь|substance-?field|без ухудшени|не ухудшая|не жертвуя|без потер[а-яё]* качеств[а-яё]*|without worsening|блокер|блокатор|\bblocker\b|paywall|стена оплаты|нет (денег|средств|времени)|не хватает (денег|средств|времени)|no money|метрики? зел|metrics? (is|are) green|тупик|заколдованн[а-яё]* круг|замкнут[а-яё]* круг|компромисс между|двух зол)/i,
  },
  {
    skill: "demand-validation",
    re: /(примут ли|будет ли спрос|будут ли польз|будут ли плат|хотят ли|готов[а-яё]* ли плат|проверк[а-яё]* спроса|есть ли спрос|стоит ли (запуск|внедр|разрабат)|запускать ли|внедрять ли|окупится|нужно ли это|приёмк[а-яё]*|demand validation|validate demand|will (they|customers|users) (use|pay|adopt)|product-?market fit)/i,
  },
];

// Output scan reads only this many most recent messages per admission.
const OUTPUT_SCAN = 12;

export default {
  id: "inventive-trigger",
  async setup(ctx) {
    if (!ctx.session?.hook) return; // pre-V2 binary shares this config - skip silently
    // Skills already in a session's context (attached by us, the user, or seen
    // on an earlier prompt): re-injecting the body every turn is wasted tokens.
    const injected = new Map();
    try {
      await ctx.session.hook("prompt", async (event) => {
        // A throwing prompt hook rejects admission - wrap everything.
        try {
          if (existsSync(OFF)) return;
          const text = String(event.prompt?.text ?? "");
          const ids = (event.prompt.skills ?? []).map((s) => (typeof s === "string" ? s : s?.id));
          const add = (skill) => {
            if (ids.includes(skill)) return;
            event.prompt.skills = [...(event.prompt.skills ?? []), { id: skill }];
            ids.push(skill);
          };
          for (const rule of RULES) if (rule.re.test(text)) add(rule.skill);

          // Output rules: the user may phrase no trigger word while the assistant's
          // own replies do ("метрики зелёные, но ..."). Scan the transcript tail at
          // admission of the next prompt; scan text parts only, not reasoning.
          const seen = injected.get(event.sessionID) ?? new Set();
          injected.set(event.sessionID, seen);
          ids.forEach((id) => seen.add(id));
          try {
            const res = await ctx.session.context({ sessionID: event.sessionID });
            const messages = Array.isArray(res) ? res : (res?.data ?? []);
            const out = messages
              .slice(-OUTPUT_SCAN)
              .filter((m) => m?.type === "assistant")
              .map((m) => (m.content ?? []).filter((c) => c?.type === "text").map((c) => c.text).join(" "))
              .join(" \n ");
            for (const rule of RULES) {
              if (!seen.has(rule.skill) && rule.re.test(out)) {
                add(rule.skill);
                seen.add(rule.skill);
              }
            }
          } catch (err) {
            if (PROBE) appendFileSync(PROBE, JSON.stringify({ contextError: String(err) }) + "\n");
          }
          if (PROBE) appendFileSync(PROBE, JSON.stringify({ ts: Date.now(), added: ids, text: text.slice(0, 80) }) + "\n");
        } catch (err) {
          if (PROBE) appendFileSync(PROBE, JSON.stringify({ hookError: String(err) }) + "\n");
          else console.error("inventive-trigger:", err);
        }
      });
      if (PROBE) appendFileSync(PROBE, JSON.stringify({ setup: "registered" }) + "\n");
    } catch (err) {
      // A broken optional nicety must not break prompt admission on older builds.
      if (PROBE) appendFileSync(PROBE, JSON.stringify({ setupError: String(err) }) + "\n");
      console.error("inventive-trigger: prompt hook registration failed:", err);
    }
  },
};
