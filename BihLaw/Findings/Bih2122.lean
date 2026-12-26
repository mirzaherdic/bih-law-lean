import BihLaw.Defeasible

/-!
# BIH-2122: information on the vigilance of medical devices: to be given unless an exception of the law applies (state Zakon o slobodi pristupa informacijama čl. 22 st. 1 tač. b) against its confidentiality (Pravilnik o praćenju neželjenih pojava vezanih za medicinska sredstva čl. 22 st. 3)

Formalized in MH-1557; after the cross-check (MH-1899) `otherGround` also covers the exceptions other laws prescribe (čl. 6 st. 1).

Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine (ZOSPI; Službeni glasnik BiH 61/23).
* Čl. 22 st. 1 tač. b: 'Institucija BiH obavezna je omogućiti pristup informacijama: … davanjem informacije korisniku koji je podnio zahtjev'.
* Čl. 6 st. 1: 'Sve informacije institucija BiH smatraju se otvorenim i javnim, osim ako je neobjavljivanje u potpunosti opravdano i zasnovano na zakonom propisanim izuzecima.' So a bylaw alone cannot take
  information out.
* Čl. 19 st. 4 tač. d: 'Pristup informacijama može biti ograničen ako se može razumno očekivati da bi omogućavanjem pristupa informaciji nastala ozbiljna šteta u pogledu … komercijalnih i drugih ekonomskih interesa';
  čl. 26 st. 6 tač. a: the request is then refused.
* Čl. 2, čl. 19 st. 2, 5, 6 and 7, čl. 23 st. 6 and čl. 26 st. 2 and 6: the other cases in which the information is not given.

Pravilnik o praćenju neželjenih pojava vezanih za medicinska sredstva (materiovigilansa, vigilansa medicinskih sredstava) (Službeni glasnik BiH 58/12).
* Čl. 22 st. 3: 'Informacije o sistemu vigilanse medicinskih sredstava se smatraju povjerljivim.'
* Čl. 22 st. 4: 'Svaka prijava ili izvješće o neželjenoj pojavi treba biti dostupna na zahtjev drugih evropskih nadležnih tijela i drugih nacionalnih nadležnih tijela.'
* Čl. 22 st. 1 tač. c: the Agency's tasks include 'širenje svake informacije koja može doprinijeti sprječavanju daljnjih neželjenih pojava'; čl. 29 st. 3: 'Ako je potrebno Agencija će uputiti informacije direktno
  prema javnosti.'
* Čl. 22 st. 1 tač. f: the Agency keeps 'evidencije o neželjenim pojavama i sigurnosnim korektivnim radnjama'.

**Witness.** A journalist asks the Agency for Medicines and Medical Devices for the entries on one device in its record of adverse events, without data on patients. No serious harm can be expected, and the Agency has not
found it necessary to inform the public itself. The law orders the Agency to give the information. The rulebook makes it confidential. The entries exist already; a count made for the journalist could be new information,
which ZOSPI čl. 23 st. 6 does not cover.

**Priority.** The law is of higher rank, so it is the one to apply; a higher rank does not settle the pair.

**Readings.** 'Smatraju povjerljivim' is read as a ban on giving the information to an outsider; st. 4, which has to open the reports to other authorities, supports that. 'Informacije o sistemu vigilanse' is read as the
information gathered in the system (čl. 1). If it meant only how the system works, the entries would not fall under it, but a request about that would.
-/

namespace BihLaw.Findings.Bih2122

open BihLaw

/-- A request to a state institution for access to information. -/
structure Request where
  /-- a written request with the content of ZOSPI čl. 23 for information the institution holds and owns -/
  properRequest : Bool
  /-- another ground on which the information is not given: of ZOSPI (čl. 2, 19 st. 2, 5, 6, 7, čl. 23 st. 6, čl. 26 st. 2 and 6), or an
  exception another law prescribes (čl. 6 st. 1) -/
  otherGround : Bool
  /-- information of the vigilance system for medical devices (čl. 22 st. 3) -/
  vigilanceData : Bool
  /-- a report requested by another competent body (čl. 22 st. 4) -/
  competentBody : Bool
  /-- information the Agency spreads to prevent further events (čl. 22 st. 1 tač. c, čl. 29 st. 3) -/
  spreadByAgency : Bool
  deriving DecidableEq, Repr

/-- Conduct: the institution gives the information to the person who asked. -/
abbrev Given := Bool

def zospi (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 61/23", article }

def other (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o praćenju neželjenih pojava vezanih za medicinska sredstva (materiovigilansa, vigilansa medicinskih sredstava)",
    gazette := "Službeni glasnik BiH 58/12", article }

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

/-- Rulebook čl. 22 st. 3 (quoted above). Condition: a request for information of the vigilance system. Exceptions: competent bodies (st. 4), information the Agency spreads itself (st. 1 tač. c, čl. 29 st. 3). -/
def confidential : Norm Request Given :=
  { source := other "čl. 22 st. 3"
    scope := fun r => r.properRequest = true ∧ r.vigilanceData = true
    exceptions := [
      { source := other "čl. 22 st. 4", holds := fun r => r.competentBody = true },
      { source := other "čl. 22 st. 1 tač. c, čl. 29 st. 3", holds := fun r => r.spreadByAgency = true }]
    deontic := .duty fun _ c => c = false }

/-- A journalist asks for the entries on one device in the record of adverse events, without data on patients. -/
def witness : Request := ⟨true, false, true, false, false⟩

theorem give_applies (h : ¬ seriousHarm.Holds witness) : give.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  rcases List.mem_cons.1 he with rfl | he
  · exact h
  · rw [List.mem_singleton.1 he]
    exact fun h => Bool.noConfusion h

theorem confidential_applies : confidential.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  rcases List.mem_cons.1 he with rfl | he
  · exact fun h => Bool.noConfusion h
  · rw [List.mem_singleton.1 he]
    exact fun h => Bool.noConfusion h

theorem collide (h : ¬ seriousHarm.Holds witness) : Collide give confidential witness :=
  ⟨give_applies h, confidential_applies, fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩

/-- **The conflict**: a journalist asks for the entries on one device in the record of adverse events, and no serious harm can be expected. The law orders the Agency to give them, and the rulebook makes them confidential. A
law and a bylaw are never settled by *specialis* or *posterior*. -/
theorem conflict (h : ¬ seriousHarm.Holds witness) : GenuineConflict give confidential :=
  ⟨witness, collide h, unsettled_of_rank_ne (by simp [give, confidential, zospi, other]) id id⟩

/-- Control: where serious harm can be expected, the law does not order the information to be given. -/
theorem no_collision_with_harm (r : Request) (h : seriousHarm.Holds r) : ¬ Collide give confidential r :=
  not_collide_of_defeated_left ⟨_, List.mem_cons_self .., h⟩

end BihLaw.Findings.Bih2122
