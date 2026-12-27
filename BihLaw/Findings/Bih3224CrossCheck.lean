import BihLaw.Defeasible

/-!
# BIH-3224, cross-check (MH-2407)

Second formalization, written from the articles alone, before the first module was opened.

A third party's claim to property seized in the enforced collection of indirect taxes. The law lets the third party
lodge it and names no time limit (Zakon o postupku prinudne naplate indirektnih poreza čl. 8 st. 1). The rulebook lets
it be lodged at the latest until the order for the sale is issued (Pravilnik čl. 41 st. 2).
-/

namespace BihLaw.Findings.Bih3224CrossCheck

/-- What the third party relies on. The law names ownership, 'neko drugo pravo' and a right to be paid before the
Authority; the rulebook (čl. 39) only ownership and 'neko drugo stvarno pravo'. -/
inductive Basis where
  | ownership
  | otherRealRight
  | otherRight
  | priorityOfPayment
  deriving DecidableEq

/-- How far the collection from the piece of property has come. Under čl. 69 st. 6 of the rulebook the sale begins at
least 10 days after the sale order is served, so `saleOrdered` always lasts some time. -/
inductive Stage where
  | notSeized
  | seized
  | saleOrdered
  | saleEnded
  deriving DecidableEq

structure Situation where
  /-- The claimant is a third party, not the debtor. -/
  thirdParty : Bool
  /-- The third party considers that the seizure infringes the right, or that it is to be paid first ('smatra da').
  Its own view is enough; whether the claim is founded is decided later. -/
  considersInfringed : Bool
  basis : Basis
  stage : Stage
  /-- Proceedings before the competent court have begun (rulebook čl. 39). -/
  courtProceedingsBegun : Bool

inductive Conduct where
  | lodgeClaim
  | doNotLodge
  deriving DecidableEq

def lawSource : Source where
  jurisdiction := .state
  rank := .law
  act := "Zakon o postupku prinudne naplate indirektnih poreza"
  gazette := "Službeni glasnik BiH 89/05, 62/11"
  article := "čl. 8 st. 1"

def rulebookSource : Source where
  jurisdiction := .state
  rank := .bylaw
  act := "Pravilnik o provođenju postupka prinudne naplate indirektnih poreza"
  gazette := "Službeni glasnik BiH 35/20"
  article := "čl. 41 st. 2"

/-- Law čl. 8 st. 1: "Treća strana, koja smatra da zapljena narušava njeno pravo vlasništva ili neko drugo pravo ili pak
smatra da ima pravo da namiri svoja potraživanja prije UIO, može podnijeti zahtjev za potraživanje treće strane UIO."

Conditions: a third party; property seized; the party considers its right infringed or itself entitled to be paid
first (any `Basis`). The article sets no time limit. St. 3 lets the collection go on 'sve dok se ne završi prodaja
zaplijenjene imovine', so the permission is taken here only until the sale ends: the narrower reading, which can only
make a conflict harder to prove.

`yields` stays empty. Čl. 2 st. 2 b) says that rulebooks 'se donose u svrhu razrade ovog zakona', and čl. 23 st. 3
allows rules 'za daljnje provođenje': neither lets a rulebook depart from čl. 8. Where the law leaves conditions to
bylaws it says so (čl. 16 st. 1: 'pod uslovima koji će biti propisani podzakonskim aktima'), and čl. 8 does not. -/
def mayLodge : Norm Situation Conduct where
  source := lawSource
  scope s := s.thirdParty = true ∧ s.considersInfringed = true ∧ (s.stage = .seized ∨ s.stage = .saleOrdered)
  deontic := .permission fun _ c => c = .lodgeClaim

/-- Rulebook čl. 41 st. 2: "Zahtjev se može podnijeti nakon pljenidbe imovine, a najkasnije do izdavanja naloga za
prodaju iste."

'Zahtjev' is the claim of čl. 39: "Treća strana koja smatra da pljenidba imovine dužnika narušava njeno pravo vlasništva
ili neko drugo stvarno pravo nad imovinom koja je zaplijenjena može, prije pokretanja postupka pred nadležnim sudom,
podnijeti zahtjev za potraživanje UIO." Its conditions (third party, ownership or another real right, no court
proceedings yet) are the scope. The time limit is the content: a claim is lawful only after the seizure and before the
sale order. -/
def lodgeBeforeSaleOrder : Norm Situation Conduct where
  source := rulebookSource
  scope s := s.thirdParty = true ∧ s.considersInfringed = true ∧
    (s.basis = .ownership ∨ s.basis = .otherRealRight) ∧ s.courtProceedingsBegun = false
  deontic := .duty fun s c => c = .lodgeClaim → s.stage = .seized

/-- The owner of a thing seized as the debtor's; the sale order has been issued, the sale has not ended, and no court
proceedings have begun. -/
def witness : Situation where
  thirdParty := true
  considersInfringed := true
  basis := .ownership
  stage := .saleOrdered
  courtProceedingsBegun := false

theorem collide : Collide mayLodge lodgeBeforeSaleOrder witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl, rfl⟩, .lodgeClaim, rfl, ?_⟩
  intro h
  exact absurd (h rfl) (by decide)

/-- **The conflict.** An owner learns that their thing was seized as the debtor's after the sale order is issued and
before it is sold, and has not gone to court. The owner is a third party who considers the seizure an infringement of
ownership, so čl. 8 st. 1 of the law lets them lodge the claim. It is also a claim of čl. 39 of the rulebook, and čl. 41
st. 2 no longer lets it be lodged. A bylaw against its law is never settled by *lex specialis* or *posterior*. -/
theorem conflict : GenuineConflict mayLodge lodgeBeforeSaleOrder :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply in the witness situation (*lex superior*). -/
theorem law_prevails : Prevails mayLodge lodgeBeforeSaleOrder witness :=
  (superior_beats_posterior (a := mayLodge) (b := lodgeBeforeSaleOrder) rfl (by decide)
    (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- Control: until the sale order is issued nothing collides. -/
theorem no_collision_before_order (s : Situation) (h : s.stage = .seized) :
    ¬ Collide mayLodge lodgeBeforeSaleOrder s := by
  intro ⟨_, _, c, _, hn⟩
  exact hn fun _ => h

/-- Control: a claim to be paid before the Authority is no claim of čl. 39, so the time limit does not reach it. -/
theorem no_collision_priority (s : Situation) (h : s.basis = .priorityOfPayment) :
    ¬ Collide mayLodge lodgeBeforeSaleOrder s := by
  intro ⟨_, hb, _⟩
  rcases hb.1.2.2.1 with h' | h' <;> rw [h] at h' <;> cases h'

/-- Control, the reading not taken: if čl. 8 left the time limit to the rulebook (as čl. 16 st. 1 leaves the conditions of
the sale to bylaws), the rulebook would be settled over it and there would be no defect. -/
def mayLodgeIfDelegated : Norm Situation Conduct :=
  { mayLodge with yields := fun src => src.act = rulebookSource.act }

theorem settled_if_delegated : Settled lodgeBeforeSaleOrder mayLodgeIfDelegated := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact nomatch (show Rank.law = Rank.bylaw from hp.2.1)
  | posterior => exact nomatch (show Rank.law = Rank.bylaw from hp.2.1)
  | superior => exact hp.2 rfl
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

end BihLaw.Findings.Bih3224CrossCheck
