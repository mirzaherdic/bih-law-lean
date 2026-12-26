import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2121, cross-check (MH-1899)

Second formalization, written without reading `BihLaw.Findings.Bih2121` or the finding's explanation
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

Pravilnik o medicinskim sredstvima (4/10, 21/22), čl. 67:

* st. 2: "Dokumentacija zaprimljena u Agenciji i svi podaci vezani uz medicinska sredstva, osim podataka koji su upisani u
  registre Agencije, predstavljaju poslovnu tajnu."
* st. 3: "Odredba prethodnog stavka ne odnosi se na razmjenu podataka odnosno upozorenja između drugih država i nadležnih
  tijela."; čl. 85 st. 2 and 3: the Agency reports on registered devices to professionals, and to the public where the
  protection of health requires it.

Readings:

* 'predstavljaju poslovnu tajnu' forbids giving the data to an outsider: a business secret that anyone may have on request
  would be none. The rulebook does not write the ban out; this follows from the word.
* 'svi podaci': no harm, interest or decision in the single case is asked. The article stands among the rules on the
  application for registration, so the witness is taken from such an application; the wider reading only adds cases.
* A 'poslovna tajna' is not a secret 'u skladu s posebnim propisima kojima se uređuje oblast tajnih podataka' (čl. 2 st. 2):
  the state Zakon o zaštiti tajnih podataka covers marked data on public security, defence, foreign affairs and intelligence (čl. 1, 4 tač. a).
* The exceptions are to be prescribed by a law (čl. 6 st. 1); a rulebook of a minister is none. Zakon o lijekovima i medicinskim
  sredstvima čl. 16 st. 3 lets the Expert Council adopt instructions by which prescribed data 'smatrati službenom tajnom u skladu
  s propisima o slobodi pristupa informacijama': another act, of another body, and within the access law. Čl. 35 st. 2
  (documentation an official secret) is on medicines, and čl. 121 and 122 do not extend it to devices. Čl. 13 st. 2 (the
  officials' statement on secrecy) binds officials and does not say which data are secret.
-/

namespace BihLaw.Findings.Bih2121CrossCheck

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
* `otherStatutoryException`: another law excludes access; here also data declared an official secret under Zakon o lijekovima i medicinskim sredstvima čl. 16 st. 3.
* `deviceData`: documentation received by the Agency or data 'vezani uz medicinska sredstva'.
* `inAgencyRegister`: entered in a register of the Agency.
* `exchangeWithAuthorities`: exchange with other states and competent bodies (Pravilnik čl. 67 st. 3).
* `publicHealthReport`: reporting under Pravilnik čl. 85 st. 2 or 3. -/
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
  deviceData : Bool
  inAgencyRegister : Bool
  exchangeWithAuthorities : Bool
  publicHealthReport : Bool
  deriving Repr, DecidableEq

/-- Whether the Agency gives the information to the applicant. -/
inductive Answer where
  | gives
  | refuses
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

/-- čl. 22 st. 1 tač. b: the information is given to the applicant. -/
def give : Norm Request Answer :=
  { source := lawSrc "čl. 22 st. 1 tač. b",
    scope := fun s => s.ownerInstitution = true ∧ s.properRequest = true,
    exceptions := lawExceptions,
    deontic := .duty fun _ a => a = .gives }

def bylawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 4/10, 21/22", article }

/-- Pravilnik čl. 67 st. 2: documentation received and all data on medical devices outside the registers are a business
secret, so they are not given to the applicant. -/
def keep : Norm Request Answer :=
  { source := bylawSrc "čl. 67 st. 2",
    scope := fun s => s.deviceData = true ∧ s.inAgencyRegister = false,
    exceptions :=
      [ { source := bylawSrc "čl. 67 st. 3", holds := fun s => s.exchangeWithAuthorities = true },
        { source := bylawSrc "čl. 85 st. 2 i 3", holds := fun s => s.publicHealthReport = true } ],
    deontic := .duty fun _ a => a = .refuses }

/-- The witness: a citizen asks the Agency in writing on which day it received the documentation for the entry of a given
medical device in the register. The date is recorded, is not entered in the register and is not published; it is no personal
data and concerns no interest listed in čl. 19 st. 4. -/
def witness : Request :=
  {
    ownerInstitution := true, properRequest := true, partyAccessBySpecialRule := false, classified := false,
    personalData := false, interest := false, pendingJustice := false, inDrafting := false, taxSecretOrIP := false,
    alreadyAvailable := false, abusive := false, otherStatutoryException := false,
    deviceData := true, inAgencyRegister := false, exchangeWithAuthorities := false, publicHealthReport := false }

theorem give_applies : give.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [give, lawExceptions, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  case inr.inr.inr.inl => exact fun hx => Bool.noConfusion hx.1
  all_goals (intro hx; cases hx)

theorem keep_applies (s : Request) (h : s = witness ∨ s = { witness with interest := true }) : keep.applies s := by
  rcases h with rfl | rfl <;>
  · refine ⟨⟨rfl, rfl⟩, ?_⟩
    intro e he
    simp only [keep, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl <;> (intro hx; cases hx)

theorem unsettled : ¬ Settled give keep ∧ ¬ Settled keep give :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem clash (s : Request) : Deontic.Clash give.deontic keep.deontic s := by
  intro c hc
  have h1 : c = .gives := hc.1
  have h2 : c = .refuses := hc.2
  rw [h1] at h2
  cases h2

/-- In the witness the law orders the Agency to give the information and the rulebook forbids it. No determination of harm
is needed, because the information concerns no interest of čl. 19 st. 4. A bylaw against a law: no reconciling rule applies. -/
theorem conflict : GenuineConflict give keep :=
  ⟨witness, ⟨give_applies, keep_applies _ (Or.inl rfl), clash _⟩, unsettled⟩

/-- The same for data that do concern a listed interest (a commercial one, say): the collision remains wherever no serious
harm is to be expected. -/
theorem conflict_with_interest (h : ¬ seriousHarm.Holds { witness with interest := true }) :
    GenuineConflictAt give keep { witness with interest := true } := by
  refine ⟨⟨?_, keep_applies _ (Or.inr rfl), clash _⟩, unsettled⟩
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [give, lawExceptions, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  case inr.inr.inr.inl => exact fun hx => h hx.2
  all_goals (intro hx; cases hx)

/-- Control: where serious harm to a listed interest is to be expected, the law does not order the information given. -/
theorem no_collision_if_harm (s : Request) (hi : s.interest = true) (h : seriousHarm.Holds s) : ¬ Collide give keep s :=
  not_collide_of_defeated_left ⟨⟨lawSrc "čl. 19 st. 4", fun s => s.interest = true ∧ seriousHarm.Holds s⟩,
    by simp [give, lawExceptions], hi, h⟩

/-- Control: the same for an exception another law prescribes. -/
theorem no_collision_if_other_law (s : Request) (h : s.otherStatutoryException = true) : ¬ Collide give keep s :=
  not_collide_of_defeated_left ⟨⟨lawSrc "čl. 6 st. 1", fun s => s.otherStatutoryException = true⟩,
    by simp [give, lawExceptions], h⟩

end BihLaw.Findings.Bih2121CrossCheck
