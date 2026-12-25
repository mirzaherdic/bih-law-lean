import BihLaw.Defeasible

/-!
# BIH-1811, cross-check: deputy ministers in HNK

Second formalization, made from the articles' text without the first (MH-1695). Ustav HNK čl. 49 st. 1 gives
the governor the power to appoint deputy ministers; Ustav FBiH čl. V.8 st. 2 and Zakon o Vladi HNK čl. 7
st. 3 say ministers have no deputies.
-/

namespace BihLaw.Findings.Bih1811CrossCheck

/-- A minister in a canton's government and a person considered for the post of the minister's deputy. -/
structure Situation where
  /-- The minister is a member of the Government of Hercegovačko-neretvanski kanton (Ustav HNK čl. 48 st. 1),
  hence a minister of a canton in the sense of Ustav FBiH čl. V.8. -/
  ministerOfHNK : Bool
  /-- The deputy governor consents to the appointment ('uz saglasnost zamjenika guvernera Kantona'). -/
  deputyGovernorConsents : Bool
  /-- The Assembly confirms it by two thirds ('a potvrđuje Skupština dvotrećinskom većinom glasova'). -/
  confirmedByTwoThirds : Bool
  /-- The person and the minister are of the same constituent people (čl. 48 st. 2 forbids that). -/
  samePeople : Bool
  deriving Repr, DecidableEq

/-- The conduct towards the post. -/
inductive Conduct where
  | appointDeputy
  | leaveWithoutDeputy
  deriving Repr, DecidableEq

/-- The canton's legal order. -/
def hnk : Jurisdiction := .canton "Hercegovačko-neretvanski"

/-- A provision of the canton's Constitution. -/
def ustavHNK (article : String) : Source :=
  { jurisdiction := hnk, rank := .constitution, act := "Ustav Hercegovačko-neretvanskog kantona"
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04"
    article := article }

/-- A provision of the Constitution of the Federation of BiH. -/
def ustavFBiH (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article := article }

/-- Ustav FBiH čl. V.4: "Ustavi kantona moraju biti u skladu sa ovim ustavom." The Constitution of the
Federation has priority over a canton's constitution. -/
def overCantonConstitution (src : Source) : Prop :=
  src.jurisdiction = hnk ∧ src.rank = .constitution

/-- A provision of the canton's law on its Government. -/
def zakonOVladi (article : String) : Source :=
  { jurisdiction := hnk, rank := .law, act := "Zakon o Vladi Hercegovačko-neretvanskog kantona"
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 3/07, 5/09"
    article := article }

/-- Ustav HNK čl. 49 st. 1: "Vladu Kantona i zamjenike ministara imenuje guverner Kantona, uz saglasnost
zamjenika guvernera Kantona, a potvrđuje Skupština dvotrećinskom većinom glasova." With čl. 48 st. 2:
"Predsjednik i zamjenik predsjednika, te resorni ministri i njihovi zamjenici ne mogu biti iz istog
konstitutivnog naroda." Read as a permission: the weaker reading, since the text could also be read as
requiring that each minister have a deputy. -/
def mayAppointDeputy : Norm Situation Conduct :=
  { source := ustavHNK "čl. 49 st. 1; čl. 48 st. 2"
    scope := fun s => s.ministerOfHNK = true ∧ s.deputyGovernorConsents = true ∧
      s.confirmedByTwoThirds = true ∧ s.samePeople = false
    deontic := .permission fun _ c => c = .appointDeputy }

/-- Ustav FBiH čl. V.8 st. 2, third sentence: "Ministri nemaju zamjenike." The article is on the governments of
the cantons, with no exception for any canton (st. 4 changes only the majority that confirms a government). -/
def noDeputies : Norm Situation Conduct :=
  { source := ustavFBiH "čl. V.8 st. 2"
    scope := fun s => s.ministerOfHNK = true
    outranks := overCantonConstitution
    deontic := .duty fun _ c => c ≠ .appointDeputy }

/-- Zakon o Vladi HNK čl. 7 st. 3: "Ministri nemaju zamjenike." -/
def noDeputiesByLaw : Norm Situation Conduct :=
  { source := zakonOVladi "čl. 7 st. 3"
    scope := fun s => s.ministerOfHNK = true
    deontic := .duty fun _ c => c ≠ .appointDeputy }

/-- A minister of the canton and a person of another constituent people, with every consent čl. 49 asks for. -/
def witness : Situation :=
  { ministerOfHNK := true, deputyGovernorConsents := true, confirmedByTwoThirds := true, samePeople := false }

theorem mayAppointDeputy_applies : mayAppointDeputy.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩

theorem noDeputies_applies : noDeputies.applies witness := Norm.applies_of_no_exceptions rfl rfl

theorem noDeputiesByLaw_applies : noDeputiesByLaw.applies witness := Norm.applies_of_no_exceptions rfl rfl

/-- The governor appoints a deputy to a minister of the canton, with the deputy governor's consent and the
Assembly's confirmation: the canton's Constitution allows it, the Federation's Constitution excludes it. No
rule that reconciles norms reaches across the two legal orders. -/
theorem conflict : GenuineConflict mayAppointDeputy noDeputies :=
  ⟨witness, ⟨mayAppointDeputy_applies, noDeputies_applies, .appointDeputy, rfl, fun h => h rfl⟩,
    unsettled_of_order_ne (by simp [mayAppointDeputy, noDeputies, ustavHNK, ustavFBiH, hnk]) id id⟩

/-- The same collision within the canton, between its Constitution and its later law on the Government: they
differ in rank, so neither the later nor a narrower rule settles it. -/
theorem conflict_cantonal_law : GenuineConflict mayAppointDeputy noDeputiesByLaw :=
  ⟨witness, ⟨mayAppointDeputy_applies, noDeputiesByLaw_applies, .appointDeputy, rfl, fun h => h rfl⟩,
    unsettled_of_rank_ne (by simp [mayAppointDeputy, noDeputiesByLaw, ustavHNK, zakonOVladi]) id id⟩

/-- The Federation's norm is the one to apply in the witness situation (*lex superior*, Ustav FBiH čl. V.4).
That does not settle the pair: the canton's provision is contrary to the higher constitution. -/
theorem federation_prevails : Prevails noDeputies mayAppointDeputy witness := by
  refine ⟨noDeputies_applies, mayAppointDeputy_applies, ⟨.superior, Or.inr (Or.inr ⟨rfl, rfl⟩), id⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.1 (by simp [SameOrder, mayAppointDeputy, noDeputies, ustavHNK, ustavFBiH, hnk])
  | posterior => exact absurd h.1 (by simp [SameOrder, mayAppointDeputy, noDeputies, ustavHNK, ustavFBiH, hnk])
  | superior =>
    rcases h.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by simp [SameOrder, mayAppointDeputy, noDeputies, ustavHNK, ustavFBiH, hnk])
    · exact absurd h (by simp [mayAppointDeputy, ustavHNK, hnk])
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih1811CrossCheck
