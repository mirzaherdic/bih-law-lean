import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0798, cross-check (MH-3701)

Second formalization, written without reading `BihLaw.Findings.Bih0798` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-3701 and the texts in
`corpus/canton-zapadnohercegovacki/zakon-o-zdravstvenoj-zastiti/` and `corpus/fbih/zakon-o-zdravstvenoj-zastiti/`.

**The texts.**

* ŽZH čl. 61 st. 8: "Po isteku mandata ista osoba može, na temelju javnoga oglasa, ponovno biti imenovana za
  ravnatelja u istoj zdravstvenoj ustanovi." Until 23/20 the sentence went on ', ali najviše za još jedno mandatno
  razdoblje'; 23/20 čl. 3 deleted these words.
* FBiH čl. 66 st. 12: "Po isteku mandata isto lice može, na osnovu javnog oglasa, ponovo biti imenovano za direktora u
  istoj zdravstvenoj ustanovi, ali najviše za još jedan mandatni period."
* Both: four-year mandate (st. 7; st. 11), appointed by the board on a public notice (st. 1, 2), for an institution
  founded by the canton with the prior consent of the cantonal minister (st. 3; st. 4).

**Readings.**

* 'Ista osoba' whose mandate has expired is also one whose second mandate has expired. That the canton means no limit
  is shown by the deletion, so the sentence is more than silence about a limit laid down elsewhere.
* `mandates` counts consecutive full mandates at the same institution, barred on every reading of 'još jedan'.
* Neither law has a clause giving way to the other. The federal law covers institutions founded by a canton (čl. 53
  st. 4, čl. 66 st. 4).
-/

namespace BihLaw.Findings.Bih0798CrossCheck

open BihLaw

/-- A person standing for director of a health institution after a mandate there has expired. -/
structure Candidacy where
  /-- the institution works in the canton (ŽZH čl. 1) -/
  inCanton : Bool
  /-- founded by the canton: the minister consents before the appointment (ŽZH čl. 61 st. 3, FBiH čl. 66 st. 4) -/
  foundedByCanton : Bool
  consentGiven : Bool
  /-- "na temelju javnoga oglasa" / "na osnovu javnog oglasa" -/
  publicNotice : Bool
  /-- the candidate meets the conditions of both laws (ŽZH čl. 61 st. 5, FBiH čl. 66 st. 6, 9) -/
  qualified : Bool
  /-- consecutive four-year mandates already served as director of the same institution -/
  mandates : Nat

/-- What the governing board does with the candidate. -/
inductive Board where
  | appoints
  | doesNotAppoint
  deriving DecidableEq

def cantonSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Narodne novine Županije Zapadnohercegovačke 3/13, 21/17, 23/20, 19/22", article := "čl. 61 st. 8" }

def federalSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article := "čl. 66 st. 12" }

/-- ŽZH čl. 61 st. 8 with st. 1, 3, 5: a mandate has expired, there is a public notice, the candidate is qualified and,
in an institution of the canton, the Minister has consented: the person may be appointed again. -/
def again : Norm Candidacy Board where
  source := cantonSource
  scope := fun s => s.inCanton = true ∧ 1 ≤ s.mandates ∧ s.publicNotice = true ∧ s.qualified = true ∧
    (s.foundedByCanton = true → s.consentGiven = true)
  deontic := .permission fun _ c => c = .appoints

/-- FBiH čl. 66 st. 12: after an expired mandate, "najviše za još jedan mandatni period": whoever has had two is not
appointed. -/
def onceMore : Norm Candidacy Board where
  source := federalSource
  scope := fun s => 1 ≤ s.mandates
  deontic := .duty fun s c => 2 ≤ s.mandates → c = .doesNotAppoint

/-- The director of a dom zdravlja founded by the canton, after two full mandates. -/
def witness : Candidacy :=
  { inCanton := true, foundedByCanton := true, consentGiven := true, publicNotice := true, qualified := true
    mandates := 2 }

/-- After two mandates the director of a cantonal health centre applies to the new public notice, is qualified and has
the Minister's consent. The canton lets the board appoint the same person again; the Federation allowed only one more
mandate, already used. Two legal orders, no clause giving way. -/
theorem conflict : GenuineConflict again onceMore := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_of_order_ne (by simp [again, onceMore, cantonSource, federalSource])
    (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [again, witness])
  · exact Norm.applies_of_no_exceptions rfl (by simp [onceMore, witness])
  · exact ⟨.appoints, rfl, fun h => by cases h (by decide)⟩

/-- Control: the first re-appointment collides with nothing. -/
theorem second_mandate_ok (s : Candidacy) (h : s.mandates = 1) : ¬ Collide again onceMore s := by
  rintro ⟨_, _, c, _, hn⟩
  exact hn fun h2 => by omega

/-- The canton's text before 23/20, with the limit: permission for one more mandate only. -/
def againBefore2020 : Norm Candidacy Board :=
  { again with deontic := .permission fun s c => c = .appoints ∧ s.mandates < 2 }

/-- Control: before 23/20 nothing collided; the deletion made the conflict. -/
theorem no_collision_before_2020 (s : Candidacy) : ¬ Collide againBefore2020 onceMore s := by
  rintro ⟨_, _, c, ⟨_, h⟩, hn⟩
  exact hn fun h2 => by omega

end BihLaw.Findings.Bih0798CrossCheck
