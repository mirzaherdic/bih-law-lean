import BihLaw.Defeasible

/-!
# BIH-2120: commercial data in the register of concession contracts: to be given unless serious harm can be expected (state Zakon o slobodi pristupa informacijama čl. 22 st. 1 tač. b) against the prior consent of the contracting parties (Pravilnik o registru ugovora o koncesijama čl. 8 st. 5)

Formalized in MH-1557; after the cross-check (MH-1899) `otherGround` also covers the exceptions other laws prescribe (čl. 6 st. 1).

Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine (ZOSPI; Službeni glasnik BiH 61/23).
* Čl. 22 st. 1 tač. b: 'Institucija BiH obavezna je omogućiti pristup informacijama: … davanjem informacije korisniku koji je podnio zahtjev'.
* Čl. 6 st. 1: 'Sve informacije institucija BiH smatraju se otvorenim i javnim, osim ako je neobjavljivanje u potpunosti opravdano i zasnovano na zakonom propisanim izuzecima.' So a bylaw alone cannot take
  information out.
* Čl. 19 st. 4 tač. d: 'Pristup informacijama može biti ograničen ako se može razumno očekivati da bi omogućavanjem pristupa informaciji nastala ozbiljna šteta u pogledu … komercijalnih i drugih ekonomskih interesa';
  čl. 26 st. 6 tač. a: the request is then refused.
* Čl. 2, čl. 19 st. 2, 5, 6 and 7, čl. 23 st. 6 and čl. 26 st. 2 and 6: the other cases in which the information is not given.

Pravilnik o registru ugovora o koncesijama (Službeni glasnik BiH 55/12).
* Čl. 8 st. 5: 'Kada pravna ili fizička osoba zahtijevaju da im se pismeno dostave ostali podaci koji uključuju povjerljive komercijalne interese ugovornih strana, Komisija će prethodno pribaviti pismenu saglasnost
  ugovornih strana iz Ugovora o dodjeli koncesije, a u skladu sa članom 7. Zakona o slobodi pristupa informacijama u Bosni i Hercegovini ("Službeni glasnik BiH", broj 28/00).'
* 'Ostali podaci' are those of čl. 6 that čl. 8 st. 1 does not open to the public, among them the agreed concession fee (čl. 6 tač. d).

**Witness.** A citizen asks the Commission for Concessions for the agreed fee. It touches the concessionaire's confidential commercial interests, but no serious harm can be expected from giving it. The concessionaire
refuses consent. The law orders the Commission to give the information. The rulebook lets it do so only with a consent it cannot obtain.

**Priority.** The law is of higher rank, so it is the one to apply; a higher rank does not settle the pair. The rulebook rests on čl. 19 st. 1 of the concessions law, which it names in its preamble, not on the former
freedom of information law, so čl. 52 st. 4 of ZOSPI (bylaws of the former law stay in force) does not speak of it.

**Readings.** 'Prethodno pribaviti' is read as a condition of giving the data; the rulebook does not say what follows a refusal. The article of the former law it points to (28/00, repealed by ZOSPI čl. 52 st. 2) is not in
the corpus and was not read. If 'u skladu sa' were read as giving way to the freedom of information law in force, the pair would be settled for the law (`settled_if_the_rulebook_yields`).
-/

namespace BihLaw.Findings.Bih2120

open BihLaw

/-- A request to a state institution for access to information. -/
structure Request where
  /-- a written request with the content of ZOSPI čl. 23 for information the institution holds and owns -/
  properRequest : Bool
  /-- another ground on which the information is not given: of ZOSPI (čl. 2, 19 st. 2, 5, 6, 7, čl. 23 st. 6, čl. 26 st. 2 and 6), or an
  exception another law prescribes (čl. 6 st. 1); here a decision of the Commission under čl. 15 st. 5 of the concessions law -/
  otherGround : Bool
  /-- the requester is a legal or natural person, not a public body (čl. 8 st. 4, 5) -/
  privateRequester : Bool
  /-- data of the register outside čl. 8 st. 1 that include confidential commercial interests of the contracting parties (čl. 8 st. 5) -/
  commercialData : Bool
  /-- the contracting parties have consented in writing (čl. 8 st. 5) -/
  consented : Bool
  deriving DecidableEq, Repr

/-- Conduct: the institution gives the information to the person who asked. -/
abbrev Given := Bool

def zospi (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 61/23", article }

def other (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o registru ugovora o koncesijama",
    gazette := "Službeni glasnik BiH 55/12", article }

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

/-- Rulebook čl. 8 st. 5 (quoted above). Conditions: a legal or natural person asks; other data of the register; confidential commercial interests. The data are given only after written consent. -/
def consentFirst : Norm Request Given :=
  { source := other "čl. 8 st. 5"
    scope := fun r => r.properRequest = true ∧ r.privateRequester = true ∧ r.commercialData = true
    deontic := .duty fun r c => c = true → r.consented = true }

/-- A citizen asks for the agreed concession fee; the concessionaire refuses consent. -/
def witness : Request := ⟨true, false, true, true, false⟩

theorem give_applies (h : ¬ seriousHarm.Holds witness) : give.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  rcases List.mem_cons.1 he with rfl | he
  · exact h
  · rw [List.mem_singleton.1 he]
    exact fun h => Bool.noConfusion h

theorem collide (h : ¬ seriousHarm.Holds witness) : Collide give consentFirst witness :=
  ⟨give_applies h, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, fun _ hc => Bool.noConfusion (hc.2 hc.1)⟩

/-- **The conflict**: a citizen asks for the agreed concession fee, no serious harm can be expected, and the concessionaire refuses consent. The law orders the Commission to give the information and the rulebook
forbids it without the consent. A law and a bylaw are never settled by *specialis* or *posterior*. -/
theorem conflict (h : ¬ seriousHarm.Holds witness) : GenuineConflict give consentFirst :=
  ⟨witness, collide h, unsettled_of_rank_ne (by simp [give, consentFirst, zospi, other]) id id⟩

/-! ## Controls and the other reading -/

/-- With the consent, giving the data honours both. -/
theorem no_collision_with_consent (r : Request) (h : r.consented = true) : ¬ Collide give consentFirst r :=
  fun hc => hc.2.2 true ⟨rfl, fun _ => h⟩

/-- Where serious harm can be expected, the law does not order the data to be given. -/
theorem no_collision_with_harm (r : Request) (h : seriousHarm.Holds r) : ¬ Collide give consentFirst r :=
  not_collide_of_defeated_left ⟨_, List.mem_cons_self .., h⟩

/-- The rulebook's 'u skladu sa' read as giving way to the freedom of information law in force (**not** the reading taken). -/
def consentYielding : Norm Request Given :=
  { consentFirst with yields := fun src => src.act = (zospi "").act }

theorem settled_if_the_rulebook_yields : Settled give consentYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (by simp [SameRank, give, consentYielding, consentFirst, zospi, other])
  | posterior => exact absurd hp.2.1 (by simp [SameRank, give, consentYielding, consentFirst, zospi, other])
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by simp [Rank.Above, Rank.level, give, consentYielding, consentFirst, zospi, other])
    · cases h
    · exact h
  | express => exact hp.elim id And.left

end BihLaw.Findings.Bih2120
