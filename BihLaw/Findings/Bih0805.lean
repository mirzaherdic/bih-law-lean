import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-0805: severance of a ŽZH police officer dismissed as surplus, before 1 June 2026, with exactly 15 years of service, all as a police officer: nine monthly salaries (Zakon o policijskim službenicima čl. 92 st. 2) vs twelve (čl. 92 st. 3)

Zakon o policijskim službenicima Županije Zapadnohercegovačke (ZPS; Narodne novine Županije Zapadnohercegovačke 8/07, with
the amending laws to 2/25 applied in `corpus/`, none of which touches čl. 92) and Zakon o plaćama i naknadama policijskih
službenika Županije Zapadnohercegovačke (pay law; 14/26). Formalized in MH-805.

The provisions.
* ZPS čl. 92 st. 1: an officer dismissed as surplus has a severance of six monthly salaries. St. 2: 'Policijski službenik
  koji ima 10-15 godina radnog staža ima pravo na otpremninu u iznosu od 9 mjesečnih plaća.' St. 3: 'Otpremnina iz stavka 1.
  ovoga članka iznosi 12 mjesečnih plaća za policijske službenike koji imaju najmanje 15 godina radnoga staža kao policijski
  službenici.'
* Pay law čl. 37, read in the gazette (14/26 p. 852): 'a primjenjivati će se od 1. lipnja 2026.godine'.
* Pay law čl. 19 (five monthly salaries up to 15 years of pensionable service, ten above), čl. 35 a) ('Danom početka
  primjene ovoga Zakona prestaju važiti: a) odredbe Zakona o policijskim službenicima … koje se odnose na plaće, dodatke i
  ostale naknade ako su drugačije uređene ovim Zakonom') and čl. 36 (procedures begun before that day finish under the
  rules they were begun under): held in `corpus/` in the **words of the Government's bill**. The gazette pages with čl. 19 and 35 (847–851) were not found,
  three amendments of unknown content were adopted, and of čl. 36 only the last line was read in the gazette.

**What is proved, and what is not.** The conflict is proved for a dismissal before 1 June 2026 (`conflict`). It needs
nothing of the unread pages: the only fact of the pay law it uses is the day of čl. 37. BIH-0711 (Zeničko-dobojski) and
BIH-0760 (Srednjobosanski), the same two paragraphs, were rejected because pay laws read in the gazette had ended them
years ago. Here the same result, for dismissals and procedures from 1 June 2026 on, follows only **if** čl. 19 and 35 a)
were adopted as in the bill (`not_genuine_since`, with that as its hypothesis). A text that was not read cannot carry a
rejection, so the finding stays, limited in its title to the earlier dismissals. If the pages confirm the bill, it is
to be judged as BIH-0711 and BIH-0760 were.

Readings the proof rests on.
* '10-15 godina' includes both ends, as a range written with a dash does. Read as 'from 10 to below 15' it leaves exactly
  15 years to st. 3 alone (`apart_if_exclusive`); that is the finding's doubt.
* St. 2 counts any service, st. 3 only service as a police officer. The witness's service is all of the second kind.
* One severance is paid for one dismissal; st. 2 and 3 fix its amount, not a minimum.

What does not decide it. One act and one date. Neither paragraph is the narrower: 12 years fall under st. 2 only, 20 years
as a police officer under st. 3 only. Neither yields to the other, and the ZPS has no most-favourable-right clause (čl. 97
applies the labour law only 'ukoliko nije drugačije određeno ovim Zakonom'; čl. 19 st. 3 of the federal Zakon o radu does
not choose between two paragraphs of one cantonal law).

Modelling choices. Situation: an officer dismissed as surplus, by service in whole months, with the day of the dismissal and
the day the procedure for the severance was begun. Conduct: the number of monthly salaries paid. The end of the two
paragraphs is an `Exception` of each, sourced to pay law čl. 35 a).
-/

namespace BihLaw.Findings.Bih0805

open BihLaw

/-- A police officer dismissed as surplus. -/
structure Officer where
  /-- Dismissed as surplus in accordance with the law (čl. 68 st. 5, čl. 92 st. 1). -/
  dismissedAsSurplus : Bool
  /-- Months of service of any kind ('radni staž', st. 2). -/
  service : Nat
  /-- Months of service as a police officer ('radni staž kao policijski službenici', st. 3). -/
  policeService : Nat
  /-- The day of the dismissal. -/
  dismissed : Date
  /-- The day the procedure for the severance was begun (pay law čl. 36). -/
  begun : Date
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o policijskim službenicima Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 8/07, 16/07, 13/08, 17/08, 12/15, 4/18, 21/21, 29/21, 27/23, 2/25",
    article }

def paySrc (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 14/26", article }

/-- Pay law čl. 37, read in the gazette: "a primjenjivati će se od 1. lipnja 2026.godine". -/
def payLawApplies : Date := ⟨2026, 6, 1⟩

/-- The gap in the source history: whether the adopted čl. 19 and 35 a) end ZPS čl. 92 st. 2 and 3 as the bill's do. The
words are the bill's. `conflict` does not use it. -/
def endedAsInBill : OpenTerm Officer :=
  { term := "odredbe Zakona o policijskim službenicima … koje se odnose na plaće, dodatke i ostale naknade ako su drugačije uređene ovim Zakonom"
    source := paySrc "čl. 35 a)"
    decidedBy := "the gazette text of čl. 19 and 35 (Narodne novine Županije Zapadnohercegovačke 14/26, pp. 847–851)"
    why := "only the Government's bill was read; the Assembly adopted three amendments whose words were not found" }

/-- Pay law čl. 35 a), in the bill's words: "Danom početka primjene ovoga Zakona prestaju važiti: a) odredbe Zakona o
policijskim službenicima Županije Zapadnohercegovačke … koje se odnose na plaće, dodatke i ostale naknade ako su drugačije
uređene ovim Zakonom", with čl. 36: "Svi postupci za ostvarivanje naknada i drugih materijalnih prava započeti prije
početka primjene ovoga Zakona, okončat će se po odredbama propisa po kojim su započeti." If adopted so, it takes a dismissal
from that day on, with a procedure begun from that day on, out of ZPS čl. 92 st. 2 and 3. -/
def ended : Exception Officer :=
  { source := paySrc "čl. 35 a)"
    holds := fun s => payLawApplies ≤ s.dismissed ∧ payLawApplies ≤ s.begun ∧ endedAsInBill.Holds s }

/-- ZPS čl. 92 st. 2 (read with st. 1): "Policijski službenik koji ima 10-15 godina radnog staža ima pravo na otpremninu u
iznosu od 9 mjesečnih plaća."

Conditions encoded: dismissed as surplus; 10 to 15 years of service of any kind, both ends included. Exception: `ended`.
Compliant: nine monthly salaries. -/
def nineSalaries : Norm Officer Nat :=
  { source := src "čl. 92 st. 2"
    scope := fun s => s.dismissedAsSurplus = true ∧ 12 * 10 ≤ s.service ∧ s.service ≤ 12 * 15
    exceptions := [ended]
    deontic := .duty fun _ n => n = 9 }

/-- ZPS čl. 92 st. 3: "Otpremnina iz stavka 1. ovoga članka iznosi 12 mjesečnih plaća za policijske službenike koji imaju
najmanje 15 godina radnoga staža kao policijski službenici."

Conditions encoded: dismissed as surplus; at least 15 years of service as a police officer. Exception: `ended`. Compliant:
twelve monthly salaries. -/
def twelveSalaries : Norm Officer Nat :=
  { source := src "čl. 92 st. 3"
    scope := fun s => s.dismissedAsSurplus = true ∧ 12 * 15 ≤ s.policeService
    exceptions := [ended]
    deontic := .duty fun _ n => n = 12 }

/-- Before 1 June 2026 the pay law ends nothing, whatever its unread pages say. -/
theorem not_ended_before {s : Officer} (h : ¬ payLawApplies ≤ s.dismissed) : ¬ ended.holds s :=
  fun he => h he.1

/-- An officer with exactly 15 years of service, all as a police officer, dismissed as surplus on 15 May 2026. -/
def witness : Officer :=
  { dismissedAsSurplus := true, service := 12 * 15, policeService := 12 * 15, dismissed := ⟨2026, 5, 15⟩,
    begun := ⟨2026, 5, 15⟩ }

theorem collide : Collide nineSalaries twelveSalaries witness := by
  have hday : ¬ payLawApplies ≤ witness.dismissed := by decide
  refine ⟨⟨⟨rfl, by decide, by decide⟩, ?_⟩, ⟨⟨rfl, by decide⟩, ?_⟩, ?_⟩
  · intro e he
    simp only [nineSalaries, List.mem_singleton] at he
    subst he
    exact not_ended_before hday
  · intro e he
    simp only [twelveSalaries, List.mem_singleton] at he
    subst he
    exact not_ended_before hday
  · intro n ⟨h1, h2⟩
    simp only at h1 h2
    omega

/-- The witness in words: an officer whose 15 years of service, not a day more, were all spent as a police officer is
dismissed as surplus on 15 May 2026. Fifteen years are within '10-15 godina radnog staža', so čl. 92 st. 2 gives nine
monthly salaries, and are 'najmanje 15 godina radnoga staža kao policijski službenici', so st. 3 gives twelve. One severance
is paid and no number is both. One act, conditions that cross (12 years: st. 2 only; 20 years: st. 3 only), no clause on
priority: the collision is genuine. -/
theorem conflict : GenuineConflict nineSalaries twelveSalaries :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with service := 12 * 12, policeService := 12 * 12 })
        ⟨rfl, by decide, by decide⟩ (fun ⟨_, h⟩ => absurd h (by decide)))
      (not_moreSpecific_of (t := { witness with service := 12 * 20, policeService := 12 * 20 })
        ⟨rfl, by decide⟩ (fun ⟨_, _, h⟩ => absurd h (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The limit of the finding: for a dismissal and a procedure from 1 June 2026 on there is no genuine conflict, if the pay
law's čl. 19 and 35 a) were adopted as in the bill (as in BIH-0711 and BIH-0760). -/
theorem not_genuine_since (s : Officer) (hd : payLawApplies ≤ s.dismissed) (hb : payLawApplies ≤ s.begun)
    (h : Determined [endedAsInBill] s) : ¬ GenuineConflictAt nineSalaries twelveSalaries s :=
  fun hg => not_collide_of_defeated_left
    ⟨ended, List.mem_singleton.mpr rfl, hd, hb, h _ (List.mem_singleton.mpr rfl)⟩ hg.1

/-- The two paragraphs meet at exactly 15 years only (service as a police officer is part of all service). -/
theorem overlap_only_at_fifteen (s : Officer) (hpart : s.policeService ≤ s.service) (ha : nineSalaries.scope s)
    (hb : twelveSalaries.scope s) : s.service = 12 * 15 ∧ s.policeService = 12 * 15 := by
  have h₁ : s.service ≤ 12 * 15 := ha.2.2
  have h₂ : 12 * 15 ≤ s.policeService := hb.2
  omega

/-- Control, the other reading: with '10-15 godina' read as below 15 years, no officer is under both paragraphs. -/
theorem apart_if_exclusive (s : Officer) (hpart : s.policeService ≤ s.service) (h : s.service < 12 * 15) :
    ¬ twelveSalaries.scope s := by
  intro hb
  have h₂ : 12 * 15 ≤ s.policeService := hb.2
  omega

end BihLaw.Findings.Bih0805
