import BihLaw.Defeasible

/-!
# BIH-4180: documents the applicant obtains for free legal aid, Zeničko-dobojski kanton

Cantonal law ("L"): Zakon o pružanju besplatne pravne pomoći, Službene novine Zeničko-dobojskog kantona 1/14. Cantonal rulebook ("R"), issued under L čl. 51: Pravilnik o
obrascima, načinu vođenja i sadržaju evidencija o pruženoj besplatnoj pravnoj pomoći, 2/14. Federal laws: Zakon o upravnom postupku ("ZUP", 2/98, 48/99, 61/22); Zakon o
Poreznoj upravi Federacije Bosne i Hercegovine ("PU", 33/02 to 44/22). The shape of BIH-1575, BIH-4017 and BIH-4018.

* L čl. 16 st. 1: 'Zahtjev za pružanje besplatne pravne pomoći, uz priložene dokaze o ispunjavanju uslova propisanih ovim zakonom, podnosi se nadležnom organu na obrascu
  koji propisuje ministar …'. R čl. 3: the forms are an integral part of R.
* R Obrazac 2, 'Prilog: Priloženi dokumenti (označiti sa x)', five rows: certificate of the employment service, certificate on real estate, pension slip, household list and
  'Uvjerenje Porezne uprave | Original ili ovjerene kopija | Nadležna ispostava Porezne uprave FBiH | Dokument pribavlja podnosilac zahtjeva'. The last cell is the same
  in every row.
* R Obrazac 2, below: 'Rok za pregledanje zahtjeva i izdavanje poziva/saopćenja za dopunu dokumentacije: 3 dana.'
* R Obrazac 2, last line: 'Potpisom na obrascu, podnosilac zahtjeva potvrđuje saglasnost da se dokumentacija pribavlja po službenoj dužnosti ukoliko istom raspolaže
  kantonalni organ.'
* ZUP čl. 158 st. 4: 'Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju uvjerenja i druge javne isprave o
  činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene evidencije. Podaci o tim činjenicama pribavljaju se po
  službenoj dužnosti.' Čl. 14 has the same duty to obtain.

**Whether the ZUP binds the Institute.** It has the 'status samostalne upravne organizacije' (L čl. 24) and decides on a right of a citizen, by a ruling (R čl. 14 st. 1 a;
L čl. 18; ZUP čl. 1 st. 1). So the scope of ZUP is met in every situation below. Unlike the laws of other cantons, L has no words on deciding under the ZUP.

**The requirement is on the applicant.** The form does not only name the document: it says who obtains it, and has the Institute call for the missing papers within three days.
Two things remain an inference. The boxes are ticked for what is enclosed, so the list may only name what the file can hold, and the certified statement of means (L čl. 16
st. 2), checked with the data of other bodies (L čl. 17 st. 2), may be enough; on that reading, **not** taken, nothing collides (`apart_if_form_only_lists`). It would leave the
words on who obtains each document without effect. And the form does not say for whom each row is meant: here it is an applicant of poor means (L čl. 15).

**What a cantonal body holds** is obtained ex officio by the form's own last line: an `Exception` (`apart_if_cantonal_body_holds`). The Tax Administration is a federal
body, so its certificate stays with the applicant; the survey office and the household list are municipal.

**The record.** The Tax Administration has to 'vode evidenciju o poreznim obveznicima' (PU čl. 7) and issues certificates on the facts in its official records under ZUP
čl. 169 (the federal rulebook on those certificates, 68/26, 79/26, čl. 1, 4). A record set up by law is an official record, and a certificate from it a public document (ZUP
čl. 169 st. 3, 4). A fact on no such record is outside the federal norm (`apart_without_record`). Whether the pension slip and the household list are public documents on
recorded facts was not examined: the theorem is about the tax certificate.

**Limits.** An applicant who holds the document obtains nothing (`apart_if_held`). ZUP čl. 164 st. 2 has the official ask for separate proof of a fact that has
probably changed since, or obtain it: written as an exception (`apart_if_changed`), which is more than it needs, since for recorded facts čl. 158 st. 4 leaves the
second way (BIH-0005).

**Priority.** A cantonal bylaw and a federal law. ZUP gives way only to a special *federal* law (čl. 2), written as `yields`; neither L nor R has a clause by which it gives way.
-/

namespace BihLaw.Findings.Bih4180

open BihLaw

/-- The documents of Obrazac 2, in its order. -/
inductive Document where
  | employmentService
  | realEstate
  | pensionSlip
  | householdList
  | taxCertificate
  deriving Repr, DecidableEq

/-- A request on Obrazac 2, looked at for one document of its list. -/
structure Request where
  document : Document
  /-- The right is claimed by poor means (L čl. 15), which the document is to show. -/
  poorMeans : Bool
  /-- The document is not with the request. -/
  missing : Bool
  /-- A cantonal body has it (last line of the form). -/
  cantonalBodyHolds : Bool
  /-- It is a public document on a fact in the official record of an administrative body or an institution with public powers. -/
  officialRecord : Bool
  /-- The applicant already holds it. -/
  held : Bool
  /-- The fact has probably changed since it was recorded (ZUP čl. 164 st. 2). -/
  changed : Bool
  deriving Repr

/-- What the Institute does about the missing document. -/
structure Handling where
  requiresOfParty : Bool
  obtainsItself : Bool
  /-- Decides on the statement of means alone. -/
  decidesWithoutIt : Bool
  deriving Repr

def zupSource (art : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := art }

def formSource : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .bylaw,
    act := "Pravilnik o obrascima, načinu vođenja i sadržaju evidencija o pruženoj besplatnoj pravnoj pomoći",
    gazette := "Službene novine Zeničko-dobojskog kantona 2/14", article := "Obrazac 2" }

/-- R Obrazac 2 with L čl. 16 st. 1 (quoted above). Conditions: a request by poor means without a document of the list; not where a cantonal body has it. Compliant: the
Institute requires it of the applicant. -/
def form : Norm Request Handling :=
  { source := formSource
    scope := fun r => r.poorMeans = true ∧ r.missing = true
    exceptions := [{ source := formSource, holds := fun r => r.cantonalBodyHolds = true }]
    deontic := .duty fun _ h => h.requiresOfParty = true }

/-- ZUP čl. 158 st. 4 (quoted above). Conditions: a public document on a fact in an official record is missing and the applicant would have to obtain it ('pribavljaju').
Compliant: the Institute does not require it and obtains the data itself. -/
def exOfficio : Norm Request Handling :=
  { source := zupSource "čl. 158 st. 4"
    scope := fun r => r.officialRecord = true ∧ r.missing = true ∧ r.held = false
    exceptions := [{ source := zupSource "čl. 164 st. 2", holds := fun r => r.changed = true }]
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o upravnom postupku"
    deontic := .duty fun _ h => h.requiresOfParty = false ∧ h.obtainsItself = true }

def witness : Request :=
  { document := .taxCertificate, poorMeans := true, missing := true, cantonalBodyHolds := false, officialRecord := true, held := false, changed := false }

theorem form_applies : form.applies witness := by
  refine ⟨⟨rfl, rfl⟩, fun e he => ?_⟩
  simp only [form, List.mem_singleton] at he
  subst he
  simp [witness]

theorem exOfficio_applies : exOfficio.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, fun e he => ?_⟩
  simp only [exOfficio, List.mem_singleton] at he
  subst he
  simp [witness]

/-- The witness in words: a person of poor means asks for free legal aid on Obrazac 2 without the certificate of the Federation's Tax Administration, which they do not have and no
cantonal body has. The form has the Institute take it from the applicant, who is to obtain it; ZUP čl. 158 st. 4 forbids requiring that and has the Institute obtain the
data. Two legal orders, and no clause makes either give way. -/
theorem conflict : GenuineConflict form exOfficio :=
  ⟨witness, ⟨form_applies, exOfficio_applies, fun _ ⟨h1, h2⟩ => Bool.noConfusion (h2.1.symm.trans h1)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- The form under the reading **not** taken: a list of what the file may hold, which the Institute may complete itself or do without. -/
def formAsList : Norm Request Handling :=
  { form with deontic := .duty fun _ h => h.requiresOfParty = true ∨ h.obtainsItself = true ∨ h.decidesWithoutIt = true }

/-- On that reading an Institute that obtains the data itself honours both, in every case. -/
theorem apart_if_form_only_lists (r : Request) : ¬ Collide formAsList exOfficio r :=
  fun ⟨_, _, h⟩ => h { requiresOfParty := false, obtainsItself := true, decidesWithoutIt := false } ⟨Or.inr (Or.inl rfl), rfl, rfl⟩

/-- Control: a document a cantonal body has is obtained ex officio by the form itself. -/
theorem apart_if_cantonal_body_holds (r : Request) (h : r.cantonalBodyHolds = true) : ¬ Collide form exOfficio r :=
  fun ⟨ha, _, _⟩ => ha.2 _ (List.mem_singleton.2 rfl) h

/-- Control: an applicant who holds the document need only enclose it. -/
theorem apart_if_held (r : Request) (h : r.held = true) : ¬ Collide form exOfficio r :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (hb.1.2.2.symm.trans h)

/-- Control: a fact on no official record. -/
theorem apart_without_record (r : Request) (h : r.officialRecord = false) : ¬ Collide form exOfficio r :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.1)

/-- Control: a fact that has probably changed. -/
theorem apart_if_changed (r : Request) (h : r.changed = true) : ¬ Collide form exOfficio r :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

end BihLaw.Findings.Bih4180
