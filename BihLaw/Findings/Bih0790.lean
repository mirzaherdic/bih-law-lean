import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0790: re-election of a rector or college director: elected for four years 'i može biti ponovo izabran' (Okvirni zakon o visokom obrazovanju čl. 18 st. 5) vs re-election 'još jedanput' only (Zapadnohercegovački kanton Zakon o visokom obrazovanju čl. 52 st. 1)

Formalized in MH-800, on the reading of the framework the certified BIH-0326 takes; the other reading is proved to remove
the collision.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09):
* čl. 18 st. 1, 3: 'Rektora javnog univerziteta bira senat na osnovu javnog konkursa.'; the same for 'Direktora javne visoke
  škole'. st. 5: 'Rektor, odnosno direktor bira se na mandat od četiri godine i može biti ponovo izabran.'
* čl. 22: institutions, 'u skladu s odredbama ovog zakona', have the right 'izabrati svoja upravna i rukovodna tijela i
  odrediti im mandat'. čl. 63 st. 2: matters the framework does not regulate are left to the cantons.

Zakon o visokom obrazovanju (Narodne novine Županije Zapadnohercegovačke 10/09; no amending act found):
* čl. 52 st. 1: 'Rektora sveučilišta i ravnatelja visoke škole bira senat na temelju javnog natječaja, na mandat od četiri
  godine, i mogu biti ponovo izabrani još jedanput.'
* čl. 51 st. 2–3: who may be elected (a full professor; for a college a person who may teach there).

Modelling choices.
* Situation: a public university (college) under the ŽZH law electing its rector (director), and a candidate: how many times
  already elected to that office there under this law, and whether the conditions of the office are met (framework čl. 18
  st. 2, 4; ŽZH čl. 51 st. 2, 3; one flag, the witness meets both). Framework čl. 18 speaks of public institutions in
  st. 1–4, so private ones are left out of the situation type, for both norms alike.
* Conduct: whether the senate elects the candidate (`Bool`).
* 'ponovo izabrani još jedanput' allows one election after the first and excludes a third. It is written as a prohibition of
  an election beyond the second. Unlike the ZDK law (BIH-0701) it does not speak of consecutive mandates, so a break does
  not matter.
* The framework (`Reading`), the finding's main doubt:
  - `.possibility`, on which the theorem rests: re-election is allowed with no number. The framework counts where it means
    to (čl. 33 st. 1: 'bez mogućnosti reizbora'), and čl. 22 gives its right to the institutions, not to the canton, and only
    'u skladu s odredbama ovog zakona'.
  - `.notExcluded`: re-election is only not excluded, how often is left below. Then the first re-election is all it
    guarantees, and `no_collision_notExcluded` proves there is no collision anywhere.
* ŽZH čl. 6 tač. a lets institutions fix the mandate of their bodies; čl. 52 st. 1 is the special rule for these two offices.
* ŽZH čl. 154 st. 3 (mandates begun before the law) concerns Sveučilište u Mostaru only; the witness has all its elections
  under 10/09.
* Theological institutions are outside both laws (framework čl. 65 st. 1, ŽZH čl. 160): an `Exception` of each norm.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama
  ovog zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module
  does not decide. No clause of either act orders the norms: the ŽZH law does not name the framework law, and framework
  čl. 63 st. 2 leaves to the cantons only what the framework does not regulate. Hence `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0790

/-- The offices of framework čl. 18 st. 5 and ŽZH čl. 52 st. 1. -/
inductive Office where
  /-- Rector of a public university. -/
  | rector
  /-- Director of a public college ('ravnatelj visoke škole'). -/
  | director
  deriving Repr, DecidableEq

/-- A candidate for rector or director of a public higher education institution under the ŽZH law. -/
structure Candidate where
  /-- The office stood for. -/
  office : Office
  /-- How many times already elected to that office at the institution, under 10/09. -/
  elections : Nat
  /-- Meets the conditions of the office (framework čl. 18 st. 2, 4; ŽZH čl. 51 st. 2, 3). -/
  eligible : Bool
  /-- The institution is a theological faculty, school or academy. -/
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

def zzhSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Narodne novine Županije Zapadnohercegovačke 10/09",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Candidate :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- ŽZH čl. 160: 'Odredbe ovog Zakona ne odnose se na teološke fakultete, visoke teološke škole i teološke akademije.' -/
def zzhTheological : Exception Candidate :=
  { source := zzhSource "čl. 160", holds := fun s => s.theological = true }

/-- Framework čl. 18 st. 5: 'Rektor, odnosno direktor bira se na mandat od četiri godine i može biti ponovo izabran.'

Conditions encoded: a rector or director of a public institution (the situation type) who meets the conditions of the
office and has been elected to it before (the elections the reading covers). Exception: čl. 65 st. 1. Allowed: election
again. -/
def framework (r : Reading) : Norm Candidate Bool :=
  { source := frameworkSource "čl. 18 st. 5"
    scope := fun s => s.eligible = true ∧ r.covers s.elections
    exceptions := [frameworkTheological]
    deontic := .permission fun _ elected => elected = true }

/-- ŽZH čl. 52 st. 1: 'na mandat od četiri godine, i mogu biti ponovo izabrani još jedanput'.

Conditions encoded: a rector or director (the situation type) already elected twice to the office. Exception: čl. 160.
Compliant: the person is not elected. -/
def zzhLimit : Norm Candidate Bool :=
  { source := zzhSource "čl. 52 st. 1"
    scope := fun s => 2 ≤ s.elections
    exceptions := [zzhTheological]
    deontic := .duty fun _ elected => elected = false }

/-- Witness: a full professor elected rector of a public university under the ŽZH law in 2018 and re-elected in 2022 (a
hypothetical case), who applies in the 2026 competition and meets the conditions. -/
def witness : Candidate := { office := .rector, elections := 2, eligible := true, theological := false }

/-- Both norms govern anyone eligible, elected twice, at an institution that is not theological. -/
theorem collide_third (o : Office) :
    Collide (framework .possibility) zzhLimit { witness with office := o } :=
  ⟨⟨⟨rfl, show 1 ≤ 2 by decide⟩, by simp [framework, frameworkTheological, witness]⟩,
    ⟨show 2 ≤ 2 by decide, by simp [zzhLimit, zzhTheological, witness]⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩

/-- In the witness, on the `.possibility` reading, the framework allows the senate to elect the rector a third time; ŽZH
čl. 52 st. 1 allows one more election after the first only, so the third is unlawful there. Different legal orders and no
deferring clause: genuine. -/
theorem conflict : GenuineConflict (framework .possibility) zzhLimit :=
  ⟨witness, collide_third .rector, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for the director of a public college. -/
theorem conflict_director : GenuineConflictAt (framework .possibility) zzhLimit { witness with office := .director } :=
  ⟨collide_third .director, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the `.notExcluded` reading there is no collision in any situation: the framework then guarantees only the first
re-election, which the ŽZH law allows. -/
theorem no_collision_notExcluded (s : Candidate) : ¬ Collide (framework .notExcluded) zzhLimit s := by
  intro ⟨⟨⟨_, h1⟩, _⟩, ⟨h2, _⟩, _⟩
  change s.elections = 1 at h1
  change 2 ≤ s.elections at h2
  omega

/-- Control: the first re-election collides with nothing on either reading. -/
theorem no_collision_first_reelection (r : Reading) :
    ¬ Collide (framework r) zzhLimit { witness with elections := 1 } := by
  intro ⟨_, ⟨h, _⟩, _⟩
  exact absurd h (show ¬ 2 ≤ 1 by decide)

end BihLaw.Findings.Bih0790
