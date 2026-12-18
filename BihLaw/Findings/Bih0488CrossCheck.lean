import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0488, cross-check (MH-587)

Second formalization, written without reading `BihLaw.Findings.Bih0488` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o Poreznoj upravi Federacije Bosne i Hercegovine (Službene novine Federacije BiH 33/02, 28/04,
57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22). Paragraphs are cited by position.

* čl. 63 st. 2 (chapter XI, "Procedure prinudne naplate"): "Iznos koji je naplaćen koristi se prvo za
  izmirenje troškova postupka prinudne naplate, a potom za izmirenje osnovnog duga – glavnice, kazne i kamate
  na osnovni dug." Order: costs, principal, penalties, interest.
* čl. 63 st. 3: where several tax obligations are collected in one file, another order (costs, each
  obligation with its interest by age, interest). Encoded as an `Exception` of st. 2; the witness has one
  obligation.
* čl. 39 st. 2: "Naznačene uplate određenog poreza izvršavaju se po sljedećem redoslijedu: - osnovni dug -
  glavnica, - troškovi prekršajnog postupka i prinudne naplate, - kazne i - kamate."
* čl. 39 st. 4: "Ako porezni obveznik ne naznači za koji porez ili kaznu vrši plaćanje, ili ako plaćanje vrši
  Porezna uprava prema čl. 50., 52. ili 54. ovog zakona, onda će se plaćanje vršiti u skladu sa stavom 2. ovog
  člana." Order: principal, costs, penalties, interest (costs after the principal, unlike čl. 63 st. 2).
* čl. 95 st. 3: "Podzakonski akti Ministarstva ne mogu biti u suprotnosti sa poreznim zakonima i drugim
  zakonima Federacije." (*lex superior*; not a reconciling rule.)

**Bylaw.** Pravilnik o procedurama prinudne naplate poreznih obaveza (Službene novine Federacije BiH 50/02,
54/03, 31/11, 38/16, 69/17, 18/21, 30/24, 27/25), made by the Federal Minister of Finance under the law's
čl. 95:

* čl. 91 st. 2: "Iznosi se naplaćuju, odnosno uplate za vrijeme postupka prinudne naplate se vrše, sljedećim
  redosljedom: 1) troškovi prinudne naplate i troškovi zapljene; 2) iznos kamata kojeg dužnik duguje; 3) iznos
  kazni kojeg dužnik duguje; i 4) iznos duga kojeg dužnik duguje." Order: costs, interest, penalties,
  principal.
* čl. 2: the procedure is carried out "na način i pod uslovima propisanim Zakonom …, ovim Pravilnikom i drugim
  zakonima": names the sources, no clause by which the Pravilnik yields; `yields` left at its default.

**Model.** Amounts in fening. A situation is one tax debt in enforced collection with the amounts owed for
costs, principal, penalties and interest, and the amount collected (or paid) in the procedure, not designated
by the taxpayer. The conduct is the split of the collected amount among the four items. Each norm requires the
split its order gives: each item in turn takes as much of what is left as is owed (`allocate`).

The witness: costs 10 KM, principal 1.000 KM, penalties 0, interest 50 KM, 30 KM collected from the
taxpayer's account (a collection by the Porezna uprava under čl. 52, so čl. 39 st. 4 applies too). Čl. 63 st. 2
puts 10 KM to costs and 20 KM to principal; čl. 39 st. 2 puts all 30 KM to principal; čl. 91 st. 2 puts 10 KM to
costs and 20 KM to interest. No split meets the law's and the bylaw's order together.

Ranks differ, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0488CrossCheck

open BihLaw

inductive Item where
  | costs
  | principal
  | penalties
  | interest
  deriving Repr, DecidableEq

/-- An amount collected in enforced collection of a tax debt. -/
structure Situation where
  /-- the amount is collected or paid during the enforced collection procedure -/
  enforcedCollection : Bool
  /-- the taxpayer designated the tax or penalty the payment is for (ZPU čl. 39 st. 1) -/
  designated : Bool
  /-- collected by the Porezna uprava under ZPU čl. 50, 52 or 54 -/
  byTaxAdministration : Bool
  /-- several tax obligations are collected in the same file (ZPU čl. 63 st. 3) -/
  severalObligations : Bool
  /-- amounts owed, in fening -/
  owed : Item → Nat
  /-- amount collected, in fening -/
  collected : Nat

/-- How the collected amount is split, in fening per item. -/
structure Conduct where
  split : Item → Nat

/-- Each item in `order` takes, in turn, as much of what is left as is owed for it. -/
def allocate (owed : Item → Nat) : List Item → Nat → Item → Nat
  | [], _ => fun _ => 0
  | i :: rest, a => fun j =>
      if j = i then min a (owed i) else allocate owed rest (a - min a (owed i)) j

def lawOrder63 : List Item := [.costs, .principal, .penalties, .interest]
def lawOrder39 : List Item := [.principal, .costs, .penalties, .interest]
def bylawOrder : List Item := [.costs, .interest, .penalties, .principal]

def zpu (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22",
    article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o procedurama prinudne naplate poreznih obaveza",
    gazette := "Službene novine Federacije BiH 50/02, 54/03, 31/11, 38/16, 69/17, 18/21, 30/24, 27/25",
    article }

/-- ZPU čl. 63 st. 3: several obligations in one file follow another order. -/
def severalObligationsException : Exception Situation :=
  { source := zpu "čl. 63 st. 3", holds := fun s => s.severalObligations = true }

/-- ZPU čl. 63 st. 2: "Iznos koji je naplaćen koristi se prvo za izmirenje troškova postupka prinudne naplate,
a potom za izmirenje osnovnog duga – glavnice, kazne i kamate na osnovni dug." Condition: an amount collected
in enforced collection. Duty: split costs, principal, penalties, interest. Exception: st. 3. -/
def law63 : Norm Situation Conduct :=
  { source := zpu "čl. 63 st. 2",
    scope := fun s => s.enforcedCollection = true,
    exceptions := [severalObligationsException],
    deontic := .duty fun s c => ∀ i, c.split i = allocate s.owed lawOrder63 s.collected i }

/-- ZPU čl. 39 st. 4 with st. 2: a payment not designated, or made by the Porezna uprava under čl. 50, 52 or
54, is applied "osnovni dug - glavnica, troškovi prekršajnog postupka i prinudne naplate, kazne i kamate".
Duty: split principal, costs, penalties, interest. -/
def law39 : Norm Situation Conduct :=
  { source := zpu "čl. 39 st. 4",
    scope := fun s => s.designated = false ∨ s.byTaxAdministration = true,
    deontic := .duty fun s c => ∀ i, c.split i = allocate s.owed lawOrder39 s.collected i }

/-- Pravilnik čl. 91 st. 2: amounts collected or paid during enforced collection go to "1) troškovi prinudne
naplate i troškovi zapljene; 2) iznos kamata …; 3) iznos kazni …; i 4) iznos duga". Condition: an amount
collected in enforced collection. Duty: split costs, interest, penalties, principal. -/
def bylaw91 : Norm Situation Conduct :=
  { source := pravilnik "čl. 91 st. 2",
    scope := fun s => s.enforcedCollection = true,
    deontic := .duty fun s c => ∀ i, c.split i = allocate s.owed bylawOrder s.collected i }

/-- Amounts owed in the witness (fening): costs 10 KM, principal 1.000 KM, no penalty, interest 50 KM. -/
def witnessOwed : Item → Nat
  | .costs => 1000
  | .principal => 100000
  | .penalties => 0
  | .interest => 5000

/-- 30 KM collected from the taxpayer's account by the Porezna uprava (čl. 52), not designated, one
obligation. -/
def witness : Situation :=
  { enforcedCollection := true, designated := false, byTaxAdministration := true,
    severalObligations := false, owed := witnessOwed, collected := 3000 }

theorem law63_applies : law63.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [law63, List.mem_singleton] at he
  subst he
  simp [severalObligationsException, witness]

theorem law39_applies : law39.applies witness :=
  Norm.applies_of_no_exceptions rfl (Or.inl rfl)

theorem bylaw91_applies : bylaw91.applies witness :=
  Norm.applies_of_no_exceptions rfl rfl

/-- The splits at the witness, item by item. -/
theorem split63_principal : allocate witnessOwed lawOrder63 3000 .principal = 2000 := by decide
theorem split63_interest : allocate witnessOwed lawOrder63 3000 .interest = 0 := by decide
theorem split39_principal : allocate witnessOwed lawOrder39 3000 .principal = 3000 := by decide
theorem split39_interest : allocate witnessOwed lawOrder39 3000 .interest = 0 := by decide
theorem split91_principal : allocate witnessOwed bylawOrder 3000 .principal = 0 := by decide
theorem split91_interest : allocate witnessOwed bylawOrder 3000 .interest = 2000 := by decide

theorem clash63 : Deontic.Clash law63.deontic bylaw91.deontic witness := by
  intro c ⟨h1, h2⟩
  have a := h1 .interest
  have b := h2 .interest
  simp only [witness] at a b
  rw [split63_interest] at a
  rw [split91_interest] at b
  omega

theorem clash39 : Deontic.Clash law39.deontic bylaw91.deontic witness := by
  intro c ⟨h1, h2⟩
  have a := h1 .interest
  have b := h2 .interest
  simp only [witness] at a b
  rw [split39_interest] at a
  rw [split91_interest] at b
  omega

theorem unsettled63 : ¬ Settled law63 bylaw91 ∧ ¬ Settled bylaw91 law63 :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem unsettled39 : ¬ Settled law39 bylaw91 ∧ ¬ Settled bylaw91 law39 :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: 30 KM collected by the Porezna uprava from the account of a taxpayer owing 10 KM of costs,
1.000 KM of principal and 50 KM of interest on one tax obligation. The law (čl. 63 st. 2) applies it to costs
and then to the principal (20 KM), the bylaw (čl. 91 st. 2) to costs and then to interest (20 KM). Law against
its bylaw, neither yielding: genuine. -/
theorem conflict : GenuineConflict law63 bylaw91 :=
  ⟨witness, ⟨law63_applies, bylaw91_applies, clash63⟩, unsettled63⟩

/-- The same witness under čl. 39 st. 4 with st. 2 (principal first, then costs): genuine as well. -/
theorem conflict39 : GenuineConflict law39 bylaw91 :=
  ⟨witness, ⟨law39_applies, bylaw91_applies, clash39⟩, unsettled39⟩

/-- Control: when the amount collected covers everything owed, all three orders give the same split
(each item paid in full); the conflict needs an amount short of the debt. -/
theorem full_payment_agrees (i : Item) :
    allocate witnessOwed lawOrder63 106000 i = allocate witnessOwed bylawOrder 106000 i ∧
    allocate witnessOwed lawOrder39 106000 i = allocate witnessOwed bylawOrder 106000 i := by
  cases i <;> decide

end BihLaw.Findings.Bih0488CrossCheck
