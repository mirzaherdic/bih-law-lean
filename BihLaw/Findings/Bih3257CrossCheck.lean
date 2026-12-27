import BihLaw.Defeasible

/-!
# BIH-3257, cross-check (MH-2408)

Who dismisses a judge of a cantonal or municipal court in Kanton 10: the judges of the higher court by consensus (Ustav
Hercegbosanske županije čl. 52 st. 1), or the High Judicial and Prosecutorial Council (Ustav Federacije BiH čl. V.11 tač. 2,
VI.7 tač. 3).

The council of čl. V.11 and VI.7 ('Visoko sudsko i tužilačko vijeće Federacije') is today the one of Bosnia and Herzegovina:
čl. IV.C.4 tač. 4 of the same Constitution gives 'Visoko sudsko i tužilačko vijeće Bosne i Hercegovine' the 'imenovanje, vođenje
disciplinskog postupka protiv i smjenjivanja sudija', and čl. 91 st. 2 of the state law on the Council (25/04) makes it the
legal successor of the Federation's council.

Written from the articles in `corpus/` and the claim only.
-/

namespace BihLaw.Findings.Bih3257CrossCheck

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
  /-- 'suci Vrhovnog suda Federacije'. -/
  | supremeCourtJudges
  /-- 'suci Županijskog suda'. -/
  | cantonalCourtJudges
  /-- 'Visoko sudsko i tužilačko vijeće'. -/
  | council
  deriving DecidableEq

/-- A judge of a court in the Federation is to be dismissed ('smijenjen'). Resignation and the age limit end the office without a
dismissal and are no case of either rule. -/
structure Dismissal where
  kanton10 : Bool
  court : Court

/-- How the dismissal is decided. -/
structure Decision where
  decidedBy : Body
  /-- All the judges of the higher court agree. -/
  higherCourtConsensus : Bool

/-- The court whose judges dismiss, by čl. 52 st. 1 a) and b). -/
def higherCourt : Court → Body
  | .cantonal => .supremeCourtJudges
  | .municipal => .cantonalCourtJudges

/-- Čl. 52 st. 1: 'Suci Županijskog i općinskih sudova bit će u službi do dobi od 70 godina, ukoliko ne daju ostavku ili budu
smijenjeni, i to: a) suci Županijskog suda konsenzusom sudaca Vrhovnog suda Federacije, b) suci općinskih sudova konsenzusom sudaca
Županijskog suda.' The consensus is how the judges are dismissed, so those judges decide. -/
def cantonRule : Norm Dismissal Decision :=
  { source := cantonSource "čl. 52 st. 1"
    scope := fun d => d.kanton10 = true
    deontic := .duty fun d c => c.decidedBy = higherCourt d.court ∧ c.higherCourtConsensus = true }

/-- Čl. V.11 tač. 2: 'Sudije kantonalnih sudova, uključujući i predsjednike sudova, odabira, imenuje, provodi disciplinski postupak
protiv i smjenjuje Visoko sudsko i tužilačko vijeće Federacije u skladu sa zakonom' (tač. 3: 's razlogom smijenjeni od strane Visokog
sudskog i tužilačkog vijeća'); čl. VI.7 tač. 3 says the same of 'Sudije općinskih sudova'. No exception. -/
def federalRule : Norm Dismissal Decision :=
  { source := federalSource "čl. V.11 tač. 2; čl. VI.7 tač. 3"
    scope := fun _ => True
    outranks := overCantonConstitution
    deontic := .duty fun _ c => c.decidedBy = .council }

/-- Two legal orders, and neither text gives way to the other: no reconciling rule decides. -/
theorem unsettled : ¬ Settled cantonRule federalRule ∧ ¬ Settled federalRule cantonRule :=
  unsettled_of_order_ne (by simp [cantonRule, federalRule, cantonSource, federalSource]) id id

/-- For every dismissal of a judge in Kanton 10, at either court, the two cannot both be followed. -/
theorem collide_of {d : Dismissal} (h : d.kanton10 = true) : Collide cantonRule federalRule d := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  obtain ⟨k, court⟩ := d
  intro c ⟨h1, h2⟩
  have h3 := h1.1
  rw [show c.decidedBy = .council from h2] at h3
  cases court <;> cases h3

/-- Witness: a judge of the cantonal court in Kanton 10 is to be dismissed. By čl. 52 st. 1 a) the judges of the Supreme Court
decide it, by čl. V.11 tač. 2 the Council. -/
theorem conflict : GenuineConflict cantonRule federalRule :=
  ⟨{ kanton10 := true, court := .cantonal }, collide_of rfl, unsettled⟩

/-- The same for a judge of a municipal court (čl. 52 st. 1 b) against čl. VI.7 tač. 3). -/
theorem conflict_municipal : GenuineConflict cantonRule federalRule :=
  ⟨{ kanton10 := true, court := .municipal }, collide_of rfl, unsettled⟩

/-- The norm to apply is the federal one, by čl. V.4 of the FBiH Constitution; that does not cure the canton's text. -/
theorem federal_prevails {s : Dismissal} (ha : cantonRule.applies s) (hb : federalRule.applies s) :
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

/-- Control, the reading not taken: if the consensus were only a consent added to a decision of another body, the Council could
decide with it. The words are 'smijenjeni … konsenzusom sudaca', as the FBiH Constitution writes of the judges of its Constitutional
Court (čl. IV.C.6 tač. 4, 'smijenjeni konsenzusom ostalih sudija tog suda'), where no other body is named either. -/
theorem no_collision_if_only_consent :
    ∃ c : Decision, c.higherCourtConsensus = true ∧ c.decidedBy = .council :=
  ⟨⟨.council, true⟩, rfl, rfl⟩

end BihLaw.Findings.Bih3257CrossCheck
