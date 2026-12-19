import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0596: an amount the Tax Administration collects from a taxpayer's bank account in enforced collection, booked principal first (Zakon o Poreznoj upravi FBiH čl. 39 st. 4 with st. 2) or enforcement costs first (čl. 63 st. 2), both as 7/13 wrote them

Zakon o Poreznoj upravi Federacije Bosne i Hercegovine (Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10,
27/12, 7/13, 71/14, 91/15, 44/22; 33/02 from the Government's register with the eight amending acts applied in
`corpus/`). Čl. 39 st. 2 and 4 are the text of 7/13 čl. 1, čl. 63 st. 2 the text 7/13 čl. 2 left (it replaced "kamate
na osnovni dug i konačno, za izmirenje poreznih obaveza" by "osnovnog duga – glavnice, kazne i kamate na osnovni dug");
7/13 entered into force the day after its publication (its čl. 3). One amending act wrote both orders; no later act
touches čl. 39 or 63 (edit list in `scripts/corpus/amendments/`). Formalized in MH-684.

Law čl. 39 st. 2: "Naznačene uplate određenog poreza izvršavaju se po sljedećem redoslijedu: - osnovni dug - glavnica,
- troškovi prekršajnog postupka i prinudne naplate, - kazne i - kamate." St. 4: "Ako porezni obveznik ne naznači za koji
porez ili kaznu vrši plaćanje, ili ako plaćanje vrši Porezna uprava prema čl. 50., 52. ili 54. ovog zakona, onda će se
plaćanje vršiti u skladu sa stavom 2. ovog člana."
Law čl. 63 st. 1: "Kada je postupak prinudne naplate okončan, sljedeći podatci se unose u spis za prisilnu naplatu: …"
St. 2: "Iznos koji je naplaćen koristi se prvo za izmirenje troškova postupka prinudne naplate, a potom za izmirenje
osnovnog duga – glavnice, kazne i kamate na osnovni dug. Za dio porezne obaveze koji nije plaćen primjenjuje se postupak
proglašenja porezne obaveze nenaplativom." St. 3: several tax obligations in one file (its own order).
Law čl. 52 st. 1: collection "iz novčanih sredstava poreznog obveznika" is the transfer from the taxpayer's account in
the OOPP to the accounts named in the rješenje.

Modelling choices.
* **Čl. 63 st. 2 is read as the accounting at the end of the procedure** (`procedureEnded` in its scope): it follows
  st. 1 ("Kada je postupak prinudne naplate okončan"), and its second sentence sends the part not paid to the procedure
  of declaring the obligation uncollectible, which only makes sense once collection has ended (while it runs, čl. 49
  st. 3: "nastavlja se vršiti postupak prinudne naplate dok se ove obaveze ne izmire u cijelosti"). This is the
  narrower reading of čl. 63 st. 2; read as governing every amount as it is collected, its scope would contain the
  Tax Administration's branch of čl. 39 st. 4, and the collision would be the same in the witness.
* One tax obligation (čl. 63 st. 3 governs several): in čl. 63 st. 2's scope.
* Čl. 39 st. 4 is one rule with two alternative conditions ("Ako porezni obveznik ne naznači … ili ako plaćanje vrši
  Porezna uprava prema čl. 50., 52. ili 54."); both are in its scope.
* "Iznos koji je naplaćen" is every amount collected in the procedure: nothing in čl. 63 st. 2 limits it to amounts not
  yet booked under čl. 39, so an amount collected under čl. 52 is booked by both provisions.
* Each provision fixes one order and so one booking: each part takes what is left, up to what is owed (`waterfall`, as
  in BIH-0488, which proved the enforcement rulebook against each of the two law provisions and left this question
  between them open).
* Neither provision says it yields to the other or applies "bez obzira na" it; one act (amendments consolidated), so
  no *lex posterior*; their conditions cross (`not_moreSpecific`), so no *lex specialis*:
  `unsettled_within_act_of_incomparable`.
* Not used as witness: proceeds of a sale of seized property, for which čl. 54 st. 14 gives its own order ("Prihod od
  prodaje imovine poreznog obveznika se najprije koristi za plaćanje troškova pljenidbe, a zatim … u skladu sa članom
  39.").
-/

namespace BihLaw.Findings.Bih0596

open BihLaw BihLaw.Patterns

/-- An amount paid or collected on a tax debt, with what the debtor owes (all in fening). -/
structure Collection where
  /-- A payment by the taxpayer that does not name the tax or penalty it is for (čl. 39 st. 4, first alternative). -/
  undesignatedByTaxpayer : Bool
  /-- Collected by the Tax Administration under čl. 50, 52 or 54 (čl. 39 st. 4, second alternative). -/
  byTaxAdministration : Bool
  /-- Collected in a procedure of enforced collection (čl. 63 st. 2: "Iznos koji je naplaćen"). -/
  enforced : Bool
  /-- That procedure has ended (čl. 63 st. 1: "Kada je postupak prinudne naplate okončan"). -/
  procedureEnded : Bool
  /-- The file concerns one tax obligation (čl. 63 st. 3 governs several). -/
  singleObligation : Bool
  collected : Nat
  costs : Nat
  principal : Nat
  penalties : Nat
  interest : Nat
  deriving Repr

/-- How the amount is booked (fening per part). -/
structure Booking where
  costs : Nat
  principal : Nat
  penalties : Nat
  interest : Nat
  deriving DecidableEq, Repr

/-- Four parts paid in order: each takes what is left of `amt`, up to what it is owed. -/
def waterfall (amt d₁ d₂ d₃ d₄ : Nat) : Nat × Nat × Nat × Nat :=
  let a₁ := min amt d₁
  let a₂ := min (amt - a₁) d₂
  let a₃ := min (amt - a₁ - a₂) d₃
  let a₄ := min (amt - a₁ - a₂ - a₃) d₄
  (a₁, a₂, a₃, a₄)

/-- Čl. 39 st. 2: principal, costs, penalties, interest. -/
def paymentBooking (s : Collection) : Booking :=
  let (d, c, p, i) := waterfall s.collected s.principal s.costs s.penalties s.interest
  { principal := d, costs := c, penalties := p, interest := i }

/-- Čl. 63 st. 2: costs, principal, penalties, interest. -/
def finalBooking (s : Collection) : Booking :=
  let (c, d, p, i) := waterfall s.collected s.costs s.principal s.penalties s.interest
  { costs := c, principal := d, penalties := p, interest := i }

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22", article }

/-- Čl. 39 st. 4 with st. 2 (7/13 čl. 1): "Ako porezni obveznik ne naznači za koji porez ili kaznu vrši plaćanje, ili
ako plaćanje vrši Porezna uprava prema čl. 50., 52. ili 54. ovog zakona, onda će se plaćanje vršiti u skladu sa stavom
2. ovog člana." St. 2: "- osnovni dug - glavnica, - troškovi prekršajnog postupka i prinudne naplate, - kazne i
- kamate."

Conditions encoded: a payment the taxpayer makes without naming the tax or penalty, or a payment the Tax
Administration makes under čl. 50, 52 or 54. Fixed: the booking principal → costs → penalties → interest. St. 5 (an
amount larger than what is owed goes to refunds) takes no case of a smaller amount out. -/
def paymentOrder : Norm Collection Booking :=
  { source := src "čl. 39 st. 4"
    scope := fun s => s.undesignatedByTaxpayer = true ∨ s.byTaxAdministration = true
    deontic := .duty fun s b => b = paymentBooking s }

/-- Čl. 63 st. 2 (7/13 čl. 2), with st. 1: "Iznos koji je naplaćen koristi se prvo za izmirenje troškova postupka
prinudne naplate, a potom za izmirenje osnovnog duga – glavnice, kazne i kamate na osnovni dug."

Conditions encoded: an amount collected in enforced collection of one tax obligation (st. 3 governs several), once
the procedure has ended (st. 1). Fixed: the booking costs → principal → penalties → interest. -/
def finalOrder : Norm Collection Booking :=
  { source := src "čl. 63 st. 2"
    scope := fun s => s.enforced = true ∧ s.procedureEnded = true ∧ s.singleObligation = true
    deontic := .duty fun s b => b = finalBooking s }

/-- Witness: in enforced collection of one tax obligation (principal 1.000 KM, enforcement costs 100 KM, the čl. 45
minimum, default interest 50 KM), the Tax Administration has collected 600 KM from the taxpayer's bank account by a
rješenje under čl. 52, and the procedure has ended. -/
def witness : Collection :=
  { undesignatedByTaxpayer := false, byTaxAdministration := true, enforced := true, procedureEnded := true,
    singleObligation := true, collected := (km 600).val, costs := (km 100).val, principal := (km 1000).val,
    penalties := 0, interest := (km 50).val }

/-- The two bookings of the witness, in KM: čl. 39 st. 2 600 principal; čl. 63 st. 2 100 costs and 500 principal. -/
theorem witness_bookings :
    paymentBooking witness = { costs := 0, principal := 60000, penalties := 0, interest := 0 } ∧
    finalBooking witness = { costs := 10000, principal := 50000, penalties := 0, interest := 0 } := by
  decide

theorem collide : Collide paymentOrder finalOrder witness :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inr rfl), Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    fun b ⟨h₁, h₂⟩ => absurd (h₁.symm.trans h₂) (by decide)⟩

/-- A taxpayer's own payment naming no tax, outside enforced collection: čl. 39 st. 4 governs it, čl. 63 st. 2 does
not. -/
def undesignatedPayment : Collection :=
  { witness with undesignatedByTaxpayer := true, byTaxAdministration := false, enforced := false,
                 procedureEnded := false }

/-- An amount collected from the taxpayer's securities (čl. 53) in a procedure that has ended: čl. 63 st. 2 governs it,
čl. 39 st. 4 (which names čl. 50, 52 and 54 only) does not. -/
def securitiesCollection : Collection :=
  { witness with byTaxAdministration := false }

theorem not_moreSpecific : ¬ MoreSpecific paymentOrder finalOrder ∧ ¬ MoreSpecific finalOrder paymentOrder :=
  ⟨not_moreSpecific_of (t := undesignatedPayment) (Or.inl rfl)
      (fun h => Bool.noConfusion (h.1 : undesignatedPayment.enforced = true)),
   not_moreSpecific_of (t := securitiesCollection) ⟨rfl, rfl, rfl⟩
      (fun h => h.elim (fun h => Bool.noConfusion (h : securitiesCollection.undesignatedByTaxpayer = true))
        (fun h => Bool.noConfusion (h : securitiesCollection.byTaxAdministration = true)))⟩

/-- The witness in words: a company in the Federation owes, in enforced collection of one tax obligation, a principal
of 1.000 KM, enforcement costs of 100 KM (čl. 45: 5% of the obligation, not less than 100 KM) and 50 KM of default
interest (čl. 68). The Tax Administration collects 600 KM from its bank account by rješenje under čl. 52, nothing
more can be collected, and the procedure ends. Čl. 39 st. 4 ("ako plaćanje vrši Porezna uprava prema čl. … 52.")
books the 600 KM by st. 2, all to the principal, leaving 400 KM of principal (on which interest runs, čl. 68) and the
costs unpaid. Čl. 63 st. 2 books the amount collected to the costs first (100 KM) and then the principal (500 KM),
leaving 500 KM of principal. One booking is made: none honours both. Both provisions are of one act (7/13 wrote both),
neither yields or overrides, and their conditions cross, so no reconciling rule decides. -/
theorem conflict : GenuineConflict paymentOrder finalOrder :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl not_moreSpecific.1 not_moreSpecific.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- An amount that covers all four parts pays each in full, in any order. -/
theorem waterfall_full (amt d₁ d₂ d₃ d₄ : Nat) (h : d₁ + d₂ + d₃ + d₄ ≤ amt) :
    waterfall amt d₁ d₂ d₃ d₄ = (d₁, d₂, d₃, d₄) := by
  have e₁ : min amt d₁ = d₁ := Nat.min_eq_right (by omega)
  have e₂ : min (amt - d₁) d₂ = d₂ := Nat.min_eq_right (by omega)
  have e₃ : min (amt - d₁ - d₂) d₃ = d₃ := Nat.min_eq_right (by omega)
  have e₄ : min (amt - d₁ - d₂ - d₃) d₄ = d₄ := Nat.min_eq_right (by omega)
  simp only [waterfall, e₁, e₂, e₃, e₄]

/-- Control: an amount that covers everything owed is booked alike under both; nothing collides. -/
theorem no_collision_if_covered (s : Collection)
    (h : s.costs + s.principal + s.penalties + s.interest ≤ s.collected) :
    ¬ Collide paymentOrder finalOrder s := by
  intro ⟨_, _, hc⟩
  apply hc (finalBooking s)
  refine ⟨?_, rfl⟩
  have hp := waterfall_full s.collected s.principal s.costs s.penalties s.interest (by omega)
  have hf := waterfall_full s.collected s.costs s.principal s.penalties s.interest (by omega)
  simp only [finalBooking, paymentBooking, hp, hf]

/-- Control: without costs the two orders agree (principal, penalties, interest); nothing collides. -/
theorem no_collision_without_costs (s : Collection) (hc0 : s.costs = 0) :
    ¬ Collide paymentOrder finalOrder s := by
  intro ⟨_, _, hc⟩
  apply hc (finalBooking s)
  refine ⟨?_, rfl⟩
  simp [finalBooking, paymentBooking, waterfall, hc0]

end BihLaw.Findings.Bih0596
