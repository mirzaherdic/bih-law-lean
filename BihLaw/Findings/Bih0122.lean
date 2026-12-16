import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0122: establishing a business relationship before verifying identity: the law allows it only to a financial institution opening an account on which no transactions run, or during establishment at low risk (AML law čl. 14 st. 1–3) vs any obliged entity may establish any business relationship with safeguards (FBiH and RS banking agencies' AML decisions čl. 17 st. 6)

Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti (Službeni glasnik BiH 13/24), and
the two entity banking agencies' decisions: Odluka o upravljanju rizikom od pranja novca i finansiranja
terorističkih aktivnosti (Službene novine Federacije BiH 79/24) and Одлука о управљању ризиком од прања
новца и финансирања терористичких активности (Službeni glasnik Republike Srpske 22/24). Formalized in
MH-328.

The law: 'Provjeru identiteta klijenta i stvarnog vlasnika iz člana 11. ovog zakona obveznik iz člana 5.
ovog zakona dužan je izvršiti prije uspostave poslovnog odnosa ili izvršenja transakcije' (čl. 14 st. 1);
'Izuzetno od stava (1) ovog člana obveznik može provjeru identiteta klijenta i stvarnog vlasnika izvršiti u
toku uspostave poslovnog odnosa ako je to potrebno kako ne bi došlo do prekida uobičajenog poslovanja i u
slučaju gdje je rizik od pranja novca i finansiranja terorizma nizak' (st. 2); 'Izuzetno od stava (1) ovog
člana, obveznik koji je finansijska institucija, može otvoriti račun pod uslovom da postoje odgovarajući
zaštitni mehanizmi koji osiguravaju da klijenti ili neko u njihovo ime ne provodi transakcije dok nije
postignuta potpuna usklađenost sa zahtjevima identifikacije i praćenja …' (st. 3); not verifying in the
time čl. 14 st. 1–3 sets is an offence (čl. 100). A leasing company is an obliged entity (čl. 5 st. 1
tač. c) and a financial institution (čl. 4 tač. pp: 'lica koja obavljaju poslove finansijskog lizinga'); a
'poslovni odnos' is a relationship expected to last (čl. 4 tač. m). The FBiH decision: 'Verifikacija
identiteta klijenta se mora okončati prije uspostave poslovnog odnosa ili izvršenja transakcije. Izuzetno,
obveznik može verifikaciju izvršiti u toku uspostave poslovnog odnosa ako je to potrebno … i u slučaju gdje
je rizik nizak' (čl. 17 st. 5); 'Izuzetno od stava (5) ovog člana obveznici, mogu uspostaviti poslovni odnos
pod uslovom da postoje odgovarajući zaštitni mehanizmi koji osiguravaju da klijenti ili neko u njihovo ime
ne provodi transakcije dok nije postignuta potpuna usklađenost sa Zakonom propisanim zahtjevima o
identifikaciji i praćenju' (st. 6); the RS decision says the same (čl. 17 st. 5–6). The decisions bind
leasing companies (FBiH čl. 3 st. 1 tač. b, RS čl. 3 st. 1 tač. 3).

Modelling choices.
* Situation: a leasing company supervised by the entity's banking agency and a new client. Fields: the
  client's risk is low; verification during establishment is needed so as not to interrupt normal
  business; the relationship is the opening of an account; safeguards keep transactions from running
  until identification is complete. The obliged entity is a financial institution throughout (fixed in
  the type, for all norms alike).
* The law's st. 2 and st. 3 are `Exception`s to st. 1. St. 2 is read as allowing the relationship to be
  established before verification is complete (verification during it), so it defeats the duty.
* Conduct: whether the company establishes the relationship before it has verified the client's identity.
* Priority: the decisions are entity bylaws; the state law binds obliged entities in both entities.
  Within the decisions st. 6 is an express exception to st. 5, but nothing in the law yields to them.
  Different rank (and legal order), neither yielding: genuine (`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih0122

/-- A leasing company (an obliged entity, AML law čl. 5 st. 1 tač. c, and a financial institution,
čl. 4 tač. pp) supervised by the entity's banking agency, and a new client. -/
structure Case where
  /-- The risk of money laundering and terrorist financing is low (čl. 14 st. 2). -/
  lowRisk : Bool
  /-- Verifying during establishment is needed so as not to interrupt normal business (čl. 14 st. 2). -/
  avoidsInterruption : Bool
  /-- The business relationship is the opening of an account (čl. 14 st. 3). -/
  accountOpening : Bool
  /-- Safeguards keep the client from transacting until identification is complete (čl. 14 st. 3;
  decisions čl. 17 st. 6). -/
  safeguards : Bool
  deriving Repr

/-- Conduct: whether the company establishes the relationship before verifying the client's identity. -/
abbrev BeforeVerification := Bool

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službeni glasnik BiH 13/24", article }

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Odluka o upravljanju rizikom od pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službene novine Federacije BiH 79/24", article }

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Одлука о управљању ризиком од прања новца и финансирања терористичких активности",
    gazette := "Službeni glasnik Republike Srpske 22/24", article }

/-- AML law čl. 14 st. 2: "Izuzetno od stava (1) ovog člana obveznik može provjeru identiteta klijenta i
stvarnog vlasnika izvršiti u toku uspostave poslovnog odnosa ako je to potrebno kako ne bi došlo do
prekida uobičajenog poslovanja i u slučaju gdje je rizik od pranja novca i finansiranja terorizma nizak." -/
def duringEstablishment : Exception Case :=
  { source := lawSource "čl. 14 st. 2", holds := fun s => s.avoidsInterruption = true ∧ s.lowRisk = true }

/-- AML law čl. 14 st. 3: "Izuzetno od stava (1) ovog člana, obveznik koji je finansijska institucija,
može otvoriti račun pod uslovom da postoje odgovarajući zaštitni mehanizmi koji osiguravaju da klijenti
ili neko u njihovo ime ne provodi transakcije dok nije postignuta potpuna usklađenost sa zahtjevima
identifikacije i praćenja …" (the company is a financial institution: fixed in the type). -/
def accountWithSafeguards : Exception Case :=
  { source := lawSource "čl. 14 st. 3", holds := fun s => s.accountOpening = true ∧ s.safeguards = true }

/-- AML law čl. 14 st. 1: "Provjeru identiteta klijenta i stvarnog vlasnika iz člana 11. ovog zakona
obveznik iz člana 5. ovog zakona dužan je izvršiti prije uspostave poslovnog odnosa ili izvršenja
transakcije."

Conditions encoded: an obliged entity establishing a business relationship (the type). Compliant: not
before verification. Exceptions: st. 2 and st. 3. -/
def verifyFirst : Norm Case BeforeVerification :=
  { source := lawSource "čl. 14 st. 1"
    scope := fun _ => True
    exceptions := [duringEstablishment, accountWithSafeguards]
    deontic := .duty fun _ c => c = false }

/-- FBiH decision čl. 17 st. 6: "Izuzetno od stava (5) ovog člana obveznici, mogu uspostaviti poslovni
odnos pod uslovom da postoje odgovarajući zaštitni mehanizmi koji osiguravaju da klijenti ili neko u
njihovo ime ne provodi transakcije dok nije postignuta potpuna usklađenost sa Zakonom propisanim
zahtjevima o identifikaciji i praćenju."

Conditions encoded: safeguards. Allows: establishing the relationship before verification. -/
def safeguardsFbih : Norm Case BeforeVerification :=
  { source := fbihSource "čl. 17 st. 6"
    scope := fun s => s.safeguards = true
    deontic := .permission fun _ _ => True }

/-- RS decision čl. 17 st. 6: "Изузетно од става 5. овог члана обвезници, могу успоставити пословни однос
под условом да постоје одговарајући заштитни механизми који осигуравају да клијенти или неко у њихово име
не спроводи трансакције док није постигнута потпуна усклађеност са Законом о СПН и ФТА прописаним
захтјевима о идентификацији и праћењу."

Conditions encoded: safeguards. Allows: establishing the relationship before verification. -/
def safeguardsRs : Norm Case BeforeVerification :=
  { source := rsSource "čl. 17 st. 6"
    scope := fun s => s.safeguards = true
    deontic := .permission fun _ _ => True }

/-- Witness: a medium-risk client signs a leasing contract (no account), delivery blocked by safeguards
until verification. -/
def witness : Case :=
  { lowRisk := false, avoidsInterruption := true, accountOpening := false, safeguards := true }

theorem verifyFirst_applies : verifyFirst.applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he hs
  simp only [verifyFirst, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact Bool.false_ne_true hs.2
  · exact Bool.false_ne_true hs.1

theorem collide_of {p : Norm Case BeforeVerification} (hs : p.applies witness)
    (hd : p.deontic = .permission fun _ _ => True) : Collide p verifyFirst witness := by
  refine ⟨hs, verifyFirst_applies, ?_⟩
  rw [hd]
  exact ⟨true, trivial, Bool.noConfusion⟩

/-- The witness in words: a leasing company supervised by the FBiH (or RS) banking agency signs a leasing
contract, a business relationship with no account, with a new client it rates medium risk, before
verifying the client's identity; delivery of the leased asset and every payment are blocked until verification is
complete. The agency's decision allows this (čl. 17 st. 6). The state law requires verification before the
relationship is established (čl. 14 st. 1); verification during establishment is allowed only at low
risk (st. 2), and a financial institution may only open an account before it (st. 3). An entity bylaw
against the state law, neither yielding: each conflict is genuine. -/
theorem conflict :
    GenuineConflict safeguardsFbih verifyFirst ∧ GenuineConflict safeguardsRs verifyFirst :=
  ⟨⟨witness, collide_of (Norm.applies_of_no_exceptions rfl rfl) rfl,
      unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩,
    ⟨witness, collide_of (Norm.applies_of_no_exceptions rfl rfl) rfl,
      unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩⟩

end BihLaw.Findings.Bih0122
