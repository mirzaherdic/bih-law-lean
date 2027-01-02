import BihLaw.Defeasible

/-!
# BIH-4479: certificates on recorded facts with requests for family benefits, Zapadnohercegovački kanton

Instruction ("N"): Naputak o postupku ostvarivanja prava iz Zakona o zaštiti obitelji s djecom, 24/22, 16/23, issued under čl. 36 of the cantonal law
("FL", 22/22, 14/23, 2/25). Federal law ("ZUP"): Zakon o upravnom postupku, 2/98, 48/99, 61/22. The shape of BIH-1191.

* N čl. 5 st. 2, 13 st. 3, 16 st. 2: to the request 'prilaže se sljedeće', among others 'izvod iz matične knjige rođenih za dijete' (5 a, 16 c), proof of
  residence, 'uvjerenja o kretanju iz MUP-a' (5 c, 13 f, 16 b), 'potvrde o prebivalištu na istoj adresi' (5 d), 'uvjerenje porezne uprave o uplaćenim
  doprinosima' (13 d). N čl. 6 st. 2: the beneficiary 'je dužan dostaviti' the same certificates of one address each September (a).
* ZUP čl. 158 st. 4: 'Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju uvjerenja i druge javne isprave o
  činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene evidencije. Podaci o tim činjenicama pribavljaju se po
  službenoj dužnosti.' The centre is such an institution when it decides on these rights (čl. 1 st. 3; FL čl. 35 st. 2), and FL čl. 38 applies the ZUP.

**The requirement is on the party.** N writes in the same lists what the centre issues itself ('potvrda koju nadležni centar izdaje po službenoj
dužnosti', 5 e, 6 b), and in čl. 17 st. 1 what it takes over from an earlier file; for the other papers it says neither. Where the yearly papers are not
delivered, the centre ends the right (čl. 21 st. 4). On the reading **not** taken, that the lists say only what the file must hold, a centre that
obtains the paper itself honours both (`apart_if_anyone_may_supply`).

**The record.** The registers of births are 'osnovne službene evidencije' and extracts from them 'javne isprave' (FBiH Zakon o matičnim knjigama čl. 2 st. 1,
3 st. 1); čl. 6 st. 3 has whoever decides on a citizen's rights obtain the proof 'po službenoj dužnosti'. The witness is a birth extract. For the
other papers that a record is kept is a condition of `collide_of`, not shown here from the laws on residence and on the tax authority.

**Limits.** A party who holds the paper obtains nothing (`apart_if_held`). ZUP čl. 164 st. 2 lets the official ask for separate proof of a fact that has
probably changed since: an exception (`apart_if_changed`).

**Priority.** A cantonal bylaw and a federal law. ZUP gives way only to a special *federal* law (čl. 2), written as `yields`.
-/

namespace BihLaw.Findings.Bih4479

open BihLaw

/-- The kinds of request with a list in N. -/
inductive Request where
  /-- Supplement for the third and each later child (čl. 5). -/
  | supplement
  /-- Its yearly renewal in September (čl. 6). -/
  | yearly
  /-- Pay compensation with a private employer (čl. 13). -/
  | compensation
  /-- Support of a mother not in employment (čl. 16). -/
  | support
  deriving Repr, DecidableEq

/-- Papers of the lists that a public body issues on a fact. -/
inductive Paper where
  | birthExtract
  | residence
  | sameAddress
  | contributions
  deriving Repr, DecidableEq

/-- Which list names which paper: čl. 5 st. 2 a to d, 6 st. 2 a, 13 st. 3 d and f, 16 st. 2 b and c. -/
def listed : Request → Paper → Bool
  | .supplement, .birthExtract => true
  | .supplement, .residence => true
  | .supplement, .sameAddress => true
  | .yearly, .sameAddress => true
  | .compensation, .residence => true
  | .compensation, .contributions => true
  | .support, .birthExtract => true
  | .support, .residence => true
  | _, _ => false

structure Case where
  request : Request
  paper : Paper
  /-- The paper is not with the request. -/
  missing : Bool
  /-- An administrative body or an institution with public powers keeps an official record of the fact. -/
  officialRecord : Bool
  /-- The party already holds the paper. -/
  held : Bool
  /-- The fact has probably changed since it was certified, or special rules ask for separate proof of it (ZUP čl. 164 st. 2). -/
  changed : Bool
  deriving Repr

/-- What the centre does about the missing paper. -/
structure Handling where
  requiresOfParty : Bool
  obtainsItself : Bool
  deriving Repr

def instructionSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
    act := "Naputak o postupku ostvarivanja prava iz Zakona o zaštiti obitelji s djecom",
    gazette := "Narodne novine Županije Zapadnohercegovačke 24/22, 16/23", article := "čl. 5 st. 2, 6 st. 2, 13 st. 3, 16 st. 2" }

def zupSource (art : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := art }

/-- N (quoted above). Conditions: the list for the request names the paper, and it is missing. Compliant: the centre requires it of the party. -/
def enclosure : Norm Case Handling :=
  { source := instructionSource
    scope := fun c => listed c.request c.paper = true ∧ c.missing = true
    deontic := .duty fun _ h => h.requiresOfParty = true }

/-- ZUP čl. 158 st. 4 (quoted above). Conditions: the fact is in an official record, the paper is missing and the party would have to obtain it.
Compliant: the centre does not require it and obtains the data itself. -/
def exOfficio : Norm Case Handling :=
  { source := zupSource "čl. 158 st. 4"
    scope := fun c => c.officialRecord = true ∧ c.missing = true ∧ c.held = false
    exceptions := [{ source := zupSource "čl. 164 st. 2", holds := fun c => c.changed = true }]
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o upravnom postupku"
    deontic := .duty fun _ h => h.requiresOfParty = false ∧ h.obtainsItself = true }

/-- Every listed paper on a recorded fact that the party neither encloses nor holds, with no sign that the fact has changed. -/
theorem collide_of (c : Case) (hl : listed c.request c.paper = true) (hm : c.missing = true) (ho : c.officialRecord = true) (hh : c.held = false)
    (hc : c.changed = false) : Collide enclosure exOfficio c := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hl, hm⟩, ⟨⟨ho, hm, hh⟩, ?_⟩, fun _ ⟨h1, h2⟩ => Bool.noConfusion (h2.1.symm.trans h1)⟩
  intro e he
  simp only [exOfficio, List.mem_singleton] at he
  subst he
  simp [hc]

def witness : Case :=
  { request := .supplement, paper := .birthExtract, missing := true, officialRecord := true, held := false, changed := false }

/-- The witness in words: a parent asks for the supplement for a third child whose birth is entered in the register of births of a municipality of the
canton, encloses no extract and has none. N čl. 5 st. 2 tač. a has the centre require it of the parent; ZUP čl. 158 st. 4 forbids that and has the
centre obtain the data. Two legal orders, and no clause makes either give way. -/
theorem conflict : GenuineConflict enclosure exOfficio :=
  ⟨witness, collide_of witness rfl rfl rfl rfl rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- N under the reading **not** taken: met however the paper comes into the file. -/
def enclosureByAnyone : Norm Case Handling :=
  { enclosure with deontic := .duty fun _ h => h.requiresOfParty = true ∨ h.obtainsItself = true }

theorem apart_if_anyone_may_supply (c : Case) : ¬ Collide enclosureByAnyone exOfficio c :=
  fun ⟨_, _, h⟩ => h { requiresOfParty := false, obtainsItself := true } ⟨Or.inr rfl, rfl, rfl⟩

theorem apart_if_held (c : Case) (h : c.held = true) : ¬ Collide enclosure exOfficio c :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (hb.1.2.2.symm.trans h)

theorem apart_without_record (c : Case) (h : c.officialRecord = false) : ¬ Collide enclosure exOfficio c :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.1)

theorem apart_if_changed (c : Case) (h : c.changed = true) : ¬ Collide enclosure exOfficio c :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

end BihLaw.Findings.Bih4479
