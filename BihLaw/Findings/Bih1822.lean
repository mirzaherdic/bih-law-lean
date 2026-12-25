import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-1822 (rejected): an act of the Assembly of Hercegovačko-neretvanski kanton blocked over a vital interest: adopted by the Government on the governor's proposal, or declared in force by the governor (Ustav HNK čl. 38 st. 1 to 3) vs not adopted and returned for a new procedure (Ustav Federacije BiH čl. V.7b st. 4)

Formalized in MH-1330.

Ustav Hercegovačko-neretvanskog kantona, čl. 38:
* st. 1: 'Kada guverner Kantona, uz saglasnosti sa zamjenikom guvernera Kantona, utvrdi da Skupština nije u mogućnosti donijeti propis po
  postupku iz člana 37. ovog Ustava, utvrđuje uz saglasnost sa zamjenikom guvernera Kantona, prijedlog tog propisa, i upućuje ga Vladi Kantona da ga
  donese u roku od 7 dana.'
* st. 3: 'Ako Vlada u roku od 7 dana ne donese propis iz stava 1. ovog člana, guverner i zamjenik guvernera će ovaj prijedlog proglasiti
  važećim.'

Čl. 37, the procedure named: st. 1 (adoption with the majorities of the Bosniak and the Croat deputies), st. 2 (who may ask for it) and st. 3 (the
joint commission) are not applied since 18. 7. 2018 (Constitutional Court of the Federation, U-48/17, 56/18). St. 4 to 6, which stay, only name the
court for a question the commission left open.

Ustav Federacije Bosne i Hercegovine, čl. V.7b st. 4: 'Ako Sud odluči da se radi o vitalnom interesu, zakon, propis ili akt se smatra neusvojenim, te
se dokument vraća predlagaču koji treba pokrenuti novu proceduru. U tom slučaju predlagač ne može podnijeti isti tekst zakona, propisa ili
akta.'

**Does čl. 38 reach an act stopped under čl. V.7b? No.**
1. Its condition is that the Assembly cannot adopt the act 'po postupku iz člana 37. ovog Ustava'. The rule by which an act was adopted in that
   procedure is st. 1. Since it is not applied, the Assembly adopts no act by it, and cannot fail to.
2. The procedure of čl. V.7b is another one: other persons invoke it (two thirds of any people's club), another majority decides (in every club), and
   it ends with a decision of the Constitutional Court, not with a finding of the governor. Nothing in čl. 38 or in the judgment puts it in the place of čl. 37. The judgment has the
   federal rules applied directly, not čl. 38 extended to them.
3. An act stopped under čl. V.7b st. 4 is one the federal Constitution sends into a new procedure with another text. That is no inability of
   the Assembly to act, for which čl. 38 is made.

The reading not taken, that čl. 38 now refers to whatever procedure protects vital interests, is `transferred`; on it the two collide
(`collides_if_transferred`). Before 18. 7. 2018 an act could be stuck in both procedures, and they did (`collided_before`).

Conduct: whether the act comes into force by the Government or the governor, without a new procedure in the Assembly. That it does so for at most 60
days (čl. 38 st. 2) changes nothing: čl. V.7b st. 4 knows no act in force for a time.
-/

namespace BihLaw.Findings.Bih1822

/-- An act the Assembly did not adopt. -/
structure Blocked where
  /-- The day the procedure in the Assembly fails. -/
  day : Date
  /-- The governor, with the deputy governor's consent, finds that the Assembly cannot adopt it in the procedure of čl. 37. -/
  governorFinding : Bool
  /-- The Constitutional Court finds that it concerns a vital interest (čl. V.7b st. 4). -/
  courtFinding : Bool
  deriving DecidableEq

/-- What becomes of the act. -/
inductive Outcome where
  /-- Adopted by the Government or declared in force by the governor. -/
  | inForceWithoutAssembly
  /-- Not adopted; the proposer starts a new procedure. -/
  | returnedToProposer
  deriving Repr, DecidableEq

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .constitution,
    act := "Ustav Hercegovačko-neretvanskog kantona",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04",
    article }

/-- A provision of the Constitution of the Federation. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article }

/-- The first day on which čl. 37 st. 1 to 3 are not applied. -/
def struckOn : Date := ⟨2018, 7, 18⟩

/-- The end of the procedure of čl. 37 st. 1 to 3 (the Court's ruling of 19. 11. 2019 on carrying out U-48/17). -/
def procedureEnds : Ends Blocked :=
  .known struckOn (.text "rješenje of 19. 11. 2019, U-48/17"
    "jer se navedene neustavne odredbe pomenutih kantonalnih ustava ne primjenjuju od 18.07.2018. godine")

/-- Ustav HNK čl. 38 st. 1, 3 (quoted above). Conditions encoded: the governor's finding, on an act in the procedure of čl. 37, so on a day that
procedure is applied. Compliant: the act comes into force through the Government or the governor. -/
def governorsRoute : Norm Blocked Outcome :=
  { source := cantonal "čl. 38 st. 1"
    scope := fun b => b.governorFinding = true ∧ procedureEnds.Before b b.day
    deontic := .duty fun _ o => o = .inForceWithoutAssembly }

/-- Ustav FBiH čl. V.7b st. 4 (quoted above). Condition encoded: the Court's finding. Compliant: the act counts as not adopted and goes back
to its proposer. -/
def returned : Norm Blocked Outcome :=
  { source := federal "čl. V.7b st. 4"
    scope := fun b => b.courtFinding = true
    outranks := fun src => (∃ n, src.jurisdiction = .canton n) ∧ src.rank = .constitution
    deontic := .duty fun _ o => o = .returnedToProposer }

/-- From 18. 7. 2018 čl. 38 st. 1 and 3 govern no act. -/
theorem no_case_today (b : Blocked) (h : struckOn ≤ b.day) : ¬ governorsRoute.applies b := by
  intro ⟨⟨_, hb⟩, _⟩
  exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le (hb : b.day.key < struckOn.key) h)

/-- The candidate's pair does not collide on any act from 18. 7. 2018 on. -/
theorem no_collision_today (b : Blocked) (h : struckOn ≤ b.day) : ¬ GenuineConflictAt governorsRoute returned b :=
  fun hg => no_case_today b h hg.1.1

theorem unsettled : ¬ Settled governorsRoute returned ∧ ¬ Settled returned governorsRoute :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Control: before that day an act stuck in both procedures was under both. -/
theorem collided_before : GenuineConflictAt governorsRoute returned ⟨⟨2017, 3, 1⟩, true, true⟩ :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by show Date.key _ < Date.key _; decide⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨ha, hb⟩ => Outcome.noConfusion (ha.symm.trans hb)⟩, unsettled⟩

/-- Čl. 38 read as referring to any procedure on vital interests, that of čl. V.7b included. -/
def transferred : Norm Blocked Outcome :=
  { governorsRoute with scope := fun b => b.governorFinding = true }

/-- On the reading not taken the two collide today. -/
theorem collides_if_transferred (b : Blocked) (hg : b.governorFinding = true) (hc : b.courtFinding = true) :
    Collide transferred returned b :=
  ⟨Norm.applies_of_no_exceptions rfl hg, Norm.applies_of_no_exceptions rfl hc,
    fun _ ⟨ha, hb⟩ => Outcome.noConfusion (ha.symm.trans hb)⟩

end BihLaw.Findings.Bih1822
