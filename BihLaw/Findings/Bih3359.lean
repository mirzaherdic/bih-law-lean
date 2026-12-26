import BihLaw.Defeasible

/-!
# BIH-3359: price left to one party, outside the economy

FBiH Zakon o obligacionim odnosima (Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11;
the corpus text is ekavian and not a gazette page).

* čl. 462 (heading 'Kad cena nije određena') st. 1: "Ako ugovorom o prodaji cena nije određena, a ni ugovor ne sadrži dovoljno
  podataka pomoću kojih bi se ona mogla odrediti, ugovor nema pravno dejstvo." St. 2: "Kad ugovorom o prodaji u privredi cena
  nije određena, niti u njemu ima dovoljno podataka …, kupac je dužan platiti cenu koju je prodavac redovno naplaćivao …, a u
  nedostatku ove razumnu cenu."
* čl. 466: "Odredba ugovora kojim se određivanje cene ostavlja na volju jednom ugovaraču smatra se kao da nije ni ugovorena i
  tada kupac duguje cenu kao u slučaju kad cena nije određena."

Čl. 466 names no price. It sends to 'slučaj kad cena nije određena', the very words of the heading of čl. 462, so what the buyer
owes is what čl. 462 says: nothing outside the economy, the regular or a reasonable price in it. `not_genuine` proves that this
never collides with čl. 462 st. 1. `conflict_if_literal` and `settled_if_special` are the readings not taken.
-/

namespace BihLaw.Findings.Bih3359

def zoo (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima",
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11", article }

/-- A contract of sale. -/
structure Sale where
  /-- 'ugovor u privredi' (čl. 25 st. 2). -/
  economy : Bool
  /-- A term leaves the price 'na volju jednom ugovaraču' (čl. 466). -/
  leftToOneParty : Bool
  /-- Another term determines the price. A term under čl. 466 does not count: it is 'kao da nije ni ugovorena'. -/
  priceDetermined : Bool
  /-- The contract has 'dovoljno podataka pomoću kojih bi se ona mogla odrediti' (čl. 462). -/
  enoughData : Bool
  deriving Repr

/-- What the buyer owes as the price. -/
inductive Owed where
  /-- Nothing: the contract 'nema pravno dejstvo'. -/
  | nothing
  /-- The seller's regular price or a reasonable one (čl. 462 st. 2, 3). -/
  | regularOrReasonable
  deriving Repr, DecidableEq

/-- Čl. 462 st. 2: in the economy the buyer owes the regular or a reasonable price. -/
def inEconomy : Norm Sale Owed :=
  { source := zoo "čl. 462 st. 2"
    scope := fun s => s.economy = true ∧ s.priceDetermined = false ∧ s.enoughData = false
    deontic := .duty fun _ o => o = .regularOrReasonable }

/-- Čl. 462 st. 1: no determined price and not enough data, no legal effect. St. 2 takes contracts in the economy out. -/
def noEffect : Norm Sale Owed :=
  { source := zoo "čl. 462 st. 1"
    scope := fun s => s.priceDetermined = false ∧ s.enoughData = false
    exceptions := [{ source := zoo "čl. 462 st. 2", holds := inEconomy.scope }]
    deontic := .duty fun _ o => o = .nothing }

/-- Čl. 466: the price is owed 'kao u slučaju kad cena nije određena', that is, as the paragraph of čl. 462 that governs the
sale says. -/
def leftToParty : Norm Sale Owed :=
  { source := zoo "čl. 466"
    scope := fun s => s.leftToOneParty = true
    deontic := .duty fun s o =>
      (noEffect.applies s → o = .nothing) ∧ (inEconomy.applies s → o = .regularOrReasonable) }

/-- Wherever čl. 462 st. 1 governs, owing nothing honours both provisions. -/
theorem not_genuine : ¬ GenuineConflict leftToParty noEffect := by
  intro ⟨_, h⟩
  exact h.1.2.2 .nothing
    ⟨⟨fun _ => rfl, fun he => absurd he.1 (h.1.2.1.2 _ (List.mem_singleton.2 rfl))⟩, rfl⟩

/-- The words 'kupac duguje cenu' keep a case: in the economy čl. 466 makes the buyer owe the price of čl. 462 st. 2. -/
theorem price_owed_in_economy (o : Owed) :
    let s : Sale := { economy := true, leftToOneParty := true, priceDetermined := false, enoughData := false }
    leftToParty.applies s ∧
      ((noEffect.applies s → o = .nothing) ∧ (inEconomy.applies s → o = .regularOrReasonable) → o = .regularOrReasonable) :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, fun h => h.2 (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩)⟩

/-! ## The readings not taken -/

/-- Čl. 466 read by 'kupac duguje cenu' alone: a price is owed in every sale. -/
def alwaysOwed : Norm Sale Owed :=
  { leftToParty with deontic := .duty fun _ o => o = .regularOrReasonable }

/-- A private person sells a thing to another for the price the seller will name; nothing else in the contract fixes it. -/
def witness : Sale := { economy := false, leftToOneParty := true, priceDetermined := false, enoughData := false }

theorem noEffect_applies : noEffect.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he h
  cases List.mem_singleton.1 he
  exact Bool.noConfusion h.1

/-- Then the two articles would collide, and neither condition is narrower as written. -/
theorem conflict_if_literal : GenuineConflict alwaysOwed noEffect :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, noEffect_applies, fun _ h => Owed.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with enoughData := true }) rfl (fun h => Bool.noConfusion h.2))
      (not_moreSpecific_of (t := { witness with leftToOneParty := false }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 466 as a rule of its own for one case of an undetermined price (as čl. 465 is for the third party). -/
def specialCase : Norm Sale Owed :=
  { alwaysOwed with scope := fun s => s.leftToOneParty = true ∧ s.priceDetermined = false ∧ s.enoughData = false }

/-- Then it would be the narrower rule and prevail: no conflict on this reading either. -/
theorem settled_if_special : Settled specialCase noEffect :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, { witness with leftToOneParty := false }, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3359
