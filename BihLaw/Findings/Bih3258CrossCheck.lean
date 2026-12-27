import BihLaw.Defeasible

/-!
# BIH-3258, cross-check (MH-2408)

Who chooses the president of a cantonal or municipal court in Kanton 10: the court itself (Ustav Hercegbosanske županije čl. 53,
74), or the High Judicial and Prosecutorial Council (Ustav Federacije BiH čl. V.11 tač. 2, VI.7 tač. 3).

The council of čl. V.11 and VI.7 ('Visoko sudsko i tužilačko vijeće Federacije') is today the one of Bosnia and Herzegovina:
čl. IV.C.4 tač. 4 of the same Constitution gives 'Visoko sudsko i tužilačko vijeće Bosne i Hercegovine' the 'imenovanje, vođenje
disciplinskog postupka protiv i smjenjivanja sudija', and čl. 91 st. 2 of the state law on the Council (25/04) makes it the
legal successor of the Federation's council.

Written from the articles in `corpus/` and the claim only.
-/

namespace BihLaw.Findings.Bih3258CrossCheck

/-- Ustav Hercegbosanske županije: consolidated text of 3/96 with Amendments I to X and the judgment U-11/97 applied; none of
them touches the articles used here. -/
def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .constitution
    act := "Ustav Hercegbosanske županije"
    gazette := "Narodne novine Hercegbosanske županije 3/96, 9/00, 9/04, 10/05; Službene novine Federacije BiH 24/98 (U-11/97)"
    article := article }

/-- Ustav Federacije BiH with Amendments I to CIX. -/
def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution
    act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article := article }

/-- Čl. V.4: 'Ustavi kantona moraju biti u skladu sa ovim ustavom.' -/
def overCantonConstitution (src : Source) : Prop :=
  src.jurisdiction = .canton "10" ∧ src.rank = .constitution

/-- 'kantonalni sud' (in the canton's words 'Županijski sud') or 'općinski sud'. -/
inductive Court where
  | cantonal
  | municipal
  deriving DecidableEq

inductive Body where
  /-- The court whose president is chosen. -/
  | courtItself
  /-- 'Visoko sudsko i tužilačko vijeće'. -/
  | council
  deriving DecidableEq

/-- The post of president of a court in the Federation is being filled. -/
structure Vacancy where
  kanton10 : Bool
  court : Court

/-- How it is filled. -/
structure Selection where
  /-- Who chooses the person ('bira', 'odabira'). -/
  chosenBy : Body
  /-- Who issues the appointment ('imenuje'). -/
  appointedBy : Body

/-- Čl. 53: 'Županijski sud bira predsjednika suda sukladno zakonu.' Čl. 74: 'Svaki općinski sud bira predsjednika tog suda sukladno
zakonu.' 'Sukladno zakonu' leaves the law the way of the election, not who elects, so it is no clause by which the rule gives way
(`yields`). -/
def cantonRule : Norm Vacancy Selection :=
  { source := cantonSource "čl. 53; čl. 74"
    scope := fun v => v.kanton10 = true
    deontic := .duty fun _ c => c.chosenBy = .courtItself }

/-- Čl. V.11 tač. 2: 'Sudije kantonalnih sudova, uključujući i predsjednike sudova, odabira, imenuje, … Visoko sudsko i tužilačko
vijeće Federacije u skladu sa zakonom'; čl. VI.7 tač. 3: 'Sudije općinskih sudova, uključujući i predsjednike sudova, odabira,
imenuje, …'. No exception. -/
def federalRule : Norm Vacancy Selection :=
  { source := federalSource "čl. V.11 tač. 2; čl. VI.7 tač. 3"
    scope := fun _ => True
    outranks := overCantonConstitution
    deontic := .duty fun _ c => c.chosenBy = .council ∧ c.appointedBy = .council }

/-- Two legal orders, and neither text gives way to the other: no reconciling rule decides. -/
theorem unsettled : ¬ Settled cantonRule federalRule ∧ ¬ Settled federalRule cantonRule :=
  unsettled_of_order_ne (by simp [cantonRule, federalRule, cantonSource, federalSource]) id id

/-- For the president of every court in Kanton 10 the two cannot both be followed. -/
theorem collide_of {v : Vacancy} (h : v.kanton10 = true) : Collide cantonRule federalRule v := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro c ⟨h1, h2, _⟩
  have h3 : c.chosenBy = .courtItself := h1
  rw [h2] at h3
  cases h3

/-- Witness: the cantonal court in Kanton 10 is to get a new president. By čl. 53 the court chooses the president, by čl. V.11
tač. 2 the Council does. -/
theorem conflict : GenuineConflict cantonRule federalRule :=
  ⟨{ kanton10 := true, court := .cantonal }, collide_of rfl, unsettled⟩

/-- The same at a municipal court (čl. 74 against čl. VI.7 tač. 3). -/
theorem conflict_municipal : GenuineConflict cantonRule federalRule :=
  ⟨{ kanton10 := true, court := .municipal }, collide_of rfl, unsettled⟩

/-- The norm to apply is the federal one, by čl. V.4 of the FBiH Constitution; that does not cure the canton's text. -/
theorem federal_prevails {s : Vacancy} (ha : cantonRule.applies s) (hb : federalRule.applies s) :
    Prevails federalRule cantonRule s := by
  refine ⟨hb, ha, ⟨.superior, Or.inr (Or.inr ⟨rfl, rfl⟩), id⟩, ?_⟩
  intro β hp
  have hne : cantonRule.source.jurisdiction ≠ federalRule.source.jurisdiction := by
    simp [cantonRule, federalRule, cantonSource, federalSource]
  cases β with
  | specialis => exact hne hp.1
  | posterior => exact hne hp.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact hne h.1
    · have := h.1; simp [cantonRule, cantonSource] at this
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- Control, the reading not taken: if the Council only issued the appointment of the person the court elected, both could be
followed. The federal text says 'odabira' too. -/
theorem no_collision_if_only_appoints :
    ∃ c : Selection, c.chosenBy = .courtItself ∧ c.appointedBy = .council :=
  ⟨⟨.courtItself, .council⟩, rfl, rfl⟩

end BihLaw.Findings.Bih3258CrossCheck
