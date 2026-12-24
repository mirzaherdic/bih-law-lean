import BihLaw.Defeasible

/-!
# BIH-1740: notice of marriage without an extract from the register of births: the couple must enclose it (Porodični zakon FBiH čl. 17 st. 2), and the body must obtain the proof itself (FBiH Zakon o matičnim knjigama čl. 6 st. 3)

Formalized in MH-1271, on the shape of BIH-1701 (change of name). Two laws of the Federation: Porodični zakon Federacije Bosne i Hercegovine
(PZ; Službene novine Federacije BiH 35/05, in force on the eighth day after 20. 6. 2005; čl. 17 as published) and Zakon o matičnim
knjigama (ZMK; 37/12, in force 11. 5. 2012; 80/14 did not change čl. 6).

* PZ čl. 17 st. 1: 'Osobe koje namjeravaju sklopiti brak osobno podnose prijavu matičaru u općini u kojoj žele sklopiti brak.' St. 2: 'Uz
  prijavu iz stava 1. ovog člana prilažu se izvodi iz matične knjige rođenih, a kada je to potrebno i druge isprave.'
* PZ čl. 18 st. 1: the registrar checks whether the conditions of a valid marriage are met; st. 2, 3: if not, the marriage is refused, and the
  municipal service decides on the couple's request.
* ZMK čl. 6 st. 3: 'Kada organi uprave i drugi organi ili pravna lica rješavaju po zahtjevu građana ili po službenoj dužnosti o određenim
  pravima i dužnostima građana, a za rješavanje tih zahtjeva potrebne su činjenice ili podaci iz matičnih knjiga, dužni su dokaz o tim
  činjenicama i podacima pribaviti po službenoj dužnosti od organa uprave općine i grada nadležnog za matične knjige …'

**The registrar decides on a right of citizens.** The couple asks to be married, and the registrar, an official of the municipal administrative
body, allows or refuses it (PZ čl. 18). If the entry of the marriage in the register is looked at instead, ZMK čl. 6 st. 2 lays the
same duty on the municipal body.

**The enclosure is the couple's burden.** 'Prilažu se' is passive, but the persons who file the notice are those of st. 1. The ministry's
instruction reads it so (51/13, tač. 26 st. 5): 'Izuzetno …, kada se podnosi prijava za sklapanje braka, stranka je dužna uz zahtjev
priložiti izvod iz matične knjige rođenih, kako je utvrđeno u članu 17. Porodičnog zakona'. It treats this as an exception to obtaining the
proof ex officio, so it sees the two rules point apart. A bylaw does not order two laws, and the ZMK itself has no such exception.

**Ex officio excludes the demand**, as in BIH-1701: a body that makes the citizen bring the extract has not taken the proof on itself.

**Priority.** One legal order, one rank, no clause in either law about the other. For an extract from a register kept in the Federation, the notice
of marriage is one of the requests for which register data are needed, so PZ čl. 17 st. 2 is the special rule and ZMK čl. 6 st. 3 the
later one: the rules point opposite ways.

**What this rests on.** ZMK čl. 6 st. 3 reaches only registers kept in the Federation, PZ čl. 17 also a birth entered elsewhere. An extract from
a register in the Federation and one from elsewhere are different facts and are compared one by one (MH-1247), so both norms carry the
condition. Compared whole, PZ čl. 17 would not be strictly narrower, and the later law would prevail (`settled_if_compared_whole`).

**Readings not taken.** `apart_if_anyone_may_supply` (PZ met however the extract comes into the file) and `apart_if_both_may_be_done`
(ZMK met by a body that obtains the proof and still asks for the extract).

Modelling choices. A situation is a request of a citizen before a body, about one person's birth data, with no extract in the file. The bride's
and the groom's extracts are two such cases.
-/

namespace BihLaw.Findings.Bih1740

open BihLaw

/-- What is asked of the body. -/
inductive Matter where
  /-- to be married: the notice of PZ čl. 17 st. 1 -/
  | marriageNotice
  /-- another right, for which facts from the register of births are needed or not -/
  | other (needsBirthData : Bool)
  deriving DecidableEq, Repr

/-- A request with no extract from the register of births in the file. -/
structure Request where
  matter : Matter
  /-- the birth is entered in a register kept by a municipality or city in the Federation -/
  federationRegister : Bool
  deriving Repr

/-- Facts from the register of births are needed. For the notice of marriage PZ čl. 17 st. 2 says so. -/
def Request.needsBirthData (r : Request) : Prop :=
  match r.matter with
  | .marriageNotice => True
  | .other b => b = true

/-- What the body does about the missing proof. -/
structure Handling where
  /-- requires the citizen to supply the extract -/
  requiresOfCitizen : Bool
  /-- obtains the proof itself from the body that keeps the register -/
  obtainsItself : Bool
  deriving Repr

def pzSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Porodični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)", article }

def zmkSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama",
    gazette := "Službene novine Federacije BiH 37/12, 80/14", article }

/-- PZ čl. 17 st. 2 (quoted above), for an extract from a register in the Federation. Conditions encoded: a notice of marriage; the birth is
entered in the Federation. Compliant: the extract is required of the couple. -/
def enclosure : Norm Request Handling :=
  { source := pzSrc "čl. 17 st. 2"
    enacted := 20050628
    scope := fun r => r.matter = .marriageNotice ∧ r.federationRegister = true
    deontic := .duty fun _ h => h.requiresOfCitizen = true }

/-- ZMK čl. 6 st. 3 (quoted above). Conditions encoded: a body decides on a citizen's request (every situation); facts from the registers are
needed for it; a municipality or city in the Federation keeps the register. Compliant: the body obtains the proof itself and does not put it
on the citizen. -/
def exOfficio : Norm Request Handling :=
  { source := zmkSrc "čl. 6 st. 3"
    enacted := 20120511
    scope := fun r => r.needsBirthData ∧ r.federationRegister = true
    deontic := .duty fun _ h => h.obtainsItself = true ∧ h.requiresOfCitizen = false }

/-- The family law governs strictly fewer of these requests. -/
theorem more_specific : MoreSpecific enclosure exOfficio := by
  refine ⟨?_, ⟨.other true, true⟩, ⟨rfl, rfl⟩, fun h => Matter.noConfusion h.1⟩
  intro ⟨m, _⟩ ⟨hm, hf⟩
  cases hm
  exact ⟨trivial, hf⟩

/-- *Lex specialis* points to the family law and *lex posterior* to the registers law. -/
theorem unsettled : ¬ Settled enclosure exOfficio ∧ ¬ Settled exOfficio enclosure :=
  unsettled_specialis_posterior ⟨rfl, rfl, more_specific⟩ ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- Notice of marriage in Tuzla; the bride's birth is entered in Mostar. -/
def witness : Request := { matter := .marriageNotice, federationRegister := true }

/-- The witness in words: a couple gives notice of marriage in Tuzla without the bride's extract from the register of births, kept in
Mostar. The family law makes the couple enclose it; the registers law makes the body that decides obtain the proof from Mostar itself. It
cannot both require the extract of the couple and take the proof on itself. The special law is the earlier one, so no rule decides. -/
theorem conflict : GenuineConflict enclosure exOfficio :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨trivial, rfl⟩,
      fun _ h => Bool.noConfusion (h.2.2.symm.trans h.1)⟩,
    unsettled⟩

/-- PZ čl. 17 st. 2 taken whole: a birth entered anywhere. -/
def enclosureWhole : Norm Request Handling :=
  { enclosure with scope := fun r => r.matter = .marriageNotice }

/-- Compared whole, the family law also governs births entered elsewhere, is not strictly narrower, and gives way to the later law. -/
theorem settled_if_compared_whole : Settled exOfficio enclosureWhole := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Bool.noConfusion (hp.2.2.1 ⟨.marriageNotice, false⟩ rfl).2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by unfold Rank.Above; decide)
    · cases h
    · exact h

/-- PZ čl. 17 st. 2 under a reading **not** taken: met however the extract comes into the file. -/
def enclosureByAnyone : Norm Request Handling :=
  { enclosure with deontic := .duty fun _ h => h.requiresOfCitizen = true ∨ h.obtainsItself = true }

theorem apart_if_anyone_may_supply (r : Request) : ¬ Collide enclosureByAnyone exOfficio r :=
  fun ⟨_, _, h⟩ => h { requiresOfCitizen := false, obtainsItself := true } ⟨Or.inr rfl, rfl, rfl⟩

/-- ZMK čl. 6 st. 3 under a reading **not** taken: the body obtains the proof, whatever it asks of the citizen besides. -/
def exOfficioBeside : Norm Request Handling :=
  { exOfficio with deontic := .duty fun _ h => h.obtainsItself = true }

theorem apart_if_both_may_be_done (r : Request) : ¬ Collide enclosure exOfficioBeside r :=
  fun ⟨_, _, h⟩ => h { requiresOfCitizen := true, obtainsItself := true } ⟨rfl, rfl⟩

/-- Control: for a birth entered outside the Federation the registers law says nothing, and the couple encloses the extract. -/
theorem apart_without_register (r : Request) (h : r.federationRegister = false) : ¬ Collide enclosureWhole exOfficio r :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.2)

end BihLaw.Findings.Bih1740
