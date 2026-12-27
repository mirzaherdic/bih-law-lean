import BihLaw.Defeasible

/-!
# BIH-3256, cross-check (MH-2408)

Who selects the judges of the cantonal and municipal courts in Kanton 10: the župan and the Assembly, or the president of the
cantonal court (Ustav Hercegbosanske županije čl. 51, 26 tač. c, 73), against the High Judicial and Prosecutorial Council
(Ustav Federacije BiH čl. V.11 tač. 2, VI.7 tač. 3).

The council of čl. V.11 and VI.7 ('Visoko sudsko i tužilačko vijeće Federacije') is today the one of Bosnia and Herzegovina:
čl. IV.C.4 tač. 4 of the same Constitution gives 'Visoko sudsko i tužilačko vijeće Bosne i Hercegovine' the 'imenovanje, vođenje
disciplinskog postupka protiv i smjenjivanja sudija', and čl. 91 st. 2 of the state law on the Council (25/04) makes it the
legal successor of the Federation's council.

Written from the articles in `corpus/` and the claim only.
-/

namespace BihLaw.Findings.Bih3256CrossCheck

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
  | zupan
  | assembly
  | cantonalCourtPresident
  /-- 'Visoko sudsko i tužilačko vijeće'. -/
  | council
  deriving DecidableEq

/-- A judge's post (not that of a court president) in the Federation is being filled. -/
structure Vacancy where
  /-- The court is one of Kanton 10; otherwise of another canton of the Federation. -/
  kanton10 : Bool
  court : Court

/-- How it is filled. -/
structure Selection where
  proposedBy : Option Body
  /-- Who chooses the person ('bira', 'odabira'). -/
  chosenBy : Body
  /-- Who issues the appointment ('imenuje'). -/
  appointedBy : Body
  /-- The chosen person is 'iz reda uglednih pravnika' (čl. 51). -/
  eminentLawyer : Bool
  /-- 'nakon konzultacija sa općinskim načelnikom' (čl. 73). -/
  mayorConsulted : Bool

/-- Čl. 51: 'Suce Županijskog suda predlaže župan iz reda uglednih pravnika, a bira ih Skupština, …'; čl. 26 tač. c: 'Skupština: …
c) bira suce Županijskog suda'; čl. 73: 'Suce općinskih sudova imenuje predsjednik Županijskog suda, nakon konzultacija sa
općinskim načelnikom.' The rule of čl. 51 on the national composition of the judiciary as a whole binds no single selection and is left
out: it would only narrow what complies. -/
def cantonRule : Norm Vacancy Selection :=
  { source := cantonSource "čl. 51; čl. 26 tač. c; čl. 73"
    scope := fun v => v.kanton10 = true
    deontic := .duty fun v c => match v.court with
      | .cantonal => c.proposedBy = some .zupan ∧ c.eminentLawyer = true ∧ c.chosenBy = .assembly
      | .municipal => c.appointedBy = .cantonalCourtPresident ∧ c.mayorConsulted = true }

/-- Čl. V.11 tač. 2: 'Sudije kantonalnih sudova, uključujući i predsjednike sudova, odabira, imenuje, provodi disciplinski postupak
protiv i smjenjuje Visoko sudsko i tužilačko vijeće Federacije u skladu sa zakonom'; čl. VI.7 tač. 3 says the same of 'Sudije
općinskih sudova'. It holds for every such judge in the Federation, with no exception, so the scope has no condition. -/
def federalRule : Norm Vacancy Selection :=
  { source := federalSource "čl. V.11 tač. 2; čl. VI.7 tač. 3"
    scope := fun _ => True
    outranks := overCantonConstitution
    deontic := .duty fun _ c => c.chosenBy = .council ∧ c.appointedBy = .council }

/-- Two legal orders, and neither text gives way to the other: no reconciling rule decides. -/
theorem unsettled : ¬ Settled cantonRule federalRule ∧ ¬ Settled federalRule cantonRule :=
  unsettled_of_order_ne (by simp [cantonRule, federalRule, cantonSource, federalSource]) id id

/-- For every judge's post in Kanton 10, at either court, the two cannot both be followed. -/
theorem collide_of {v : Vacancy} (h : v.kanton10 = true) : Collide cantonRule federalRule v := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  obtain ⟨k, court⟩ := v
  intro c ⟨h1, h2, h3⟩
  cases court with
  | cantonal => have := h1.2.2; rw [h2] at this; cases this
  | municipal => have := h1.1; rw [h3] at this; cases this

/-- Witness: a judge's post at the cantonal court in Kanton 10 is filled. It is a post of čl. 51 and of čl. V.11 tač. 2: the
Assembly chooses the judge, and the Council chooses the judge. -/
theorem conflict : GenuineConflict cantonRule federalRule :=
  ⟨{ kanton10 := true, court := .cantonal }, collide_of rfl, unsettled⟩

/-- The same at a municipal court (čl. 73 against čl. VI.7 tač. 3): two bodies are each to issue the one appointment. -/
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

/-- Control, the reading not taken: if the Council only had to issue the appointment ('imenuje') of a person chosen elsewhere, the
election by the Assembly could stand beside it. Čl. V.11 tač. 2 says 'odabira' too. -/
theorem no_collision_if_only_appoints :
    ∃ c : Selection, (c.proposedBy = some .zupan ∧ c.eminentLawyer = true ∧ c.chosenBy = .assembly) ∧
      c.appointedBy = .council :=
  ⟨⟨some .zupan, .assembly, .council, true, false⟩, ⟨rfl, rfl, rfl⟩, rfl⟩

end BihLaw.Findings.Bih3256CrossCheck
