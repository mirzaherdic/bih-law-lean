import BihLaw.Defeasible

/-!
# BIH-3061 (rejected): a residence application with a formal defect: a period to correct it first (state Zakon o upravnom postupku čl. 60 st. 1) vs rejected by conclusion (rulebook on foreigners čl. 79 st. 1 tač. e, 80 st. 1 tač. f)

Decided in MH-2692.

**The law** ("ZUP"), čl. 60 st. 1: a submission with a formal defect that prevents acting on it 'ne može se samo zbog toga odbaciti'; the body 'odredit će podnosiocu rok u kome je dužan to učiniti'. St. 2: 'Ako podnosilac otkloni nedostatke u određenom roku, smatrat će se da je podnesak bio od početka
uredan. Ako podnosilac ne otkloni nedostatke u određenom roku, pa se usljed toga ne može po podnesku postupati, smatrat će se da podnesak nije ni podnesen. O tome će organ donijeti zaključak'. It applies unless the aliens law provides otherwise (Zakon o strancima čl. 4 st. 1); čl. 85 and 89, on
rejection, do not name formal defects.

**The rulebook**, čl. 79 st. 1 tač. e (temporary) and čl. 80 st. 1 tač. f (permanent residence): the application 'odbacuje se zaključkom … ako zahtjev sadrži koji formalni nedostatak iz člana 60. Zakona o upravnom postupku'.

**Why nothing collides.** The rulebook does not say when the application is rejected, nor that no period is set. It names čl. 60 itself. Under čl. 60 st. 2 a corrected application was in order from the start, so it does not 'contain' the defect; one not corrected ends by a conclusion, the form the rulebook
names. A unit that sets the period and rejects only what stays uncorrected honours both (`both_honoured`). An inference, from čl. 60 st. 2 and the reference. BIH-1728 (travel documents) was decided the same way.

**The reading not taken**: the defect at filing is enough and the application is rejected also when it was, or would be, corrected. Then the conflict would be genuine (`conflict_if_at_once`).

Not judged: that the law treats an uncorrected application as not filed and the rulebook as rejected. Both end by a conclusion open to appeal (ZUP čl. 60 st. 2; Zakon o strancima čl. 83 st. 7, 87 st. 5).
-/

namespace BihLaw.Findings.Bih3061

open BihLaw

/-- An application for residence. -/
structure Application where
  /-- permanent residence (rulebook čl. 80), otherwise temporary (čl. 79) -/
  permanent : Bool
  /-- at filing it has a formal defect of ZUP čl. 60 that prevents acting on it, such as no signature -/
  formalDefect : Bool
  /-- the applicant corrects it if a period is set -/
  wouldCorrect : Bool
  /-- the aliens law provides otherwise for formal defects (it does not) -/
  aliensLawOtherwise : Bool
  deriving Repr

/-- What the unit does with it. -/
structure Handling where
  /-- sets a period for the correction and waits for it -/
  periodSet : Bool
  /-- ends the case by a conclusion that rejects the application -/
  rejects : Bool
  deriving Repr

/-- The defect remains at the time of the decision: no period was set, or it passed in vain (ZUP čl. 60 st. 2). -/
def Remains (s : Application) (c : Handling) : Prop := ¬ (c.periodSet = true ∧ s.wouldCorrect = true)

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o ulasku i boravku stranaca",
    gazette := "Službeni glasnik BiH 25/16, 83/22, 57/24", article }

/-- Zakon o strancima čl. 4 st. 1: the ZUP applies 'osim ako ovim zakonom nije drugačije propisano'. -/
def aliensLaw : Exception Application :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o strancima",
                gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23", article := "čl. 4 st. 1" }
    holds := fun s => s.aliensLawOtherwise = true }

/-- ZUP čl. 60 st. 1, 2 (quoted above): a period is set, and the application is rejected for the defect only if it remains. -/
def periodFirst : Norm Application Handling :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o upravnom postupku",
                gazette := "Službeni glasnik BiH 29/02, 12/04, 88/07, 93/09, 41/13, 53/16", article := "čl. 60 st. 1, 2" }
    scope := fun s => s.formalDefect = true
    exceptions := [aliensLaw]
    deontic := .duty fun s c => c.periodSet = true ∧ (c.rejects = true ↔ Remains s c) }

/-- Rulebook čl. 79 st. 1 tač. e (`p = false`) and čl. 80 st. 1 tač. f (`p = true`): an application that contains the defect is rejected; one corrected in the period does not contain it. -/
def reject (p : Bool) : Norm Application Handling :=
  { source := rulebook (if p then "čl. 80 st. 1 tač. f" else "čl. 79 st. 1 tač. e")
    scope := fun s => s.permanent = p ∧ s.formalDefect = true
    deontic := .duty fun s c => Remains s c → c.rejects = true }

/-- Setting the period and rejecting exactly what stays uncorrected honours both. -/
theorem both_honoured (p : Bool) (s : Application) : ¬ Collide periodFirst (reject p) s := by
  intro h
  refine h.2.2 ⟨true, !s.wouldCorrect⟩ ⟨⟨rfl, ?_⟩, ?_⟩ <;> cases hw : s.wouldCorrect <;> simp [Remains, hw]

theorem not_genuine (p : Bool) : ¬ GenuineConflict periodFirst (reject p) :=
  fun ⟨s, h⟩ => both_honoured p s h.1

/-- The reading not taken: the defect at filing is enough, corrected or not. -/
def rejectAtOnce (p : Bool) : Norm Application Handling :=
  { reject p with deontic := .duty fun _ c => c.rejects = true }

/-- Control: on that reading an unsigned application that the applicant would sign when asked is rejected by the rulebook and saved by the law. -/
theorem conflict_if_at_once (p : Bool) : GenuineConflict periodFirst (rejectAtOnce p) := by
  refine ⟨⟨p, true, true, false⟩, ⟨⟨rfl, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_rank_ne (by show Rank.law ≠ Rank.bylaw; decide) (fun h => h) (fun h => h)⟩
  · intro e he
    rw [List.mem_singleton.1 he]
    exact Bool.noConfusion
  · intro c ⟨⟨hp, hr⟩, h⟩
    exact hr.1 h ⟨hp, rfl⟩

end BihLaw.Findings.Bih3061
