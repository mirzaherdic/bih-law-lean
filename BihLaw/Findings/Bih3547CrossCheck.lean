import BihLaw.Defeasible

/-!
# BIH-3547, second formalization (MH-2528)

Written from the claim and the articles alone. A judge of the Constitutional Court of BiH turns 70 and nobody has been
elected to the seat. Čl. 99a st. 1 of the Court's Rules has the judge go on in office until a successor takes over; čl. VI
st. 1 tač. c of the Constitution has judges serve until the age of 70 and names two exceptions only, resignation and removal.

The conflict rests on reading 'služiće do navršenih 70 godina života' as the end of the service. The Rules read it so
themselves ('prestanak mandata sudije zbog starosne dobi', čl. 99 st. 1 and 4, čl. 99a st. 1).
`no_conflict_if_only_guaranteed_term` shows that nothing collides if the words only secured the office up to that age.
-/

namespace BihLaw.Findings.Bih3547CrossCheck

/-- A person elected judge of the Constitutional Court of BiH, on a given day. -/
structure Situation where
  /-- Appointed after the first composition ('imenovani nakon prvog saziva'); the first judges had five years. -/
  afterFirstComposition : Bool
  /-- Completed years of age. -/
  age : Nat
  /-- The judge has resigned ('podnesu ostavku'; Rules čl. 98 st. 1 tač. a). -/
  resigned : Bool
  /-- The judge was removed for cause by consensus of the others (Rules čl. 98 st. 1 tač. b to e, st. 2). -/
  removed : Bool
  /-- The competent body elected a judge by the day the term ended because of age. -/
  electedInTime : Bool
  /-- A newly elected judge has taken over the duty under čl. 82. -/
  successorTookOver : Bool
  deriving Repr, DecidableEq

/-- Whether the person performs the office of judge. -/
structure Conduct where
  serves : Bool
  deriving Repr, DecidableEq

def rulesSource : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravila Ustavnog suda Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 94/14 (prečišćeni tekst), 47/23, 41/24"
    article := "čl. 99a st. 1" }

def constitutionSource : Source :=
  { jurisdiction := .state, rank := .constitution, act := "Ustav Bosne i Hercegovine"
    gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09"
    article := "čl. VI st. 1 tač. c" }

/-- Čl. 99a st. 1: "Izuzetno, ukoliko nadležni organ ne izabere sudiju do dana prestanka mandata sudije zbog starosne dobi,
taj sudija će nastaviti vršiti sudijsku dužnost sve dok nadležni organ ne izabere novog sudiju u smislu člana 99. ovih
pravila i dok novoizabrani sudija ne preuzme dužnost u skladu sa članom 82. ovih pravila." The term ends because of age only
for a judge appointed after the first composition, at 70. By st. 2 the judge keeps all rights and duties, so may still
resign or be removed (čl. 98): then there is no service to go on with. Čl. 1 of the Rules says that they regulate the procedure "u skladu sa Ustavom": that states
their duty to conform and names no norm that gives way, so `yields` stays empty. -/
def goesOn : Norm Situation Conduct :=
  { source := rulesSource
    scope := fun s => s.afterFirstComposition = true ∧ 70 ≤ s.age ∧ s.electedInTime = false ∧
      s.successorTookOver = false ∧ s.resigned = false ∧ s.removed = false
    deontic := .duty fun _ c => c.serves = true }

/-- "… izuzev ako podnesu ostavku ili budu s razlogom razriješeni na osnovu konsenzusa ostalih sudija." -/
def resignationOrRemoval : Exception Situation :=
  { source := constitutionSource, holds := fun s => s.resigned = true ∨ s.removed = true }

/-- Čl. VI st. 1 tač. c: "Sudije koje će biti imenovani nakon prvog saziva služiće do navršenih 70 godina života, izuzev ako
…": in office before 70, not from 70 on. No exception for a seat that would stay empty. -/
def untilSeventy : Norm Situation Conduct :=
  { source := constitutionSource
    enacted := 19951214
    scope := fun s => s.afterFirstComposition = true
    exceptions := [resignationOrRemoval]
    deontic := .duty fun s c => c.serves = true ↔ s.age < 70 }

/-- The other reading: the words only secure the office up to 70. -/
def securedUntilSeventy : Norm Situation Conduct :=
  { untilSeventy with deontic := .duty fun s c => s.age < 70 → c.serves = true }

/-- A judge of the present composition has turned 70; nobody was elected by that day and nobody has taken over. -/
def witness : Situation :=
  { afterFirstComposition := true, age := 70, resigned := false, removed := false
    electedInTime := false, successorTookOver := false }

theorem goesOn_applies : goesOn.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, Nat.le_refl 70, rfl, rfl, rfl, rfl⟩

theorem untilSeventy_applies : untilSeventy.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  cases he with
  | head => intro h; rcases h with h | h <;> cases h
  | tail _ h => cases h

/-- **BIH-3547.** The judge of the witness must go on in office (Rules čl. 99a st. 1) and must not (Constitution čl. VI
st. 1 tač. c). The Rules rank below the Constitution, so neither their later date nor their narrower case settles it. -/
theorem conflict : GenuineConflict goesOn untilSeventy := by
  refine ⟨witness, ⟨goesOn_applies, untilSeventy_applies, ?_⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c h
  exact absurd (h.2.1 h.1) (show ¬ (70 < 70) by decide)

/-- The Constitution is the norm to apply. -/
theorem constitution_prevails : Prevails untilSeventy goesOn witness :=
  (superior_beats_posterior (a := untilSeventy) (b := goesOn) rfl (by decide) (fun h => h) (fun h => h)
    untilSeventy_applies goesOn_applies).2

/-- Control: nothing collides if the Constitution only secured the office up to 70. -/
theorem no_conflict_if_only_guaranteed_term : ¬ GenuineConflict goesOn securedUntilSeventy := by
  intro ⟨s, hc, _⟩
  exact hc.2.2 ⟨true⟩ ⟨rfl, fun _ => rfl⟩

/-- Control: once a successor has taken over, the Rules keep nobody in office. -/
theorem no_conflict_after_takeover (s : Situation) (h : s.successorTookOver = true) :
    ¬ GenuineConflictAt goesOn untilSeventy s := by
  intro hg
  have h' : s.successorTookOver = false := hg.1.1.1.2.2.2.1
  rw [h] at h'; cases h'

end BihLaw.Findings.Bih3547CrossCheck
