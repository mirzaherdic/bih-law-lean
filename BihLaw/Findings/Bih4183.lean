import BihLaw.Defeasible

/-!
# BIH-4183: certificate of a former displaced person with a request for free legal aid, Tuzlanski kanton

Cantonal law ("Z"): Zakon o pružanju besplatne pravne pomoći, 17/23. Federal law ("ZUP"): Zakon o upravnom postupku, 2/98, 48/99, 61/22.
The shape of BIH-4036 to 4038 and BIH-1575.

* Z čl. 10 st. 1 b: a beneficiary is also a 'državljanin Bosne i Hercegovine - povratnik, koji je prije povratka u prijeratno mjesto stanovanja imao status raseljenog
  lica na području Kantona, osim ostvarivanja prava na odbranu po službenoj dužnosti'.
* Z čl. 15 st. 2: 'Status lica iz člana 10. tačka b) ovog zakona, osim dokumentacijom propisanom stavom (1) ovog člana, dokazuje se odgovarajućim uvjerenjem o
  ostvarenom statusu raseljenog lica izdatim od strane gradskog odnosno općinskog organa za upravu na čijem području je to lice ostvarilo status raseljenog lica.'
* Z čl. 15 st. 1: 'Status lica iz člana 14. stav (2) ovog zakona dokazuje se odgovarajućom dokumentacijom izdatom od nadležnog organa kojim je utvrđen status tog lica.'
* Z čl. 18 st. 1: 'Zahtjev za pružanje besplatne pravne pomoći, uz priložene dokaze o ispunjavanju uslova propisanih ovim zakonom, podnosi se Zavodu.'
* ZUP čl. 158 st. 4: 'Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju uvjerenja i druge javne isprave o
  činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene evidencije. Podaci o tim činjenicama pribavljaju se po
  službenoj dužnosti.' Čl. 14 has the same duty to obtain.

**Whether the ZUP binds the Institute.** It is 'samostalna upravna organizacija Kantona' (Z čl. 27 st. 1) and decides on the request by a ruling, open to an
administrative dispute (Z čl. 20; ZUP čl. 1 st. 1). So the scope of ZUP is met in every situation below.

**The requirement is on the applicant: an inference.** Z čl. 15 st. 2 names the certificate and the body that issues it; čl. 18 st. 1 has the proofs enclosed with
the applicant's own request. Z gives the Institute data of other bodies only on the facts of the statements of means (čl. 19 st. 2), not on a status. So the
norm is written as what the Institute requires. No clause says so expressly. On the readings **not** taken nothing collides: that the Institute may complete the
file itself (`apart_if_anyone_may_supply`), and that the words on deciding 'shodno' the ZUP (čl. 20 st. 1) leave the proof of a recorded fact to it
(`apart_if_procedure_law_governs_proof`). The second was not taken because those words speak of the decision and its time.

**The record.** That the municipal body keeps an official record of the persons whose status it recognised is a *condition* here (`officialRecord`), not shown: the
law on displaced persons is not in the corpus. Z itself supports it, since a body must issue certificates on facts in its official record (ZUP čl. 169 st. 1) and on
others only where a law says so (čl. 170 st. 1). For a former displaced person on no record nothing collides (`apart_without_record`). Therefore the
same conflict is also proved for a status of čl. 14 st. 2 whose record the corpus shows (`conflict_social`): the centre for social work 'vodi propisanu evidenciju,
prikuplja dokumentaciju o korisnicima socijalne zaštite' (cantonal law on social protection, 18/23, 7/24, čl. 48; also čl. 41) and decides in the first instance
(čl. 91). A record set up by law is an official record, and a certificate from it a public document (ZUP čl. 169 st. 3, 4).

**Limits.** An applicant who holds the document obtains nothing (`apart_if_held`). ZUP čl. 164 st. 2 has the official ask for separate proof of a fact that has
probably changed since, or obtain it: written as an exception (`apart_if_changed`), which is more than it needs, since for recorded facts čl. 158 st. 4 leaves the
second way (BIH-0005). That the applicant once had the status of a displaced person is a past fact, which does not change; the exception matters for the
statuses of čl. 14 st. 2.

**Priority.** A cantonal law and a federal law. ZUP gives way only to a special *federal* law (čl. 2), written as `yields`; Z has no clause by which it gives way.
That Z is later than 61/22 decides nothing between two legal orders.
-/

namespace BihLaw.Findings.Bih4183

open BihLaw

/-- The statuses whose proof Z čl. 15 regulates. -/
inductive Status where
  /-- čl. 10 st. 1 b: a returnee who had been a displaced person in the canton (proof: čl. 15 st. 2) -/
  | formerDisplacedPerson
  /-- čl. 14 st. 2 a: beneficiary of permanent social assistance (proof: čl. 15 st. 1, as for the next one) -/
  | socialAssistance
  /-- čl. 14 st. 2 b to j: the other statuses of the list -/
  | otherListed
  deriving Repr, DecidableEq

/-- A request for free legal aid before the Institute. -/
structure Request where
  /-- The status the request rests on and čl. 15 has proved; `none`: it rests on none of them. -/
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
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o pružanju besplatne pravne pomoći",
    gazette := "Službene novine Tuzlanskog kantona 17/23", article := art }

/-- Z čl. 15 with čl. 18 st. 1 (quoted above). Conditions: the request rests on a status čl. 15 has proved, and its proof is missing. Compliant: the Institute
requires the document of the applicant. The source names st. 2, the returnee's certificate; for a status of čl. 14 st. 2 it is st. 1. -/
def enclosure : Norm Request Handling :=
  { source := aidSource "čl. 15 st. 2"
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
  { status := some .formerDisplacedPerson, missing := true, officialRecord := true, held := false, changed := false }

/-- The witness in words: a citizen who has returned to the pre-war home and had been a displaced person in the canton asks the Institute for representation in a
lawsuit (not for defence by appointment), encloses no certificate of that status and has none at hand; the municipal body that recognised it has it in an official record.
Z čl. 15 st. 2 and 18 st. 1 have the Institute take the certificate from the applicant; ZUP čl. 158 st. 4 forbids requiring it and has the Institute obtain
the data. Two legal orders, and no clause makes either give way. -/
theorem conflict : GenuineConflict enclosure exOfficio :=
  ⟨witness, collide_of witness rfl rfl rfl rfl rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- The same for a beneficiary of permanent social assistance (Z čl. 14 st. 2 a, 15 st. 1), on the records of the centre for social work. -/
theorem conflict_social : GenuineConflict enclosure exOfficio :=
  ⟨{ witness with status := some .socialAssistance }, collide_of _ rfl rfl rfl rfl rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- The law under a reading **not** taken: met however the proof comes into the file, also when the Institute completes it itself. -/
def enclosureByAnyone : Norm Request Handling :=
  { enclosure with deontic := .duty fun _ h => h.requiresOfParty = true ∨ h.obtainsItself = true }

/-- On that reading an Institute that obtains the data itself honours both, in every case. -/
theorem apart_if_anyone_may_supply (r : Request) : ¬ Collide enclosureByAnyone exOfficio r :=
  fun ⟨_, _, h⟩ => h { requiresOfParty := false, obtainsItself := true } ⟨Or.inr rfl, rfl, rfl⟩

/-- The law under the other reading **not** taken: čl. 20 st. 1 leaves the proof of a recorded status to ZUP. -/
def enclosureUnderZup : Norm Request Handling :=
  { enclosure with exceptions := [{ source := aidSource "čl. 20 st. 1", holds := fun r => r.officialRecord = true }] }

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

end BihLaw.Findings.Bih4183
