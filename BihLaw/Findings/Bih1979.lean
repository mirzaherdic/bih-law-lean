import BihLaw.Defeasible

/-!
# BIH-1979: application for the registrars' exam without the certificate from the register of births: the candidate must enclose it (FBiH Pravilnik o postupku polaganja i sadržaju posebnog stručnog ispita za matičara čl. 6 st. 3 tač. 3) vs it may not be asked of a party and the body obtains the data (FBiH Zakon o upravnom postupku čl. 158 st. 4, Zakon o matičnim knjigama čl. 6 st. 3)

Formalized in MH-1422, on the shape of BIH-1837 and BIH-1941 (registers law) and BIH-1749 (procedure law).

* Rulebook (Službene novine Federacije BiH 83/14, 101/14, 32/17) čl. 6 st. 3: 'Kandidat je dužan uz zahtjev iz stava 1. ovog člana priložiti
  sljedeće akte: … 3) uvjerenje iz matične knjige rođenih koje sadrži lično ime (ime oca ili majke), datum i mjesto rođenja kandidata.' St. 4:
  the Federal Minister admits or refuses the candidate by a decision ('rješenje').
* Procedure law (ZUP; 2/98, 48/99, 61/22) čl. 158 st. 4: 'Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da
  pribavljaju uvjerenja i druge javne isprave o činjenicama o kojima organi uprave i institucije … vode službene evidencije. Podaci o tim
  činjenicama pribavljaju se po službenoj dužnosti.'
* Registers law (ZMK; 37/12, 80/14) čl. 6 st. 3: bodies that decide on a citizen's request about rights and duties, for which data from the
  registers are needed, 'dužni su dokaz o tim činjenicama i podacima pribaviti po službenoj dužnosti'. Čl. 2 st. 1: the registers are
  'osnovne službene evidencije o ličnim stanjima građana'; čl. 3 st. 1: certificates from them are public documents.

**Two laws.** The theorem `conflict` is against the ZUP, which forbids the demand in words. Against the ZMK (`conflict_registers_law`) the clash
needs the reading of BIH-1837, that obtaining the proof ex officio takes its burden off the citizen (`apart_if_both_may_be_done` on the other).

**Reading of the rulebook.** 'Kandidat je dužan … priložiti' puts the certificate on the candidate. The secretary of the commission
'kompletira potrebnu dokumentaciju' (čl. 7 st. 2); read as obtaining what the candidate left out, that would reconcile the texts
(`apart_if_secretary_obtains`). Not taken: čl. 7 lists the secretary's tasks and does not lift the duty of čl. 6 st. 3.

**Priority.** The ranks differ, so nothing settles the pair. ZUP čl. 2 admits departures only by a special federal law; ZMK čl. 10 st. 4, on which
the rulebook rests, lets the minister prescribe the procedure of the exam and says nothing against ZMK čl. 6 or the ZUP.
-/

namespace BihLaw.Findings.Bih1979

open BihLaw

/-- A citizen's request on which an administrative body decides, with no certificate of the citizen's birth data in the file. -/
structure Request where
  /-- the request to be admitted to the registrars' exam (rulebook čl. 6 st. 1) -/
  registrarsExam : Bool
  /-- in another matter: data from the register of births are needed -/
  otherNeedsBirthData : Bool
  /-- the birth is entered in a register kept by a municipality or city in the Federation -/
  federationRegister : Bool
  /-- the citizen already has the certificate and need not obtain it -/
  holdsCertificate : Bool
  deriving Repr

/-- The body needs the birth data: for the exam the rulebook itself asks for them (čl. 6 st. 3 tač. 3; for the records of čl. 21). -/
def Request.needsBirthData (r : Request) : Prop := r.registrarsExam = true ∨ r.otherNeedsBirthData = true

/-- What the body does about the missing certificate. -/
structure Handling where
  /-- requires the citizen to obtain and enclose it -/
  requiresOfCitizen : Bool
  /-- obtains the data itself from the body that keeps the register -/
  obtainsItself : Bool
  deriving Repr

/-- Rulebook čl. 6 st. 3 tač. 3 (quoted above). Condition encoded: a request for the registrars' exam. Compliant: the certificate is required of
the candidate. -/
def enclosure : Norm Request Handling :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o postupku polaganja i sadržaju posebnog stručnog ispita za matičara",
        gazette := "Službene novine Federacije BiH 83/14, 101/14, 32/17", article := "čl. 6 st. 3" }
    enacted := 20141018
    scope := fun r => r.registrarsExam = true
    deontic := .duty fun _ h => h.requiresOfCitizen = true }

/-- ZUP čl. 158 st. 4 (quoted above). Conditions encoded: a body decides in the administrative procedure (every situation); it needs the facts;
an administrative body of the Federation keeps the official record of them; the party would have to obtain the document. Compliant: it is not
asked of the party, and the body obtains the data. -/
def noDemand : Norm Request Handling :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
        gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := "čl. 158 st. 4" }
    scope := fun r => r.needsBirthData ∧ r.federationRegister = true ∧ r.holdsCertificate = false
    deontic := .duty fun _ h => h.requiresOfCitizen = false ∧ h.obtainsItself = true }

/-- ZMK čl. 6 st. 3 (quoted above). Conditions encoded: a body decides on a citizen's request (every situation); data from the registers are
needed; a municipality or city in the Federation keeps the register. Compliant: the body obtains the proof and does not put it on the citizen. -/
def exOfficio : Norm Request Handling :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama",
        gazette := "Službene novine Federacije BiH 37/12, 80/14", article := "čl. 6 st. 3" }
    enacted := 20120511
    scope := fun r => r.needsBirthData ∧ r.federationRegister = true
    deontic := .duty fun _ h => h.obtainsItself = true ∧ h.requiresOfCitizen = false }

/-- A candidate born in Zenica applies to the Federal Ministry of the Interior without the certificate, and has none. -/
def witness : Request :=
  { registrarsExam := true, otherNeedsBirthData := false, federationRegister := true, holdsCertificate := false }

/-- The witness in words: a candidate whose birth is entered in Zenica asks the Federal Ministry to be admitted to the exam and encloses no
certificate. The rulebook makes the candidate enclose it; the procedure law forbids asking the candidate for it and makes the Ministry get the data
from Zenica. A bylaw against a law is not settled by any reconciling rule. -/
theorem conflict : GenuineConflict enclosure noDemand :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl⟩,
      fun _ h => Bool.noConfusion (h.2.1.symm.trans h.1)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same case against the registers law, on the reading of BIH-1837. -/
theorem conflict_registers_law : GenuineConflict enclosure exOfficio :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩,
      fun _ h => Bool.noConfusion (h.2.2.symm.trans h.1)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- ZMK čl. 6 st. 3 under a reading **not** taken: the body obtains the proof, whatever it asks of the citizen besides. The ZUP has no such
reading. -/
def exOfficioBeside : Norm Request Handling :=
  { exOfficio with deontic := .duty fun _ h => h.obtainsItself = true }

theorem apart_if_both_may_be_done (r : Request) : ¬ Collide enclosure exOfficioBeside r :=
  fun ⟨_, _, h⟩ => h { requiresOfCitizen := true, obtainsItself := true } ⟨rfl, rfl⟩

/-- Rulebook čl. 6 st. 3 under a reading **not** taken: with čl. 7 st. 2, it is met also when the secretary obtains the certificate. -/
def enclosureOrObtained : Norm Request Handling :=
  { enclosure with deontic := .duty fun _ h => h.requiresOfCitizen = true ∨ h.obtainsItself = true }

theorem apart_if_secretary_obtains (r : Request) : ¬ Collide enclosureOrObtained noDemand r :=
  fun ⟨_, _, h⟩ => h { requiresOfCitizen := false, obtainsItself := true } ⟨Or.inr rfl, rfl, rfl⟩

/-- Control: for a birth entered in no register of the Federation neither law says anything, and the candidate encloses the certificate. -/
theorem apart_without_register (r : Request) (h : r.federationRegister = false) :
    ¬ Collide enclosure noDemand r ∧ ¬ Collide enclosure exOfficio r :=
  ⟨fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.2.1), fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.2)⟩

end BihLaw.Findings.Bih1979
