import BihLaw.Defeasible

/-!
# BIH-4176: proof of a status with a request for free legal aid, Kanton Sarajevo

Cantonal law ("Z"): Zakon o pružanju besplatne pravne pomoći, 1/12, 26/14, 40/17, 19/23. Federal law ("ZUP"): Zakon o upravnom postupku, 2/98, 48/99, 61/22.
The shape of BIH-4036 to 4038 and BIH-1575.

* Z čl. 11 st. 1: 'Pravo na besplatnu pravnu pomoć na osnovu statusa ostvaruje: … d) korisnik stalne novčane pomoći ostvarene prema kantonalnom propisu o
  socijalnoj zaštiti, …' (items a to i).
* Z čl. 12: 'Status lica iz člana 11. stav (1) ovog zakona dokazuje se odgovarajućim dokumentima izdatim od nadležnog organa kojima je utvrđen status tog lica.'
* Z čl. 16 st. 1: 'Zahtjev za pružanje besplatne pravne pomoći, uz priložene dokaze o ispunjavanju uslova propisanih ovim zakonom, podnosi se nadležnom organu
  na obrascu koji propisuje ministar pravde.'
* ZUP čl. 158 st. 4: 'Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju uvjerenja i druge javne isprave o
  činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene evidencije. Podaci o tim činjenicama pribavljaju se po
  službenoj dužnosti.' Čl. 14 has the same duty to obtain.

**Whether the ZUP binds the Institute.** It is 'samostalna upravna organizacija Kantona' (Z čl. 38) and decides on the request by a ruling under the federal law on
administrative procedure, with an appeal and an administrative dispute (Z čl. 18; ZUP čl. 1 st. 1). So the scope of ZUP is met in every situation below.

**The requirement is on the applicant: an inference.** Z čl. 12 says by what the status is proved, a document of the body that established it; čl. 16 st. 1 has
the proofs enclosed with the applicant's own request. Z gives the Institute data of other bodies only on 'činjenicama navedenim u izjavi o imovinskom stanju'
(čl. 17 st. 2), not on a status. So the norm is written as what the Institute requires. No clause says so expressly. On the readings **not** taken nothing
collides: that the Institute may complete the file itself (`apart_if_anyone_may_supply`), and that the words on deciding 'u skladu sa' the federal law (čl. 18
st. 1) leave the proof of a recorded fact to ZUP (`apart_if_procedure_law_governs_proof`). The second was not taken because those words speak of the decision and
its time, while čl. 12 and 16 regulate the proof and the request themselves.

**The record.** The cantonal law on social protection (38/14 to 13/25) sets up an 'elektronska evidencija korisnika prava iz socijalne zaštite', which the bodies
of first instance must keep (čl. 171a); the centre for social work is that body (čl. 4), 'vodi propisanu evidenciju, izdaje uvjerenja i druge potvrde' (čl. 81).
A record set up by law is an official record, and a certificate from it a public document (ZUP čl. 169 st. 3, 4). A status on no such record is outside the
federal norm (`apart_without_record`).

**Limits.** An applicant who holds the document obtains nothing (`apart_if_held`). ZUP čl. 164 st. 2 has the official ask for separate proof of a fact that has
probably changed since, or obtain it: written as an exception (`apart_if_changed`), which is more than it needs, since for recorded facts čl. 158 st. 4 leaves the
second way (BIH-0005).

**Priority.** A cantonal law and a federal law. ZUP gives way only to a special *federal* law (čl. 2), written as `yields`; Z has no clause by which it gives way.
-/

namespace BihLaw.Findings.Bih4176

open BihLaw

/-- The statuses that give the right (Z čl. 11 st. 1, in its order). -/
inductive Status where
  /-- a) child -/
  | child
  /-- b) person deprived of legal capacity, mentally ill person -/
  | incapacity
  /-- c) victim of domestic or gender-based violence -/
  | violence
  /-- d) beneficiary of permanent social assistance under the cantonal law -/
  | socialAssistance
  /-- e) recipient of the lowest pension with no other member of the household -/
  | lowestPension
  /-- f) person under international protection -/
  | protection
  /-- g) family of a fallen soldier, war invalid, holder of war honours, in matters of those rights -/
  | veteranCategory
  /-- h) other person with a disability, in matters of those rights -/
  | disability
  /-- i) victim of sexual violence during the armed conflict, in matters of those rights -/
  | conflictVictim
  deriving Repr, DecidableEq

/-- A request for free legal aid before the Institute. -/
structure Request where
  /-- The status of čl. 11 st. 1 on which the applicant rests the right; `none`: the right is claimed by poor means (čl. 11 st. 2). -/
  status : Option Status
  /-- No proof of the status is with the request. -/
  missing : Bool
  /-- An administrative body or an institution with public powers keeps an official record of the status. -/
  officialRecord : Bool
  /-- The applicant already holds a document that proves it. -/
  held : Bool
  /-- The status has probably changed since it was recorded (ZUP čl. 164 st. 2). -/
  changed : Bool
  deriving Repr

/-- What the Institute does about the missing proof. -/
structure Handling where
  requiresOfParty : Bool
  obtainsItself : Bool
  deriving Repr

def zupSource (art : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := art }

def aidSource (art : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o pružanju besplatne pravne pomoći",
    gazette := "Službene novine Kantona Sarajevo 1/12, 26/14, 40/17, 19/23", article := art }

/-- Z čl. 16 st. 1 with čl. 12 (quoted above). Conditions: the right is claimed by a status of čl. 11 st. 1 and its proof is missing. Compliant: the Institute
requires the document of the applicant. -/
def enclosure : Norm Request Handling :=
  { source := aidSource "čl. 16 st. 1"
    scope := fun r => r.status.isSome = true ∧ r.missing = true
    deontic := .duty fun _ h => h.requiresOfParty = true }

/-- ZUP čl. 158 st. 4 (quoted above). Conditions: a status is claimed, it is in an official record, its proof is missing and the applicant would have to
obtain it. Compliant: the Institute does not require it and obtains the data itself. -/
def exOfficio : Norm Request Handling :=
  { source := zupSource "čl. 158 st. 4"
    scope := fun r => r.status.isSome = true ∧ r.officialRecord = true ∧ r.missing = true ∧ r.held = false
    exceptions := [{ source := zupSource "čl. 164 st. 2", holds := fun r => r.changed = true }]
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o upravnom postupku"
    deontic := .duty fun _ h => h.requiresOfParty = false ∧ h.obtainsItself = true }

/-- Every claim by a recorded status whose proof the applicant neither encloses nor holds, with no sign that the status has changed. -/
theorem collide_of (r : Request) (hs : r.status.isSome = true) (hm : r.missing = true) (ho : r.officialRecord = true) (hh : r.held = false)
    (hc : r.changed = false) : Collide enclosure exOfficio r := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hs, hm⟩, ⟨⟨hs, ho, hm, hh⟩, ?_⟩, fun _ ⟨h1, h2⟩ => Bool.noConfusion (h2.1.symm.trans h1)⟩
  intro e he
  simp only [exOfficio, List.mem_singleton] at he
  subst he
  simp [hc]

def witness : Request :=
  { status := some .socialAssistance, missing := true, officialRecord := true, held := false, changed := false }

/-- The witness in words: a beneficiary of permanent social assistance, in the record the centre for social work keeps, asks the Institute for representation in a
lawsuit, encloses no proof of that status and has none at hand. Z čl. 12 and 16 st. 1 have the Institute take the document from the applicant; ZUP čl. 158 st. 4
forbids requiring it and has the Institute obtain the data. Two legal orders, and no clause makes either give way. -/
theorem conflict : GenuineConflict enclosure exOfficio :=
  ⟨witness, collide_of witness rfl rfl rfl rfl rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- The law under a reading **not** taken: met however the proof comes into the file, also when the Institute completes it itself. -/
def enclosureByAnyone : Norm Request Handling :=
  { enclosure with deontic := .duty fun _ h => h.requiresOfParty = true ∨ h.obtainsItself = true }

/-- On that reading an Institute that obtains the data itself honours both, in every case. -/
theorem apart_if_anyone_may_supply (r : Request) : ¬ Collide enclosureByAnyone exOfficio r :=
  fun ⟨_, _, h⟩ => h { requiresOfParty := false, obtainsItself := true } ⟨Or.inr rfl, rfl, rfl⟩

/-- The law under the other reading **not** taken: čl. 18 st. 1 leaves the proof of a recorded status to ZUP. -/
def enclosureUnderZup : Norm Request Handling :=
  { enclosure with exceptions := [{ source := aidSource "čl. 18 st. 1", holds := fun r => r.officialRecord = true }] }

/-- On that reading the cantonal rule keeps only statuses on no record, and nothing collides. -/
theorem apart_if_procedure_law_governs_proof (r : Request) : ¬ Collide enclosureUnderZup exOfficio r :=
  fun ⟨ha, hb, _⟩ => ha.2 _ (List.mem_singleton.2 rfl) hb.1.2.1

/-- Control: an applicant who holds the document need only enclose it. -/
theorem apart_if_held (r : Request) (h : r.held = true) : ¬ Collide enclosure exOfficio r :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (hb.1.2.2.2.symm.trans h)

/-- Control: a status on no official record. -/
theorem apart_without_record (r : Request) (h : r.officialRecord = false) : ¬ Collide enclosure exOfficio r :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.2.1)

/-- Control: a status that has probably changed. -/
theorem apart_if_changed (r : Request) (h : r.changed = true) : ¬ Collide enclosure exOfficio r :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

end BihLaw.Findings.Bih4176
