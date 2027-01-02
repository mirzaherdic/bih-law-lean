import BihLaw.Defeasible

/-!
# BIH-4439 (rejected): Kanton 10 Uredba 5/26: a mother who gave birth in the year before the payment and was not paid may get the support (čl. 3 st. 1) vs the child must be born in the year of the payment (čl. 4 st. 1 b)

* Čl. 3 st. 1: 'Pod uvjetima utvrđenim ovom uredbom, novčanu potporu … može ostvariti rodilja koja je ostvarila potomstvo … u kalendarskoj godini u kojoj se iz proračuna Županije za tu godinu vrši
  isplata …, kao i rodilja koja je ostvarila potomstvo u kalendarskoj godini koja je prethodila kalendarskoj godini u kojoj se … vrši isplata … pod uvjetom da joj ta potpora nije isplaćena.'
* Čl. 4 st. 1 b: '… da je rođeno u Bosni i Hercegovini u razdoblju od 1. siječnja do 31. prosinca u kalendarskoj godini u kojoj se iz proračuna Županije za tu godinu vrši isplata na temelju ove uredbe.'

**The second half of čl. 3 st. 1 is the rule for one of the cases čl. 4 leaves out, and prevails** (`settled`). If čl. 4 held there too, that half would never apply to anything
(`second_half_never_usable_otherwise`); read as its exception, čl. 4 still shuts out every earlier birth (`cl4_keeps_a_use`). Čl. 7 fits: requests are taken until 15 February of the next year.
It is an inference, not a clause. The reading not taken, `conflict_if_proviso_reaches_the_year`: the opening words 'Pod uvjetima utvrđenim ovom uredbom' make čl. 3 give way to čl. 4 on the year as well.
-/

namespace BihLaw.Findings.Bih4439

open BihLaw

def uredba (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .bylaw, act := "Uredba o novčanoj potpori roditeljima u prvoj godini života djeteta",
    gazette := "Narodne novine Hercegbosanske županije 5/26", article }

/-- A mother's request. Every request here meets the conditions that do not concern the year of birth (citizenship, residence, birth in BiH: čl. 4 st. 1 to 4; no bar of čl. 3 st. 3), which bind both halves of
čl. 3 alike; so neither norm looks narrower because of them. -/
structure Request where
  birthYear : Nat
  /-- the year from whose budget the payment is made -/
  paymentYear : Nat
  alreadyPaid : Bool
  deriving DecidableEq, Repr

inductive Step where
  | approves
  | refuses
  deriving DecidableEq, Repr

/-- Čl. 3 st. 1, second half: birth in the year before, and not paid yet. -/
def yearBefore : Norm Request Step :=
  { source := uredba "čl. 3 st. 1"
    scope := fun s => s.birthYear + 1 = s.paymentYear ∧ s.alreadyPaid = false
    deontic := .permission fun _ c => c = .approves }

/-- Čl. 4 st. 1 b with čl. 6 st. 10 b ('zahtjev konačno odbiti ukoliko utvrdi nepostojanje uvjeta'): a request for a child not born in the year of the payment is refused. -/
def bornInPaymentYear : Norm Request Step :=
  { source := uredba "čl. 4 st. 1 tač. b"
    scope := fun s => s.birthYear ≠ s.paymentYear
    deontic := .duty fun _ c => c ≠ .approves }

theorem inside (s : Request) (h : yearBefore.scope s) : bornInPaymentYear.scope s := by
  have h1 : s.birthYear + 1 = s.paymentYear := h.1
  show s.birthYear ≠ s.paymentYear
  omega

/-- Born in 2024, payment in 2026: only čl. 4 speaks. -/
theorem narrower : MoreSpecific yearBefore bornInPaymentYear :=
  ⟨inside, ⟨2024, 2026, false⟩, by show (2024 : Nat) ≠ 2026; decide, fun h => absurd h.1 (by decide)⟩

/-- **Čl. 3 prevails**: one act, the narrower rule, no clause the other way. -/
theorem settled : Settled yearBefore bornInPaymentYear :=
  settled_specialis_within_act rfl rfl rfl narrower (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **BIH-4439 is no genuine conflict.** -/
theorem not_genuine : ¬ GenuineConflict yearBefore bornInPaymentYear :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- The ground of the reading: wherever the second half of čl. 3 applies, čl. 4 without an exception forbids what it allows. -/
theorem second_half_never_usable_otherwise (s : Request) (h : yearBefore.applies s) : Collide yearBefore bornInPaymentYear s :=
  ⟨h, Norm.applies_of_no_exceptions rfl (inside s h.1), .approves, rfl, fun h => h rfl⟩

/-- Čl. 4 keeps a use: a birth two years before. -/
theorem cl4_keeps_a_use : ∃ s, bornInPaymentYear.applies s ∧ ¬ yearBefore.applies s :=
  ⟨⟨2024, 2026, false⟩, Norm.applies_of_no_exceptions rfl (by show (2024 : Nat) ≠ 2026; decide), fun h => absurd h.1.1 (by decide)⟩

/-! ## The reading not taken -/

/-- 'Pod uvjetima utvrđenim ovom uredbom' as a clause by which čl. 3 gives way to the decree's conditions, the year of birth among them. -/
def yearBeforeYielding : Norm Request Step :=
  { yearBefore with yields := fun src => src.act = (uredba "").act }

/-- Then the clause points to čl. 4 and *lex specialis* to čl. 3: a child born in December 2026, paid from the budget of 2027, is left without an answer. -/
theorem conflict_if_proviso_reaches_the_year : GenuineConflict yearBeforeYielding bornInPaymentYear :=
  ⟨⟨2026, 2027, false⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (by show (2026 : Nat) ≠ 2027; decide), .approves, rfl, fun h => h rfl⟩,
    fun h => h.2 .express (Or.inl rfl), fun h => h.2 .specialis ⟨rfl, rfl, narrower⟩⟩

end BihLaw.Findings.Bih4439
