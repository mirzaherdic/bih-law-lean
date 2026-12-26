import BihLaw.Defeasible

/-!
# BIH-2315: proof of the status that exempts from the administrative fee in Zapadnohercegovački kanton: shown by the party (ŽZH Zakon o upravnim pristojbama čl. 9 st. 2) vs not to be required of the party where the fact is on an official record (FBiH Zakon o upravnom postupku čl. 158 st. 4)

The shape of BIH-1191 and BIH-1575.

ŽZH Zakon o upravnim pristojbama s Tarifom (8/14, 25/19, 29/21, 23/25), "Z":
* čl. 9 st. 1: free of the fee are, among others, 'g) osobe kojim je rješenjem mjerodavnog tijela priznato svojstvo člana obitelji poginulih, umrlih ili
  nestalih branitelja' and 'i) korisnici socijalne zaštite'.
* čl. 9 st. 2: 'Kao dokaz o svom statusu koji je utvrđen kao temelj za oslobađanje od plaćanja pristojbe, pristojbeni obveznik je dužan tijelu koje vodi postupak
  dati na uvid odgovarajuću dokumentaciju ili javnu ispravu kojom dokazuje svoj status iz stavka (1) ovog članka.'

FBiH Zakon o upravnom postupku (2/98, 48/99, 61/22), "ZUP":
* čl. 158 st. 4: 'Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju uvjerenja i druge javne isprave o činjenicama o kojima
  organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene evidencije. Podaci o tim činjenicama pribavljaju se po službenoj dužnosti.'
  Čl. 14 and čl. 134 st. 3 have the same duty to obtain.
* čl. 1 st. 2, čl. 2: cantonal rules of procedure must conform to ZUP; only a special federal law may depart from it.

**The requirement.** Čl. 9 st. 2 is worded as a duty of the payer towards the body that conducts the proceeding. That body collects the fee (čl. 12 st. 1), so it is the
one that takes the proof and without it cannot treat the party as exempt; nothing in Z has it obtain the proof. The norm is therefore written as what the body
requires. On the reading **not** taken, that the proof may come into the file from anyone, a body that obtains it honours both (`apart_if_anyone_may_supply`).

**The official record.** The first-instance body 'vodi kompletnu evidenciju o korisnicima … prema ovom Zakonu' (FBiH Zakon o pravima branilaca i članova njihovih
porodica čl. 40 st. 1), so the status of a family member who draws a right under that law is on an official record (ZUP čl. 169 st. 4: a record set up by law). A status on
no such record is outside the federal norm (`apart_without_record`).

**A party who holds the document.** Z has it shown ('dati na uvid'), ZUP forbids having it *obtained* ('pribavljaju'). A party who holds it is left out of the federal
norm (`apart_if_held`).

**In the proceeding.** ZUP counts fees among the costs of the proceeding (čl. 112 st. 1) and has the body that conducts it decide on release from them (čl. 118), so the
exemption is examined 'prilikom rješavanja u upravnom postupku'.
-/

namespace BihLaw.Findings.Bih2315

open BihLaw

/-- A party's request on which a fee would be due, with a claim to be exempt. -/
structure Claim where
  /-- The body is one the fee law governs (Z čl. 1, 8). -/
  cantonalBody : Bool
  /-- It decides in an administrative matter (ZUP čl. 1). -/
  administrativeMatter : Bool
  /-- The party claims the exemption by a status of Z čl. 9 st. 1. -/
  claimsStatus : Bool
  /-- No document proving the status is before the body. -/
  missing : Bool
  /-- An administrative body or an institution with public powers keeps an official record of the status. -/
  officialRecord : Bool
  /-- The party holds a document that proves it. -/
  held : Bool
  deriving DecidableEq, Repr

/-- What the body does about the missing proof. -/
structure Handling where
  /-- Requires the party to supply it. -/
  requiresOfParty : Bool
  /-- Obtains the data itself. -/
  obtainsItself : Bool
  deriving DecidableEq, Repr

/-- Z čl. 9 st. 2 with st. 1 and čl. 1 (quoted above). Conditions: a body the law governs, a claim to be exempt by status, no proof before the body.
Compliant: the proof is required of the party. -/
def proofFromParty : Norm Claim Handling :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
        act := "Zakon o upravnim pristojbama s Tarifom upravnih pristojbi Županije Zapadnohercegovačke",
        gazette := "Narodne novine Županije Zapadnohercegovačke 8/14, 25/19, 29/21, 23/25", article := "čl. 9 st. 2" }
    scope := fun s => s.cantonalBody = true ∧ s.claimsStatus = true ∧ s.missing = true
    deontic := .duty fun _ h => h.requiresOfParty = true }

/-- ZUP čl. 158 st. 4 with čl. 1 st. 1 (quoted above). Conditions: an administrative matter; the status is claimed and is on an official record; the document is not
before the body and the party would have to obtain it. Gives way to a special federal law (čl. 2). Compliant: it is not required of the party, and the body
obtains the data. -/
def exOfficio : Norm Claim Handling :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
        gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := "čl. 158 st. 4" }
    scope := fun s => s.administrativeMatter = true ∧ s.claimsStatus = true ∧ s.officialRecord = true ∧ s.missing = true ∧ s.held = false
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o upravnom postupku"
    deontic := .duty fun _ h => h.requiresOfParty = false ∧ h.obtainsItself = true }

def witness : Claim :=
  { cantonalBody := true, administrativeMatter := true, claimsStatus := true, missing := true, officialRecord := true, held := false }

/-- Witness: a member of the family of a fallen defender, a beneficiary on the records of the first-instance body for veterans' rights, files a request with a cantonal
ministry in another matter and claims the exemption of čl. 9 st. 1 g). The decision that recognised the status is lost and no certificate is at hand. Čl. 9 st. 2 has the
ministry take the proof from the party; ZUP čl. 158 st. 4 forbids requiring it and has the ministry obtain the data. Two legal orders; Z does not give way, and ZUP
gives way only to a special federal law. -/
theorem conflict : GenuineConflict proofFromParty exOfficio :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩,
      fun _ ⟨h1, h2⟩ => Bool.noConfusion (h2.1.symm.trans h1)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- Z čl. 9 st. 2 on the reading **not** taken: met however the proof comes into the file. -/
def proofFromAnyone : Norm Claim Handling :=
  { proofFromParty with deontic := .duty fun _ h => h.requiresOfParty = true ∨ h.obtainsItself = true }

/-- On that reading a body that obtains the data itself honours both. -/
theorem apart_if_anyone_may_supply (s : Claim) : ¬ Collide proofFromAnyone exOfficio s :=
  fun ⟨_, _, h⟩ => h ⟨false, true⟩ ⟨Or.inr rfl, rfl, rfl⟩

/-- Control: a status on no official record. -/
theorem apart_without_record (s : Claim) (h : s.officialRecord = false) : ¬ Collide proofFromParty exOfficio s :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.2.2.1)

/-- Control: a party who holds the document and need only show it. -/
theorem apart_if_held (s : Claim) (h : s.held = true) : ¬ Collide proofFromParty exOfficio s :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (hb.1.2.2.2.2.symm.trans h)

end BihLaw.Findings.Bih2315
