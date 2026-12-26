import BihLaw.Defeasible

/-!
# BIH-2121: data on medical devices outside the registers: to be given unless an exception of the law applies (state Zakon o slobodi pristupa informacijama čl. 22 st. 1 tač. b) against the business secret (Pravilnik o medicinskim sredstvima čl. 67 st. 2)

Formalized in MH-1557; after the cross-check (MH-1899) `otherGround` also covers the exceptions other laws prescribe (čl. 6 st. 1),
and the Agency's own reports (čl. 85 st. 2 and 3 of the rulebook) are an exception of the business secret.

Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine (ZOSPI; Službeni glasnik BiH 61/23).
* Čl. 22 st. 1 tač. b: 'Institucija BiH obavezna je omogućiti pristup informacijama: … davanjem informacije korisniku koji je podnio zahtjev'.
* Čl. 6 st. 1: 'Sve informacije institucija BiH smatraju se otvorenim i javnim, osim ako je neobjavljivanje u potpunosti opravdano i zasnovano na zakonom propisanim izuzecima.' So a bylaw alone cannot take
  information out.
* Čl. 19 st. 4 tač. d: 'Pristup informacijama može biti ograničen ako se može razumno očekivati da bi omogućavanjem pristupa informaciji nastala ozbiljna šteta u pogledu … komercijalnih i drugih ekonomskih interesa';
  čl. 26 st. 6 tač. a: the request is then refused.
* Čl. 2, čl. 19 st. 2, 5, 6 and 7, čl. 23 st. 6 and čl. 26 st. 2 and 6: the other cases in which the information is not given.

Pravilnik o medicinskim sredstvima (Službeni glasnik BiH 4/10, 21/22).
* Čl. 67 st. 2: 'Dokumentacija zaprimljena u Agenciji i svi podaci vezani uz medicinska sredstva, osim podataka koji su upisani u registre Agencije, predstavljaju poslovnu tajnu.'
* Čl. 67 st. 3: 'Odredba prethodnog stavka ne odnosi se na razmjenu podataka odnosno upozorenja između drugih država i nadležnih tijela.'

**Witness.** A patient asks the Agency for Medicines and Medical Devices for the certificate of conformity filed with the application for a device. Its content is not in the registers, and no serious harm can be expected
from giving it. The law orders the Agency to give it. The rulebook makes all of the documentation a business secret, whatever it contains and without a test of harm.

**Priority.** The law is of higher rank, so it is the one to apply; a higher rank does not settle the pair.

**Readings.** 'Predstavljaju poslovnu tajnu' is read as a ban on giving the data to an outsider; without that it would say nothing. The medicines law (58/08) gives the rule no basis that would make it an exception
prescribed by law: its official secret of čl. 35 st. 2 covers the documentation of medicines, not of devices, and its čl. 16 st. 3 lets the Expert Council determine official secrets only 'u skladu s propisima o
slobodi pristupa informacijama'.
-/

namespace BihLaw.Findings.Bih2121

open BihLaw

/-- A request to a state institution for access to information. -/
structure Request where
  /-- a written request with the content of ZOSPI čl. 23 for information the institution holds and owns -/
  properRequest : Bool
  /-- another ground on which the information is not given: of ZOSPI (čl. 2, 19 st. 2, 5, 6, 7, čl. 23 st. 6, čl. 26 st. 2 and 6), or an
  exception another law prescribes (čl. 6 st. 1) -/
  otherGround : Bool
  /-- documentation received by the Agency or data on medical devices (čl. 67 st. 2) -/
  deviceData : Bool
  /-- the data are entered in the Agency's registers (čl. 67 st. 2) -/
  inRegisters : Bool
  /-- an exchange of data or warnings between states and competent bodies (čl. 67 st. 3) -/
  officialExchange : Bool
  /-- the Agency reports on devices to professionals or the public (čl. 85 st. 2, 3) -/
  agencyReport : Bool
  deriving DecidableEq, Repr

/-- Conduct: the institution gives the information to the person who asked. -/
abbrev Given := Bool

def zospi (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 61/23", article }

def other (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 4/10, 21/22", article }

/-- Serious harm that can reasonably be expected (ZOSPI čl. 19 st. 4). -/
def seriousHarm : OpenTerm Request :=
  { term := "ako se može razumno očekivati da bi omogućavanjem pristupa informaciji nastala ozbiljna šteta", source := zospi "čl. 19 st. 4",
    decidedBy := "the institution deciding on the request, under review by the appeals council and the court",
    why := "the law gives no measure of serious harm or of a reasonable expectation" }

/-- ZOSPI čl. 22 st. 1 tač. b (quoted above). Condition: a proper request for information the institution holds. Exceptions: serious harm (čl. 19 st. 4), and every other case in which the act does not give the
information. -/
def give : Norm Request Given :=
  { source := zospi "čl. 22 st. 1 tač. b"
    scope := fun r => r.properRequest = true
    exceptions := [
      { source := zospi "čl. 19 st. 4", holds := fun r => seriousHarm.Holds r },
      { source := zospi "čl. 2, 6, 19, 23, 26", holds := fun r => r.otherGround = true }]
    deontic := .duty fun _ c => c = true }

/-- Rulebook čl. 67 st. 2 (quoted above). Condition: a request for documentation or data on medical devices. Exceptions: data entered in the registers (st. 2), exchange between states and bodies (st. 3), the Agency's own
reports to professionals and the public (čl. 85 st. 2, 3). -/
def businessSecret : Norm Request Given :=
  { source := other "čl. 67 st. 2"
    scope := fun r => r.properRequest = true ∧ r.deviceData = true
    exceptions := [
      { source := other "čl. 67 st. 2", holds := fun r => r.inRegisters = true },
      { source := other "čl. 67 st. 3", holds := fun r => r.officialExchange = true },
      { source := other "čl. 85 st. 2 i 3", holds := fun r => r.agencyReport = true }]
    deontic := .duty fun _ c => c = false }

/-- A patient asks for the certificate of conformity filed with the application for a device. -/
def witness : Request := ⟨true, false, true, false, false, false⟩

theorem give_applies (h : ¬ seriousHarm.Holds witness) : give.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  rcases List.mem_cons.1 he with rfl | he
  · exact h
  · rw [List.mem_singleton.1 he]
    exact fun h => Bool.noConfusion h

theorem businessSecret_applies : businessSecret.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  rcases List.mem_cons.1 he with rfl | he
  · exact fun h => Bool.noConfusion h
  rcases List.mem_cons.1 he with rfl | he
  · exact fun h => Bool.noConfusion h
  · rw [List.mem_singleton.1 he]
    exact fun h => Bool.noConfusion h

theorem collide (h : ¬ seriousHarm.Holds witness) : Collide give businessSecret witness :=
  ⟨give_applies h, businessSecret_applies, fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩

/-- **The conflict**: a patient asks for the certificate of conformity of a device, and no serious harm can be expected. The law orders the Agency to give it, and the rulebook makes it a business secret. A law and a bylaw
are never settled by *specialis* or *posterior*. -/
theorem conflict (h : ¬ seriousHarm.Holds witness) : GenuineConflict give businessSecret :=
  ⟨witness, collide h, unsettled_of_rank_ne (by simp [give, businessSecret, zospi, other]) id id⟩

/-- Control: where serious harm can be expected, the law does not order the information to be given. -/
theorem no_collision_with_harm (r : Request) (h : seriousHarm.Holds r) : ¬ Collide give businessSecret r :=
  not_collide_of_defeated_left ⟨_, List.mem_cons_self .., h⟩

end BihLaw.Findings.Bih2121
