import BihLaw.Defeasible

/-!
# BIH-2373, cross-check (MH-2183)

Second, independent formalization, written from the claim and the articles in `corpus/` only.

The state law says that immunity does not stop or delay an investigation of a judge (čl. 87 st. 2) and gives immunity only for
opinions and decisions (st. 1). The Constitution of the Federation says that judges of the courts of the Federation are not
prosecuted for any act done in office (čl. IV.C.5 st. 2).
-/

namespace BihLaw.Findings.Bih2373CrossCheck

/-- The court of the judge. 'Sudovi Federacije' are the first two only (Constitution čl. IV.C.1 st. 2). -/
inductive Court where
  | constitutionalOfFederation | supremeOfFederation | cantonal | municipal | otherInBiH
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
The law governs the judges its Council appoints, so not those of the entities' constitutional courts (čl. 17 tač. 1).
Čl. 87 st. 1 bars prosecution 'za mišljenja koja daje ili za odluke koje donese u okviru svojih službenih dužnosti': written as an
exception, so that the finding does not rest on whether st. 2 opens an investigation of these too. -/
def investigationNotPrevented : Norm Suspicion Prosecution :=
  { source := vstv "čl. 87 st. 2"
    scope := fun s => s.court ≠ .constitutionalOfFederation ∧ s.lawfulInvestigation = true
    exceptions := [{ source := vstv "čl. 87 st. 1", holds := fun s => s.opinionOrDecision = true }]
    deontic := .permission fun _ c => c.investigates = true ∧ c.indicts = false }

/-- Čl. IV.C.5 st. 2: "Sudije sudova Federacije neće biti krivično gonjeni niti odgovorni u građanskom postupku za bilo koju
radnju učinjenu u vršenju svoje funkcije." Čl. IV.C.1 st. 2: "Sudovi Federacije su: a) Ustavni sud, b) Vrhovni sud".
The immunity covers every act in office, not only opinions and decisions. An investigation against the judge is a part of
criminal prosecution: by the Federation's Zakon o krivičnom postupku the prosecutor may not open or continue one where the
approval needed 'za krivično gonjenje' is missing (čl. 223), and orders none where circumstances 'isključuju krivično gonjenje'
(čl. 231 st. 3). -/
def noProsecution : Norm Suspicion Prosecution :=
  { source :=
      { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine"
        gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
        article := "čl. IV.C.5 st. 2" }
    scope := fun s => (s.court = .constitutionalOfFederation ∨ s.court = .supremeOfFederation) ∧ s.actInOffice = true
    deontic := .duty fun _ c => c.investigates = false ∧ c.indicts = false }

/-- A judge of the Supreme Court of the Federation is suspected of having destroyed a case file in office: an act in office that is
neither an opinion nor a decision. The prosecutor has ordered an investigation. -/
def witness : Suspicion :=
  { court := .supremeOfFederation, actInOffice := true, opinionOrDecision := false, lawfulInvestigation := true }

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

/-- A second reading not taken. Čl. IV.C.7 item 2 of the Constitution: "Plaća i drugi uvjeti obavljanja funkcije, uključujući i
imunitet, za sve sudije sudova Federacije utvrđuju se zakonom." Read as leaving the immunity itself to a law, the state's
included, it would make čl. IV.C.5 st. 2 give way. It is not read so here: it has no words of priority, and čl. IV.C.5 st. 2
stands beside it with its own unconditional rule, which a law fills in and cannot take away. -/
def noProsecutionUnlessLaw : Norm Suspicion Prosecution :=
  { noProsecution with yields := fun src => src.rank = .law }

/-- Control: on that reading the state law prevails expressly and the pair is settled. -/
theorem settled_if_immunity_left_to_law : Settled investigationNotPrevented noProsecutionUnlessLaw := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion (show Jurisdiction.fbih = .state from hp.1)
  | posterior => exact Jurisdiction.noConfusion (show Jurisdiction.fbih = .state from hp.1)
  | express => exact hp.elim (fun h => h) (fun h => h.1)
  | superior =>
    rcases hp.1 with h | h | h
    · exact Jurisdiction.noConfusion (show Jurisdiction.fbih = .state from h.1)
    · exact Jurisdiction.noConfusion (show Jurisdiction.fbih = .state from h.1)
    · exact h

end BihLaw.Findings.Bih2373CrossCheck
