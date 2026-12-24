import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0652, cross-check (MH-1095)

Second formalization, written without reading `BihLaw.Findings.Bih0652` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-1095 and the text in `corpus/`: ZP = Zakon o prostornom
uređenju i građenju Županije Posavske (6/16 with 10/19 and 9/24 applied by the project), ZUP = Zakon o upravnom
postupku of the Federation (unofficial consolidated text).

**The text.** ZP čl. 70 st. 3: "Protiv Rješenja nadležne gradske/općinske službe, stranka može izjaviti žalbu
Ministarstvu." st. 5: "Protiv Rješenja Ministarstva može se izjaviti žalba drugostupanjskom Povjerenstvu Županije
Posavske." The article is about the "rješenje o lokacijskoj informaciji" (its heading).

**Is the Ministry's decision always second-instance?** st. 5 does not say so, but the preconditions, the location
information among them (čl. 64 st. 2), are determined by the municipal service (čl. 65 st. 1; also in the cases of st.
2, where the Ministry only gives an opinion). The works moved to the Federal Ministry are outside the cantonal
Ministry's competence. So the Ministry's 'Rješenje' of st. 5 is the one on the appeal of st. 3. The scope below keeps
st. 5 as printed, without an instance; the witness is the only case the act produces.

**Is it an administrative matter?** čl. 68 st. 1 calls the location information "upravni akt po skraćenom postupku",
and čl. 70 speaks of a 'Rješenje', a 'stranka' and a 'žalba'. The shortened procedure changes nothing in ZUP čl. 11.

**Priority.** The norms belong to two legal orders and neither yields to the other. The ZUP leaves room only to a
special *federal* law (čl. 2, čl. 3) and to cantonal rules that conform to it (čl. 1 st. 2); čl. 222 st. 2 leaves
the canton the appeal "protiv prvostepenog rješenja" only, and čl. 222 st. 3 names the principle of two instances. So
a cantonal law is no exception, and `unsettled_of_order_ne` applies.
-/

namespace BihLaw.Findings.Bih0652CrossCheck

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

/-- ZP čl. 70 st. 5 (quoted above). Conditions: a decision of the Ministry on a location information. The article
names no appellant ("može se izjaviti"), so any party may appeal. -/
def partyMayAppeal : Norm Situation Conduct :=
  { source := zp "čl. 70 st. 5"
    enacted := 20160726
    scope := fun s => s.subject = .locationInformation ∧ s.decidedBy = .ministry ∧ s.administrativeMatter = true
    deontic := .permission fun _ c => c = .appeal }

/-- The Ministry has decided the appeal (čl. 70 st. 3) against the municipal decision on a location information. -/
def witness : Situation :=
  { subject := .locationInformation, decidedBy := .ministry, instanceNo := 2, administrativeMatter := true
    appellant := .investor }

/-- In the witness ZP čl. 70 st. 5 allows an appeal to the canton's Commission, while ZUP čl. 11 st. 4 allows none,
since the Ministry decided in the second instance. Two legal orders, no yielding clause: genuine. -/
theorem conflict : GenuineConflict partyMayAppeal noSecondAppeal :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      .appeal, rfl, fun h => h rfl⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Whoever appeals, the norms collide whenever the Ministry decided on appeal. -/
theorem collides_on_appeal (s : Situation) (h : partyMayAppeal.applies s) (h2 : s.instanceNo = 2) :
    Collide partyMayAppeal noSecondAppeal s :=
  ⟨h, Norm.applies_of_no_exceptions rfl ⟨h.1.2.2, h2⟩, .appeal, rfl, fun hn => hn rfl⟩

/-- Control: were the Ministry ever to decide in the first instance, the ZUP would bar nothing. -/
theorem no_collide_first_instance :
    ¬ Collide partyMayAppeal noSecondAppeal { witness with instanceNo := 1 } :=
  fun h => absurd h.2.1.1.2 (by decide)

end BihLaw.Findings.Bih0652CrossCheck
