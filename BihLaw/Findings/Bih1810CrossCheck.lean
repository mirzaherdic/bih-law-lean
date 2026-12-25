import BihLaw.Defeasible

/-!
# BIH-1810, cross-check: who forms the Government of HNK

Second formalization, made from the articles' text without the first (MH-1695). Under Ustav HNK čl. 49 st. 1
(with čl. 45 a) and 46) the governor, with the deputy governor's consent, names the Government the Assembly
confirms. Under Ustav FBiH čl. V.8 st. 2 and 3 (and Zakon o Vladi HNK čl. 7) it is made of the candidate the
chair of the Assembly named and the ministers that candidate proposed; no governor takes part.

"Imenuje" alone would leave a way out: a governor who names exactly the people the chair and the candidate
chose. So the conduct here is not who signs, but which Government is laid before the Assembly for
confirmation, and the situation says whom each procedure produced. `compatible_when_same` shows that the
norms collide only where the two lists differ; nothing in either act binds the governor to the chair's
candidate, or the chair to the governor's choice.
-/

namespace BihLaw.Findings.Bih1810CrossCheck

/-- The formation of a Government of Hercegovačko-neretvanski kanton. A list (the prime minister and the
ministers) is identified by a number. -/
structure Situation where
  /-- A Government of the canton is to be formed. -/
  formation : Bool
  /-- The governor has named a Government ('imenuje'). -/
  governorNamed : Bool
  /-- The deputy governor consented ('uz saglasnost zamjenika guvernera'). -/
  deputyGovernorConsents : Bool
  /-- The Government the governor named. -/
  governorsList : Nat
  /-- The chair of the Assembly has named a candidate for prime minister. -/
  chairNamed : Bool
  /-- The chair consulted the deputy chairs ('u konsultaciji sa zamjenicima predsjedavajućeg'). -/
  deputyChairsConsulted : Bool
  /-- That candidate has proposed the ministers. -/
  candidateProposed : Bool
  /-- The candidate and the ministers the candidate proposed. -/
  candidatesList : Nat
  deriving Repr, DecidableEq

/-- The conduct: which Government is laid before the Assembly for confirmation. -/
structure Conduct where
  laidBeforeAssembly : Nat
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
zamjenika guvernera Kantona, a potvrđuje Skupština dvotrećinskom većinom glasova." Čl. 46: "Guverner u
saglasnosti sa zamjenikom guvernerom imenuje i smjenjuje Vladu, …"; čl. 45: "Guverner Kantona je nadležan za:
a) imenovanje Vlade Kantona". What the Assembly confirms is the Government the governor named (čl. 39 c):
"potvrđuje imenovanje Vlade Kantona"). -/
def governorForms : Norm Situation Conduct :=
  { source := ustavHNK "čl. 49 st. 1; čl. 46; čl. 45 tač. a"
    scope := fun s => s.formation = true ∧ s.governorNamed = true ∧ s.deputyGovernorConsents = true
    deontic := .duty fun s c => c.laidBeforeAssembly = s.governorsList }

/-- The conditions of the nomination by the chair, the same in Ustav FBiH čl. V.8 st. 2 and Zakon o Vladi HNK
čl. 7 st. 1 and 2. -/
def nominated (s : Situation) : Prop :=
  s.formation = true ∧ s.chairNamed = true ∧ s.deputyChairsConsulted = true ∧ s.candidateProposed = true

/-- Ustav FBiH čl. V.8 st. 2: "Kandidata za mjesto premijera kantona imenuje predsjedavajući kantonalnog
zakonodavnog organa u konsultaciji sa zamjenicima predsjedavajućeg. Kandidat za mjesto premijera kantona
predlaže ministre."; st. 3: "Ministri zajedno sa premijerom čine vladu kantona. Vladu kantona potvrđuje
zakonodavni organ kantona …". St. 4 changes only the majority of the vote. -/
def chairForms : Norm Situation Conduct :=
  { source := ustavFBiH "čl. V.8 st. 2 i 3"
    scope := nominated
    outranks := overCantonConstitution
    deontic := .duty fun s c => c.laidBeforeAssembly = s.candidatesList }

/-- Zakon o Vladi HNK čl. 7 st. 1: "Kandidata za mjesto predsjednika Vlade imenuje predsjedavajući Skupštine
Kantona uz konsultacije sa zamjenicima predsjedavajućeg."; st. 2: "Kandidat za mjesto predsjednika Vlade
predlaže ministre."; st. 4: "Vladu Kantona potvrđuje Skupština …". -/
def chairFormsByLaw : Norm Situation Conduct :=
  { source := zakonOVladi "čl. 7 st. 1, 2 i 4"
    scope := nominated
    deontic := .duty fun s c => c.laidBeforeAssembly = s.candidatesList }

/-- Both procedures were carried out in full and produced different Governments. -/
def witness : Situation :=
  { formation := true, governorNamed := true, deputyGovernorConsents := true, governorsList := 1
    chairNamed := true, deputyChairsConsulted := true, candidateProposed := true, candidatesList := 2 }

theorem governorForms_applies : governorForms.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

theorem chairForms_applies : chairForms.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩

theorem chairFormsByLaw_applies : chairFormsByLaw.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩

theorem no_common_government (c : Conduct) :
    ¬ (c.laidBeforeAssembly = witness.governorsList ∧ c.laidBeforeAssembly = witness.candidatesList) := by
  intro ⟨h, h'⟩
  rw [h] at h'
  exact absurd h' (by decide)

/-- The governor, with the deputy governor's consent, named one Government; the candidate named by the chair
of the Assembly proposed another. The canton's Constitution has the first laid before the Assembly, the
Federation's Constitution the second. One Government cannot be both, and no rule that reconciles norms
reaches across the two legal orders. -/
theorem conflict : GenuineConflict governorForms chairForms :=
  ⟨witness, ⟨governorForms_applies, chairForms_applies, no_common_government⟩,
    unsettled_of_order_ne (by simp [governorForms, chairForms, ustavHNK, ustavFBiH, hnk]) id id⟩

/-- The same collision within the canton, between its Constitution and its later law on the Government: they
differ in rank, so neither the later nor a narrower rule settles it. -/
theorem conflict_cantonal_law : GenuineConflict governorForms chairFormsByLaw :=
  ⟨witness, ⟨governorForms_applies, chairFormsByLaw_applies, no_common_government⟩,
    unsettled_of_rank_ne (by simp [governorForms, chairFormsByLaw, ustavHNK, zakonOVladi]) id id⟩

/-- Where the governor names exactly the candidate and the ministers the candidate proposed, one conduct
honours both norms. The conflict lies in the two independent powers to choose, not in the word 'imenuje'. -/
theorem compatible_when_same (s : Situation) (h : s.governorsList = s.candidatesList) :
    ¬ Collide governorForms chairForms s :=
  fun hc => hc.2.2 ⟨s.governorsList⟩ ⟨rfl, h⟩

/-- The Federation's norm is the one to apply in the witness situation (*lex superior*, Ustav FBiH čl. V.4).
That does not settle the pair: the canton's provision is contrary to the higher constitution. -/
theorem federation_prevails : Prevails chairForms governorForms witness := by
  refine ⟨chairForms_applies, governorForms_applies, ⟨.superior, Or.inr (Or.inr ⟨rfl, rfl⟩), id⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.1 (by simp [SameOrder, governorForms, chairForms, ustavHNK, ustavFBiH, hnk])
  | posterior => exact absurd h.1 (by simp [SameOrder, governorForms, chairForms, ustavHNK, ustavFBiH, hnk])
  | superior =>
    rcases h.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by simp [SameOrder, governorForms, chairForms, ustavHNK, ustavFBiH, hnk])
    · exact absurd h (by simp [governorForms, ustavHNK, hnk])
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih1810CrossCheck
