import BihLaw.Defeasible

/-!
# BIH-3357, blind cross-check (MH-2491)

Written from the claim and the corpus text, before the first formalization was opened.

Zakon o obligacionim odnosima (FBiH; the corpus text is the ekavian SFRJ edition):

* Čl. 374 st. 1: 'Međusobna potraživanja pravnih lica iz ugovora o prometu robe i usluga kao i potraživanja naknade za izdatke učinjene u vezi s tim ugovorima,
  zastarevaju za tri godine.' ('društvenih' before 'pravnih lica' was deleted by 42/11.) 'Međusobna' is read as claims of one legal person against another, not as
  claims on both sides.
* Čl. 378 st. 1: 'Zastarevaju za jednu godinu: 1) potraživanje naknade za isporučenu električnu i toplotnu energiju, …, kad je isporuka odnosno usluga izvršena za
  potrebe domaćinstva; 2) potraživanje radio-stanice i radio-televizijske stanice za upotrebu radio-prijemnika i televizijskog prijemnika; 3) potraživanje pošte,
  telegrafa i telefona za upotrebu telefona i poštanskih pregradaka, kao i druga njihova potraživanja koja se naplaćuju u tromesečnim ili kraćim rokovima;
  4) potraživanje pretplate na povremene publikacije, računajući od isteka vremena za koje je publikacija naručena.'
* Only tač. 1 has the condition of a household, so tač. 2 to 4 cover a debtor that is a legal person. An inference from the words; `no_common_case_if_households_only`.
* Čl. 360: after the time has run the right to demand performance ends, and the court may take it into account only when the debtor invokes it. Čl. 361, 362: the
  time runs from the day after the claim could be demanded and is complete when its last day ends.
* Čl. 379 st. 1: claims established by a final decision or a settlement in court are barred in ten years, 'pa i ona za koja zakon inače predviđa kraći rok'.
* Čl. 364: a contract cannot change the times.

Tač. 2 meets čl. 374 only where the station's claim rests on a contract on services; a fee owed by law alone does not (`feeByLaw`). The conditions cross: čl. 378 also
covers natural persons, čl. 374 every other claim between legal persons. No clause orders them. If only the subject of the claim counted, čl. 378 would be the
special rule: `settled_if_only_between_legal_persons`.
-/

namespace BihLaw.Findings.Bih3357CrossCheck

open BihLaw

/-- What the claim is for. -/
inductive Subject where
  /-- tač. 2: use of a radio or television set, claimed by the station -/
  | receiver
  /-- tač. 3: use of a telephone or post-office box, claimed by the post, telegraph or telephone -/
  | telephoneOrBox
  /-- tač. 3: another claim of the post, telegraph or telephone -/
  | otherPostal
  /-- tač. 4: subscription to a periodical -/
  | periodical
  | anythingElse
  deriving DecidableEq, Repr

/-- A claim, with the time that has run. Times are complete years since the last interruption, without standstill (čl. 381 to 392). -/
structure Claim where
  subject : Subject
  creditorLegalPerson : Bool
  debtorLegalPerson : Bool
  /-- from a contract on trade in goods or services, or for expenses made in connection with one -/
  fromTradeContract : Bool
  /-- charged at intervals of three months or less (tač. 3, second half) -/
  chargedQuarterlyOrMore : Bool
  /-- the use or delivery was for a household (named only in tač. 1) -/
  household : Bool
  /-- established by a final decision or a settlement in court (čl. 379) -/
  established : Bool
  /-- the debtor invokes the limitation (čl. 360 st. 3) -/
  invoked : Bool
  /-- complete years since the claim could be demanded (čl. 361 st. 1) -/
  yearsSinceDue : Nat
  /-- complete years since the end of the subscribed time (tač. 4) -/
  yearsSinceSubscriptionEnd : Nat
  deriving DecidableEq, Repr

/-- What the court does with the creditor's demand for performance, as far as time is concerned. -/
inductive Ruling where
  | barred
  | notBarred
  deriving DecidableEq, Repr

def source (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima"
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11"
    article }

/-- Čl. 379 st. 1. -/
def established : Exception Claim := { source := source "čl. 379 st. 1", holds := fun s => s.established = true }

/-- The claim is treated as barred exactly when the debtor invokes it and the time of the article has run (čl. 360, 362). -/
def barredAfter (years : Nat) (elapsed : Claim → Nat) : Deontic Claim Ruling :=
  .duty fun s r => r = .barred ↔ (s.invoked = true ∧ years ≤ elapsed s)

/-- From when each claim of čl. 378 counts: tač. 4 from the end of the subscription, the others from when they could be demanded. -/
def elapsed (s : Claim) : Nat := if s.subject = .periodical then s.yearsSinceSubscriptionEnd else s.yearsSinceDue

/-- Čl. 374 st. 1: a claim of one legal person against another from a contract on trade in goods and services, or for expenses in connection with it: three years. -/
def threeYears : Norm Claim Ruling where
  source := source "čl. 374 st. 1"
  enacted := 19781001
  scope s := s.creditorLegalPerson = true ∧ s.debtorLegalPerson = true ∧ s.fromTradeContract = true
  exceptions := [established]
  deontic := barredAfter 3 Claim.yearsSinceDue

/-- The claims of čl. 378 st. 1 tač. 2 to 4; the interval of three months binds only the other claims of tač. 3. -/
def Listed (s : Claim) : Prop :=
  s.subject = .receiver ∨ s.subject = .telephoneOrBox ∨ (s.subject = .otherPostal ∧ s.chargedQuarterlyOrMore = true) ∨ s.subject = .periodical

/-- Čl. 378 st. 1 tač. 2, 3 and 4: one year, whoever the debtor is. -/
def oneYear : Norm Claim Ruling where
  source := source "čl. 378 st. 1 tač. 2, 3 i 4"
  enacted := 19781001
  scope := Listed
  exceptions := [established]
  deontic := barredAfter 1 elapsed

/-- A telephone bill of a natural person: under čl. 378 only. -/
def citizen : Claim := ⟨.telephoneOrBox, true, false, true, true, true, false, true, 2, 2⟩

/-- The price of goods between two companies: under čl. 374 only. -/
def goods : Claim := ⟨.anythingElse, true, true, true, false, false, false, true, 2, 2⟩

theorem not_listed_goods : ¬ Listed goods := by
  intro h
  rcases h with h | h | h | h
  · cases h
  · cases h
  · cases h.1
  · cases h

theorem unsettled : ¬ Settled threeYears oneYear ∧ ¬ Settled oneYear threeYears :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := goods) ⟨rfl, rfl, rfl⟩ not_listed_goods)
    (not_moreSpecific_of (t := citizen) (Or.inr (Or.inl rfl)) (fun h => by cases h.2.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem applies_of {n : Norm Claim Ruling} (hn : n.exceptions = [established]) {s : Claim} (h : n.scope s) (he : s.established = false) :
    n.applies s := by
  refine ⟨h, ?_⟩
  rw [hn]
  intro e hm hh
  cases hm with
  | head =>
    have hh' : s.established = true := hh
    rw [he] at hh'
    cases hh'
  | tail _ h' => cases h'

/-- Every claim under both articles that is not established by a decision, once a year has run by čl. 378 and three have not by čl. 374, and the debtor invokes it. -/
theorem conflict_each {s : Claim} (ha : threeYears.scope s) (hb : Listed s) (he : s.established = false) (hi : s.invoked = true)
    (h₁ : 1 ≤ elapsed s) (h₃ : s.yearsSinceDue < 3) : GenuineConflictAt threeYears oneYear s := by
  refine ⟨⟨applies_of rfl ha he, applies_of rfl hb he, ?_⟩, unsettled⟩
  intro r ⟨hr₃, hr₁⟩
  have hbar : r = .barred := hr₁.2 ⟨hi, h₁⟩
  have h := (hr₃.1 hbar).2
  omega

/-- A company owes a telephone company for calls; the bill could be demanded two years ago. -/
def telephone : Claim := ⟨.telephoneOrBox, true, true, true, true, false, false, true, 2, 2⟩

/-- **BIH-3357.** The witness: a telephone company sues another company for a bill that fell due two years ago, and the debtor invokes the limitation. By čl. 374 st. 1 (two
legal persons, a contract on services) the claim is not barred before three years; by čl. 378 st. 1 tač. 3 (use of a telephone) it was barred after one. -/
theorem conflict : GenuineConflict threeYears oneYear :=
  ⟨telephone, conflict_each ⟨rfl, rfl, rfl⟩ (Or.inr (Or.inl rfl)) rfl rfl (by decide) (by decide)⟩

/-- Tač. 2, where the station's claim rests on a contract. -/
theorem conflict_receiver : GenuineConflictAt threeYears oneYear { telephone with subject := .receiver } :=
  conflict_each ⟨rfl, rfl, rfl⟩ (Or.inl rfl) rfl rfl (by decide) (by decide)

/-- Tač. 3, another claim charged at short intervals. -/
theorem conflict_other_postal : GenuineConflictAt threeYears oneYear { telephone with subject := .otherPostal } :=
  conflict_each ⟨rfl, rfl, rfl⟩ (Or.inr (Or.inr (Or.inl ⟨rfl, rfl⟩))) rfl rfl (by decide) (by decide)

/-- Tač. 4: the subscription was due two years ago and ended one year ago. -/
theorem conflict_periodical :
    GenuineConflictAt threeYears oneYear { telephone with subject := .periodical, yearsSinceSubscriptionEnd := 1 } :=
  conflict_each ⟨rfl, rfl, rfl⟩ (Or.inr (Or.inr (Or.inr rfl))) rfl rfl (by decide) (by decide)

/-! ## Controls -/

/-- A fee for a receiver owed by law and not by contract is outside čl. 374. -/
def feeByLaw : Claim := { telephone with subject := .receiver, fromTradeContract := false }

theorem fee_by_law_outside : ¬ threeYears.applies feeByLaw := fun h => by cases h.1.2.2

/-- A claim established by a final decision is outside both. -/
theorem no_conflict_if_established {s : Claim} (h : s.established = true) : ¬ GenuineConflictAt threeYears oneYear s :=
  not_genuine_of_defeated (Or.inl ⟨established, List.Mem.head _, h⟩)

/-- The household condition of tač. 1 read into tač. 2 to 4, a legal person having no household. -/
def oneYearHousehold : Norm Claim Ruling :=
  { oneYear with scope := fun s => Listed s ∧ s.household = true ∧ s.debtorLegalPerson = false }

theorem no_common_case_if_households_only : ¬ GenuineConflict threeYears oneYearHousehold := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  have h₁ : s.debtorLegalPerson = true := ha.1.2.1
  have h₂ : s.debtorLegalPerson = false := hb.1.2.2
  rw [h₁] at h₂
  cases h₂

/-- Čl. 378 compared with čl. 374 only for the claims both cover. It would then be the narrower rule and prevail; but its words are not limited to legal persons. -/
def oneYearLegalPersons : Norm Claim Ruling :=
  { oneYear with scope := fun s => Listed s ∧ threeYears.scope s }

theorem settled_if_only_between_legal_persons : Settled oneYearLegalPersons threeYears :=
  settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.2, goods, ⟨rfl, rfl, rfl⟩, fun h => not_listed_goods h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3357CrossCheck
