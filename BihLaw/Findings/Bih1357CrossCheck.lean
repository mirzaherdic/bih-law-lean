import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1357, cross-check (MH-1338)

Second formalization, written without reading `BihLaw.Findings.Bih1357` or the finding's explanation
(`docs/method/cross-check.md`).

* ŽZH čl. 26 st. 4: "Protiv rješenja iz stavaka (1) ovog članka kandidat koji nije primljen u radni odnos može u roku od
  15 dana od dana prijema rješenja, izjaviti priziv Odboru za prizive"; st. 1: the decision is delivered to all candidates
  of the public competition.
* FBiH čl. 26 st. 1: "Kandidat koji nije primljen u radni odnos ima pravo da po prijemu obavještenja o izboru primljenih
  kandidata, na obavještenje, odnosno rješenje o prijemu u radni odnos izjavi žalbu Odboru za žalbe u roku od osam dana
  od dana prijema rješenja, odnosno obavještenja."

**Reading.** Both periods run from the candidate's receipt and are given in days without more, so in one unit. Each law
fixes the one period of the same remedy: the decision's instruction on the remedy must state it and the appeals body must
judge lateness by it. The conduct is therefore the period applied. The two laws also name different appeals bodies
(BIH-1364); that does not change the period. The general period of čl. 16 st. 1 of both laws (15 days) is for the
employee's own rights and gives way in the FBiH law to čl. 26 ("ako ovim Zakonom nije drugačije određeno").


**Priority.** Two legal orders (canton and Federation) of one rank: *specialis* and *posterior* do not reach across them.
ŽZH čl. 62: with the 2008 law's entry into force "na teritoriju Županije se prestaje primjenjivati Zakon o namještenicima
u organima državne službe u Federaciji". A canton cannot end a federal law's validity; the clause is encoded as
`overrides`, which has no effect across legal orders. FBiH čl. 79 had told the cantons to repeal their own laws on
employees within three months ("staviti van snage svoje zakone"). Neither law yields to the other. `enacted` is the
entry into force of each law as first published (18. 11. 2008, 16. 8. 2005); nothing here rests on it.
-/

namespace BihLaw.Findings.Bih1357CrossCheck

open BihLaw

def cantonSrc (art : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 6/21 – pročišćeni tekst (16/08, 14/13, 6/20)",
    article := art }

def fbihSrc (art : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article := art }

/-- Whose administrative body it is. ŽZH čl. 1: "u tijelima državne uprave Županije Zapadnohercegovačke …, grada i
općina". FBiH čl. 1: "u organima državne uprave Federacije Bosne i Hercegovine …, kantona, grada i općina". Bodies to
which each law applies only correspondingly and unless a special law provides otherwise (ŽZH čl. 56, FBiH čl. 73:
services of the legislature, courts, prosecutors, prisons) are outside the type, so outside both norms alike. -/
inductive Body where
  | zzhCanton | zzhLocal | elsewhereInFederation
  deriving Repr, DecidableEq

/-- An administrative body of the canton or of a city or municipality in it (ŽZH čl. 1). -/
def Body.inZzh (b : Body) : Prop := b = .zzhCanton ∨ b = .zzhLocal

/-- Which advertisement the candidate answered. Internal ones have the same appeal: ŽZH čl. 21 st. 5 applies čl. 23 to
26 to them, FBiH čl. 22 st. 4 applies čl. 26. -/
inductive Call where
  | publicAd | internalAd
  deriving Repr, DecidableEq

/-- What the candidate received: the decision on admission of the chosen person, or a notice of who was chosen (FBiH
čl. 22 st. 3; the ŽZH law knows only the decision). -/
inductive Received where
  | decision | notice
  deriving Repr, DecidableEq

/-- A person applied for a post in a body. `employeePost`: of an employee (namještenik; čl. 3 of both laws), not of a
civil servant. `admitted`: the person was taken into employment. -/
structure Candidacy where
  body : Body
  employeePost : Bool
  call : Call
  admitted : Bool
  received : Received
  deriving Repr, DecidableEq

/-- The appeal period applied to the decision, in days from its receipt. -/
abbrev PeriodDays := Nat

/-- ŽZH čl. 26 st. 4 with st. 1, čl. 21 st. 5, čl. 1 and 3: a candidate not admitted to an employee's post in a body of
the canton, a city or a municipality, who received the decision. The period is 15 days. -/
def canton : Norm Candidacy PeriodDays :=
  { source := cantonSrc "čl. 26 st. 4", enacted := 20081118,
    scope := fun s => s.body.inZzh ∧ s.employeePost = true ∧ s.admitted = false ∧ s.received = .decision,
    overrides := fun src => src.act = (fbihSrc "").act,
    deontic := .duty fun _ c => c = 15 }

/-- FBiH čl. 26 st. 1 with čl. 1 and 3: a candidate not admitted to an employee's post in a body of any level of the
Federation, who received the decision or the notice. The period is eight days. -/
def federal : Norm Candidacy PeriodDays :=
  { source := fbihSrc "čl. 26 st. 1", enacted := 20050816,
    scope := fun s => s.employeePost = true ∧ s.admitted = false,
    deontic := .duty fun _ c => c = 8 }

/-- An unsuccessful candidate of a public competition for an employee's post in a cantonal ministry, who received the
decision admitting another. -/
def witness : Candidacy :=
  { body := .zzhCanton, employeePost := true, call := .publicAd, admitted := false, received := .decision }

/-- The witness is a candidate not admitted (both articles) in a cantonal body (čl. 1 of both laws): ŽZH čl. 26 st. 4
gives 15 days from receipt, FBiH čl. 26 st. 1 eight. No single period is both. -/
theorem conflict : GenuineConflict canton federal := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c h
  exact absurd (h.1.symm.trans h.2) (by decide)

/-- What turns on it: an appeal lodged on day `d` after receipt is in time under the ŽZH period and late under the FBiH
one exactly on days 9 to 15. -/
theorem lateness_differs (d : Nat) : (d ≤ 15 ∧ ¬ d ≤ 8) ↔ (9 ≤ d ∧ d ≤ 15) := by omega

end BihLaw.Findings.Bih1357CrossCheck
