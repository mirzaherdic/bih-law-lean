import BihLaw.Defeasible

/-!
# BIH-1559, cross-check (MH-1430)

Second formalization, written without reading `BihLaw.Findings.Bih1559` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1430 and the texts in `corpus/`.

**The texts.**
* Canton, čl. 53 st. 1: "Suci Županijskog i općinskih sudova bit će u službi do dobi od 70 godina, ukoliko ne daju ostavku ili budu
  razriješeni, i to: a) suci Županijskog suda konsenzusom sudaca Vrhovnog suda Federacije, b) suci općinskih sudova konsenzusom sudaca
  Županijskog suda".
* Canton, čl. 74: "Suce Županijskog i općinskih sudova, uključujući i predsjednike sudova, odabire, imenuje, provodi stegovni postupak
  protiv i smjenjuje Visoko sudbeno i tužiteljsko vijeće Federacije, sukladno zakonu."
* FBiH, čl. V.11 tač. 2 (cantonal courts) and čl. VI.7 tač. 3 (municipal courts): "Sudije … sudova, uključujući i predsjednike sudova,
  odabira, imenuje, provodi disciplinski postupak protiv i smjenjuje Visoko sudsko i tužilačko vijeće Federacije u skladu sa zakonom."

**Reading.** The provisions do not say that a judge must be dismissed; they say who dismisses a judge who is dismissed. So the situation
is a dismissal, and the conduct is whose decision it is. A dismissal has one author: a consensus of judges followed by a decision
of the Council is a dismissal by the Council. Leaving the judge in office is no answer to the situation. Retirement, resignation and
the end of office after a reorganization are not dismissals. 'Sukladno zakonu' and 'u skladu sa zakonom' leave grounds and procedure to
the law, not the choice of the body.

**The Council.** Both constitutions name the Council 'Federacije'. Čl. IV.C.4 tač. 4 of the FBiH Constitution gives the appointment,
discipline and dismissal of the judges in the Federation to the 'Visoko sudsko i tužilačko vijeće Bosne i Hercegovine'. Which of the two
Councils acts makes no difference here: neither is a court or its judges.

-/

namespace BihLaw.Findings.Bih1559CrossCheck

open BihLaw

inductive Court where
  | cantonal
  | municipal
  deriving DecidableEq, Repr

/-- Who takes the decision by which a judge is dismissed. -/
inductive Author where
  /-- all judges of the Supreme Court of the Federation, by consensus -/
  | supremeCourtJudges
  /-- all judges of the cantonal court, by consensus -/
  | cantonalCourtJudges
  /-- the High Judicial and Prosecutorial Council -/
  | council
  deriving DecidableEq, Repr

structure Situation where
  /-- the court, in Zapadnohercegovački kanton, whose judge is concerned -/
  court : Court
  /-- the person holds the office of judge there -/
  inOffice : Bool
  /-- the judge is dismissed (not: retires, resigns, loses office in a reorganization) -/
  dismissed : Bool
  deriving DecidableEq, Repr

/-- Constitution of the canton: 1/96 with the amendments to 17/11 applied. -/
def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .constitution
    act := "Ustav Županije Zapadnohercegovačke"
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/96, 2/99, 14/00, 17/00, 1/03, 10/04, 17/11"
    article := article }

/-- Constitution of the Federation, amendments I–CIX; CX–CXXXI (79/22, 31/23) do not touch the provisions cited. -/
def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution
    act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article := article }

/-- FBiH Constitution čl. V.4: "Ustavi kantona moraju biti u skladu sa ovim ustavom." -/
def overCantonConstitution (src : Source) : Prop :=
  src.jurisdiction = .canton "Zapadnohercegovački" ∧ src.rank = .constitution

/-- Items a) and b) of čl. 53 st. 1. -/
def higherJudges : Court → Author
  | .cantonal => .supremeCourtJudges
  | .municipal => .cantonalCourtJudges

/-- Canton, čl. 53 st. 1: dismissed "konsenzusom sudaca" of the higher court. -/
def canton : Norm Situation Author where
  source := cantonSource "čl. 53 st. 1"
  scope s := s.inOffice = true ∧ s.dismissed = true
  deontic := .duty fun s c => c = higherJudges s.court

/-- FBiH, čl. V.11 tač. 2 and čl. VI.7 tač. 3: the Council "smjenjuje" the judges of both courts. -/
def federal : Norm Situation Author where
  source := fbihSource "čl. V.11 tač. 2; čl. VI.7 tač. 3"
  scope s := s.inOffice = true ∧ s.dismissed = true
  outranks := overCantonConstitution
  deontic := .duty fun _ c => c = .council

/-- Canton, čl. 74: the same rule as the federal one, in the canton's own Constitution. -/
def canton74 : Norm Situation Author where
  source := cantonSource "čl. 74"
  scope s := s.inOffice = true ∧ s.dismissed = true
  deontic := .duty fun _ c => c = .council

theorem higherJudges_ne (k : Court) : higherJudges k ≠ .council := by cases k <;> decide

/-- Every dismissal of a judge of either court is a collision. -/
theorem conflict_at (s : Situation) (hc : canton.scope s) (hf : federal.scope s) : GenuineConflictAt canton federal s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl hc, Norm.applies_of_no_exceptions rfl hf,
    fun _ h => higherJudges_ne s.court (Eq.trans (Eq.symm h.1) h.2)⟩, unsettled_of_order_ne (by decide) id id⟩

/-- A judge of the cantonal court in Široki Brijeg is dismissed. Under čl. 53 st. 1 a) the judges of the Supreme Court do it by
consensus, under čl. V.11 tač. 2 the Council does. -/
theorem conflict : GenuineConflict canton federal :=
  ⟨⟨.cantonal, true, true⟩, conflict_at _ ⟨rfl, rfl⟩ ⟨rfl, rfl⟩⟩

/-- The same for a judge of a municipal court (čl. 53 st. 1 b), čl. VI.7 tač. 3). -/
theorem conflict_municipal : ∃ s : Situation, s.court = .municipal ∧ GenuineConflictAt canton federal s :=
  ⟨⟨.municipal, true, true⟩, rfl, conflict_at _ ⟨rfl, rfl⟩ ⟨rfl, rfl⟩⟩

/-- Čl. 53 st. 1 also collides with čl. 74 of the same Constitution. -/
theorem conflict_within : GenuineConflict canton canton74 :=
  ⟨⟨.cantonal, true, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ h => higherJudges_ne .cantonal (Eq.trans (Eq.symm h.1) h.2)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)⟩

/-- *Lex superior* (čl. V.4 of the FBiH Constitution) says which norm to apply; it does not make the collision go away. -/
theorem federal_prevails (s : Situation) (hc : canton.scope s) (hf : federal.scope s) : Prevails federal canton s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hf, Norm.applies_of_no_exceptions rfl hc,
    ⟨.superior, Or.inr (Or.inr ⟨rfl, rfl⟩), id⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.1 (by simp [SameOrder, canton, federal, cantonSource, fbihSource])
  | posterior => exact absurd h.1 (by simp [SameOrder, canton, federal, cantonSource, fbihSource])
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.1 (by simp [SameOrder, canton, federal, cantonSource, fbihSource])
    · exact absurd h.1 (by simp [canton, cantonSource])
    · exact h
  | express =>
    cases h with
    | inl h => exact h
    | inr h => exact h.1

end BihLaw.Findings.Bih1559CrossCheck
