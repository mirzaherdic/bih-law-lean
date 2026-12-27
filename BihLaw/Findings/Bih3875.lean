import BihLaw.Defeasible

/-!
# BIH-3875 (rejected): appeal against a decision imposing prison together with a fine of up to 3.000 KM: a single judge (RS Zakon o prekršajima čl. 213 st. 2) vs a panel of three (čl. 213 st. 3)

Decided in MH-2594. Act: Zakon o prekršajima Republike Srpske (63/14, 110/16, 100/17, 90/23), consolidated by hand in `corpus/`; čl. 112 and 213 were never amended.

* Čl. 213 st. 2: 'Po žalbi na rješenje prvostepenog suda kojim je izrečena novčana kazna do 3.000 KM odlučuje sudija pojedinac drugostepenog suda.'
* Čl. 213 st. 3: 'Po žalbama na rješenja prvostepenog suda kojim je izrečena kazna zatvora ili novčana kazna veća od 3.000 KM, drugostepeni sud odlučuje u vijeću sastavljenom od troje sudija …'
* Čl. 112 ('Sastav suda') st. 1: 'Prekršajni postupak u prvom i drugom stepenu vodi sudija pojedinac, osim u slučajevima predviđenim ovim zakonom, kada odlučuje vijeće.' St. 2: 'U prekršajnom postupku odlučuje vijeće u sastavu
  troje sudija, u slučajevima propisanim ovim zakonom, …'
* Čl. 39 st. 1: prison and a fine 'se mogu izreći i zajedno'.

**Why it is no defect.** Read side by side, both paragraphs of čl. 213 take a decision with prison and a small fine (`conflict_without_112`). Čl. 112 st. 1 orders the two forms of the court, also at second instance: the single judge
sits except in the cases for which the law provides a panel. Čl. 213 st. 3 provides one for every decision with a prison sentence, and st. 2, a case of the single judge, does not say that it applies in spite of that. So čl. 112 st. 1 is
an exception of st. 2 wherever st. 3 has its conditions. This is an inference: the clause stands in čl. 112, not in čl. 213 st. 2.
-/

namespace BihLaw.Findings.Bih3875

/-- The first-instance decision appealed against. -/
structure Decision where
  /-- the fine imposed, in KM -/
  fine : Option Nat
  prison : Bool
  deriving Repr, DecidableEq

/-- Who decides on the appeal. -/
inductive Court where
  | singleJudge
  | panel
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o prekršajima Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 63/14, 110/16, 100/17, 90/23", article }

/-- 'kojim je izrečena novčana kazna do 3.000 KM' -/
def SmallFine (d : Decision) : Prop := ∃ f, d.fine = some f ∧ f ≤ 3000

/-- 'kojim je izrečena kazna zatvora ili novčana kazna veća od 3.000 KM' -/
def PrisonOrLargeFine (d : Decision) : Prop := d.prison = true ∨ ∃ f, d.fine = some f ∧ 3000 < f

/-- Čl. 213 st. 2 read alone. -/
def singleAlone : Norm Decision Court :=
  { source := src "čl. 213 st. 2", scope := SmallFine, deontic := .duty fun _ c => c = .singleJudge }

/-- Čl. 213 st. 3. -/
def panel : Norm Decision Court :=
  { source := src "čl. 213 st. 3", scope := PrisonOrLargeFine, deontic := .duty fun _ c => c = .panel }

/-- Čl. 213 st. 2 with čl. 112 st. 1: not in the cases for which the law provides a panel. -/
def single : Norm Decision Court :=
  { singleAlone with exceptions := [{ source := src "čl. 112 st. 1", holds := PrisonOrLargeFine }] }

/-- With čl. 112 st. 1 the panel decides and nothing collides. -/
theorem not_genuine : ¬ GenuineConflict single panel :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => ha.2 _ (List.mem_singleton.2 rfl) hb.1

/-- St. 2 keeps its cases: a decision that imposes only a small fine. -/
theorem single_keeps_cases : single.applies ⟨some 500, false⟩ := by
  refine ⟨⟨500, rfl, by decide⟩, fun e he h => ?_⟩
  cases he with
  | tail _ he => cases he
  | head =>
    cases h with
    | inl h => cases h
    | inr h => obtain ⟨f, hf, hl⟩ := h; cases hf; exact absurd hl (by decide)

/-- The reading not taken: čl. 213 read without čl. 112. A decision with 20 days of prison and a fine of 500 KM falls under both paragraphs, and their conditions cross. -/
theorem conflict_without_112 : GenuineConflict singleAlone panel := by
  refine ⟨⟨some 500, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨500, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl (Or.inl rfl),
     fun c h => Court.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨some 500, false⟩) ⟨500, rfl, by decide⟩ ?_)
      (not_moreSpecific_of (t := ⟨none, true⟩) (Or.inl rfl) ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · intro h
    cases h with
    | inl h => cases h
    | inr h => obtain ⟨f, hf, hl⟩ := h; cases hf; exact absurd hl (by decide)
  · intro ⟨_, hf, _⟩
    cases hf

end BihLaw.Findings.Bih3875
