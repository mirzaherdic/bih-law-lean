import BihLaw.Defeasible

/-!
# BIH-1560, cross-check (MH-1430)

Second formalization, written without reading `BihLaw.Findings.Bih1560` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1430 and the texts in `corpus/`.

**The texts.**
* Canton, čl. 54: "Županijski sud bira svog predsjednika sukladno zakonu."
* Canton, čl. 74: "Suce Županijskog i općinskih sudova, uključujući i predsjednike sudova, odabire, imenuje, provodi stegovni postupak
  protiv i smjenjuje Visoko sudbeno i tužiteljsko vijeće Federacije, sukladno zakonu."
* FBiH, čl. V.11 tač. 2: "Sudije kantonalnih sudova, uključujući i predsjednike sudova, odabira, imenuje, provodi disciplinski postupak
  protiv i smjenjuje Visoko sudsko i tužilačko vijeće Federacije u skladu sa zakonom."

**Reading.** Čl. 54 says who chooses the president ('bira'), not who issues the act of appointment, so the conduct keeps the two apart
and the canton's norm binds only the choice. An election by the court and a formal appointment by the Council would satisfy čl. 54; it
does not satisfy čl. V.11, under which the Council also chooses ('odabira'). 'Sukladno zakonu' leaves the manner of the
election to the law; it does not say 'ako zakonom nije drukčije određeno', so čl. 54 yields to nothing. The filling of the office for a
mandate is meant, not who stands in for an absent president.

**The Council.** Both constitutions name the Council 'Federacije'. Čl. IV.C.4 tač. 4 of the FBiH Constitution gives the appointment,
discipline and dismissal of the judges in the Federation to the 'Visoko sudsko i tužilačko vijeće Bosne i Hercegovine'. Which of the two
Councils acts makes no difference here: neither is a court or its judges.

-/

namespace BihLaw.Findings.Bih1560CrossCheck

open BihLaw

inductive Body where
  /-- the cantonal court itself -/
  | cantonalCourt
  /-- the High Judicial and Prosecutorial Council -/
  | council
  deriving DecidableEq, Repr

inductive Court where
  | cantonal
  | municipal
  deriving DecidableEq, Repr

structure Situation where
  /-- the court, in Zapadnohercegovački kanton, whose president is concerned -/
  court : Court
  /-- the office of president is to be filled (not: a temporary replacement) -/
  toBeFilled : Bool
  deriving DecidableEq, Repr

/-- How the office is filled. -/
structure Filling where
  chosenBy : Body
  appointedBy : Body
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

/-- Canton, čl. 54: the cantonal court "bira svog predsjednika". -/
def canton : Norm Situation Filling where
  source := cantonSource "čl. 54"
  scope s := s.court = .cantonal ∧ s.toBeFilled = true
  deontic := .duty fun _ c => c.chosenBy = .cantonalCourt

/-- FBiH, čl. V.11 tač. 2: the Council "odabira, imenuje" the judges of the cantonal courts, "uključujući i predsjednike sudova". -/
def federal : Norm Situation Filling where
  source := fbihSource "čl. V.11 tač. 2"
  scope s := s.court = .cantonal ∧ s.toBeFilled = true
  outranks := overCantonConstitution
  deontic := .duty fun _ c => c.chosenBy = .council ∧ c.appointedBy = .council

theorem conflict_at (s : Situation) (hc : canton.scope s) (hf : federal.scope s) : GenuineConflictAt canton federal s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl hc, Norm.applies_of_no_exceptions rfl hf, ?_⟩,
    unsettled_of_order_ne (by decide) id id⟩
  intro c h
  have h₁ : c.chosenBy = .cantonalCourt := h.1
  have h₂ : c.chosenBy = .council := h.2.1
  rw [h₁] at h₂
  cases h₂

/-- The mandate of the president of the cantonal court in Široki Brijeg has ended. Čl. 54 has the court elect the next one, čl. V.11
tač. 2 has the Council select and appoint that person. -/
theorem conflict : GenuineConflict canton federal :=
  ⟨⟨.cantonal, true⟩, conflict_at _ ⟨rfl, rfl⟩ ⟨rfl, rfl⟩⟩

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

end BihLaw.Findings.Bih1560CrossCheck
