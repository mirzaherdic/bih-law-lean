import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0830: re-election of a rector or college director: elected for four years 'i može biti ponovo izabran' (Okvirni zakon o visokom obrazovanju čl. 18 st. 5) vs four years 'sa mogućnošću još jednog izbora' (Kanton Sarajevo Zakon o visokom obrazovanju čl. 63 st. 5, čl. 175 st. 14)

Formalized in MH-815, on the reading of the framework the certified BIH-0326 takes (the same cantonal words); the other
reading is proved to remove the collision.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09):
* čl. 18 st. 1, 3: 'Rektora javnog univerziteta bira senat na osnovu javnog konkursa.'; the same for 'Direktora javne visoke
  škole'. St. 5: 'Rektor, odnosno direktor bira se na mandat od četiri godine i može biti ponovo izabran.'
* čl. 22: institutions, 'u skladu s odredbama ovog zakona', have the right 'izabrati svoja upravna i rukovodna tijela i
  odrediti im mandat'. čl. 63 st. 2: matters the framework does not regulate are left to the cantons.

Zakon o visokom obrazovanju (Službene novine Kantona Sarajevo 36/22, 28/25; 28/25 did not change these provisions):
* čl. 63 st. 5: 'Rektor univerziteta, odnosno direktor visoke škole ustanove se bira na mandatni period od četiri godine sa
  mogućnošću još jednog izbora.' St. 2 and 4: who may be elected.
* čl. 175 st. 13: a rector or director found in a first mandate when the law entered into force 'može biti biran na istu
  funkciju samo u drugi mandatni period'; st. 14: one found in a second consecutive mandate 'ne može biti biran na istu
  funkciju rukovodioca u treći uzastopni mandatni period'.

Modelling choices.
* Situation: a public university (college) in Kanton Sarajevo electing its rector (director), and a candidate: how many
  times already elected to that office there, and whether the conditions of the office are met under both laws (framework
  čl. 18 st. 2, 4; KS čl. 63 st. 2, 4; one flag, the witness meets both). Framework čl. 18 st. 1–4 speak of public
  institutions, so private ones are left out of the situation type, for both norms alike.
* Conduct: whether the senate elects the candidate (`Bool`).
* KS: 'sa mogućnošću još jednog izbora' allows one election after the first and excludes a further one; encoded as a
  prohibition of an election beyond the second. Čl. 175 st. 14 shows the legislator reading the limit so. It speaks of
  consecutive mandates, čl. 63 st. 5 does not; the witness's mandates are consecutive, so nothing rests on the
  difference. Čl. 175 itself governs only those in office when the law entered into force; the witness is not one of
  them, and čl. 63 st. 5 is the norm formalized.
* The framework (`Reading`), the finding's main doubt:
  - `.possibility`, on which the theorem rests: re-election is allowed with no number. The framework counts where it means
    to (čl. 33 st. 1: 'bez mogućnosti reizbora'), and čl. 22 gives its right to the institutions, not to the canton, and only
    'u skladu s odredbama ovog zakona'.
  - `.notExcluded`: re-election is only not excluded, how often is left below. Then the first re-election is all it
    guarantees, and `no_collision_notExcluded` proves there is no collision anywhere.
* The framework does not concern theological faculties, schools and academies (čl. 65 st. 1): an `Exception` of its norm.
  The KS law has no such clause.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama
  ovog zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module
  does not decide. No clause of either act orders the norms. Hence `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0830

/-- The offices of framework čl. 18 st. 5 and KS čl. 63 st. 5. -/
inductive Office where
  /-- Rector of a public university. -/
  | rector
  /-- Director of a public college. -/
  | director
  deriving Repr, DecidableEq

/-- A candidate for rector or director of a public higher education institution in Kanton Sarajevo. -/
structure Candidate where
  /-- The office stood for. -/
  office : Office
  /-- How many times already elected to that office at the institution. -/
  elections : Nat
  /-- Meets the conditions of the office (framework čl. 18 st. 2, 4; KS čl. 63 st. 2, 4). -/
  eligible : Bool
  /-- The institution is a theological one (framework čl. 65 st. 1). -/
  theological : Bool
  deriving Repr

/-- How framework čl. 18 st. 5 'i može biti ponovo izabran' is read. -/
inductive Reading where
  /-- A possibility of re-election with no number, which cantonal law may not cut. -/
  | possibility
  /-- Re-election is not excluded; the number is left to cantonal law (at least one re-election). -/
  | notExcluded
  deriving Repr, DecidableEq

/-- Re-elections the reading guarantees, by the number of elections already held: any, or only the first. -/
def Reading.covers : Reading → Nat → Prop
  | .possibility, n => 1 ≤ n
  | .notExcluded, n => n = 1

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def ksSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Candidate :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- Framework čl. 18 st. 5: 'Rektor, odnosno direktor bira se na mandat od četiri godine i može biti ponovo izabran.'

Conditions encoded: a rector or director of a public institution (the situation type) who meets the conditions of the
office and has been elected to it before (the elections the reading covers). Exception: čl. 65 st. 1. Allowed: election
again. -/
def framework (r : Reading) : Norm Candidate Bool :=
  { source := frameworkSource "čl. 18 st. 5"
    scope := fun s => s.eligible = true ∧ r.covers s.elections
    exceptions := [frameworkTheological]
    deontic := .permission fun _ elected => elected = true }

/-- KS čl. 63 st. 5: 'na mandatni period od četiri godine sa mogućnošću još jednog izbora'.

Conditions encoded: a rector or director (the situation type) already elected twice to the office. Compliant: the person
is not elected. -/
def ksLimit : Norm Candidate Bool :=
  { source := ksSource "čl. 63 st. 5"
    scope := fun s => 2 ≤ s.elections
    deontic := .duty fun _ elected => elected = false }

/-- Witness: a full professor elected rector of a public university in Kanton Sarajevo for 2024–2028 and re-elected for
2028–2032 (a hypothetical case), who applies in the 2032 competition and meets the conditions. -/
def witness : Candidate := { office := .rector, elections := 2, eligible := true, theological := false }

/-- Both norms govern anyone eligible, elected twice, at an institution that is not theological. -/
theorem collide_third (o : Office) :
    Collide (framework .possibility) ksLimit { witness with office := o } :=
  ⟨⟨⟨rfl, show 1 ≤ 2 by decide⟩, by simp [framework, frameworkTheological, witness]⟩,
    Norm.applies_of_no_exceptions rfl (show 2 ≤ 2 by decide),
    ⟨true, rfl, Bool.noConfusion⟩⟩

/-- In the witness, on the `.possibility` reading, the framework allows the senate to elect the rector a third time; KS
čl. 63 st. 5 allows one more election after the first only, so the third is unlawful there. Different legal orders and no
deferring clause: genuine. -/
theorem conflict : GenuineConflict (framework .possibility) ksLimit :=
  ⟨witness, collide_third .rector, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for the director of a public college. -/
theorem conflict_director : GenuineConflictAt (framework .possibility) ksLimit { witness with office := .director } :=
  ⟨collide_third .director, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the `.notExcluded` reading there is no collision in any situation: the framework then guarantees only the first
re-election, which the KS law allows. -/
theorem no_collision_notExcluded (s : Candidate) : ¬ Collide (framework .notExcluded) ksLimit s := by
  intro ⟨⟨⟨_, h1⟩, _⟩, ⟨h2, _⟩, _⟩
  change s.elections = 1 at h1
  change 2 ≤ s.elections at h2
  omega

/-- Control: the first re-election collides with nothing on either reading. -/
theorem no_collision_first_reelection (r : Reading) :
    ¬ Collide (framework r) ksLimit { witness with elections := 1 } := by
  intro ⟨_, ⟨h, _⟩, _⟩
  exact absurd h (show ¬ 2 ≤ 1 by decide)

end BihLaw.Findings.Bih0830
