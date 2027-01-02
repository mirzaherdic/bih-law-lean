import BihLaw.Defeasible

/-!
# BIH-4392: documents for a social protection right, Tuzlanski kanton

Cantonal law ("Z"): Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom, 18/23 (second consolidated text), 7/24.
Federal law ("ZUP"): Zakon o upravnom postupku, 2/98, 48/99, 61/22. The shape of BIH-2315 and BIH-4036.

* Z čl. 92 st. 2: 'Lica, odnosno članovi domaćinstva, dužni su, uz zahtjev za ostvarivanje prava utvrđenih ovim zakonom, priložiti svu dokumentaciju
  neophodno potrebnu za ostvarenje konkretnog prava.'
* ZUP čl. 158 st. 4: 'Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju uvjerenja i druge javne isprave o
  činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene evidencije. Podaci o tim činjenicama pribavljaju se po
  službenoj dužnosti.' Čl. 14, čl. 134 st. 3 and čl. 135 st. 2 ('Od stranke se neće tražiti da pribavi i podnese dokaze koje brže i lakše može pribaviti organ')
  point the same way. The centre for social work decides on the right in the first instance (Z čl. 91 st. 1) and applies ZUP (Z čl. 90; ZUP
  čl. 1 st. 3), so the scope of ZUP is met in every situation below.

**The requirement is on the party: an inference.** Čl. 92 st. 2 binds the party ('dužni su'); that the centre asks for what is missing follows from that duty
and from ZUP čl. 67 st. 1 on an incomplete request. Z has no clause by which the centre obtains a paper. It is firmer than in BIH-4036 (an express duty,
'svu dokumentaciju'), weaker than where a list names the paper. On the readings **not** taken nothing collides: that the paper may come into the file
from anyone (`apart_if_anyone_may_supply`), and that 'neophodno potrebnu', with čl. 90, leaves out what the centre must obtain itself
(`apart_if_recorded_facts_left_to_zup`). No words decide the second.

**The record.** The aid is claimed where the person has had residence or stay for the last six months (Z čl. 6 st. 2). Each competent body, a cantonal ministry of the
interior, 'vodi i održava lokalnu evidenciju o prebivalištu i boravištu državljana' (Zakon o prebivalištu i boravištu državljana BiH čl. 5 st. 1, 11 st. 3). A
record set up by law is an official record, and a certificate from it a public document (ZUP čl. 169 st. 3, 4).

**Limits.** A party who holds the document obtains nothing (`apart_if_held`). ZUP čl. 164 st. 2 has the official ask for separate proof of a fact that has
probably changed since, or obtain it: written as an exception (`apart_if_changed`).

**Priority.** A cantonal law and a federal law. ZUP gives way only to a special *federal* law (čl. 2), written as `yields`. Z čl. 90 applies ZUP 'ako ovim
zakonom nije drukčije određeno': that is the canton's own claim to depart from ZUP. It does not make Z give way, and it cannot bind a law of another order.
-/

namespace BihLaw.Findings.Bih4392

open BihLaw

/-- A request for a right under Z before the centre for social work, looked at for one fact. -/
structure Request where
  /-- The right claimed cannot be recognised without proof of the fact ('neophodno potrebnu'). -/
  needed : Bool
  /-- No proof of the fact is with the request. -/
  missing : Bool
  /-- An administrative body or an institution with public powers keeps an official record of the fact. -/
  officialRecord : Bool
  /-- The party already holds a document that proves it. -/
  held : Bool
  /-- The fact has probably changed since it was recorded (ZUP čl. 164 st. 2). -/
  changed : Bool
  deriving Repr

/-- What the body does about the missing proof. -/
structure Handling where
  requiresOfParty : Bool
  obtainsItself : Bool
  deriving Repr

def zupSource (art : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := art }

def cantonSource (art : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom",
    gazette := "Službene novine Tuzlanskog kantona 18/23 – drugi prečišćeni tekst, 7/24", article := art }

/-- Z čl. 92 st. 2 (quoted above). Conditions: a right under Z is claimed, the document is needed for it and is not enclosed. Compliant: it is required of
the party. -/
def enclosure : Norm Request Handling :=
  { source := cantonSource "čl. 92 st. 2"
    scope := fun r => r.needed = true ∧ r.missing = true
    deontic := .duty fun _ h => h.requiresOfParty = true }

/-- ZUP čl. 158 st. 4 (quoted above). Conditions: the fact has to be proved, it is in an official record, its proof is missing and the party would have to
obtain it. Compliant: the body does not require it and obtains the data itself. -/
def exOfficio : Norm Request Handling :=
  { source := zupSource "čl. 158 st. 4"
    scope := fun r => r.needed = true ∧ r.officialRecord = true ∧ r.missing = true ∧ r.held = false
    exceptions := [{ source := zupSource "čl. 164 st. 2", holds := fun r => r.changed = true }]
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o upravnom postupku"
    deontic := .duty fun _ h => h.requiresOfParty = false ∧ h.obtainsItself = true }

/-- Every recorded fact the right needs, whose proof the party neither encloses nor holds, with no sign that it has changed. -/
theorem collide_of (r : Request) (hn : r.needed = true) (hm : r.missing = true) (ho : r.officialRecord = true) (hh : r.held = false)
    (hc : r.changed = false) : Collide enclosure exOfficio r := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hn, hm⟩, ⟨⟨hn, ho, hm, hh⟩, ?_⟩, fun _ ⟨h1, h2⟩ => Bool.noConfusion (h2.1.symm.trans h1)⟩
  intro e he
  simp only [exOfficio, List.mem_singleton] at he
  subst he
  simp [hc]

def witness : Request :=
  { needed := true, missing := true, officialRecord := true, held := false, changed := false }

/-- The witness in words: a person unfit for work, resident in Tuzla for years, asks the centre for the permanent allowance, encloses no certificate of residence and has
none at hand. The ministry of the interior has the residence on record. Z čl. 92 st. 2 makes the certificate something the party has to bring; ZUP čl. 158 st. 4
forbids requiring it and has the centre obtain the data. Two legal orders, and no clause makes either give way. -/
theorem conflict : GenuineConflict enclosure exOfficio :=
  ⟨witness, collide_of witness rfl rfl rfl rfl rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- Z under a reading **not** taken: met however the document comes into the file. -/
def enclosureByAnyone : Norm Request Handling :=
  { enclosure with deontic := .duty fun _ h => h.requiresOfParty = true ∨ h.obtainsItself = true }

/-- On that reading a body that obtains the data itself honours both, in every case. -/
theorem apart_if_anyone_may_supply (r : Request) : ¬ Collide enclosureByAnyone exOfficio r :=
  fun ⟨_, _, h⟩ => h { requiresOfParty := false, obtainsItself := true } ⟨Or.inr rfl, rfl, rfl⟩

/-- Z under the other reading **not** taken: 'neophodno potrebnu' with čl. 90 leaves recorded facts to ZUP. -/
def enclosureUnderZup : Norm Request Handling :=
  { enclosure with exceptions := [{ source := cantonSource "čl. 90", holds := fun r => r.officialRecord = true }] }

/-- On that reading the cantonal rule keeps only facts on no record, and nothing collides. -/
theorem apart_if_recorded_facts_left_to_zup (r : Request) : ¬ Collide enclosureUnderZup exOfficio r :=
  fun ⟨ha, hb, _⟩ => ha.2 _ (List.mem_singleton.2 rfl) hb.1.2.1

/-- Control: a party who holds the document need only hand it in. -/
theorem apart_if_held (r : Request) (h : r.held = true) : ¬ Collide enclosure exOfficio r :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (hb.1.2.2.2.symm.trans h)

/-- Control: a fact on no official record. -/
theorem apart_without_record (r : Request) (h : r.officialRecord = false) : ¬ Collide enclosure exOfficio r :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.2.1)

/-- Control: a fact that has probably changed. -/
theorem apart_if_changed (r : Request) (h : r.changed = true) : ¬ Collide enclosure exOfficio r :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

end BihLaw.Findings.Bih4392
