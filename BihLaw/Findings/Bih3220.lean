import BihLaw.Defects

/-!
# BIH-3220: payment of excise after the first sale for stamped goods 'koji ne podliježu plaćanju akcize prema stavu (3)' (Zakon o akcizama u BiH čl. 23 st. 4) — not a dead rule

Bosnia and Herzegovina: Zakon o akcizama u Bosni i Hercegovini (Službeni glasnik BiH 49/09, 49/14, 60/14, 91/17, 50/22; the
Parliamentary Assembly's unofficial consolidation of August 2022, with čl. 23 as 50/22 čl. 2 left it). Read in MH-2211.

The texts.
* Čl. 22: excise is calculated on '… c) preuzimanja akciznih markica za duhanske prerađevine; d) preuzimanja akciznih markica
  za alkoholna pića, voćne prirodne rakije i vina;'.
* Čl. 23 st. 3: 'U slučajevima iz člana 22. stav (1) tač. b) i c) i kod uvoza akciznih proizvoda iz tačke d) ovog zakona,
  poreski obveznik dužan je platiti akcizu u roku propisanom za plaćanje uvoznih dažbina.'
* Čl. 23 st. 4: 'U slučajevima iz člana 22. stav (1) tač. c) i d) ovog zakona, za proizvode koji ne podliježu plaćanju akcize
  prema stavu (3) ovog člana poreski obveznik dužan je akcizu platiti u roku od deset dana po isteku mjeseca u kojem je
  došlo do izdavanja računa proizvođača pri prvoj prodaji …'.

Why it is no dead rule.
* St. 4 names two cases, tač. c and tač. d; one is enough. Domestic spirits and wine are in tač. d and never in st. 3, whichever
  way st. 3 is read, so the conditions of st. 4 hold for them (`not_dead`).
* The claim is only about its tobacco case. That is empty if st. 3 takes in every taking of tobacco stamps
  (`tobacco_case_empty_if_all`), and has cases if st. 3 speaks of imports, as its time limit ('u roku propisanom za plaćanje
  uvoznih dažbina') does (`tobacco_case_live`). The act shows that it means the second: st. 4 itself names tač. c among cases
  that can be outside st. 3; čl. 46a st. 2, on tobacco products, speaks of payment 'na način propisan članom 23. st. (3) i
  (4)', so st. 4 pays for tobacco too; 50/22 čl. 2 deleted the separate paragraph that had tobacco excise paid when the
  stamps are taken; and a domestic producer has no import duties. Rulebook čl. 25 st. 1, as 85/22 changed it, applies the
  import time limit 'kod uvoza … duhanskih prerađevina'.
-/

namespace BihLaw.Findings.Bih3220

/-- How far 'tač. b) i c) i kod uvoza … iz tačke d)' in čl. 23 st. 3 reaches for tobacco. -/
inductive Reading where
  /-- Only imported tobacco products. -/
  | imports
  /-- Every taking of stamps for tobacco products. -/
  | all
  deriving Repr, DecidableEq

/-- What the stamps are for. -/
inductive Goods where
  /-- Čl. 22 tač. c. -/
  | tobacco
  /-- Čl. 22 tač. d: spirits, fruit brandy, wine. -/
  | alcohol
  deriving Repr, DecidableEq

/-- A taking of excise stamps. -/
structure Taking where
  goods : Goods
  imported : Bool
  /-- First sale or delivery has taken place. -/
  soldOrDelivered : Bool
  deriving Repr

/-- Whether excise was paid within ten days after the month of the first sale or delivery. -/
structure Payment where
  paidInTime : Bool
  deriving Repr, DecidableEq

/-- Subject to payment under čl. 23 st. 3 (stamped goods). -/
def underSt3 (r : Reading) (s : Taking) : Prop :=
  match s.goods with
  | .tobacco => r = .all ∨ s.imported = true
  | .alcohol => s.imported = true

/-- Čl. 23 st. 4: "U slučajevima iz člana 22. stav (1) tač. c) i d) ovog zakona, za proizvode koji ne podliježu plaćanju
akcize prema stavu (3) ovog člana poreski obveznik dužan je akcizu platiti u roku od deset dana po isteku mjeseca u kojem
je došlo do izdavanja računa proizvođača pri prvoj prodaji …". Conditions: stamps of tač. c or d, goods not subject to
st. 3, first sale or delivery. -/
def payAfterFirstSale (r : Reading) : Norm Taking Payment :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o akcizama u Bosni i Hercegovini",
                gazette := "Službeni glasnik BiH 49/09, 49/14, 60/14, 91/17, 50/22", article := "čl. 23 st. 4" }
    scope := fun s => (s.goods = .tobacco ∨ s.goods = .alcohol) ∧ ¬ underSt3 r s ∧ s.soldOrDelivered = true
    deontic := .duty fun _ c => c.paidInTime = true }

/-- On either reading of st. 3 the rule has cases: a winery in BiH that sold the wine it took stamps for. -/
theorem not_dead (r : Reading) : ¬ DeadRule (payAfterFirstSale r) :=
  not_deadRule_of_scope (s := ⟨.alcohol, false, true⟩) ⟨Or.inr rfl, fun h => Bool.noConfusion h, rfl⟩

/-- On the act's own reading the tobacco case has cases too: a cigarette factory in BiH. -/
theorem tobacco_case_live : ∃ s : Taking, s.goods = .tobacco ∧ (payAfterFirstSale .imports).scope s :=
  ⟨⟨.tobacco, false, true⟩, rfl, Or.inl rfl,
    fun h => h.elim (fun h => Reading.noConfusion h) (fun h => Bool.noConfusion h), rfl⟩

/-- The reading not taken: only if st. 3 takes in domestic tobacco is the mention of tač. c in st. 4 empty. -/
theorem tobacco_case_empty_if_all (s : Taking) (h : s.goods = .tobacco) : ¬ (payAfterFirstSale .all).scope s := by
  intro ⟨_, hn, _⟩
  apply hn
  unfold underSt3
  rw [h]
  exact Or.inl rfl

end BihLaw.Findings.Bih3220
