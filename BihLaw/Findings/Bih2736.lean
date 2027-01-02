import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2736: retail sale of ozone-depleting substances to a buyer without a permit: the responsible person is fined 2.000 to 10.000 KM (čl. 74 st. 2 tač. c, st. 4) vs 500 to 1.000 KM (čl. 76 st. 1 tač. f, st. 2)

Formalized in MH-1974. FBiH Zakon o zaštiti zraka (Službene novine Federacije BiH 72/24).

Čl. 49 tač. c bans 'stavljanje u promet na malo supstanci koje oštećuju ozonski omotač i zamjenskih supstanci, odnosno zabrana prodaje kupcima koji
nemaju pribavljenu dozvolu iz člana 47. ovog Zakona'. Two penal items cite čl. 49 for it: čl. 74 st. 2 tač. c (any sale to a person without the permit)
and čl. 76 st. 1 tač. f (any retail trade).

Modelling choices.
* Situation: who is before the misdemeanour court, and the sale. Conduct: the fine, in KM.
* **One misdemeanour.** Both items cite one point of one article and the act is one sale by one seller. 'Odnosno' is read as joining two descriptions of
  one ban. If the point holds two bans, there are two misdemeanours, each with its own fine (FBiH Zakon o prekršajima, 63/14 and 19/25, čl. 24), and
  nothing collides (`no_collision_if_two`).
* **Priority.** One act, no clause on priority. Each item is compared whole: tač. c also covers wholesale, tač. f also a buyer who has the permit. The
  conditions cross. Dividing one item only would settle the pair, in either direction (`settled_if_retail_limb_alone`, `settled_if_item_f_without_permit`).
* **Mitigation.** Čl. 19 of the Zakon o prekršajima lets a fine go below the minimum, not below the least statutory amount (čl. 22 st. 4). It is part of
  the compliant fines; the witness has no mitigating circumstances.
* A craftsman is outside both items (čl. 78 has neither).
-/

namespace BihLaw.Findings.Bih2736

inductive Offender where
  /-- 'pravno lice' -/
  | legalPerson
  /-- 'odgovorno lice u pravnom licu' -/
  | responsible
  deriving DecidableEq, Repr

/-- A sale of ozone-depleting or substitute substances in the Federation. -/
structure Case where
  offender : Offender
  /-- The sale is retail trade ('stavlja u promet na malo'); false: wholesale. -/
  retail : Bool
  /-- The buyer has the permit of čl. 47. -/
  buyerPermit : Bool
  /-- The court finds the grounds of čl. 19 of the Zakon o prekršajima and mitigates the fine. -/
  mitigated : Bool
  deriving Repr

/-- The least statutory fine, in KM (Zakon o prekršajima čl. 22 st. 4). -/
def leastFine : Offender → Nat
  | .legalPerson => 500
  | .responsible => 50

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti zraka"
    gazette := "Službene novine Federacije BiH 72/24", article }

/-- A fine within a range, or below its minimum when it is mitigated. -/
def Within (lo hi : Nat) (s : Case) (c : Nat) : Prop :=
  (lo ≤ c ∨ (s.mitigated = true ∧ leastFine s.offender ≤ c)) ∧ c ≤ hi

/-- čl. 74 st. 2 tač. c: 'vrši prodaju supstanci koje oštećuju ozonski omotač i zamjenskih supstanci licima koja nemaju pribavljene dozvole (član 49.)';
st. 4: 'Za prekršaj iz stava (2) ovog člana bit će kažnjeno i odgovorno lice u pravnom licu novčanom kaznom od 2.000,00 KM do 10.000,00 KM.'

Conditions encoded: the responsible person; a sale, retail or not, to a buyer without the permit. -/
def noPermitFine : Norm Case Nat :=
  { source := src "čl. 74 st. 2 tač. c, st. 4"
    scope := fun s => s.offender = .responsible ∧ s.buyerPermit = false
    deontic := .duty (Within 2000 10000) }

/-- čl. 76 st. 1 tač. f: 'stavlja u promet na malo supstance koje oštećuju ozonski omotač i zamjenske supstance (član 49.)'; st. 2: 'Za prekršaj iz stava
(1) ovog člana bit će kažnjeno novčanom kaznom od 500,00 KM do 1.000,00 KM i odgovorno lice u pravnom licu.'

Conditions encoded: the responsible person; retail trade, whoever buys. -/
def retailFine : Norm Case Nat :=
  { source := src "čl. 76 st. 1 tač. f, st. 2"
    scope := fun s => s.offender = .responsible ∧ s.retail = true
    deontic := .duty (Within 500 1000) }

/-- A shop sells a cylinder of refrigerant over the counter to a customer without the permit of čl. 47; its manager is before the court. No mitigating
circumstances. -/
def witness : Case :=
  { offender := .responsible, retail := true, buyerPermit := false, mitigated := false }

theorem collide : Collide noPermitFine retailFine witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩
  intro c ⟨⟨h1, _⟩, _, h2⟩
  rcases h1 with h1 | h1
  · omega
  · exact Bool.noConfusion h1.1

/-- The items cross: a wholesale sale without the permit is under the first alone, a retail sale to a buyer with the permit under the second alone. -/
theorem items_cross : ¬ MoreSpecific noPermitFine retailFine ∧ ¬ MoreSpecific retailFine noPermitFine :=
  ⟨not_moreSpecific_of (t := { witness with retail := false }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2),
    not_moreSpecific_of (t := { witness with buyerPermit := true }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2)⟩

/-- The witness in words: a shop sells refrigerant over the counter to a customer without the permit. Čl. 74 st. 4 asks for at least 2.000 KM from the
responsible person, čl. 76 st. 2 for at most 1.000 KM, for the same sale. One act, crossing conditions, no clause on priority. -/
theorem conflict : GenuineConflict noPermitFine retailFine :=
  ⟨witness, collide, unsettled_within_act_of_incomparable rfl items_cross.1 items_cross.2
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- For the company the ranges (4.000 to 20.000 and 2.000 to 10.000 KM) meet: a fine of 5.000 KM keeps both. -/
theorem company_ranges_meet (s : Case) : Within 4000 20000 s 5000 ∧ Within 2000 10000 s 5000 :=
  ⟨⟨Or.inl (by decide), by decide⟩, Or.inl (by decide), by decide⟩

/-- A mitigated fine can keep both items: 800 KM. -/
theorem no_collision_if_mitigated : ¬ Collide noPermitFine retailFine { witness with mitigated := true } :=
  fun h => h.2.2 800 ⟨⟨Or.inr ⟨rfl, by decide⟩, by decide⟩, Or.inl (by decide), by decide⟩

/-- A fine for each of two misdemeanours (Zakon o prekršajima čl. 24). -/
structure Fines where
  forNoPermit : Nat
  forRetail : Nat

def noPermitOwn : Norm Case Fines :=
  { source := noPermitFine.source, scope := noPermitFine.scope, deontic := .duty fun s f => Within 2000 10000 s f.forNoPermit }

def retailOwn : Norm Case Fines :=
  { source := retailFine.source, scope := retailFine.scope, deontic := .duty fun s f => Within 500 1000 s f.forRetail }

/-- Reading not taken: čl. 49 tač. c holds two bans, retail trade as such and sale without the permit. Each range then bounds its own fine. -/
theorem no_collision_if_two (s : Case) : ¬ Collide noPermitOwn retailOwn s :=
  fun h => h.2.2 ⟨2000, 500⟩ ⟨⟨Or.inl (Nat.le_refl _), by decide⟩, Or.inl (Nat.le_refl _), by decide⟩

/-- Čl. 76 tač. f kept for buyers who have the permit. -/
def retailToPermitHolders : Norm Case Nat :=
  { retailFine with scope := fun s => retailFine.scope s ∧ s.buyerPermit = true }

theorem no_collision_if_retail_to_permit_holders (s : Case) : ¬ Collide noPermitFine retailToPermitHolders s := by
  intro ⟨h1, h2, _⟩
  have a := h1.1.2
  rw [h2.1.2] at a
  exact Bool.noConfusion a

/-- The retail sales of čl. 74 tač. c taken alone. -/
def noPermitRetailLimb : Norm Case Nat :=
  { noPermitFine with scope := fun s => noPermitFine.scope s ∧ s.retail = true }

/-- Reading not taken: then čl. 74 is the special rule and 2.000 to 10.000 KM prevails. -/
theorem settled_if_retail_limb_alone : Settled noPermitRetailLimb retailFine :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.1, h.2⟩, { witness with buyerPermit := true }, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 76 tač. f read with the second half of čl. 49 tač. c: retail trade with buyers who have no permit. -/
def retailWithoutPermit : Norm Case Nat :=
  { retailFine with scope := fun s => retailFine.scope s ∧ s.buyerPermit = false }

/-- Reading not taken: if 'odnosno' makes the missing permit a part of the banned retail trade, čl. 76 is the special rule and 500 to 1.000 KM prevails. -/
theorem settled_if_item_f_without_permit : Settled retailWithoutPermit noPermitFine :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.1, h.2⟩, { witness with retail := false }, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2736
