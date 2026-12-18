import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0488: the order of applying an amount collected in enforced collection: costs, interest, penalties, principal (FBiH Pravilnik o procedurama prinudne naplate poreznih obaveza čl. 91 st. 2) vs costs, principal, penalties, interest (Zakon o Poreznoj upravi FBiH čl. 63 st. 2, since 7/13) and principal, costs, penalties, interest (čl. 39 st. 4 with st. 2, since 7/13)

Zakon o Poreznoj upravi Federacije Bosne i Hercegovine (Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10,
27/12, 7/13, 71/14, 91/15, 44/22; 33/02 from the Government's register with the eight amending acts applied in
`corpus/`). The Federal Minister of Finance's Pravilnik o procedurama prinudne naplate poreznih obaveza (Službene novine
Federacije BiH 50/02, 54/03, 31/11, 38/16, 69/17, 18/21, 30/24, 27/25; the Tax Administration's consolidation, corrected
against the amending acts), adopted under law čl. 95 ('Ministarstvo izdaje … podzakonske akte za provedbu ovog ili
drugih poreznih zakona'), whose st. 3 says 'Podzakonski akti Ministarstva ne mogu biti u suprotnosti sa poreznim
zakonima i drugim zakonima Federacije.' Formalized in MH-583.

Dates. Law čl. 39 st. 2 and 4 and čl. 63 st. 2 and 3 are the text of the Zakon o izmjenama i dopunama Zakona o Poreznoj
upravi FBiH, Službene novine FBiH 7/13 (čl. 1 and 2), read in MH-583 on the Government's register page
(fbihvlada.gov.ba/bosanski/zakoni/2013/zakoni/3.html): čl. 2 replaces in čl. 63 st. 2 the words 'kamate na osnovni dug i
konačno izmirenje poreznih obaveza' (the old order: costs, interest, then the tax) by 'osnovnog duga – glavnice, kazne i
kamate na osnovni dug'; čl. 3: 'Ovaj zakon stupa na snagu narednog dana od dana objavljivanja'. No later act touches
čl. 39 or 63 (edit list in `scripts/corpus/amendments/`). Rulebook čl. 91 is the 50/02 text: none of the seven amending
rulebooks edits it (the consolidation's notes list the articles they wrote). So both texts govern together from 2013 to
this day; the rulebook keeps the order the law had before 7/13.

Law čl. 63 st. 1: 'Kada je postupak prinudne naplate okončan, sljedeći podatci se unose u spis za prisilnu naplatu: …'
St. 2: 'Iznos koji je naplaćen koristi se prvo za izmirenje troškova postupka prinudne naplate, a potom za izmirenje
osnovnog duga – glavnice, kazne i kamate na osnovni dug. …' St. 3: for several tax obligations in one file, costs, then
each obligation with its interest by age, then interest.
Law čl. 39 st. 2: 'Naznačene uplate određenog poreza izvršavaju se po sljedećem redoslijedu: - osnovni dug - glavnica,
- troškovi prekršajnog postupka i prinudne naplate, - kazne i - kamate.' St. 4: 'Ako porezni obveznik ne naznači za koji
porez ili kaznu vrši plaćanje, ili ako plaćanje vrši Porezna uprava prema čl. 50., 52. ili 54. ovog zakona, onda će se
plaćanje vršiti u skladu sa stavom 2. ovog člana.' čl. 52: collection from the taxpayer's bank accounts by rješenje.
Rulebook čl. 91 st. 2: 'Iznosi se naplaćuju, odnosno uplate za vrijeme postupka prinudne naplate se vrše, sljedećim
redosljedom: 1) troškovi prinudne naplate i troškovi zapljene; 2) iznos kamata kojeg dužnik duguje; 3) iznos kazni kojeg
dužnik duguje; i 4) iznos duga kojeg dužnik duguje.' Its čl. 52 st. 5 tač. 2 (38/16) sends instalments under a deferral
agreement to law čl. 39: 'rate se izmiruju u skladu sa članom 39. Zakona'.

Modelling choices.
* Situation: an amount collected in enforced collection of one tax obligation (law čl. 63 st. 3 governs several), with
  what the debtor owes: costs of the enforcement, principal, penalties, interest, all in fening; whether the Tax
  Administration collected it under law čl. 50, 52 or 54 (law čl. 39 st. 4); whether it is an instalment under a deferral
  agreement (rulebook čl. 52 st. 5 tač. 2, an exception to čl. 91). Conduct: how the amount is booked to the four parts.
* Each provision fixes one order, and so one booking: each part takes what is left, up to what is owed (`waterfall`).
* The two law provisions differ on where the costs go (čl. 63 st. 2: first; čl. 39 st. 2: after the principal); both put
  the principal before penalties and penalties before interest, which is what the rulebook reverses. The rulebook is
  proved in conflict with each (`conflict`, `conflict_art39`); the costs question inside the law is not part of this claim.
* The rulebook's general reference to the law (čl. 2: 'Postupak prinudne naplate provodi se na način i pod uslovima
  propisanim Zakonom …, ovim Pravilnikom …') is not a clause that makes čl. 91 give way; `yields` stays unset.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0488

open BihLaw BihLaw.Patterns

/-- An amount collected in enforced collection, with what the debtor owes (all in fening). -/
structure Collection where
  /-- Collected or paid during enforced collection (law čl. 63 st. 2; rulebook čl. 91 st. 2). -/
  enforced : Bool
  /-- The file concerns one tax obligation (law čl. 63 st. 3 governs several). -/
  singleObligation : Bool
  /-- The Tax Administration collected it under law čl. 50, 52 or 54 (law čl. 39 st. 4). -/
  byTaxAdministration : Bool
  /-- An instalment under a deferral agreement (rulebook čl. 52 st. 5 tač. 2). -/
  deferralInstalment : Bool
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

/-- Rulebook čl. 91 st. 2: costs, interest, penalties, principal. -/
def rulebookBooking (s : Collection) : Booking :=
  let (c, i, p, d) := waterfall s.collected s.costs s.interest s.penalties s.principal
  { costs := c, interest := i, penalties := p, principal := d }

/-- Law čl. 63 st. 2: costs, principal, penalties, interest. -/
def finalBooking (s : Collection) : Booking :=
  let (c, d, p, i) := waterfall s.collected s.costs s.principal s.penalties s.interest
  { costs := c, principal := d, penalties := p, interest := i }

/-- Law čl. 39 st. 2: principal, costs, penalties, interest. -/
def paymentBooking (s : Collection) : Booking :=
  let (d, c, p, i) := waterfall s.collected s.principal s.costs s.penalties s.interest
  { principal := d, costs := c, penalties := p, interest := i }

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o procedurama prinudne naplate poreznih obaveza",
    gazette := "Službene novine Federacije BiH 50/02, 54/03, 31/11, 38/16, 69/17, 18/21, 30/24, 27/25", article }

/-- Rulebook čl. 52 st. 5 tač. 2: "rate se izmiruju u skladu sa članom 39. Zakona" (instalments under a deferral
agreement follow the law). -/
def instalment : Exception Collection :=
  { source := rulebookSrc "čl. 52 st. 5 tač. 2", holds := fun s => s.deferralInstalment = true }

/-- Rulebook čl. 91 st. 2: "Iznosi se naplaćuju, odnosno uplate za vrijeme postupka prinudne naplate se vrše, sljedećim
redosljedom: 1) troškovi prinudne naplate i troškovi zapljene; 2) iznos kamata kojeg dužnik duguje; 3) iznos kazni kojeg
dužnik duguje; i 4) iznos duga kojeg dužnik duguje."

Conditions encoded: an amount collected or paid in enforced collection. Exception: an instalment under a deferral
agreement (čl. 52 st. 5 tač. 2). Fixed: the booking costs → interest → penalties → principal. -/
def rulebookOrder : Norm Collection Booking :=
  { source := rulebookSrc "čl. 91 st. 2"
    scope := fun s => s.enforced = true
    exceptions := [instalment]
    deontic := .duty fun s b => b = rulebookBooking s }

/-- Law čl. 63 st. 2 (7/13 čl. 2): "Iznos koji je naplaćen koristi se prvo za izmirenje troškova postupka prinudne
naplate, a potom za izmirenje osnovnog duga – glavnice, kazne i kamate na osnovni dug."

Conditions encoded: an amount collected in enforced collection of one tax obligation. Fixed: the booking costs →
principal → penalties → interest. -/
def finalOrder : Norm Collection Booking :=
  { source := lawSrc "čl. 63 st. 2"
    scope := fun s => s.enforced = true ∧ s.singleObligation = true
    deontic := .duty fun s b => b = finalBooking s }

/-- Law čl. 39 st. 4 with st. 2 (7/13 čl. 1): "… ili ako plaćanje vrši Porezna uprava prema čl. 50., 52. ili 54. ovog
zakona, onda će se plaćanje vršiti u skladu sa stavom 2. ovog člana." St. 2: "- osnovni dug - glavnica, - troškovi
prekršajnog postupka i prinudne naplate, - kazne i - kamate."

Conditions encoded: a payment the Tax Administration makes under čl. 50, 52 or 54. Fixed: the booking principal →
costs → penalties → interest. -/
def paymentOrder : Norm Collection Booking :=
  { source := lawSrc "čl. 39 st. 4"
    scope := fun s => s.byTaxAdministration = true
    deontic := .duty fun s b => b = paymentBooking s }

/-- Witness: 8.000 KM collected from the bank account against costs 500 KM, principal 10.000 KM, interest 3.000 KM. -/
def witness : Collection :=
  { enforced := true, singleObligation := true, byTaxAdministration := true, deferralInstalment := false,
    collected := (km 8000).val, costs := (km 500).val, principal := (km 10000).val, penalties := 0,
    interest := (km 3000).val }

/-- The three bookings of the witness, in KM: rulebook 500 costs, 3.000 interest, 4.500 principal; law čl. 63 st. 2
500 costs, 7.500 principal; law čl. 39 st. 2 8.000 principal. -/
theorem witness_bookings :
    rulebookBooking witness = { costs := 50000, principal := 450000, penalties := 0, interest := 300000 } ∧
    finalBooking witness = { costs := 50000, principal := 750000, penalties := 0, interest := 0 } ∧
    paymentBooking witness = { costs := 0, principal := 800000, penalties := 0, interest := 0 } := by
  decide

theorem rulebook_applies_of (s : Collection) (he : s.enforced = true) (hi : s.deferralInstalment = false) :
    rulebookOrder.applies s := by
  refine ⟨he, ?_⟩
  intro e hm
  simp only [rulebookOrder, List.mem_cons, List.not_mem_nil, or_false] at hm
  subst hm
  intro h
  change s.deferralInstalment = true at h
  rw [hi] at h
  exact Bool.noConfusion h

theorem collide : Collide rulebookOrder finalOrder witness :=
  ⟨rulebook_applies_of witness rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun b ⟨h₁, h₂⟩ => absurd (h₁.symm.trans h₂) (by decide)⟩

theorem collide_art39 : Collide rulebookOrder paymentOrder witness :=
  ⟨rulebook_applies_of witness rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun b ⟨h₁, h₂⟩ => absurd (h₁.symm.trans h₂) (by decide)⟩

/-- The witness in words: in 2026 a company in the Federation owes, in enforced collection of one tax obligation, a
principal of 10.000 KM, default interest of 3.000 KM (law čl. 68) and 500 KM of enforcement costs. The Tax
Administration collects 8.000 KM from its bank account by rješenje (law čl. 52) and must book it. Under rulebook čl. 91
st. 2 it goes to the costs (500 KM), all the interest (3.000 KM) and 4.500 KM of principal, leaving 5.500 KM of principal
on which interest keeps running. Under law čl. 63 st. 2 it goes to the costs and 7.500 KM of principal, leaving 2.500 KM
of principal and the interest. One booking is made: none honours both. The rulebook is a bylaw of the law and neither
yields, so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict rulebookOrder finalOrder :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same witness against law čl. 39 st. 4 with st. 2 (a payment the Tax Administration makes under čl. 52): it
books all 8.000 KM to the principal. -/
theorem conflict_art39 : GenuineConflict rulebookOrder paymentOrder :=
  ⟨witness, collide_art39, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- An amount that covers all four parts pays each in full, in any order. -/
theorem waterfall_full (amt d₁ d₂ d₃ d₄ : Nat) (h : d₁ + d₂ + d₃ + d₄ ≤ amt) :
    waterfall amt d₁ d₂ d₃ d₄ = (d₁, d₂, d₃, d₄) := by
  have e₁ : min amt d₁ = d₁ := Nat.min_eq_right (by omega)
  have e₂ : min (amt - d₁) d₂ = d₂ := Nat.min_eq_right (by omega)
  have e₃ : min (amt - d₁ - d₂) d₃ = d₃ := Nat.min_eq_right (by omega)
  have e₄ : min (amt - d₁ - d₂ - d₃) d₄ = d₄ := Nat.min_eq_right (by omega)
  simp only [waterfall, e₁, e₂, e₃, e₄]

/-- Control: an amount that covers everything the debtor owes is booked alike under the rulebook and law čl. 63 st. 2;
nothing collides. -/
theorem no_collision_if_covered (s : Collection)
    (h : s.costs + s.principal + s.penalties + s.interest ≤ s.collected) :
    ¬ Collide rulebookOrder finalOrder s := by
  intro ⟨_, _, hc⟩
  apply hc (finalBooking s)
  refine ⟨?_, rfl⟩
  have hr := waterfall_full s.collected s.costs s.interest s.penalties s.principal (by omega)
  have hf := waterfall_full s.collected s.costs s.principal s.penalties s.interest (by omega)
  simp only [finalBooking, rulebookBooking, hr, hf]

/-- Control: without interest and penalties the two orders agree; nothing collides. -/
theorem no_collision_without_interest (s : Collection) (hi : s.interest = 0) (hp : s.penalties = 0) :
    ¬ Collide rulebookOrder finalOrder s := by
  intro ⟨_, _, hc⟩
  apply hc (finalBooking s)
  refine ⟨?_, rfl⟩
  simp [finalBooking, rulebookBooking, waterfall, hi, hp]

/-- Control: an instalment under a deferral agreement is booked under law čl. 39 by the rulebook itself (čl. 52 st. 5
tač. 2); čl. 91 st. 2 does not govern it. -/
theorem no_collision_instalment (s : Collection) (h : s.deferralInstalment = true) :
    ¬ Collide rulebookOrder finalOrder s :=
  not_collide_of_defeated_left ⟨instalment, by simp [rulebookOrder], h⟩

end BihLaw.Findings.Bih0488
