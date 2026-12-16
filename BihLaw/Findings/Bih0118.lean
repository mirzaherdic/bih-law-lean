import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0118: verification of a client's identity: before any transaction, deferred only during the establishment of a low-risk relationship or for an account kept free of transactions (AML law čl. 14 st. 1–3) vs deferred until transactions exceed an internally set threshold or a reasonable time has passed (Pravilnik čl. 29 st. 3 tač. a podtač. 2): rejected

Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti (Službeni glasnik BiH 13/24) and
the Council of Ministers' Pravilnik o provođenju … (Službeni glasnik BiH 8/26). Examined in MH-336.

The law: 'Provjeru identiteta klijenta i stvarnog vlasnika iz člana 11. ovog zakona obveznik iz člana 5.
ovog zakona dužan je izvršiti prije uspostave poslovnog odnosa ili izvršenja transakcije.' (čl. 14 st. 1);
'Izuzetno od stava (1) …' verification during the establishment of a relationship where needed not to
interrupt normal business and the risk is low, 'što je prije moguće nakon prvog kontakta' (st. 2), and an
account a financial institution opens with safeguards that no transactions run until identification is
complete (st. 3). Identification is required when a business relationship is established, for a
transaction of 30 000 KM or more, for an occasional transfer of funds of 2 000 KM or more, and on doubt or
suspicion (čl. 12 st. 1).

The Pravilnik: simplified measures may include 'prilagodbu vremena provođenja identifikacije i praćenja
klijenta …: … 2) provjerom identiteta klijenta i/ili stvarnog vlasnika klijenta kada transakcije premaše
internom politikom utvrđeni prag ili po isteku razumnog roka. U tom slučaju obveznik mora osigurati da: …
5. ne odgađa identifikaciju i praćenje klijenta u slučaju kada se relevantnim zakonodavstvom u Bosni i
Hercegovini, odnosno uredbama EU, propisuje prikupljanje takvih informacija;' (čl. 29 st. 3 tač. a); not
where there is suspicion, high risk, a complex and unusual transaction or a duty of enhanced measures
(st. 5).

Why rejected.
* Item 5 is a condition of the deferral itself ('U tom slučaju obveznik mora osigurati da'): the deferral
  is allowed only where no law in BiH prescribes collecting the information at that time. The AML law
  prescribes it, with its timing, for every case of čl. 12 st. 1 (čl. 14 st. 1–3). So the Pravilnik's
  deferral and the law's timing never govern the same case (`compatible`).
* Read so, podtač. 2 keeps a field of its own: occasional transactions below the law's thresholds (under
  30 000 KM, transfers under 2 000 KM, čl. 12 st. 1 tač. b, c), for which the law requires no
  identification and the obliged entity may set its own threshold; podtač. 1 is the law's čl. 14 st. 2.
  MH-334 left the finding because this reading seemed to leave podtač. 2 no case beyond podtač. 1; the
  thresholds of čl. 12 give it one.
* Read without item 5, the deferral would collide with čl. 14 st. 1 for an account a low-risk client uses
  before being verified, and the collision would be genuine (a bylaw against its law):
  `literal_collides`, `literal_genuine`.
-/

namespace BihLaw.Findings.Bih0118

/-- A client relationship or transaction of an obliged entity. -/
structure Case where
  /-- The relationship or occasional transaction is categorised as low risk (Pravilnik čl. 29 st. 2). -/
  lowRisk : Bool
  /-- Suspicion, high risk, a complex and unusual transaction or a duty of enhanced measures (Pravilnik
  čl. 29 st. 5). -/
  barsSimplified : Bool
  /-- The law requires identification here: a business relationship, a transaction of 30 000 KM or more,
  a transfer of 2 000 KM or more, doubt or suspicion (law čl. 12 st. 1). -/
  lawRequiresIdentification : Bool
  /-- Verification during the establishment of a low-risk relationship, as soon as possible after the
  first contact (law čl. 14 st. 2). -/
  duringEstablishment : Bool
  /-- An account opened by a financial institution on which no transactions run until identification is
  complete (law čl. 14 st. 3). -/
  accountWithoutTransactions : Bool
  deriving Repr

/-- Conduct: when the identity is verified. -/
inductive Timing where
  /-- Before the relationship is established or the transaction carried out. -/
  | before
  /-- Only once transactions exceed an internal threshold or a reasonable time has passed. -/
  | deferred
  deriving Repr, DecidableEq

def zakonSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službeni glasnik BiH 13/24", article }

def pravilnikSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o provođenju Zakona o sprečavanju pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službeni glasnik BiH 8/26", article }

/-- Law čl. 14 st. 2: "Izuzetno od stava (1) ovog člana obveznik može provjeru identiteta klijenta i stvarnog
vlasnika izvršiti u toku uspostave poslovnog odnosa …" -/
def duringEstablishmentException : Exception Case :=
  { source := zakonSource "čl. 14 st. 2", holds := fun s => s.duringEstablishment = true }

/-- Law čl. 14 st. 3: "Izuzetno od stava (1) ovog člana, obveznik koji je finansijska institucija, može
otvoriti račun pod uslovom da postoje odgovarajući zaštitni mehanizmi …" -/
def accountException : Exception Case :=
  { source := zakonSource "čl. 14 st. 3", holds := fun s => s.accountWithoutTransactions = true }

/-- Law čl. 14 st. 1: "Provjeru identiteta klijenta i stvarnog vlasnika iz člana 11. ovog zakona obveznik
iz člana 5. ovog zakona dužan je izvršiti prije uspostave poslovnog odnosa ili izvršenja transakcije."

Conditions encoded: a case in which the law requires identification (čl. 12 st. 1). Exceptions: st. 2
and st. 3. Compliant: verification before. -/
def lawTiming : Norm Case Timing :=
  { source := zakonSource "čl. 14 st. 1"
    scope := fun s => s.lawRequiresIdentification = true
    exceptions := [duringEstablishmentException, accountException]
    deontic := .duty fun _ c => c = .before }

/-- Pravilnik čl. 29 st. 3 tač. a podtač. 2, with st. 2 and st. 5: "provjerom identiteta klijenta i/ili
stvarnog vlasnika klijenta kada transakcije premaše internom politikom utvrđeni prag ili po isteku razumnog
roka. U tom slučaju obveznik mora osigurati da: … 5. ne odgađa identifikaciju i praćenje klijenta u slučaju
kada se relevantnim zakonodavstvom u Bosni i Hercegovini, odnosno uredbama EU, propisuje prikupljanje takvih
informacija;"

Conditions encoded: low risk, nothing of st. 5, and (item 5) no law requiring identification at that
time. Allowed: deferred verification. -/
def pravilnikDeferral : Norm Case Timing :=
  { source := pravilnikSource "čl. 29 st. 3 tač. a podtač. 2"
    scope := fun s => s.lowRisk = true ∧ s.barsSimplified = false ∧ s.lawRequiresIdentification = false
    deontic := .permission fun _ c => c = .deferred }

/-- Why rejected: the deferral (item 5 included) and the law's timing never govern the same case. -/
theorem compatible (s : Case) : ¬ Collide pravilnikDeferral lawTiming s := by
  intro ⟨⟨⟨_, _, hp⟩, _⟩, ⟨hl, _⟩, _⟩
  have hl' : s.lawRequiresIdentification = true := hl
  rw [hp] at hl'
  exact Bool.noConfusion hl'

/-- The deferral read without item 5 (the finding's reading). -/
def literalDeferral : Norm Case Timing :=
  { source := pravilnikSource "čl. 29 st. 3 tač. a podtač. 2"
    scope := fun s => s.lowRisk = true ∧ s.barsSimplified = false
    deontic := .permission fun _ c => c = .deferred }

/-- A low-risk natural person's current account, used for transfers before the identity is verified. -/
def lowRiskAccount : Case :=
  { lowRisk := true, barsSimplified := false, lawRequiresIdentification := true,
    duringEstablishment := false, accountWithoutTransactions := false }

theorem literal_collides : Collide literalDeferral lawTiming lowRiskAccount :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨rfl, fun e he => by
      simp only [lawTiming, List.mem_cons, List.mem_nil_iff, or_false] at he
      rcases he with rfl | rfl
      · exact fun h => Bool.noConfusion (show false = true from h)
      · exact fun h => Bool.noConfusion (show false = true from h)⟩,
    ⟨.deferred, rfl, fun h => Timing.noConfusion h⟩⟩

/-- On that reading the collision would be genuine: a bylaw against its law, neither yielding. -/
theorem literal_genuine : GenuineConflict literalDeferral lawTiming :=
  ⟨lowRiskAccount, literal_collides, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0118
