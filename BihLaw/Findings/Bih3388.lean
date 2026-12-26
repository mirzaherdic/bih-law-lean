import BihLaw.Defeasible

/-!
# BIH-3388: the traveller leaves after the journey has begun and a replacement is found

FBiH Zakon o obligacionim odnosima (Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11;
the corpus text is ekavian and not a gazette page).

Čl. 877:
* st. 4: "Organizator putovanja ima pravo samo na naknadu učinjenih troškova ako je putnik odustao od ugovora zbog okolnosti
  koje nije mogao izbeći ili otkloniti i koje bi, da su postojale u vreme zaključenja ugovora, predstavljale opravdan razlog da
  ne zaključi ugovor, kao i u slučaju ako je putnik obezbedio odgovarajuću zamenu ili je zamenu našao sam organizator."
* st. 5: "Ako putnik odustane od ugovora nakon početka putovanja, a razlog za to nisu okolnosti iz prethodnog stava ovog člana,
  organizator ima pravo na puni iznos ugovorene cene putovanja."

The readings that remove the collision are at the end: `no_collision_if_replacement_excepted` (st. 5 gives way to both cases of
st. 4) and `no_collision_if_only_before_start` (a replacement counts only before the journey).
-/

namespace BihLaw.Findings.Bih3388

def zoo (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima",
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11", article }

/-- A traveller withdraws from a contract on an organised journey. Sums in fening. -/
structure Withdrawal where
  /-- 'pre početka putovanja' (st. 2); otherwise 'nakon početka putovanja' (st. 5). -/
  beforeStart : Bool
  /-- 'zbog okolnosti koje nije mogao izbeći ili otkloniti i koje bi, da su postojale u vreme zaključenja ugovora,
  predstavljale opravdan razlog da ne zaključi ugovor' (st. 4). -/
  unavoidableCause : Bool
  /-- 'ako je putnik obezbedio odgovarajuću zamenu' (st. 4). -/
  replacementByTraveller : Bool
  /-- 'ili je zamenu našao sam organizator' (st. 4). -/
  replacementByOrganiser : Bool
  /-- 'učinjeni troškovi' (st. 4). -/
  costsIncurred : Nat
  /-- 'puni iznos ugovorene cene putovanja' (st. 5). -/
  fullPrice : Nat
  deriving Repr

/-- St. 5: after the beginning, the organiser may claim the full price, unless the reason for the withdrawal is 'okolnosti iz
prethodnog stava'. In st. 4 that word names the circumstances the traveller could not avoid; the replacement is a further
'slučaj' there, and no reason for the withdrawal. The conduct is the sum the organiser claims. -/
def mayClaimFullPrice : Norm Withdrawal Nat :=
  { source := zoo "čl. 877 st. 5"
    scope := fun s => s.beforeStart = false ∧ s.unavoidableCause = false
    deontic := .permission fun s claim => claim ≤ s.fullPrice }

/-- St. 4: only the costs incurred, for an unavoidable cause and also where a replacement was found. The paragraph names no
time. -/
def onlyCosts : Norm Withdrawal Nat :=
  { source := zoo "čl. 877 st. 4"
    scope := fun s => s.unavoidableCause = true ∨ s.replacementByTraveller = true ∨ s.replacementByOrganiser = true
    deontic := .duty fun s claim => claim ≤ s.costsIncurred }

/-- A journey of several weeks for 3,000 KM. After it has begun the traveller gives it up only because it no longer likes
it, so there is no circumstance to judge under st. 4; the organiser finds another person for the place and has spent 800 KM. -/
def witness : Withdrawal :=
  { beforeStart := false, unavoidableCause := false, replacementByTraveller := false,
    replacementByOrganiser := true, costsIncurred := 80000, fullPrice := 300000 }

theorem collide : Collide mayClaimFullPrice onlyCosts witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (Or.inr (Or.inr rfl)),
    300000, Nat.le_refl 300000, (by decide : ¬ 300000 ≤ 80000)⟩

/-- The conditions cross: st. 5 also covers a withdrawal with no replacement, st. 4 also one before the journey. One act, and
the only clause on the two paragraphs, in st. 5, does not name the replacement. -/
theorem unsettled : ¬ Settled mayClaimFullPrice onlyCosts ∧ ¬ Settled onlyCosts mayClaimFullPrice :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with replacementByOrganiser := false }) ⟨rfl, rfl⟩
      (fun h => h.elim Bool.noConfusion (fun h => h.elim Bool.noConfusion Bool.noConfusion)))
    (not_moreSpecific_of (t := { witness with beforeStart := true }) (Or.inr (Or.inr rfl)) (fun h => Bool.noConfusion h.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- In the witness st. 5 gives the organiser the full price (after the beginning, no unavoidable circumstance) and st. 4 only
the costs incurred (the organiser found a replacement). -/
theorem conflict : GenuineConflict mayClaimFullPrice onlyCosts := ⟨witness, collide, unsettled⟩

/-! ## The readings not taken -/

/-- St. 5 if it gave way to st. 4 as a whole, the replacement included. -/
def fullPriceUnlessSt4 : Norm Withdrawal Nat :=
  { mayClaimFullPrice with exceptions := [{ source := zoo "čl. 877 st. 4", holds := onlyCosts.scope }] }

theorem no_collision_if_replacement_excepted : ¬ GenuineConflict fullPriceUnlessSt4 onlyCosts := by
  intro ⟨_, h⟩
  exact not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, h.1.2.1.1⟩) h

/-- St. 4 if a replacement counted only before the journey begins. -/
def onlyCostsReplacementBefore : Norm Withdrawal Nat :=
  { onlyCosts with
    scope := fun s => s.unavoidableCause = true ∨
      ((s.replacementByTraveller = true ∨ s.replacementByOrganiser = true) ∧ s.beforeStart = true) }

theorem no_collision_if_only_before_start : ¬ GenuineConflict mayClaimFullPrice onlyCostsReplacementBefore := by
  intro ⟨_, h⟩
  have h5 := h.1.1.1
  cases h.1.2.1.1 with
  | inl h4 => exact Bool.noConfusion (h5.2.symm.trans h4)
  | inr h4 => exact Bool.noConfusion (h5.1.symm.trans h4.2)

end BihLaw.Findings.Bih3388
