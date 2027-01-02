import BihLaw.Defeasible

/-!
# BIH-4018: the employment service's certificate with an application for free legal aid, Kanton 10

Cantonal law ("L"): Zakon o pružanju besplatne pravne pomoći, Narodne novine Hercegbosanske županije 9/16. Cantonal rulebook ("R"), issued under L čl. 17 st. 1, 57: Pravilnik o obrascima, načinu vođenja i sadržaju evidencija o pruženoj besplatnoj pravnoj pomoći, Narodne novine Hercegbosanske županije 4/17.
Federal laws: Zakon o upravnom postupku ("ZUP", 2/98, 48/99, 61/22); Zakon o posredovanju u zapošljavanju i socijalnoj sigurnosti nezaposlenih osoba
("EL", 41/01, 22/05, 9/08). Formalized in MH-3536 in the shape of BIH-1191 and BIH-1575.

* L čl. 17 st. 1: 'Zahtjev za pružanje besplatne pravne pomoći, uz priložene dokaze o ispunjavanju uvjeta propisanih ovim zakonom, podnosi se
  nadležnom tijelu na obrascu koji propisuje ministar pravosuđa.'
* R čl. 3: the application on the ground of poor means is filed on Obrazac 2, an integral part of R. Obrazac 2: 'U prilogu ovog zahtjeva dostavljam slijedeće ispave, kao dokaz mog imovinskog stanja …', item 5:
  'Uvjerenje Službe za zapošljavanje da sam nezaposleno lice, izdato od ___'.
* ZUP čl. 158 st. 4: 'Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju uvjerenja i druge javne isprave o
  činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene evidencije. Podaci o tim činjenicama pribavljaju se po
  službenoj dužnosti.' (čl. 14 has the same duty to obtain.)

**Whether the ZUP binds the institute.** It decides on the application by a ruling under the ZUP (L čl. 19 st. 1). ZUP čl. 1 st. 1 covers cantonal bodies when
they decide on rights in administrative matters.

**The requirement is on the applicant.** L has the application filed with the proofs enclosed; the form is the applicant's own letter, and its item 5 names
the certificate among the papers the applicant sends. No clause has the institute obtain it. L čl. 18 st. 2 lets it ask other bodies
for data only to check the statement on property. A sign against: R čl. 6 speaks of papers 'upućenih Zavodu od strane državnih organa i institucija … kojima
se utvrđuju činjenice na osnovu kojih stranka traži ostvarivanje prava', so papers on those facts may also come straight from other bodies.
On the reading **not** taken, that the form lists what the file may hold, an institute that obtains the data itself honours both
(`apart_if_anyone_may_supply`). The words do not exclude that reading, so the result rests on an inference.

**The record.** The employment services keep records of the unemployed (EL čl. 14 st. 1), give cantonal bodies the data on request (čl. 16) and decide on
rights by a ruling under the ZUP (čl. 35), so they are institutions with public powers (ZUP čl. 1 st. 3). A record laid down by a law is an official one,
and a certificate from it has the force of a public document (ZUP čl. 169 st. 3, 4). The canton's own employment law (1/13) has
the same records (čl. 13) and the same duty to give the data (čl. 14). A person who is out of work but not registered
is in no record: outside the federal norm (`apart_without_record`).

**Limits.** An applicant who holds the certificate obtains nothing (`apart_if_held`). ZUP čl. 164 st. 2 lets the official ask for separate proof of a fact
already established or certified that has probably changed since: an exception (`apart_if_changed`).

**Priority.** A cantonal bylaw and a federal law. ZUP gives way only to a special *federal* law (čl. 2), written as `yields`; cantonal rules of procedure
must conform to it (čl. 1 st. 2). L čl. 19 st. 1 has the decision made under the ZUP: taken as a reminder that the ZUP applies, not as a clause by which the form
gives way. If it were one, the ZUP would prevail and the pair be settled (`settled_if_reference_yields`).
-/

namespace BihLaw.Findings.Bih4018

open BihLaw

/-- An application for free legal aid on the ground of poor means (Obrazac 2), looked at for item 5. -/
structure Application where
  /-- The applicant says they are out of work. -/
  unemployed : Bool
  /-- The applicant is in the employment service's record of the unemployed. -/
  onRecord : Bool
  /-- The certificate is not with the application. -/
  missing : Bool
  /-- The applicant already holds the certificate. -/
  held : Bool
  /-- The fact was established or certified before and has probably changed since (ZUP čl. 164 st. 2). -/
  changed : Bool
  deriving Repr

/-- What the institute does about the missing certificate. -/
structure Handling where
  requiresOfApplicant : Bool
  /-- Obtains the data from the employment service. -/
  obtainsItself : Bool
  deriving Repr

def zupSource (art : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := art }

/-- R Obrazac 2, item 5, with L čl. 17 st. 1 (quoted above). Conditions: an application for poor means by a person out of work, without the certificate.
Compliant: the institute requires it of the applicant. -/
def enclosure : Norm Application Handling :=
  { source :=
      { jurisdiction := .canton "10", rank := .bylaw,
        act := "Pravilnik o obrascima, načinu vođenja i sadržaju evidencija o pruženoj besplatnoj pravnoj pomoći",
        gazette := "Narodne novine Hercegbosanske županije 4/17", article := "Obrazac 2" }
    enacted := 20170330
    scope := fun q => q.unemployed = true ∧ q.missing = true
    deontic := .duty fun _ h => h.requiresOfApplicant = true }

/-- ZUP čl. 158 st. 4 (quoted above). Conditions: the fact is in an official record, the certificate is missing and the party would have to obtain it
('pribavljaju'). Compliant: the institute does not require it and obtains the data itself. -/
def exOfficio : Norm Application Handling :=
  { source := zupSource "čl. 158 st. 4"
    scope := fun q => q.onRecord = true ∧ q.missing = true ∧ q.held = false
    exceptions := [{ source := zupSource "čl. 164 st. 2", holds := fun q => q.changed = true }]
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o upravnom postupku"
    deontic := .duty fun _ h => h.requiresOfApplicant = false ∧ h.obtainsItself = true }

def witness : Application :=
  { unemployed := true, onRecord := true, missing := true, held := false, changed := false }

theorem exOfficio_applies : exOfficio.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, fun e he => ?_⟩
  simp only [exOfficio, List.mem_singleton] at he
  subst he
  simp [witness]

theorem collide_witness : Collide enclosure exOfficio witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, exOfficio_applies, fun _ ⟨h1, h2⟩ => Bool.noConfusion (h2.1.symm.trans h1)⟩

/-- The witness in words: a person of poor means, registered as unemployed, applies for free legal aid on Obrazac 2, encloses no certificate of the
employment service and has none. The form has the institute take it from the applicant; ZUP čl. 158 st. 4 forbids it to require the certificate and has it
obtain the data. Two legal orders, and no clause makes either give way. -/
theorem conflict : GenuineConflict enclosure exOfficio :=
  ⟨witness, collide_witness,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- The form under the reading **not** taken: met however the certificate, or its data, comes into the file. -/
def enclosureByAnyone : Norm Application Handling :=
  { enclosure with deontic := .duty fun _ h => h.requiresOfApplicant = true ∨ h.obtainsItself = true }

theorem apart_if_anyone_may_supply (q : Application) : ¬ Collide enclosureByAnyone exOfficio q :=
  fun ⟨_, _, h⟩ => h { requiresOfApplicant := false, obtainsItself := true } ⟨Or.inr rfl, rfl, rfl⟩

theorem apart_if_held (q : Application) (h : q.held = true) : ¬ Collide enclosure exOfficio q :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (hb.1.2.2.symm.trans h)

theorem apart_without_record (q : Application) (h : q.onRecord = false) : ¬ Collide enclosure exOfficio q :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.1)

theorem apart_if_changed (q : Application) (h : q.changed = true) : ¬ Collide enclosure exOfficio q :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

/-- The form if L čl. 19 st. 1 made it give way to the ZUP: the reading **not** taken. -/
def enclosureYielding : Norm Application Handling :=
  { enclosure with yields := fun src => src.jurisdiction = .fbih ∧ src.act = "Zakon o upravnom postupku" }

/-- Control: then the ZUP prevails by an express clause. -/
theorem settled_if_reference_yields : Settled exOfficio enclosureYielding := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | superior =>
    rcases hp with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    cases hp with
    | inl h => exact Jurisdiction.noConfusion h.1
    | inr h => exact h.1

end BihLaw.Findings.Bih4018
