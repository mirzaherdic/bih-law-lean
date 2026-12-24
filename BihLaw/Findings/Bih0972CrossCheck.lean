import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-0972, cross-check (MH-1188)

Second formalization, written without reading `BihLaw.Findings.Bih0972` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1188 and the texts in
`corpus/canton-tuzlanski/zakon-o-zavodu-zdravstvenog-osiguranja-tuzlanskog-kantona/` and
`corpus/fbih/zakon-o-zdravstvenom-osiguranju/`.

**The texts.**

* Cantonal čl. 23 st. 1: on the day the law enters into force the institute takes over "prava i obaveze, sredstva, … od institucija koje
  su obavljale poslove zdravstvenog osiguranja na području Kantona."
* Cantonal čl. 23 st. 2: "Zavod ne preuzima obaveze nastale poslije 31. 12. 1993. godine, kao dana prestanka rada fondova zdravstvenog
  osiguranja, do početka rada Kantonalnog zavoda."
* Cantonal čl. 23 st. 3: those that arose "u periodu kada su kantonalni organi raspolagali sredstvima doprinosa za zdravstveno
  osiguranje, padaju na teret kantonalnog budžeta."
* Federal čl. 121 st. 1: the cantonal institutes, "odnosno" the Federal institute, take over the "pripadajuća prava i obaveze" the
  Ministry of Health took from the Republic's health fund.
* Federal čl. 121 st. 2: "Pored sredstava iz stava 1. ovog člana kantonalni zavodi osiguranja odnosno Federalni zavod osiguranja i
  reosiguranja preuzimaju prava, obaveze i sredstva ostvarena tokom rada na poslovima zdravstvenog osiguranja do dana početka rada
  kantonalnog zavoda osiguranja odnosno Federalnog zavoda osiguranja i reosiguranja."

**Reading.** St. 2 of the cantonal article takes a class of obligations out of the takeover of its st. 1: read with st. 1, those of the
institutions that did the health insurance work in the canton. The federal st. 2 orders the takeover of what arose in that work until
the institute begins to work, with no earlier limit in time and no exception. "Odnosno" shares the takeover between the cantonal and
the Federal institute by whose work it was, so the federal duty is limited to obligations that fall to the cantonal one.
"Ostvarena" stands for rights, obligations and funds alike.

**Clauses that might reconcile the two, and do not.** Cantonal st. 3 names another debtor, the cantonal budget, for part of the
obligations. The federal law names the institute as the one that takes them over and leaves the canton no choice of debtor, so st. 3
confirms the collision. Cantonal čl. 3 st. 1 refers to the federal law for the institute's rights and duties without making čl. 23 give
way to it.

**The day work begins** is a fact of the situation. The two articles word the end of the period differently ('do početka rada', 'do dana
početka rada'); an obligation of an earlier day falls under both on any reading, and the scopes below use strict limits.

**The witness.** A debt to a hospital for services to insured persons, made on 1 June 1998 by the institution that then did the health
insurance work in the canton, still unpaid when the institute begins to work. The witness takes 16 November 1999 for that beginning,
the day the cantonal law entered into force; `collide_of_scopes` holds for any other day.
-/

namespace BihLaw.Findings.Bih0972CrossCheck

open BihLaw

/-- An obligation outstanding when the health insurance institute of Tuzlanski kanton begins to work. -/
structure Situation where
  /-- the day the obligation arose -/
  arose : Date
  /-- 'početak rada Kantonalnog zavoda' -/
  workBegins : Date
  /-- it arose in doing health insurance work ('tokom rada na poslovima zdravstvenog osiguranja') -/
  insuranceWork : Bool
  /-- it is an obligation of an institution that did this work in the canton (cantonal čl. 23 st. 1) -/
  institutionOfCanton : Bool
  /-- it falls to the cantonal institute, not to the Federal one ('odnosno', federal čl. 121) -/
  fallsToCantonal : Bool

/-- Whether the institute takes the obligation over. -/
inductive Conduct where
  | takesOver
  | leaves
  deriving DecidableEq

/-- "31. 12. 1993. godine, kao dana prestanka rada fondova zdravstvenog osiguranja" -/
def fundsEnded : Date := ⟨1993, 12, 31⟩

/-- The cantonal law's entry into force (čl. 28): the eighth day after 14/99 of 8 November 1999. -/
def cantonalInForce : Date := ⟨1999, 11, 16⟩

theorem cantonalInForce_eq : cantonalInForce = (⟨1999, 11, 8⟩ : Date).addDays 8 := by decide

/-- Cantonal čl. 23 st. 2: an obligation from health insurance work of an institution of st. 1, which arose after 31 December 1993 and
before the institute began to work, is not taken over. -/
def cantonalNoTakeover : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Tuzlanski", rank := .law
      act := "Zakon o Zavodu zdravstvenog osiguranja Tuzlanskog kantona"
      gazette := "Službene novine Tuzlanskog kantona 14/99, 15/13, 7/15, 14/16", article := "čl. 23 st. 2" }
  enacted := 19991116
  scope s := s.insuranceWork = true ∧ s.institutionOfCanton = true ∧ fundsEnded < s.arose ∧ s.arose < s.workBegins
  deontic := .duty fun _ c => c = .leaves

/-- Federal čl. 121 st. 2: an obligation that arose in health insurance work before the cantonal institute began to work, and falls to
it, is taken over. -/
def federalTakeover : Norm Situation Conduct where
  source :=
    { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju"
      gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article := "čl. 121 st. 2" }
  enacted := 19980102
  scope s := s.insuranceWork = true ∧ s.fallsToCantonal = true ∧ s.arose < s.workBegins
  deontic := .duty fun _ c => c = .takesOver

/-- Every obligation under both provisions is a case, whichever day the institute began to work. -/
theorem collide_of_scopes {s : Situation} (hc : cantonalNoTakeover.scope s) (hf : federalTakeover.scope s) :
    Collide cantonalNoTakeover federalTakeover s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hc, Norm.applies_of_no_exceptions rfl hf, ?_⟩
  intro c h
  have h1 : c = .leaves := h.1
  have h2 : c = .takesOver := h.2
  rw [h1] at h2
  cases h2

def hospitalDebt : Situation :=
  { arose := ⟨1998, 6, 1⟩, workBegins := cantonalInForce, insuranceWork := true, institutionOfCanton := true
    fallsToCantonal := true }

/-- The debt of 1 June 1998: the federal law has the institute take it over, the cantonal law says it does not. Two legal orders, and
neither law yields. -/
theorem conflict : GenuineConflict cantonalNoTakeover federalTakeover :=
  ⟨hospitalDebt, collide_of_scopes ⟨rfl, rfl, by decide, by decide⟩ ⟨rfl, rfl, by decide⟩,
    unsettled_of_order_ne (by simp [cantonalNoTakeover, federalTakeover]) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0972CrossCheck
