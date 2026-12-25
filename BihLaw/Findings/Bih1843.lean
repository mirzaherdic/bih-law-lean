import BihLaw.Defeasible

/-!
# BIH-1843 (rejected): inspection of a relative's register entry: allowed to the family (FBiH Zakon o matičnim knjigama čl. 67 st. 1 with čl. 64 st. 1), and only for data on the person who asks (FBiH Uputstvo o načinu vođenja matičnih knjiga tač. 173 st. 2)

Formalized in MH-1345.

* Zakon o matičnim knjigama (ZMK; Službene novine Federacije BiH 37/12, 80/14) čl. 67 st. 1: 'Pravo uvida u matične knjige … dozvolit će se licima iz
  člana 64. stav 1. ovog zakona …'; those are the person the data are about, their proxy, a member of the close or wider family, the adopter and the
  guardian. St. 2: 'Dozvola uvida u matične knjige i spise licima iz stava 1. ovog člana vrši se u skladu sa Zakonom o zaštiti ličnih podataka'.
* Uputstvo o načinu vođenja matičnih knjiga (51/13, 55/13, 82/13, 6/15) tač. 173 st. 1: 'Pravo uvida u matične knjige i spise imaju samo lica iz
  člana 64. stav 1. Zakona utvrđena u tački 151. Uputstva.' St. 2: 'Uvid se dozvoljava samo za podatke koji se odnose na lice koje traži uvid, a druga
  lica uvid u knjige i spise mogu vršiti u skladu sa Zakonom o zaštiti ličnih podataka i Zakonom o slobodi pristupa informacijama u Federaciji Bosne
  i Hercegovine …'

**The second half of st. 2 was left out of the claim.** The paragraph speaks first of data about the person who asks, then of 'druga lica'. Set
against that person, the others are those who ask for data that are *not* about them, a grandson with his grandmother's entry among them.
For them the instruction refers to the data protection law, as ZMK čl. 67 st. 2 does. So whatever the law allows the family, the
instruction allows too (`not_genuine`).

**Why this reading.** (1) Tač. 173 st. 1 gives the right to the same circle, and tač. 151 st. 2, to which it refers, lists the family down to
grandchildren and grandparents. (2) Tač. 174 has a rule for the copying of data that 'se ne odnose na lice koje vrši uvid', so the
instruction expects such inspection. (3) Tač. 172 has inspection follow 'u skladu s odredbom člana 67. Zakona', and tač. 4 says the law and
the instruction 'međusobno dopunjuju'. (4) If 'druga lica' were only those outside the circle, a stranger could inspect an entry on terms under
which a grandchild could not.

**What the rejection rests on.** On the other reading (the circle sees only its own data) the pair would be a conflict of a bylaw with its law
(`conflict_if_own_data_only`). The reference to the freedom of information law is read as applying to requests under that law, not as a further
condition on the family's right; were it one, a request it fails would collide (`conflict_if_second_law_is_a_condition`). The FBiH law on
freedom of information and the data protection law are not in the corpus and were not read, so what they allow is a parameter here.
-/

namespace BihLaw.Findings.Bih1843

open BihLaw

/-- Who asks to inspect an entry. -/
inductive Asker where
  /-- the person the data are about -/
  | self
  /-- the others of ZMK čl. 64 st. 1: proxy, close or wider family, adopter, guardian -/
  | circle
  | outsider
  deriving DecidableEq, Repr

/-- A request to inspect an entry; `case` tells one request from another. -/
structure Request where
  asker : Asker
  case : Nat
  deriving DecidableEq, Repr

/-- Whether the registrar allows the inspection. -/
inductive Answer where
  | allow
  | refuse
  deriving DecidableEq, Repr

def zmkSrc : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama",
    gazette := "Službene novine Federacije BiH 37/12, 80/14", article := "čl. 67 st. 1" }

def instructionSrc : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Uputstvo o načinu vođenja matičnih knjiga",
    gazette := "Službene novine Federacije BiH 51/13, 55/13, 82/13, 6/15", article := "čl. 173 st. 2" }

/-- ZMK čl. 67 st. 1 and 2 with čl. 64 st. 1 (quoted above). Conditions encoded: the asker belongs to the circle of čl. 64 st. 1; the inspection
accords with the data protection law (`dp`). Allows: the inspection. -/
def familyMayInspect (dp : Request → Prop) : Norm Request Answer :=
  { source := zmkSrc
    enacted := 20120511
    scope := fun r => r.asker ≠ .outsider ∧ dp r
    deontic := .permission fun _ a => a = .allow }

/-- Tač. 173 st. 2 (quoted above), whole: inspection only of the asker's own data, and by others in accordance with the data protection law. -/
def ownDataOrByLaw (dp : Request → Prop) : Norm Request Answer :=
  { source := instructionSrc
    enacted := 20130704
    scope := fun _ => True
    deontic := .duty fun r a => a = .allow → r.asker = .self ∨ dp r }

/-- What the law allows, the instruction does not forbid. -/
theorem not_collide (dp : Request → Prop) (r : Request) : ¬ Collide (familyMayInspect dp) (ownDataOrByLaw dp) r :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => Or.inr ha.1.2

/-- **BIH-1843 is no genuine conflict.** -/
theorem not_genuine (dp : Request → Prop) : ¬ GenuineConflict (familyMayInspect dp) (ownDataOrByLaw dp) :=
  fun ⟨r, h⟩ => not_collide dp r h.1

/-- The grandson asks for his grandmother's entry in the register of births. -/
def grandson : Request := { asker := .circle, case := 0 }

/-- Tač. 173 st. 2 under a reading **not** taken: 'druga lica' are only those outside the circle, who themselves see only their own data. -/
def ownDataOnly (dp : Request → Prop) : Norm Request Answer :=
  { ownDataOrByLaw dp with deontic := .duty fun r a => a = .allow → r.asker = .self ∨ (r.asker = .outsider ∧ dp r) }

theorem conflict_if_own_data_only (dp : Request → Prop) (h : dp grandson) :
    GenuineConflict (familyMayInspect dp) (ownDataOnly dp) :=
  ⟨grandson,
    ⟨Norm.applies_of_no_exceptions rfl ⟨fun h => Asker.noConfusion h, h⟩, Norm.applies_of_no_exceptions rfl trivial,
      .allow, rfl, fun hc => (hc rfl).elim (fun h => Asker.noConfusion h) (fun h => Asker.noConfusion h.1)⟩,
    unsettled_of_rank_ne (by simp [familyMayInspect, ownDataOnly, ownDataOrByLaw, zmkSrc, instructionSrc]) (fun h => h) (fun h => h)⟩

/-- Tač. 173 st. 2 under another reading **not** taken: the freedom of information law (`foi`) is a further condition for everyone but the person
the data are about. -/
def bothLaws (dp foi : Request → Prop) : Norm Request Answer :=
  { ownDataOrByLaw dp with deontic := .duty fun r a => a = .allow → r.asker = .self ∨ (dp r ∧ foi r) }

theorem conflict_if_second_law_is_a_condition (dp foi : Request → Prop) (h : dp grandson) (hf : ¬ foi grandson) :
    GenuineConflict (familyMayInspect dp) (bothLaws dp foi) :=
  ⟨grandson,
    ⟨Norm.applies_of_no_exceptions rfl ⟨fun h => Asker.noConfusion h, h⟩, Norm.applies_of_no_exceptions rfl trivial,
      .allow, rfl, fun hc => (hc rfl).elim (fun h => Asker.noConfusion h) (fun h => hf h.2)⟩,
    unsettled_of_rank_ne (by simp [familyMayInspect, bothLaws, ownDataOrByLaw, zmkSrc, instructionSrc]) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1843
