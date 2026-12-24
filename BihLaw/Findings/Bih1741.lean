import BihLaw.Defects

/-!
# BIH-1741 (rejected): full adoption of a child whose birth was entered at the mother's residence: new entry in the register of the place of birth and, at the same time, annulment of the earlier entry (FBiH Zakon o matičnim knjigama čl. 19 st. 3, 4), which stands in another register (čl. 13 st. 1)

Zakon o matičnim knjigama (Službene novine Federacije BiH 37/12, 80/14; 80/14 applied in the corpus). Formalized in MH-1271.

* Čl. 19 st. 2: for a full adoption 'u matičnu knjigu rođenih za dijete se vrši novi upis'; st. 3: 'Upis usvojenja iz stava 1. ovog člana … vrši se
  u matičnu knjigu rođenih koja se vodi za mjesto gdje je dijete rođeno.'
* Čl. 19 st. 4: 'Prilikom upisa usvojenja iz stava 2. ovog člana u matičnu knjigu rođenih, istovremeno se poništava raniji upis činjenice rođenja
  djeteta - usvojenika koje matičar vrši zabilješkom na osnovu rješenja iz stava 1. ovog člana.'
* Čl. 13 st. 1 (as replaced by 80/14): the birth is entered in the municipality 'u kojoj majka djeteta ima prijavljeno prebivalište', without one
  where the child was born. Čl. 77a st. 1: books kept until then by the place of birth stay where they are.

**Why it is no impossible duty.** The registrar of the place of birth has no earlier entry to annul, but st. 4 does not say that this registrar does
it. It says that the earlier entry is annulled when the new one is made, and that 'matičar' does so by a note 'na osnovu rješenja iz stava 1':
on the decision on adoption, not on the new entry. The registrar who keeps the earlier entry can act on that decision: čl. 48 has the body
that made it send it to the competent registrar (so does the family law, 35/05, čl. 111 st. 4). The law knows acts of two registers in one matter (čl. 30 st. 3, čl. 51 st. 2). So the duty
can be met in every case (`meetable`): the new entry in one book, the note in the other, on one decision, at the same time.

**The reading not taken** (`impossible_if_one_registrar`): if one registrar had to do both, the duty would be impossible whenever the
mother's municipality is not the place of birth. Before 80/14 the two were the same (`possible_when_entered_at_birthplace`), which explains
the wording: the amendment left a coordination unregulated, not a duty nobody can meet.

Modelling choices. Municipalities are numbers; the child was born in the Federation (čl. 19 st. 3 needs a register kept under this law for the place
of birth). An entry can be annulled only in the book that holds it.
-/

namespace BihLaw.Findings.Bih1741

open BihLaw

/-- A decision on adoption, final, for a child born in the Federation. -/
structure Adoption where
  /-- full adoption (čl. 19 st. 2) -/
  full : Bool
  /-- the municipality of the place of birth -/
  bornIn : Nat
  /-- the municipality whose register holds the entry of the birth (čl. 13 st. 1, 77a st. 1) -/
  birthEnteredIn : Nat
  deriving Repr

/-- What the registrars do. -/
structure Conduct where
  /-- the municipality in whose register the adoption is entered -/
  newEntryIn : Nat
  /-- the municipality in whose register an entry is annulled -/
  annulledIn : Nat
  /-- both on the same occasion -/
  together : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama",
    gazette := "Službene novine Federacije BiH 37/12, 80/14", article }

/-- Čl. 19 st. 4 with st. 2 and 3 (quoted above). Condition encoded: a full adoption. Compliant: the new entry in the register of the place of
birth (st. 3), the earlier entry annulled where it stands (čl. 13 st. 1), at the same time. -/
def annulment : Norm Adoption Conduct :=
  { source := src "čl. 19 st. 4"
    scope := fun s => s.full = true
    deontic := .duty fun s c => c.newEntryIn = s.bornIn ∧ c.annulledIn = s.birthEnteredIn ∧ c.together = true }

/-- The rejection: two registrars acting on one decision meet the duty, wherever the birth was entered. -/
theorem meetable : ¬ ImpossibleDuty annulment :=
  not_impossibleDuty_of_meetable rfl fun s _ => ⟨⟨s.bornIn, s.birthEnteredIn, true⟩, rfl, rfl, rfl⟩

/-- Čl. 19 st. 4 under the reading **not** taken: the registrar who makes the new entry annuls the earlier one. -/
def annulmentByOne : Norm Adoption Conduct :=
  { annulment with
    deontic := .duty fun s c =>
      c.newEntryIn = s.bornIn ∧ c.annulledIn = s.birthEnteredIn ∧ c.together = true ∧ c.annulledIn = c.newEntryIn }

/-- Born in a Sarajevo hospital (1), entered in Konjic (2). -/
def konjic : Adoption := { full := true, bornIn := 1, birthEnteredIn := 2 }

/-- Under that reading nobody could comply, so the rejection rests on 'matičar' not being bound to the one of st. 3. -/
theorem impossible_if_one_registrar : ImpossibleDuty annulmentByOne :=
  (impossibleDuty_iff rfl).2 ⟨konjic, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨hn, ha, _, he⟩ => absurd (ha.symm.trans (he.trans hn)) (by decide)⟩

/-- Even then the duty can be met where the birth was entered at the place of birth, as before 80/14. -/
theorem possible_when_entered_at_birthplace (s : Adoption) (h : s.birthEnteredIn = s.bornIn) :
    ¬ ImpossibleDutyAt annulmentByOne s :=
  fun ⟨_, hu⟩ => hu ⟨s.bornIn, s.birthEnteredIn, true⟩ ⟨rfl, rfl, rfl, h⟩

end BihLaw.Findings.Bih1741
