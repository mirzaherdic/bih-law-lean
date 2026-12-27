import BihLaw.Defeasible

/-!
# BIH-3512, second formalization (MH-2512)

Written from the claim and the articles alone. The Constitution of Bosansko-podrinjski kanton čl. 48 has the judges of the cantonal and
municipal courts not prosecuted for any act done in the exercise of their function. The state law on the High Judicial and
Prosecutorial Council čl. 87 gives judges immunity for opinions and decisions only (st. 1) and says that immunity does not prevent or
delay an investigation conducted against a judge in accordance with the law (st. 2).

Three readings carry the result, each with a control:

* **Investigation is part of prosecution.** The two texts do not use one word: "istraga" and "krivično gonjen". The Federation's law on
  criminal procedure (Službene novine Federacije BiH 35/03 and later) treats a bar to prosecution as a bar to the investigation:
  čl. 223 (where "krivično gonjenje" needs an approval the prosecutor may not open or continue the "istragu" without it) and čl. 231
  st. 3 (no investigation where there are circumstances "koje isključuju krivično gonjenje"). If prosecution began only with the
  indictment, nothing would collide: `no_conflict_if_prosecution_starts_later`.
* **"U skladu sa zakonom vodi"** (st. 2) are the grounds and forms of the procedure law. The canton's immunity is not counted among
  them, because st. 2 itself says immunity does not stop the investigation.
* **Immunity left to a federal law.** Čl. 45 st. 2 and čl. 57 st. 7 of the canton's Constitution, written in 2003, leave "uslovi
  obavljanja funkcije, uključujući i imunitet" to "Zakonom Federacije", beside čl. 48, which was not changed. A law of the Federation
  on the matter would take the case out of čl. 48: an exception. None was found in the corpus; the state law is not one by its words. If it
  counted as that law, čl. 48 would give way: `settled_if_state_law_fills_the_reference`.
-/

namespace BihLaw.Findings.Bih3512CrossCheck

/-- A judge or prosecutor is suspected of a criminal offence. -/
structure Situation where
  /-- A judge (čl. 87 also covers prosecutors, čl. 48 does not). -/
  judge : Bool
  /-- The judge's court is the cantonal court or a municipal court of Bosansko-podrinjski kanton. -/
  courtOfCanton : Bool
  /-- The act was done in the exercise of the judge's function. -/
  inFunction : Bool
  /-- The act is an opinion given or a decision taken in office (čl. 87 st. 1). -/
  opinionOrDecision : Bool
  /-- The grounds and forms the procedure law asks of an investigation are met. -/
  investigationLawful : Bool
  /-- A law of the Federation lays down the immunity of these judges. -/
  federationLawOnImmunity : Bool
  deriving Repr, DecidableEq

/-- How far the prosecutor goes against the judge. -/
inductive Step where
  | nothing
  | investigation
  | indictment
  deriving Repr, DecidableEq

def stateSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24"
    article := "čl. 87 st. 2" }

def cantonArt (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .constitution, act := "Ustav Bosansko-podrinjskog kantona Goražde"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 8/98 (prečišćeni tekst), 10/00, 5/03, 8/04"
    article }

/-- Čl. 87 st. 2: "Posjedovanje imuniteta neće spriječiti ili odgoditi istragu u krivičnom ili građanskom postupku koja se o nekoj stvari
u skladu sa zakonom vodi protiv sudije ili tužioca." It allows the investigation, not the indictment. It is not limited to acts outside
st. 1, so `opinionOrDecision` is no condition. -/
def investigationAllowed : Norm Situation Step :=
  { source := stateSource
    enacted := 20040601
    scope := fun s => s.investigationLawful = true
    deontic := .permission fun _ c => c = .investigation }

/-- Čl. 45 st. 2: "Uslovi obavljanja funkcije, uključujući i imunitet za sudije Kantonalnog suda utvrđuju se Zakonom Federacije." Čl. 57
st. 7 says the same for the municipal courts. -/
def leftToFederationLaw : Exception Situation :=
  { source := cantonArt "čl. 45 st. 2; čl. 57 st. 7"
    holds := fun s => s.federationLawOnImmunity = true }

/-- Čl. 48: "Sudije kantonalnih i opštinskih sudova neće biti krivično gonjeni niti odgovorni u građanskom postupku za bilo koju radnju
učinjenu u vršenju svoje funkcije." Any act, not only opinions and decisions; prosecution read to include the investigation. -/
def noProsecution : Norm Situation Step :=
  { source := cantonArt "čl. 48"
    scope := fun s => s.judge = true ∧ s.courtOfCanton = true ∧ s.inFunction = true
    exceptions := [leftToFederationLaw]
    deontic := .duty fun _ c => c = .nothing }

/-- A judge of the municipal court in Goražde is suspected of having destroyed a document in a file of a case the judge was hearing: an
act in the exercise of the function, no opinion and no decision. The procedure law's grounds for an investigation are met. -/
def witness : Situation :=
  { judge := true, courtOfCanton := true, inFunction := true, opinionOrDecision := false
    investigationLawful := true, federationLawOnImmunity := false }

theorem noProsecution_applies : noProsecution.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [noProsecution, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  intro h; cases h

/-- **BIH-3512.** The state law allows the investigation of the witness situation whatever immunity the judge has; the canton's
Constitution forbids any prosecution for the act. A state law and a constitution of a canton: no rule reconciles them. -/
theorem conflict : GenuineConflict investigationAllowed noProsecution :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, noProsecution_applies, .investigation, rfl, fun h => by cases h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: čl. 48 with prosecution read to begin only with the indictment. -/
def noIndictment : Norm Situation Step :=
  { noProsecution with deontic := .duty fun _ c => c ≠ .indictment }

theorem no_conflict_if_prosecution_starts_later : ¬ GenuineConflict investigationAllowed noIndictment := by
  rintro ⟨s, ⟨_, _, c, hc, hn⟩, _⟩
  have hc' : c = .investigation := hc
  exact hn (by rw [hc']; intro h; cases h)

/-- Control: where a law of the Federation lays down the immunity, čl. 48 gives way to it. -/
theorem no_conflict_with_federation_law (s : Situation) (h : s.federationLawOnImmunity = true) :
    ¬ GenuineConflictAt investigationAllowed noProsecution s :=
  not_genuine_of_defeated (Or.inr ⟨leftToFederationLaw, by simp [noProsecution], h⟩)

/-- Control: čl. 48 with "Zakonom Federacije" read to take in the state law on the Council. -/
def yieldsToStateLaw : Norm Situation Step :=
  { noProsecution with yields := fun src => src.act = stateSource.act }

theorem settled_if_state_law_fills_the_reference : Settled investigationAllowed yieldsToStateLaw := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.1 (by simp [SameOrder, yieldsToStateLaw, noProsecution, investigationAllowed, cantonArt, stateSource])
  | posterior => exact absurd h.1 (by simp [SameOrder, yieldsToStateLaw, noProsecution, investigationAllowed, cantonArt, stateSource])
  | superior => exact h.2 rfl
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

/-- Control: for an act outside the function čl. 48 says nothing. -/
theorem no_conflict_outside_function (s : Situation) (h : s.inFunction = false) :
    ¬ GenuineConflictAt investigationAllowed noProsecution s := by
  intro hg
  have h' := hg.1.2.1.1.2.2
  rw [h] at h'; cases h'

end BihLaw.Findings.Bih3512CrossCheck
