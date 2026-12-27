import BihLaw.Defeasible

/-!
# BIH-3388, second formalization (MH-2499)

Written from the claim and the articles alone. Čl. 877 of the law on obligations says what the travel organiser may claim when
the traveller withdraws. St. 4 limits it to the costs incurred in two cases: an unavoidable cause, or a replacement for the
traveller. St. 5 gives it the full price for a withdrawal after the journey has begun, and leaves out only withdrawals whose
**reason** is a circumstance of st. 4. A replacement is no reason for withdrawing, so a traveller who leaves on a whim and is
replaced falls under both.
-/

namespace BihLaw.Findings.Bih3388CrossCheck

/-- Who found the person who takes the traveller's place. -/
inductive Replacement where
  | none
  /-- "putnik obezbedio odgovarajuću zamenu". -/
  | byTraveller
  /-- "zamenu našao sam organizator". -/
  | byOrganiser
  deriving Repr, DecidableEq

/-- A traveller has withdrawn from a contract on organised travel (čl. 859; čl. 877 st. 1: "u svakom trenutku … potpuno ili
delimično"). The contract has no term of its own on withdrawal, and the organiser has carried out the programme as agreed, so
that čl. 878 and 879 are not in play. -/
structure Situation where
  /-- "nakon početka putovanja". -/
  afterStart : Bool
  /-- The reason for the withdrawal is a circumstance the traveller "nije mogao izbeći ili otkloniti" **and** which, had it
  existed at the conclusion of the contract, would have been "opravdan razlog da ne zaključi ugovor". False in the witness
  because the reason there is the traveller's free choice, so nothing rests on what a justified reason is. -/
  unavoidableCause : Bool
  replacement : Replacement
  /-- The costs the organiser incurred ("učinjeni troškovi"), in KM. -/
  costs : Nat
  /-- The agreed price, in KM. -/
  price : Nat
  deriving Repr, DecidableEq

/-- What the organiser claims (or keeps of what was paid) for the withdrawal, in KM. -/
abbrev Claim := Nat

def src (paragraph : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima"
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; \
Službene novine Federacije BiH 29/03, 42/11"
    article := "čl. 877 " ++ paragraph }

/-- St. 5: "Ako putnik odustane od ugovora nakon početka putovanja, a razlog za to nisu okolnosti iz prethodnog stava ovog člana,
organizator ima pravo na puni iznos ugovorene cene putovanja." In force 1. 10. 1978 (čl. 1109). -/
def fullPrice : Norm Situation Claim :=
  { source := src "st. 5"
    enacted := 19781001
    scope := fun s => s.afterStart = true ∧ s.unavoidableCause = false
    deontic := .permission fun s c => c ≤ s.price }

/-- St. 4: "Organizator putovanja ima pravo samo na naknadu učinjenih troškova ako je putnik odustao od ugovora zbog okolnosti
koje nije mogao izbeći ili otkloniti i koje bi, da su postojale u vreme zaključenja ugovora, predstavljale opravdan razlog da ne
zaključi ugovor, kao i u slučaju ako je putnik obezbedio odgovarajuću zamenu ili je zamenu našao sam organizator." No word limits
it to withdrawals before the journey, as st. 2 is limited; 'samo' forbids claiming more. -/
def costsOnly : Norm Situation Claim :=
  { source := src "st. 4"
    enacted := 19781001
    scope := fun s => s.unavoidableCause = true ∨ s.replacement ≠ .none
    deontic := .duty fun s c => c ≤ s.costs }

/-- On the third day of a ten-day tour a traveller decides to go home because they no longer feel like travelling. The organiser
sells the free place for the remaining days to another person. Its costs for the traveller are 600 KM, the price was 1000 KM. -/
def witness : Situation :=
  { afterStart := true, unavoidableCause := false, replacement := .byOrganiser, costs := 600, price := 1000 }

/-- The conditions cross: st. 5 also covers a traveller without a replacement, st. 4 also one who withdraws before departure. -/
theorem unsettled : ¬ Settled fullPrice costsOnly ∧ ¬ Settled costsOnly fullPrice := by
  refine unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨true, false, .none, 600, 1000⟩) ⟨rfl, rfl⟩ ?_)
    (not_moreSpecific_of (t := ⟨false, false, .byOrganiser, 600, 1000⟩) (Or.inr (by decide)) ?_)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro h
    cases h with
    | inl h => cases h
    | inr h => exact h rfl
  · intro h
    cases h.1

/-- **BIH-3388.** The traveller left after the start and not for an unavoidable cause, so the organiser may claim 1000 KM (st. 5);
the organiser found a replacement, so it may claim no more than 600 KM (st. 4). -/
theorem conflict : GenuineConflict fullPrice costsOnly :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (Or.inr (by decide)),
      1000, Nat.le_refl 1000, show ¬ 1000 ≤ 600 by decide⟩, unsettled⟩

/-- Control, the main objection: if 'okolnosti iz prethodnog stava' meant every case of st. 4, the replacement too, st. 5 would
leave out all of st. 4 and nothing would collide. The words are against it: st. 5 asks for the 'razlog' of the withdrawal, and
st. 4 uses 'okolnosti' for the unavoidable cause only and adds the replacement with 'kao i u slučaju'. -/
theorem no_conflict_if_replacement_is_a_circumstance :
    ¬ GenuineConflict
      { fullPrice with exceptions := [{ source := src "st. 5", holds := fun s => s.replacement ≠ .none }] } costsOnly := by
  rintro ⟨s, ⟨ha, hb, _⟩, _⟩
  cases hb.1 with
  | inl h => exact Bool.noConfusion (h.symm.trans ha.1.2)
  | inr h => exact ha.2 _ (List.mem_singleton.2 rfl) h

/-- Control: where the costs reach the price nothing collides. -/
theorem no_conflict_if_costs_reach_price (s : Situation) (h : s.price ≤ s.costs) :
    ¬ GenuineConflictAt fullPrice costsOnly s := by
  intro hg
  obtain ⟨_, hc, hn⟩ := hg.1.2.2
  exact hn (Nat.le_trans hc h)

end BihLaw.Findings.Bih3388CrossCheck
