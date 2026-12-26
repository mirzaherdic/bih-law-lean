import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2462 (rejected): no step after five years from the breach (rulebook čl. 76 st. 6) and two years from learning of a serious breach and its author (Zakon o Upravi za indirektno oporezivanje čl. 62 st. 2, 6) are two limits that can both be kept

Formalized in MH-1850.

Pravilnik o disciplinskoj i materijalnoj odgovornosti zaposlenih u Upravi za indirektno oporezivanje (Službeni glasnik BiH 6/20) čl. 76 st. 6: 'Ukoliko postoje objektivne okolnosti koje utiču na
preduzimanje radnji iz ovog člana, tok zastare se prekida, s tim što se propisane radnje ne mogu preduzimati po isteku roka od pet godina od dana činjenja povrede službene dužnosti.'

Zakon o Upravi za indirektno oporezivanje (89/05) čl. 62 st. 2: 'Pokretanje disciplinskog postupka za težu povredu službene dužnosti zastarijeva u roku od dvije godine od dana saznanja za povredu i
učinioca.' St. 6: 'Ako postoje objektivne okolnosti koje utiču na preduzimanje radnji iz ovog člana, tok zastarjelosti se prekida.'

Both articles bar a step after a time; neither orders or grants one before it. The law is silent on an outer limit, and its čl. 57 st. 4 leaves the rulebook the 'disciplinski postupak, rokovi'. The five
years are read here in their widest sense, as binding also without an interruption, which is the reading most favourable to a conflict.

Conduct: whether the procedure for a serious breach is started.
-/

namespace BihLaw.Findings.Bih2462

/-- A serious breach and the day on which the Authority considers starting the procedure. -/
structure Case where
  /-- Days since the breach. -/
  sinceBreach : Nat
  /-- Days since the breach and its author became known, without the time before an interruption (st. 6). -/
  sinceKnown : Nat
  deriving Repr

/-- Rulebook čl. 76 st. 6: no step after five years from the breach. -/
def fiveYears : Norm Case Bool :=
  { source := { jurisdiction := .state, rank := .bylaw,
                act := "Pravilnik o disciplinskoj i materijalnoj odgovornosti zaposlenih u Upravi za indirektno oporezivanje",
                gazette := "Službeni glasnik BiH 6/20", article := "čl. 76 st. 6" }
    scope := fun _ => True
    deontic := .duty fun s started => started = true → s.sinceBreach ≤ 5 * 365 }

/-- Law čl. 62 st. 2 and 6: no start after two years from learning of the breach and its author. -/
def twoYears : Norm Case Bool :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o Upravi za indirektno oporezivanje",
                gazette := "Službeni glasnik BiH 89/05", article := "čl. 62 st. 2, 6" }
    scope := fun _ => True
    deontic := .duty fun s started => started = true → s.sinceKnown ≤ 2 * 365 }

/-- In every case both limits are kept by not starting. -/
theorem not_collide (s : Case) : ¬ Collide fiveYears twoYears s :=
  fun h => h.2.2 false ⟨fun hs => Bool.noConfusion hs, fun hs => Bool.noConfusion hs⟩

/-- Two limits on one step never clash. -/
theorem not_genuine : ¬ GenuineConflict fiveYears twoYears :=
  fun ⟨s, h⟩ => not_collide s h.1

/-- Nor do they make every start unlawful: a breach a year old, known for a month, can be prosecuted under both. -/
theorem start_possible : ∃ s : Case, s.sinceBreach = 365 ∧ s.sinceKnown = 30 ∧ s.sinceBreach ≤ 5 * 365 ∧ s.sinceKnown ≤ 2 * 365 :=
  ⟨⟨365, 30⟩, rfl, rfl, by decide, by decide⟩

end BihLaw.Findings.Bih2462
