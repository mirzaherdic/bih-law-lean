import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1557: official languages and script of Zapadnohercegovački kanton: Croatian and Bosnian, Latin (Ustav ŽZH čl. 10 st. 1) vs Bosnian, Croatian and Serbian, Latin and Cyrillic (Ustav Federacije BiH čl. I.6 st. 1)

Formalized in MH-1083.

Ustav Županije Zapadnohercegovačke, čl. 10:
* st. 1: 'Službeni jezici Županije su hrvatski i bošnjački jezik. Službeno pismo je latinica.'
* st. 2: 'Ostali jezici se mogu upotrebljavati kao sredstva komunikacije i nastave, sukladno Zakonu.'

Ustav Federacije Bosne i Hercegovine, čl. I.6:
* st. 1: 'Službeni jezici Federacije Bosne i Hercegovine su: bosanski jezik, hrvatski jezik i srpski jezik. Službena pisma su
  latinica i ćirilica.'
* st. 2: 'Ostali jezici mogu se koristiti kao sredstvo komunikacije i nastave.'

Text of the cantonal Constitution: that of 1996 with its 52 amendments applied in the corpus (no official consolidated text).

Modelling choices.
* Situation: a submission to an authority, in some language and script. Conduct: whether the authority treats it as made in an
  official language and script.
* **Both provisions are closed lists.** Each names the official languages and scripts, and its st. 2 puts all other languages in a
  second class, a means of communication and teaching. So a language on the list is official and one off it is not. Čl. 10 st. 2 is
  no exception: it lets the law open such uses to Serbian, it does not make Serbian official.
* **Reading of čl. I.6.** 'Službeni jezici Federacije' are official before the authorities of its cantons too: the canton is 'federalna
  jedinica Federacije' (Ustav ŽZH čl. 1), a canton acts 'u skladu sa ovim ustavom' (čl. V.1 a) and 'Ustavi kantona moraju biti u
  skladu sa ovim ustavom' (čl. V.4). Read as naming the languages of the federal authorities only, it does not reach the canton
  and nothing collides (`no_collision_if_federal_only`). The finding rests on the first reading, as BIH-1140 and BIH-1538 do.
* 'Bošnjački' and 'bosanski' are taken as one language: the difference in name is not the finding.
* Two legal orders, neither text yields to the other (`unsettled_of_order_ne`). That the federal Constitution is higher names the
  norm to apply; it does not remove the defect.
-/

namespace BihLaw.Findings.Bih1557

inductive Language where
  | croatian
  | bosnian
  | serbian
  | other
  deriving Repr, DecidableEq

inductive Script where
  | latin
  | cyrillic
  deriving Repr, DecidableEq

inductive Authority where
  | federal
  /-- An authority of the canton or of a municipality in it. -/
  | ofCanton
  deriving Repr, DecidableEq

/-- A submission to an authority. -/
structure Submission where
  authority : Authority
  language : Language
  script : Script
  deriving Repr, DecidableEq

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .constitution,
    act := "Ustav Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/96, 2/99, 14/00, 17/00, 1/03, 10/04, 17/11",
    article }

/-- A provision of the Constitution of the Federation. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article }

/-- Ustav ŽZH čl. 10 st. 1 (quoted above). Condition encoded: an authority of the canton ('Službeni jezici Županije'). Compliant:
the submission is treated as made in an official language and script exactly when it is in Croatian or Bosnian and in the Latin
script. -/
def cantonList : Norm Submission Bool :=
  { source := cantonal "čl. 10 st. 1"
    scope := fun s => s.authority = .ofCanton
    deontic := .duty fun s official =>
      official = true ↔ (s.language = .croatian ∨ s.language = .bosnian) ∧ s.script = .latin }

/-- Ustav FBiH čl. I.6 st. 1 (quoted above). Conditions encoded: none, every authority in the Federation. Compliant: the submission is
treated as made in an official language and script exactly when it is in Bosnian, Croatian or Serbian (both scripts are
official). -/
def federalList : Norm Submission Bool :=
  { source := federal "čl. I.6 st. 1"
    scope := fun _ => True
    deontic := .duty fun s official =>
      official = true ↔ s.language = .bosnian ∨ s.language = .croatian ∨ s.language = .serbian }

/-- Witness: a citizen files a request with a cantonal ministry in Serbian and in Cyrillic. -/
def witness : Submission := { authority := .ofCanton, language := .serbian, script := .cyrillic }

theorem unsettled : ¬ Settled cantonList federalList ∧ ¬ Settled federalList cantonList :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The request is in an official language and script under the federal Constitution (čl. I.6 st. 1) and in neither under the
canton's own (čl. 10 st. 1), so the ministry cannot treat it as both require. -/
theorem conflict : GenuineConflict cantonList federalList :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    fun _ ⟨hc, hf⟩ => Script.noConfusion (hc.1 (hf.2 (.inr (.inr rfl)))).2⟩, unsettled⟩

/-- The language alone: Serbian in the Latin script. -/
theorem conflict_language :
    GenuineConflictAt cantonList federalList { authority := .ofCanton, language := .serbian, script := .latin } :=
  ⟨⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    fun _ ⟨hc, hf⟩ => (hc.1 (hf.2 (.inr (.inr rfl)))).1.elim (fun h => Language.noConfusion h)
      (fun h => Language.noConfusion h)⟩, unsettled⟩

/-- The script alone: Croatian in Cyrillic. -/
theorem conflict_script :
    GenuineConflictAt cantonList federalList { authority := .ofCanton, language := .croatian, script := .cyrillic } :=
  ⟨⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    fun _ ⟨hc, hf⟩ => Script.noConfusion (hc.1 (hf.2 (.inr (.inl rfl)))).2⟩, unsettled⟩

/-- Čl. I.6 st. 1 read as naming the languages of the federal authorities only. -/
def federalOnly : Norm Submission Bool :=
  { federalList with scope := fun s => s.authority = .federal }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_federal_only (s : Submission) : ¬ Collide cantonList federalOnly s := by
  intro ⟨hc, hf, _⟩
  exact Authority.noConfusion ((hc.1 : s.authority = .ofCanton).symm.trans (hf.1 : s.authority = .federal))

end BihLaw.Findings.Bih1557
