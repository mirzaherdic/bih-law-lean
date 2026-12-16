import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0122, cross-check (MH-329)

Second formalization, written without reading `BihLaw.Findings.Bih0122` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/state/zakon-o-sprecavanju-pranja-novca-i-finansiranja-teroristickih-aktivnosti/` (13/24, not
amended), `corpus/fbih/odluka-o-upravljanju-rizikom-od-pranja-novca-i-finansiranja-teroristickih-aktivnosti/`
(79/24, not amended) and `corpus/rs/odluka-o-upravljanju-rizikom-od-pranja-novca-i-finansiranja-teroristickih-aktivnosti/`
(22/24, not amended).

**The provisions.** Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti (Službeni
glasnik BiH 13/24), a state law binding the obliged entities of the whole country (čl. 5):

* čl. 4 tač. m: "poslovni odnos" is a business, professional or commercial relationship expected to last;
  tač. pp: "finansijske institucije" are legal persons in the financial sector, notably banks, …
* čl. 14 st. 1: "Provjeru identiteta klijenta i stvarnog vlasnika iz člana 11. ovog zakona obveznik iz
  člana 5. ovog zakona dužan je izvršiti prije uspostave poslovnog odnosa ili izvršenja transakcije."
* čl. 14 st. 2: "Izuzetno od stava (1) ovog člana obveznik može provjeru identiteta klijenta i stvarnog
  vlasnika izvršiti u toku uspostave poslovnog odnosa ako je to potrebno kako ne bi došlo do prekida
  uobičajenog poslovanja i u slučaju gdje je rizik od pranja novca i finansiranja terorizma nizak. …"
* čl. 14 st. 3: "Izuzetno od stava (1) ovog člana, obveznik koji je finansijska institucija, može
  otvoriti račun pod uslovom da postoje odgovarajući zaštitni mehanizmi koji osiguravaju da klijenti ili
  neko u njihovo ime ne provodi transakcije dok nije postignuta potpuna usklađenost sa zahtjevima
  identifikacije i praćenja utvrđenim u članu 11. stav (1) tač. a), b) i c)."
* čl. 105: in force on 27. 2. 2024.

Odluka o upravljanju rizikom od pranja novca i finansiranja terorističkih aktivnosti (Službene novine
Federacije BiH 79/24), for the obliged entities the FBiH Banking Agency supervises (čl. 3 st. 1); terms as
in the law (čl. 2 st. 1):

* čl. 17 st. 5: verification "se mora okončati prije uspostave poslovnog odnosa ili izvršenja
  transakcije", except during establishment where necessary and the risk is low (the law's st. 2).
* čl. 17 st. 6: "Izuzetno od stava (5) ovog člana obveznici, mogu uspostaviti poslovni odnos pod uslovom
  da postoje odgovarajući zaštitni mehanizmi koji osiguravaju da klijenti ili neko u njihovo ime ne
  provodi transakcije dok nije postignuta potpuna usklađenost sa Zakonom propisanim zahtjevima o
  identifikaciji i praćenju."
* čl. 48: in force on 17. 10. 2024.

Одлука о управљању ризиком од прања новца и финансирања терористичких активности (Službeni glasnik
Republike Srpske 22/24), for the obliged entities the RS Banking Agency supervises (čl. 3 st. 1):

* čl. 17 st. 6, the same rule: "Изузетно од става 5. овог члана обвезници, могу успоставити пословни однос
  под условом да постоје одговарајући заштитни механизми који осигуравају да клијенти или неко у њихово име
  не спроводи трансакције док није постигнута потпуна усклађеност са Законом о СПН и ФТА прописаним
  захтјевима о идентификацији и праћењу."
* čl. 47 st. 4: in force on 16. 3. 2024.

**The collision.** A bank concludes a loan agreement (a business relationship that is not the opening of
an account) with a new client whose money-laundering risk is not low, before verifying the client's
identity, with safeguards that no transaction runs until full compliance. Each decision allows it; the
law requires verification first, and neither of its exceptions applies (st. 2 needs low risk; st. 3 covers
only opening an account).

**Priority.** A state law against an entity bylaw: different rank and legal order, neither yields to the
other ("Izuzetno od stava (5)" departs from the decision's own st. 5, not from the law). Genuine
(`unsettled_of_rank_ne`). No *lex superior* across legal orders is built in, so no `Prevails` theorem.

**Readings.**

* "otvoriti račun" (st. 3) is narrower than "uspostaviti poslovni odnos": a loan, leasing or safe-deposit
  contract is a business relationship (čl. 4 tač. m) and not the opening of an account.
* The decisions' safeguards (no transactions until full compliance "sa Zakonom propisanim zahtjevima")
  imply the law's (until compliance with čl. 11 st. 1 tač. a–c); one field covers both, true in the
  witness.
* The decisions' addressees include entities that may not be financial institutions in the law's sense
  (exchange offices); the witness is a bank, a financial institution, so the conflict does not rest on
  that difference.
* Establishing the relationship before verification, outside st. 2 and st. 3, is what st. 1 forbids; the
  conduct is a single Boolean.
-/

namespace BihLaw.Findings.Bih0122CrossCheck

open BihLaw

/-- An obliged entity establishing a business relationship with a new client. -/
structure Situation where
  /-- an obliged entity of the law's čl. 5 -/
  obligedEntity : Bool
  /-- an obliged entity the FBiH Banking Agency supervises (FBiH decision čl. 3 st. 1) -/
  fbaSupervised : Bool
  /-- an obliged entity the RS Banking Agency supervises (RS decision čl. 3 st. 1) -/
  abrsSupervised : Bool
  /-- a financial institution (law čl. 4 tač. pp) -/
  financialInstitution : Bool
  /-- the relationship is the opening of an account (law čl. 14 st. 3) -/
  openingAccount : Bool
  /-- safeguards ensure that the client, or anyone for it, runs no transaction until full compliance with
  the identification requirements (law čl. 14 st. 3; decisions čl. 17 st. 6) -/
  safeguards : Bool
  /-- verifying only during establishment is necessary not to interrupt the normal course of business
  (law čl. 14 st. 2) -/
  necessaryForBusiness : Bool
  /-- the risk of money laundering and terrorist financing is low (law čl. 14 st. 2) -/
  lowRisk : Bool
  deriving Repr, DecidableEq

/-- What the obliged entity does. -/
structure Conduct where
  /-- it establishes the business relationship before verifying the client's identity -/
  establishesBeforeVerification : Bool
  deriving Repr, DecidableEq

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službeni glasnik BiH 13/24", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Odluka o upravljanju rizikom od pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službene novine Federacije BiH 79/24", article }

def rsSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Одлука о управљању ризиком од прања новца и финансирања терористичких активности",
    gazette := "Službeni glasnik Republike Srpske 22/24", article }

/-- Law čl. 14 st. 2: verification during establishment where necessary and the risk is low. -/
def duringEstablishment : Exception Situation :=
  { source := lawSrc "čl. 14 st. 2",
    holds := fun s => s.necessaryForBusiness = true ∧ s.lowRisk = true }

/-- Law čl. 14 st. 3: a financial institution may open an account with safeguards. -/
def accountWithSafeguards : Exception Situation :=
  { source := lawSrc "čl. 14 st. 3",
    holds := fun s => s.financialInstitution = true ∧ s.openingAccount = true ∧ s.safeguards = true }

/-- Law čl. 14 st. 1: "Provjeru identiteta klijenta i stvarnog vlasnika … obveznik iz člana 5. ovog zakona
dužan je izvršiti prije uspostave poslovnog odnosa ili izvršenja transakcije." Condition: an obliged
entity. Duty: do not establish the relationship before verification. Exceptions: st. 2, st. 3. -/
def lawDuty : Norm Situation Conduct :=
  { source := lawSrc "čl. 14 st. 1",
    enacted := 20240227,
    scope := fun s => s.obligedEntity = true,
    exceptions := [duringEstablishment, accountWithSafeguards],
    deontic := .duty fun _ c => c.establishesBeforeVerification = false }

/-- FBiH decision čl. 17 st. 6: "obveznici, mogu uspostaviti poslovni odnos pod uslovom da postoje
odgovarajući zaštitni mehanizmi …". Conditions: an obliged entity the Agency supervises; safeguards.
Allows: establishing the relationship before verification. -/
def fbihPermission : Norm Situation Conduct :=
  { source := fbihSrc "čl. 17 st. 6",
    enacted := 20241017,
    scope := fun s => s.fbaSupervised = true ∧ s.safeguards = true,
    deontic := .permission fun _ c => c.establishesBeforeVerification = true }

/-- RS decision čl. 17 st. 6: "обвезници, могу успоставити пословни однос под условом да постоје
одговарајући заштитни механизми …". Conditions: an obliged entity the Agency supervises; safeguards.
Allows: establishing the relationship before verification. -/
def rsPermission : Norm Situation Conduct :=
  { source := rsSrc "čl. 17 st. 6",
    enacted := 20240316,
    scope := fun s => s.abrsSupervised = true ∧ s.safeguards = true,
    deontic := .permission fun _ c => c.establishesBeforeVerification = true }

/-- The witness in FBiH: a bank concluding a loan agreement (no account) with a client whose risk is not
low, with safeguards. -/
def witness : Situation :=
  { obligedEntity := true, fbaSupervised := true, abrsSupervised := false, financialInstitution := true,
    openingAccount := false, safeguards := true, necessaryForBusiness := true, lowRisk := false }

/-- The witness in RS. -/
def witnessRs : Situation := { witness with fbaSupervised := false, abrsSupervised := true }

def early : Conduct := { establishesBeforeVerification := true }

theorem law_applies (s : Situation) (ho : s.obligedEntity = true) (hl : s.lowRisk = false)
    (ha : s.openingAccount = false) : lawDuty.applies s := by
  refine ⟨ho, ?_⟩
  intro e he
  simp [lawDuty] at he
  rcases he with he | he <;> subst he
  · simp [duringEstablishment, hl]
  · simp [accountWithSafeguards, ha]

theorem collide : Collide fbihPermission lawDuty witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, law_applies witness rfl rfl rfl,
    early, rfl, fun h => Bool.noConfusion h⟩

theorem collide_rs : Collide rsPermission lawDuty witnessRs :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, law_applies witnessRs rfl rfl rfl,
    early, rfl, fun h => Bool.noConfusion h⟩

/-- An FBiH bank concludes a loan agreement with a new client whose money-laundering risk is not low,
before verifying the client's identity, with safeguards that no transaction runs until full compliance.
FBiH decision čl. 17 st. 6 allows it; law čl. 14 st. 1 requires verification first, and its exceptions do
not apply (st. 2: the risk is not low; st. 3: no account is opened). Entity bylaw against state law: no
reconciling rule decides it. -/
theorem conflict : GenuineConflict fbihPermission lawDuty :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same collision for an RS bank and RS decision čl. 17 st. 6. -/
theorem conflict_rs : GenuineConflict rsPermission lawDuty :=
  ⟨witnessRs, collide_rs, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0122CrossCheck
