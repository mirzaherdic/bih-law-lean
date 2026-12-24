import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1151, cross-check (MH-1234)

Second formalization, written without reading `BihLaw.Findings.Bih1151` or the finding's explanation
(docs/method/cross-check.md), from the claim in MH-1234 and the acts in `corpus/`.

**The situation.** A person of 16 who has not finished primary school, and has lived in the Hercegovačko-neretvanski
kanton for less than a year, enrols in the programme of primary education for adults at a public institution. **The
conduct** is whether the participant is charged for it.

* Canton, Zakon o obrazovanju odraslih:
  * čl. 4 tač. e: "Odrasli su osobe starije od 15 godina koje nisu završile osnovno obrazovanje, …";
  * čl. 53 st. 1 tač. a: "U budžetu Kantona obavezno se osiguravaju sredstva za: a) troškove izvođenje programa osnovnog
    obrazovanja odraslih koji vrše javne ustanove za osobe koje imaju neprekidno mjesto prebivališta na području Kantona
    najmanje godinu dana prije raspisivanja javnog poziva";
  * čl. 52 st. 2: "Finansiranje obrazovanja odraslih vrši se iz javnih sredstava, sredstava polaznika, …";
  * čl. 34 st. 3 tač. f: the call states "visinu školarine po polazniku, ukoliko obrazovanje nije finansirano ili
    sufinansirano iz budžeta ili na drugi način".
* State, Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16 st. 5: "Obavezno obrazovanje je besplatno. Besplatno
  osnovno obrazovanje osigurava se svoj djeci."; st. 6: "Dijete u smislu ovog zakona je svaka osoba do navršene
  osamnaeste godine života."; čl. 20 st. 3: adult education is regulated "u skladu s principima i standardima
  definiranim ovim zakonom".

**The reading the proof needs.** No provision of the cantonal law says in so many words that a child may be charged.
The permission is read from čl. 34 st. 3 tač. f with čl. 52 st. 2: where the budget does not pay, there is a fee.

**The reading that removes it.** Čl. 53 st. 1 tač. a fixes what the budget *must* contain; it does not forbid paying for
others, and a fee is only one of the sources in čl. 52 st. 2. On what the law does not regulate, the laws of the
corresponding education area apply (čl. 3 st. 3), and the canton's Zakon o osnovnom odgoju i obrazovanju čl. 5 st. 2 and 3
makes primary education compulsory and free "za svu djecu" up to 18. Read so, the canton can and must provide the
programme free of charge, and nothing clashes (`no_conflict_on_budget_reading`). The text leaves both readings open.
-/

namespace BihLaw.Findings.Bih1151CrossCheck

open BihLaw

/-- A participant of a programme of primary education for adults. -/
structure Situation where
  age : Nat
  finishedPrimary : Bool
  /-- "programa osnovnog obrazovanja odraslih" -/
  primaryProgramme : Bool
  /-- "koji vrše javne ustanove" -/
  publicInstitution : Bool
  /-- days of uninterrupted residence in the canton before the public call -/
  residenceDays : Nat
  /-- financed or co-financed from the budget or otherwise (čl. 34 st. 3 tač. f), without the duty of čl. 53 st. 1 -/
  otherwiseFinanced : Bool

/-- What happens with the cost. -/
structure Conduct where
  participantCharged : Bool
  budgetPays : Bool

def zoo (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o obrazovanju odraslih Hercegovačko-neretvanskog kantona",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 4/18", article }

def ozoso : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03", article := "čl. 16 st. 5" }

/-- čl. 4 tač. e -/
def Adult (s : Situation) : Prop :=
  (15 < s.age ∧ s.finishedPrimary = false) ∨ (18 < s.age ∧ s.finishedPrimary = true)

/-- čl. 53 st. 1 tač. a: the budget must pay. -/
def BudgetMustPay (s : Situation) : Prop :=
  s.primaryProgramme = true ∧ s.publicInstitution = true ∧ 365 ≤ s.residenceDays

/-- čl. 52 st. 2 with čl. 34 st. 3 tač. f: a fee where neither the budget nor another source pays. 4/18, in force 11 May
2018. -/
def feeAllowed : Norm Situation Conduct :=
  { source := zoo "čl. 52 st. 2", enacted := 20180511
    scope := fun s => Adult s ∧ ¬ BudgetMustPay s ∧ s.otherwiseFinanced = false
    deontic := .permission fun _ c => c.participantCharged = true }

/-- čl. 53 st. 1 tač. a as it is written: a duty on the budget. -/
def budgetDuty : Norm Situation Conduct :=
  { source := zoo "čl. 53 st. 1 tač. a", enacted := 20180511
    scope := fun s => Adult s ∧ BudgetMustPay s
    deontic := .duty fun _ c => c.budgetPays = true }

/-- čl. 16 st. 5 and 6: primary education is free for everyone under 18. In force 1 July 2003. -/
def freeForChildren : Norm Situation Conduct :=
  { source := ozoso, enacted := 20030701
    scope := fun s => s.age < 18 ∧ s.primaryProgramme = true ∧ s.finishedPrimary = false
    deontic := .duty fun _ c => c.participantCharged = false }

/-- A sixteen-year-old without finished primary school, 200 days in the canton, at a public institution. -/
def witness : Situation :=
  { age := 16, finishedPrimary := false, primaryProgramme := true, publicInstitution := true, residenceDays := 200,
    otherwiseFinanced := false }

/-- On the reading that čl. 34 st. 3 tač. f and čl. 52 st. 2 allow a fee wherever the budget need not pay: the cantonal law
allows charging a child for primary education, which the state law forbids. -/
theorem conflict : GenuineConflict feeAllowed freeForChildren := by
  refine ⟨witness, ⟨?_, ?_, ⟨true, false⟩, rfl, ?_⟩, ?_⟩
  · refine Norm.applies_of_no_exceptions rfl ⟨Or.inl ⟨by decide, rfl⟩, ?_, rfl⟩
    intro h
    exact absurd h.2.2 (by decide)
  · exact Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl⟩
  · intro h
    cases h
  · exact unsettled_of_order_ne (by simp [feeAllowed, freeForChildren, zoo, ozoso]) (fun h => h) (fun h => h)

/-- On the other reading (čl. 53 st. 1 tač. a is only the least the budget must contain), there is no conflict in any
situation: paying from the budget and charging nothing honours both. -/
theorem no_conflict_on_budget_reading : ¬ GenuineConflict budgetDuty freeForChildren :=
  fun ⟨_, hc, _⟩ => hc.2.2 ⟨false, true⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih1151CrossCheck
