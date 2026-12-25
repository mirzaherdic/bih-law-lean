import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1727, cross-check (MH-1532)

Second formalization, written without reading `BihLaw.Findings.Bih1727` or the finding's explanation
(docs/method/cross-check.md). Written from the claim and the text in
`corpus/state/zakon-o-putnim-ispravama-bosne-i-hercegovine/`.

**The law.** Zakon o putnim ispravama Bosne i Hercegovine, čl. 29:

* st. 1, first sentence: "Pasoš za državljane Bosne i Hercegovine izdaje se sa rokom važenja od deset godina."
* st. 1, second sentence: "Državljaninu koji nije navršio tri godine starosti pasoš se izdaje s rokom važenja od
  tri godine, a državljaninu u dobi od tri godine do osamnaest godina starosti s rokom važenja od pet godina."
* st. 2: diplomatic and official passports, five years (other documents: čl. 4 st. 1; outside this pair).
* st. 3: "Državljaninu koji ima status raseljenog lica i ima prijavljeno boravište pasoš se izdaje sa rokom
  važenja od dvije godine."
* st. 4: "Državljaninu kojem se privremeno ne mogu uzeti otisci prstiju izdat će se pasoš s kraćim rokom
  važenja, …": an exception to both.

**The collision.** A child who has the status of a displaced person and a registered residence
('prijavljeno boravište'). By age the passport is valid for three or five years, by status for two. St. 3 has no
age limit, and st. 1's second sentence does not leave out displaced children.

**Priority.** One act. The conditions cross: a child need not be displaced and a displaced person need not be a
child, so neither is *lex specialis* to the other. No clause orders them. Both are special to the first sentence of
st. 1, which is why an adult displaced person is no conflict (`settled_adult_rule`).

**Reading.** 'Izdaje se s rokom važenja od X' fixes the validity at X; it is not a maximum (čl. 10 st. 5 says 'ne
može biti duži od' where the law means one).
-/

namespace BihLaw.Findings.Bih1727CrossCheck

open BihLaw

/-- An ordinary passport (čl. 4 st. 1 'pasoš') to be issued to a citizen of BiH. -/
structure Situation where
  /-- completed years of age -/
  age : Nat
  /-- has the status of a displaced person ('status raseljenog lica') -/
  displaced : Bool
  /-- has a registered residence ('prijavljeno boravište') -/
  registeredResidence : Bool
  /-- fingerprints temporarily cannot be taken (st. 4) -/
  fingerprintsTemporarilyImpossible : Bool
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o putnim ispravama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13",
    article }

/-- čl. 29 st. 4: a shorter validity where fingerprints temporarily cannot be taken. -/
def fingerprints : Exception Situation :=
  { source := src "čl. 29 st. 4", holds := fun s => s.fingerprintsTemporarilyImpossible = true }

/-- čl. 29 st. 1, second sentence. Condition: a citizen under eighteen. Validity in years: three for one who has not
completed three years of age, five from three to eighteen. -/
def byAge : Norm Situation Nat :=
  { source := src "čl. 29 st. 1",
    scope := fun s => s.age < 18,
    exceptions := [fingerprints],
    deontic := .duty fun s years => years = if s.age < 3 then 3 else 5 }

/-- čl. 29 st. 3. Conditions: the status of a displaced person *and* a registered residence. Validity: two years. -/
def byStatus : Norm Situation Nat :=
  { source := src "čl. 29 st. 3",
    scope := fun s => s.displaced = true ∧ s.registeredResidence = true,
    exceptions := [fingerprints],
    deontic := .duty fun _ years => years = 2 }

/-- čl. 29 st. 1, first sentence: ten years, for citizens in general. -/
def generalRule : Norm Situation Nat :=
  { source := src "čl. 29 st. 1",
    scope := fun _ => True,
    exceptions := [fingerprints],
    deontic := .duty fun _ years => years = 10 }

theorem not_excepted {s : Situation} (h : s.fingerprintsTemporarilyImpossible = false) :
    ∀ e ∈ [fingerprints], ¬ e.holds s := by
  intro e he
  cases he with
  | head =>
    intro hh
    have hh' : s.fingerprintsTemporarilyImpossible = true := hh
    rw [h] at hh'
    cases hh'
  | tail _ h => cases h

/-- Every displaced child with a registered residence is a case of the collision, below three years and above. -/
theorem collide (s : Situation) (hage : s.age < 18) (hd : s.displaced = true)
    (hr : s.registeredResidence = true) (hf : s.fingerprintsTemporarilyImpossible = false) :
    Collide byAge byStatus s := by
  refine ⟨⟨hage, not_excepted hf⟩, ⟨⟨hd, hr⟩, not_excepted hf⟩, ?_⟩
  intro years ⟨h1, h2⟩
  have h1' : years = if s.age < 3 then 3 else 5 := h1
  have h2' : years = 2 := h2
  split at h1' <;> omega

theorem unsettled : ¬ Settled byAge byStatus ∧ ¬ Settled byStatus byAge := by
  refine unsettled_within_act_of_incomparable (a := byAge) (b := byStatus) rfl ?_ ?_
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro ⟨h, _⟩
    have h' := (h ⟨10, false, true, false⟩ (show (10 : Nat) < 18 by decide)).1
    cases h'
  · intro ⟨h, _⟩
    exact absurd (h ⟨40, true, true, false⟩ ⟨rfl, rfl⟩) (show ¬ (40 : Nat) < 18 by decide)

/-- A fourteen-year-old citizen with the status of a displaced person and a registered residence, whose fingerprints
can be taken (from twelve on they are, čl. 19c st. 4): čl. 29 st. 1 gives a passport valid for five years, st. 3 one
valid for two. -/
theorem conflict : GenuineConflict byAge byStatus :=
  ⟨⟨14, true, true, false⟩, collide _ (by decide) rfl rfl rfl, unsettled⟩

/-- The same below three years of age: three years against two. -/
theorem conflict_under_three : GenuineConflictAt byAge byStatus ⟨1, true, true, false⟩ :=
  ⟨collide _ (by decide) rfl rfl rfl, unsettled⟩

/-- Control: against the ten-year rule of the first sentence st. 3 is *lex specialis*; an adult displaced person
is no conflict. -/
theorem settled_adult_rule : Settled byStatus generalRule :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨40, false, false, false⟩, trivial, fun h => by cases h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih1727CrossCheck
