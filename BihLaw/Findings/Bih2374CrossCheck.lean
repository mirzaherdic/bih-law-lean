import BihLaw.Defeasible

/-!
# BIH-2374, cross-check (MH-2183)

Second, independent formalization, written from the claim and the articles in `corpus/` only.

The state law says that immunity does not stop or delay an investigation of a judge (čl. 87 st. 2) and gives immunity only for
opinions and decisions (st. 1). The Constitution of the canton says that judges of its cantonal and municipal courts are not
prosecuted for any act done in office (čl. 55 st. 2).
-/

namespace BihLaw.Findings.Bih2374CrossCheck

/-- The court of the judge. -/
inductive Court where
  | cantonalOfZZH | municipalInZZH | otherInBiH
  deriving DecidableEq

/-- A judge suspected of a criminal offence. -/
structure Suspicion where
  court : Court
  /-- The act was done in the exercise of the office. -/
  actInOffice : Bool
  /-- The act is an opinion given or a decision taken in the office (state law čl. 87 st. 1). -/
  opinionOrDecision : Bool
  /-- The prosecutor has ordered an investigation and the conditions of the procedure law for it are met ('osnovana sumnja'). -/
  lawfulInvestigation : Bool
  deriving DecidableEq

/-- What the prosecutor does. -/
structure Prosecution where
  investigates : Bool
  indicts : Bool
  deriving DecidableEq

def vstv (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24"
    article := article }

/-- Čl. 87 st. 2: "Posjedovanje imuniteta neće spriječiti ili odgoditi istragu u krivičnom ili građanskom postupku koja se o
nekoj stvari u skladu sa zakonom vodi protiv sudije ili tužioca." It allows the investigation; it says nothing of an indictment.
The law governs the judges of cantonal and municipal courts (čl. 17 tač. 1). 'Other' leaves out the constitutional courts.
Čl. 87 st. 1 bars prosecution 'za mišljenja koja daje ili za odluke koje donese u okviru svojih službenih dužnosti': written as an
exception, so that the finding does not rest on whether st. 2 opens an investigation of these too. -/
def investigationNotPrevented : Norm Suspicion Prosecution :=
  { source := vstv "čl. 87 st. 2"
    scope := fun s => s.lawfulInvestigation = true
    exceptions := [{ source := vstv "čl. 87 st. 1", holds := fun s => s.opinionOrDecision = true }]
    deontic := .permission fun _ c => c.investigates = true ∧ c.indicts = false }

/-- Čl. 55 st. 2: "Suci Županijskog i općinskih sudova neće biti krivično gonjeni niti odgovorni u građanskom postupku za bilo
koju radnju učinjenu u obavljanju svoje dužnosti." The Constitution of the Federation leaves the immunity of cantonal and
municipal judges to a law of the Federation (čl. V.11 item 3, čl. VI.7 item 4); that bears on whether the canton could write
čl. 55 st. 2 at all, and does not make it yield to a state law.
The immunity covers every act in office, not only opinions and decisions. An investigation against the judge is a part of
criminal prosecution: by the Federation's Zakon o krivičnom postupku the prosecutor may not open or continue one where the
approval needed 'za krivično gonjenje' is missing (čl. 223), and orders none where circumstances 'isključuju krivično gonjenje'
(čl. 231 st. 3). -/
def noProsecution : Norm Suspicion Prosecution :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .constitution, act := "Ustav Županije Zapadnohercegovačke"
        gazette := "Narodne novine Županije Zapadnohercegovačke 1/96, 2/99, 14/00, 17/00, 1/03, 10/04, 17/11"
        article := "čl. 55 st. 2" }
    scope := fun s => (s.court = .cantonalOfZZH ∨ s.court = .municipalInZZH) ∧ s.actInOffice = true
    deontic := .duty fun _ c => c.investigates = false ∧ c.indicts = false }

/-- A judge of the cantonal court is suspected of having destroyed a case file in office: an act in office that is neither an
opinion nor a decision. The prosecutor has ordered an investigation. -/
def witness : Suspicion :=
  { court := .cantonalOfZZH, actInOffice := true, opinionOrDecision := false, lawfulInvestigation := true }

/-- **The conflict.** The state law allows the investigation of the witness whatever immunity the judge has; the constitution
forbids prosecuting the judge for the act. Two legal orders and no clause by which one yields: nothing settles it. -/
theorem conflict : GenuineConflict investigationNotPrevented noProsecution :=
  ⟨witness,
    ⟨⟨by simp [investigationNotPrevented, witness], by simp [investigationNotPrevented, witness]⟩,
      Norm.applies_of_no_exceptions rfl (by simp [noProsecution, witness]),
      ⟨⟨true, false⟩, ⟨rfl, rfl⟩, by simp⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The reading not taken: 'krivično gonjen' only from the indictment on. -/
def noProsecutionFromIndictment : Norm Suspicion Prosecution :=
  { noProsecution with deontic := .duty fun _ c => c.indicts = false }

/-- Control: on that reading an investigation meets both texts, so the finding rests on the investigation being prosecution. -/
theorem no_conflict_if_from_indictment :
    ¬ GenuineConflict investigationNotPrevented noProsecutionFromIndictment := by
  rintro ⟨s, ⟨_, _, c, ha, hn⟩, _⟩
  exact hn ha.2

end BihLaw.Findings.Bih2374CrossCheck
