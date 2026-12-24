import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0651, cross-check (MH-1095)

Second formalization, written without reading `BihLaw.Findings.Bih0651` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-1095 and the text in `corpus/`: ZP = Zakon o prostornom
uređenju i građenju Županije Posavske (6/16 with 10/19 and 9/24 applied by the project), ZUP = Zakon o upravnom
postupku of the Federation (unofficial consolidated text).

**The text.** ZP čl. 78 st. 1: "Protiv rješenja nadležne gradske/općinske službe, podnosilac zahtjeva – investitor
može izjaviti žalbu Ministarstvu." st. 3: "Protiv rješenja donesenih u drugostupanjskom postupku od strane
Ministarstva, podnosilac zahtjeva – investitor može izjaviti žalbu drugostupanjskom upravnom Povjerenstvu Vlade
Županije Posavske." st. 4 closes the way only after the Commission's decision. The article is about the "rješenje o
urbanističkoj suglasnosti" (its heading; čl. 76), an "upravni akt" (čl. 71 st. 1) issued under the ZUP itself
(čl. 71 st. 2: "se provodi po Zakonu o upravnom postupku Federacije BiH").

**Second instance on both sides.** ZP čl. 78 st. 3 itself calls the Ministry's procedure "drugostupanjski", and ZUP
čl. 223 st. 3 says that against first-instance decisions of municipal services under cantonal law "u drugom stupnju
rješava nadležni kantonalni organ". So the Commission's name ("drugostupanjsko") does not make the Ministry a first
instance.

**Priority.** The norms belong to two legal orders and neither yields to the other. The ZUP leaves room only to a
special *federal* law (čl. 2, čl. 3) and to cantonal rules that conform to it (čl. 1 st. 2); čl. 222 st. 2 leaves
the canton the appeal "protiv prvostepenog rješenja" only, and čl. 222 st. 3 names the principle of two instances. So
a cantonal law is no exception, and `unsettled_of_order_ne` applies.

**Other provisions checked.** ZP čl. 130 st. 2, 150 st. 2 and 156 st. 2 exclude an appeal against the Ministry's
second-instance decisions in the act's other procedures: they do not govern planning consents.
-/

namespace BihLaw.Findings.Bih0651CrossCheck

open BihLaw

/-- The administrative act the case is about. -/
inductive Subject where
  /-- "urbanistička suglasnost" (ZP čl. 71 st. 1: "upravni akt, koji izdaje nadležna gradska/općinska služba") -/
  | planningConsent
  /-- "lokacijska informacija" (ZP čl. 68 st. 1: "upravni akt po skraćenom postupku") -/
  | locationInformation
  | other
  deriving DecidableEq, Repr

inductive Body where
  | municipalService
  | ministry
  | commission
  deriving DecidableEq, Repr

/-- Who would appeal. -/
inductive Appellant where
  /-- "podnosilac zahtjeva – investitor" -/
  | investor
  | otherParty
  deriving DecidableEq, Repr

/-- One decision, delivered to a person who wants to appeal it. -/
structure Situation where
  subject : Subject
  decidedBy : Body
  /-- the instance in which the decision was made: 1 on the request, 2 on an appeal against a first-instance
  decision -/
  instanceNo : Nat
  /-- "u upravnim stvarima, neposredno primjenjujući propise, rješavaju o pravima, obavezama ili pravnim
  interesima … stranaka" (ZUP čl. 1 st. 1) -/
  administrativeMatter : Bool
  appellant : Appellant
  deriving DecidableEq, Repr

inductive Conduct where
  | appeal
  | noAppeal
  deriving DecidableEq, Repr

def zp (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law
    act := "Zakon o prostornom uređenju i građenju Županije Posavske"
    gazette := "Narodne novine Županije Posavske 6/16, 10/19, 9/24", article }

def zup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku"
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- ZUP čl. 11 st. 4: "Protiv rješenja donesenog u drugom stupnju žalba nije dopuštena." It binds "organi uprave
kantona, kao i gradske i općinske službe za upravu i drugi organi … kad u upravnim stvarima … rješavaju" (čl. 1
st. 1): all three bodies of `Body`, so the only condition left of čl. 1 is the administrative matter. No exception
and no `yields`: čl. 2 lets only a "posebnim federalnim zakonom" depart from the act, and čl. 1 st. 2 wants a
canton's supplementary rules "sukladna ovom zakonu". -/
def noSecondAppeal : Norm Situation Conduct :=
  { source := zup "čl. 11 st. 4"
    scope := fun s => s.administrativeMatter = true ∧ s.instanceNo = 2
    deontic := .duty fun _ c => c ≠ .appeal }

/-- ZP čl. 78 st. 3 (quoted above). Conditions: a decision on a planning consent, made by the Ministry in the
second-instance procedure; the appellant is the applicant, the investor. -/
def investorMayAppeal : Norm Situation Conduct :=
  { source := zp "čl. 78 st. 3"
    enacted := 20160726
    scope := fun s => s.subject = .planningConsent ∧ s.decidedBy = .ministry ∧ s.instanceNo = 2 ∧
      s.administrativeMatter = true ∧ s.appellant = .investor
    deontic := .permission fun _ c => c = .appeal }

/-- The Ministry has rejected the investor's appeal against the municipal decision on a planning consent. -/
def witness : Situation :=
  { subject := .planningConsent, decidedBy := .ministry, instanceNo := 2, administrativeMatter := true
    appellant := .investor }

/-- In the witness the investor may appeal to the Government's Commission under ZP čl. 78 st. 3, while ZUP čl. 11
st. 4 allows no appeal, since the Ministry decided in the second instance. Two legal orders, no yielding clause:
genuine. -/
theorem conflict : GenuineConflict investorMayAppeal noSecondAppeal :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      .appeal, rfl, fun h => h rfl⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The conflict is not a matter of one case: the norms collide wherever ZP čl. 78 st. 3 applies. -/
theorem collides_throughout (s : Situation) (h : investorMayAppeal.applies s) :
    Collide investorMayAppeal noSecondAppeal s :=
  ⟨h, Norm.applies_of_no_exceptions rfl ⟨h.1.2.2.2.1, h.1.2.2.1⟩, .appeal, rfl, fun hn => hn rfl⟩

/-- Control: against the first-instance decision (ZP čl. 78 st. 1) the ZUP bars nothing. -/
theorem no_collide_first_instance :
    ¬ Collide investorMayAppeal noSecondAppeal
      { witness with decidedBy := .municipalService, instanceNo := 1 } :=
  fun h => absurd h.2.1.1.2 (by decide)

end BihLaw.Findings.Bih0651CrossCheck
