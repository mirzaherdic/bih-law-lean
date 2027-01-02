import BihLaw.Defeasible

/-!
# BIH-4304: service between 23 April and 23 December 1996 and the rights of defenders in Unsko-sanski kanton

Formalized in MH-3739. The federal side is read as in BIH-4482 (Zapadnohercegovački kanton, certified).

FBiH Zakon o pravima branilaca i članova njihovih porodica (33/04 to 6/26; paragraphs by position):
* čl. 2 st. 1: 'Braniocima … smatraju se pripadnici Armije Republike Bosne i Hercegovine, Hrvatskog vijeća obrane i policije …, a koji su učestvovali u odbrani suvereniteta i cjelovitosti
  Bosne i Hercegovine …, od 18.09.1991. do 23.12.1996. godine, odnosno do prestanka neposredne ratne opasnosti i koji su demobilizirani rješenjem nadležnog vojnog organa, kao i lice koje je
  učestvovalo u pripremi za odbranu i u odbrani Bosne i Hercegovine.'
* čl. 2 st. 5: 'Pojmovi i definicije iz ovog člana koriste se i primjenjuju kod regulisanja prava i pogodnosti u svim oblastima i nivoima vlasti koje se tiču branilaca …'

Unsko-sanski kanton, Zakon o dopunskim pravima branilaca i članova njihovih porodica (VB; 31/20 to 13/26):
* čl. 1 st. 4: 'Pod učešćem u odbrani Bosne i Hercegovine, u smislu ovog Zakona smatra se učešće u oružanom otporu i djelovanje koje je u direktnoj vezi sa pružanjem otpora tokom perioda od
  18. 09. 1991. do 22. 04. 1996. godine, pod uslovom da ne postoje okolnosti iz člana 36.' of the federal law.
* čl. 2 st. 1: 'Braniocem … smatra se pripadnik' of the same forces 'koji je učestvovao u odbrani …' from 18. 9. 1991 to 23. 12. 1996, 'odnosno do prestanka neposredne ratne opasnosti'.
* čl. 44 st. 1: the rights go by 'rješenja o priznatom statusu u skladu sa odredbama Federalnog zakona' or a decision under the cantonal law; st. 2: 'Ministar Ministarstva donosi poseban propis za
  priznavanje statusa'.

**Who is bound.** The federal st. 5 speaks of regulating rights. The witness is the minister who makes the rules on status (VB čl. 44 st. 2), so the narrow reading of BIH-4482 is enough.

**Readings taken, each open.**
* VB čl. 1 st. 4 governs the word 'učestvovao' in čl. 2 st. 1 too ('u smislu ovog Zakona'). But čl. 2 st. 1 prints the later date itself; if its own dates prevail for the 'branilac', as the special rule,
  and čl. 1 st. 4 keeps the other cases, nothing collides (`no_collision_if_own_dates_prevail`). This is the main doubt: on the reading taken, the date in čl. 2 st. 1 is dead.
* The period runs to 23. 12. 1996. If the end of the immediate danger of war is the limit and fell by 22. 4. 1996, the periods meet (`no_collision_if_danger_ended_by_april`). The day is not in the corpus.
* A decision on status under the federal law opens the cantonal rights (čl. 44 st. 1). If that is an exception of čl. 1 st. 4, nothing collides for whoever has one (`no_collision_with_federal_decision`).
-/

namespace BihLaw.Findings.Bih4304

open BihLaw

/-- A former member of the forces named in both laws, and a rule on who is a defender. Days as `YYYYMMDD`. -/
structure Case where
  /-- the rule is made by a body that regulates rights of defenders -/
  makesRules : Bool
  /-- the rights are those of the cantonal law -/
  underCantonalLaw : Bool
  memberOfForces : Bool
  /-- took part in the defence from this day -/
  start : Nat
  /-- to this day -/
  stop : Nat
  demobilised : Bool
  /-- took part in preparing the defence and in the defence (second half of st. 1) -/
  preparedAndDefended : Bool
  /-- circumstances of čl. 36 of the federal law -/
  article36 : Bool
  /-- has a decision on status under the federal law -/
  federalDecision : Bool
  deriving Repr

/-- Took part on some day from 18. 9. 1991 to `last`. -/
def Case.tookPartUntil (last : Nat) (s : Case) : Prop := s.start ≤ last ∧ 19910918 ≤ s.stop ∧ s.start ≤ s.stop

/-- 'Branilac' by federal čl. 2 st. 1, for a period that ends on `last`. -/
def Case.defender (last : Nat) (s : Case) : Prop :=
  (s.memberOfForces = true ∧ s.tookPartUntil last ∧ s.demobilised = true) ∨ s.preparedAndDefended = true

/-- Whether the rule counts the person as a defender. -/
abbrev Counts := Bool

/-- Federal čl. 2 st. 1 and 5 (quoted above). Condition encoded: the body regulates rights of defenders; `last` is the end of the period. Compliant: who is a 'branilac' and not barred by čl. 36 is counted. -/
def federalTerm (last : Nat) : Norm Case Counts :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima branilaca i članova njihovih porodica"
        gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26", article := "čl. 2 st. 1, 5" }
    scope := fun s => s.makesRules = true
    deontic := .duty fun s c => s.defender last ∧ s.article36 = false → c = true }

def cantonSrc (a : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o dopunskim pravima branilaca i članova njihovih porodica"
    gazette := "Službeni glasnik Unsko-sanskog kantona 31/20, 9/23, 27/23, 15/25, 13/26", article := a }

/-- VB čl. 1 st. 4, for the 'branilac' of čl. 2 st. 1 (quoted above), with a period that ends on `last`. Condition encoded: the rights are those of this law. Compliant: only who took part in the defence in
that period, without the circumstances of čl. 36, is counted. -/
def cantonalTermUntil (last : Nat) : Norm Case Counts :=
  { source := cantonSrc "čl. 1 st. 4, čl. 2 st. 1"
    scope := fun s => s.underCantonalLaw = true
    deontic := .duty fun s c => c = true → s.tookPartUntil last ∧ s.article36 = false }

def cantonalTerm : Norm Case Counts := cantonalTermUntil 19960422

/-- Joined the Army in May 1996, was wounded clearing mines in the summer, demobilised by decision in November 1996. -/
def soldier : Case :=
  { makesRules := true, underCantonalLaw := true, memberOfForces := true, start := 19960506, stop := 19961115, demobilised := true, preparedAndDefended := false
    article36 := false, federalDecision := false }

/-- Witness: the minister makes the rules on status under čl. 44 st. 2. By the federal definition they have to count this soldier; by čl. 1 st. 4 the soldier did not take part in the defence. That service in those
months can be taking part in the defence is assumed, as the federal law's own period does. -/
theorem conflict : GenuineConflict (federalTerm 19961223) cantonalTerm := by
  refine ⟨soldier, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro c ⟨h₁, h₂⟩
  have hc : c = true := h₁ ⟨Or.inl ⟨rfl, ⟨by decide, by decide, by decide⟩, rfl⟩, rfl⟩
  exact absurd (h₂ hc).1.1 (by decide)

/-! ## Controls -/

/-- For whoever took part by the last day of both rules nothing collides. -/
theorem no_collision_if_periods_meet (last : Nat) (s : Case) (hp : s.preparedAndDefended = false) :
    ¬ Collide (federalTerm last) (cantonalTermUntil last) s := by
  intro hc
  by_cases h : s.defender last ∧ s.article36 = false
  · refine hc.2.2 true ⟨fun _ => rfl, fun _ => ⟨?_, h.2⟩⟩
    rcases h.1 with h' | h'
    · exact h'.2.1
    · rw [hp] at h'; exact Bool.noConfusion h'
  · exact hc.2.2 false ⟨fun h' => absurd h' h, fun h' => Bool.noConfusion h'⟩

/-- The reading not taken: for the 'branilac' the canton's own čl. 2 st. 1, with its date of 23. 12. 1996, prevails over čl. 1 st. 4. -/
theorem no_collision_if_own_dates_prevail (s : Case) (hp : s.preparedAndDefended = false) :
    ¬ Collide (federalTerm 19961223) (cantonalTermUntil 19961223) s :=
  no_collision_if_periods_meet _ s hp

/-- The reading not taken: the federal period ended with the immediate danger of war, on 22. 4. 1996. -/
theorem no_collision_if_danger_ended_by_april (s : Case) (hp : s.preparedAndDefended = false) :
    ¬ Collide (federalTerm 19960422) cantonalTerm s :=
  no_collision_if_periods_meet _ s hp

/-- The reading not taken: čl. 44 st. 1 lifts čl. 1 st. 4 for whoever has a decision on status under the federal law. -/
theorem no_collision_with_federal_decision (s : Case) (h : s.federalDecision = true) :
    ¬ Collide (federalTerm 19961223)
      { cantonalTerm with exceptions := [{ source := cantonSrc "čl. 44 st. 1", holds := fun s => s.federalDecision = true }] } s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

end BihLaw.Findings.Bih4304
