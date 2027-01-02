import BihLaw.Defeasible

/-!
# BIH-4400: proof of the status of veteran or family member, Tuzlanski kanton

Cantonal law ("B"): Закон о допунским правима бранилаца и чланова њихових породица, 8/26 (third consolidated text). Federal law ("ZUP"): Zakon o upravnom
postupku, 2/98, 48/99, 61/22. The shape of BIH-2315 and BIH-4392.

* B čl. 52: 'У поступку остваривања права по овом закону, лица из члана 1. овог закона свој статус доказују рјешењем или увјерењем надлежног органа,
  издатим у складу са законом.'
* ZUP čl. 158 st. 4: 'Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju uvjerenja i druge javne isprave o
  činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene evidencije. Podaci o tim činjenicama pribavljaju se po
  službenoj dužnosti.' Čl. 14, čl. 134 st. 3 and čl. 135 st. 2 ('Od stranke se neće tražiti da pribavi i podnese dokaze koje brže i lakše može pribaviti organ')
  point the same way. The municipal service decides in the first instance (B čl. 53 st. 1; ZUP čl. 1 st. 1), so the scope of ZUP is met in every
  situation below.

**The requirement is on the party: an inference, and the main doubt.** The persons themselves 'свој статус доказују', by one of two public documents, and B has no
clause by which the service obtains it. But the article is headed 'Доказивање статуса' and has no 'дужни су' (unlike B čl. 14 st. 3, Z čl. 92 st. 2 in
BIH-4392 and the fee law in BIH-2315): it may say only what counts as proof, and leave open who brings it. Then nothing collides (`apart_if_anyone_may_supply`).
No words decide.

**The record.** The first-instance body 'vodi kompletnu evidenciju o korisnicima' of the federal veterans' law (FBiH Zakon o pravima branilaca i članova njihovih porodica
čl. 40 st. 1), so the status of a war invalid who draws the personal disability allowance is on record before any cantonal right is asked for. B čl. 53 st. 2 adds
the service's own 'Службену евиденцију' of those who already have a cantonal right. A record set up by law is an official record (ZUP čl. 169 st. 4).

**Limits.** A party who holds the document obtains nothing (`apart_if_held`). ZUP čl. 164 st. 2 has the official ask for separate proof of a fact that has
probably changed since, or obtain it: written as an exception (`apart_if_changed`).

**Priority.** A cantonal law and a federal law. ZUP gives way only to a special *federal* law (čl. 2), written as `yields`. B čl. 55 applies ZUP 'уколико овим законом … није
другачије одређено': the canton's own claim to depart, which does not make B give way and cannot bind a law of another order. If čl. 55 meant that recorded facts
stay with ZUP because čl. 52 says nothing else on them, nothing would collide (`apart_if_recorded_facts_left_to_zup`).
-/

namespace BihLaw.Findings.Bih4400

open BihLaw

/-- A request for a supplementary right under B before the municipal service. -/
structure Request where
  /-- The right rests on a status of a person of B čl. 1, which has to be proved. -/
  needed : Bool
  /-- Neither the decision nor a certificate on the status is with the request. -/
  missing : Bool
  /-- An administrative body or an institution with public powers keeps an official record of the status. -/
  officialRecord : Bool
  /-- The party already holds the decision or a certificate. -/
  held : Bool
  /-- The status has probably changed since it was recorded (ZUP čl. 164 st. 2). -/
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
    act := "Закон о допунским правима бранилаца и чланова њихових породица",
    gazette := "Službene novine Tuzlanskog kantona 8/26 – treći prečišćeni tekst", article := art }

/-- B čl. 52 (quoted above). Conditions: a right under B is claimed by a status of čl. 1 and neither document is with the request. Compliant: the proof is
required of the party. -/
def statusProof : Norm Request Handling :=
  { source := cantonSource "čl. 52"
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
    (hc : r.changed = false) : Collide statusProof exOfficio r := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hn, hm⟩, ⟨⟨hn, ho, hm, hh⟩, ?_⟩, fun _ ⟨h1, h2⟩ => Bool.noConfusion (h2.1.symm.trans h1)⟩
  intro e he
  simp only [exOfficio, List.mem_singleton] at he
  subst he
  simp [hc]

def witness : Request :=
  { needed := true, missing := true, officialRecord := true, held := false, changed := false }

/-- The witness in words: a war invalid who draws the personal disability allowance, on the records of the municipal service, asks that service for a supplementary right,
encloses neither the decision on the status nor a certificate and has lost the decision. B čl. 52 has the party prove the status by one of them; ZUP čl. 158 st. 4
forbids requiring it and has the service take the data from the record. Two legal orders, and no clause makes either give way. -/
theorem conflict : GenuineConflict statusProof exOfficio :=
  ⟨witness, collide_of witness rfl rfl rfl rfl rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- B under a reading **not** taken: it says what counts as proof, and is met however the proof comes into the file. -/
def statusProofByAnyone : Norm Request Handling :=
  { statusProof with deontic := .duty fun _ h => h.requiresOfParty = true ∨ h.obtainsItself = true }

/-- On that reading a body that obtains the data itself honours both, in every case. -/
theorem apart_if_anyone_may_supply (r : Request) : ¬ Collide statusProofByAnyone exOfficio r :=
  fun ⟨_, _, h⟩ => h { requiresOfParty := false, obtainsItself := true } ⟨Or.inr rfl, rfl, rfl⟩

/-- B under the other reading **not** taken: čl. 55 leaves a recorded status to ZUP. -/
def statusProofUnderZup : Norm Request Handling :=
  { statusProof with exceptions := [{ source := cantonSource "čl. 55", holds := fun r => r.officialRecord = true }] }

/-- On that reading the cantonal rule keeps only facts on no record, and nothing collides. -/
theorem apart_if_recorded_facts_left_to_zup (r : Request) : ¬ Collide statusProofUnderZup exOfficio r :=
  fun ⟨ha, hb, _⟩ => ha.2 _ (List.mem_singleton.2 rfl) hb.1.2.1

/-- Control: a party who holds the document need only hand it in. -/
theorem apart_if_held (r : Request) (h : r.held = true) : ¬ Collide statusProof exOfficio r :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (hb.1.2.2.2.symm.trans h)

/-- Control: a fact on no official record. -/
theorem apart_without_record (r : Request) (h : r.officialRecord = false) : ¬ Collide statusProof exOfficio r :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.2.1)

/-- Control: a fact that has probably changed. -/
theorem apart_if_changed (r : Request) (h : r.changed = true) : ¬ Collide statusProof exOfficio r :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

end BihLaw.Findings.Bih4400
