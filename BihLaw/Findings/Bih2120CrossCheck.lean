import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2120, cross-check (MH-1899)

Second formalization, written without reading `BihLaw.Findings.Bih2120` or the finding's explanation
(`docs/method/cross-check.md`).

Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine (61/23):

* čl. 22 st. 1 tač. b: "Institucija BiH obavezna je omogućiti pristup informacijama: … davanjem informacije
  korisniku koji je podnio zahtjev na jedan od sljedećih načina: …"; st. 2: the applicant "može u zahtjevu …
  naznačiti prikladan način prijema informacije".
* čl. 6 st. 1: "Sve informacije institucija BiH smatraju se otvorenim i javnim, osim ako je neobjavljivanje u
  potpunosti opravdano i zasnovano na zakonom propisanim izuzecima."
* čl. 19 st. 4: "Pristup informacijama može biti ograničen ako se može razumno očekivati da bi omogućavanjem
  pristupa informaciji nastala ozbiljna šteta u pogledu sljedećih interesa: …"
* čl. 5 tač. a, b, c, i: korisnik (any person), institucija BiH, informacija ("svaki sadržaj u posjedu institucija
  BiH … nezavisno od vremena nastanka ili kategorizacije"), vlasnik informacije.
* čl. 23 st. 1 to 4, 6: the owner of the information decides on a written request with the listed data; opinions,
  analyses and new information are not covered.
* Taken out of the duty, each an `Exception` below: čl. 2 st. 1 and 2, čl. 19 st. 2, 4, 5, 6 and 7, čl. 26 st. 2
  tač. a and b, čl. 26 st. 6 tač. d, and an exception another law prescribes (čl. 6 st. 1).

Pravilnik o registru ugovora o koncesijama (55/12), čl. 8:

* st. 1 lists the data open to the public (st. 2: also on the website); st. 4 gives the other data of čl. 6 to
  ministries and bodies of BiH, the entities and the cantons.
* st. 5: "Kada pravna ili fizička osoba zahtijevaju da im se pismeno dostave ostali podaci koji uključuju povjerljive
  komercijalne interese ugovornih strana, Komisija će prethodno pribaviti pismenu saglasnost ugovornih strana iz Ugovora
  o dodjeli koncesije, a u skladu sa članom 7. Zakona o slobodi pristupa informacijama u Bosni i Hercegovini
  ("Službeni glasnik BiH", broj 28/00)."

Readings:

* "prethodno pribaviti pismenu saglasnost" makes the consent a condition: without it the data are not delivered. If it
  were only a duty to ask, nothing would collide (`no_collision_if_only_asking`).
* A confidential commercial interest is not yet a serious harm: čl. 19 st. 4 tač. d needs the second for the case at hand,
  and it does not make the parties' will decisive. The two sets therefore overlap; that no serious harm is to be
  expected is the hypothesis of `conflict`.
* The reference to čl. 7 of the law 28/00 is no clause giving way to the law of 2023: it names an act that ceased to be
  in force (61/23 čl. 52 st. 2), and 'u skladu sa' describes how the consent is obtained. The rulebook itself was issued
  under čl. 19 st. 1 of the Zakon o koncesijama BiH and no provision repeals it.
* Zakon o koncesijama BiH čl. 15 st. 5 lets the Commission forbid or limit the release of information 'ukoliko to zahtijeva
  karakter toga dokumenta ili je to u cilju zaštite javnih interesa'. That is an exception a law prescribes
  (`otherStatutoryException`); it needs a decision of the Commission on those grounds, which the parties' refusal is not.
-/

namespace BihLaw.Findings.Bih2120CrossCheck

open BihLaw

/-- A written request for information held by an institution of BiH.

* `ownerInstitution`: the body asked is an 'institucija BiH' and 'vlasnik informacije' (čl. 5 tač. b, i; čl. 23 st. 1).
* `properRequest`: a written request with the data of čl. 23 st. 3, for recorded content (čl. 5 tač. c), not for an
  opinion, an analysis or new information (čl. 23 st. 6).
* `partyAccessBySpecialRule`: the applicant is a party to proceedings whose files a special regulation opens to them (čl. 2 st. 1).
* `classified`: secrecy under the regulations on secret data (čl. 2 st. 2: 'propisima kojima se uređuje oblast tajnih podataka').
* `personalData`: privacy or personal data limit access (čl. 19 st. 2).
* `interest`: the information concerns an interest listed in čl. 19 st. 4.
* `pendingJustice`: court, criminal or disciplinary proceedings (čl. 19 st. 5).
* `inDrafting`: information still being drawn up (čl. 19 st. 6).
* `taxSecretOrIP`: a tax secret, or intellectual property in a case of re-use (čl. 19 st. 7).
* `alreadyAvailable`: given to the applicant in the last 90 days, or published (čl. 26 st. 2 tač. a, b).
* `abusive`: abuse of the right (čl. 26 st. 6 tač. d).
* `otherStatutoryException`: another law excludes access; here the Commission limited it under Zakon o koncesijama BiH čl. 15 st. 5.
* `privateApplicant`: a legal or natural person, not a body of Pravilnik čl. 8 st. 4.
* `inRegister`: data of čl. 6 entered in the register; `openToPublic`: they are among those of čl. 8 st. 1.
* `confidentialCommercial`: the data 'uključuju povjerljive komercijalne interese ugovornih strana'.
* `asksInWriting`: the applicant asks for written delivery.
* `partiesConsent`: the contracting parties gave their written consent. -/
structure Request where
  ownerInstitution : Bool
  properRequest : Bool
  partyAccessBySpecialRule : Bool
  classified : Bool
  personalData : Bool
  interest : Bool
  pendingJustice : Bool
  inDrafting : Bool
  taxSecretOrIP : Bool
  alreadyAvailable : Bool
  abusive : Bool
  otherStatutoryException : Bool
  privateApplicant : Bool
  inRegister : Bool
  openToPublic : Bool
  confidentialCommercial : Bool
  asksInWriting : Bool
  partiesConsent : Bool
  deriving Repr, DecidableEq

/-- How the Commission answers: whether it asks the parties for consent, and whether and how it gives the data. -/
inductive Delivery where
  | none
  | written
  | otherWay
  deriving Repr, DecidableEq

structure Answer where
  asksParties : Bool
  delivery : Delivery
  deriving Repr, DecidableEq

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 61/23",
    article }

/-- The forecast of čl. 19 st. 4. -/
def seriousHarm : OpenTerm Request :=
  { term := "ako se može razumno očekivati da bi omogućavanjem pristupa informaciji nastala ozbiljna šteta",
    source := lawSrc "čl. 19 st. 4",
    decidedBy := "the institution deciding on the request, on appeal the Žalbeno vijeće (čl. 26 st. 6 tač. a, čl. 28), then the court (čl. 29)",
    why := "a forecast of harm and a judgment on its weight ('razumno očekivati', 'ozbiljna'); the law gives no criteria" }

/-- The cases the law itself, or another law, takes out of the duty to give the information. For čl. 19 st. 4 the
information must concern a listed interest **and** serious harm to it must reasonably be expected. -/
def lawExceptions : List (Exception Request) :=
  [ { source := lawSrc "čl. 2 st. 1", holds := fun s => s.partyAccessBySpecialRule = true },
    { source := lawSrc "čl. 2 st. 2", holds := fun s => s.classified = true },
    { source := lawSrc "čl. 19 st. 2", holds := fun s => s.personalData = true },
    { source := lawSrc "čl. 19 st. 4", holds := fun s => s.interest = true ∧ seriousHarm.Holds s },
    { source := lawSrc "čl. 19 st. 5", holds := fun s => s.pendingJustice = true },
    { source := lawSrc "čl. 19 st. 6", holds := fun s => s.inDrafting = true },
    { source := lawSrc "čl. 19 st. 7", holds := fun s => s.taxSecretOrIP = true },
    { source := lawSrc "čl. 26 st. 2 tač. a i b", holds := fun s => s.alreadyAvailable = true },
    { source := lawSrc "čl. 26 st. 6 tač. d", holds := fun s => s.abusive = true },
    { source := lawSrc "čl. 6 st. 1", holds := fun s => s.otherStatutoryException = true } ]

/-- čl. 22 st. 1 tač. b with st. 2: the information is given, in writing where the applicant asks for that. -/
def give : Norm Request Answer :=
  { source := lawSrc "čl. 22 st. 1 tač. b",
    scope := fun s => s.ownerInstitution = true ∧ s.properRequest = true,
    exceptions := lawExceptions,
    deontic := .duty fun s a => a.delivery ≠ .none ∧ (s.asksInWriting = true → a.delivery = .written) }

def bylawSrc : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o registru ugovora o koncesijama",
    gazette := "Službeni glasnik BiH 55/12", article := "čl. 8 st. 5" }

def ConsentScope (s : Request) : Prop :=
  s.privateApplicant = true ∧ s.inRegister = true ∧ s.openToPublic = false ∧ s.confidentialCommercial = true ∧
    s.asksInWriting = true

/-- Pravilnik čl. 8 st. 5: written delivery only with the parties' prior written consent. -/
def consent : Norm Request Answer :=
  { source := bylawSrc, scope := ConsentScope,
    deontic := .duty fun s a => a.delivery = .written → s.partiesConsent = true }

/-- The witness: a company asks the Commission in writing for the agreed concession fee of a contract (čl. 6 tač. d), to
be delivered in writing. The fee concerns the parties' confidential commercial interests, the parties refuse consent, and
none of the law's other exceptions is present. -/
def witness : Request :=
  {
    ownerInstitution := true, properRequest := true, partyAccessBySpecialRule := false, classified := false,
    personalData := false, interest := true, pendingJustice := false, inDrafting := false, taxSecretOrIP := false,
    alreadyAvailable := false, abusive := false, otherStatutoryException := false,
    privateApplicant := true, inRegister := true, openToPublic := false, confidentialCommercial := true,
    asksInWriting := true, partiesConsent := false }

theorem give_applies (h : ¬ seriousHarm.Holds witness) : give.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [give, lawExceptions, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  case inr.inr.inr.inl => exact fun hx => h hx.2
  all_goals (intro hx; cases hx)

theorem unsettled : ¬ Settled give consent ∧ ¬ Settled consent give :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- If no serious harm is to be expected in the witness, the law orders the Commission to deliver the fee in writing and
the rulebook forbids it because the parties refused. A bylaw against a law: no reconciling rule applies. -/
theorem conflict (h : ¬ seriousHarm.Holds witness) : GenuineConflict give consent :=
  ⟨witness,
    ⟨give_applies h, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩,
      fun _ hc => absurd (hc.2 (hc.1.2 rfl)) (by decide)⟩,
    unsettled⟩

/-- Control: where serious harm to a listed interest is to be expected, the law does not order delivery. -/
theorem no_collision_if_harm (s : Request) (hi : s.interest = true) (h : seriousHarm.Holds s) : ¬ Collide give consent s :=
  not_collide_of_defeated_left ⟨⟨lawSrc "čl. 19 st. 4", fun s => s.interest = true ∧ seriousHarm.Holds s⟩,
    by simp [give, lawExceptions], hi, h⟩

/-- Control: with the parties' consent both are honoured. -/
theorem no_collision_if_consent (s : Request) (hc : s.partiesConsent = true) : ¬ Collide give consent s :=
  fun h => h.2.2 ⟨true, .written⟩ ⟨⟨by decide, fun _ => rfl⟩, fun _ => hc⟩

/-- The reading not taken: st. 5 as a duty only to ask the parties. -/
def onlyAsk : Norm Request Answer :=
  { source := bylawSrc, scope := ConsentScope, deontic := .duty fun _ a => a.asksParties = true }

theorem no_collision_if_only_asking (s : Request) : ¬ Collide give onlyAsk s :=
  fun h => h.2.2 ⟨true, .written⟩ ⟨⟨by decide, fun _ => rfl⟩, rfl⟩

end BihLaw.Findings.Bih2120CrossCheck
