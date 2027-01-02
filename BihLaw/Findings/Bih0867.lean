import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0867: re-election of a rector or college director: elected for four years 'i može biti ponovo izabran' (Okvirni zakon o visokom obrazovanju čl. 18 st. 5) vs re-election 'još jedanput' only (Kanton 10 Zakon o visokom obrazovanju čl. 56 st. 1)

Formalized in MH-3028, on the reading of the framework the certified BIH-0326 and BIH-0790 take; the other reading is proved
to remove the collision.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09):
* čl. 18 st. 1, 3: 'Rektora javnog univerziteta bira senat na osnovu javnog konkursa.'; the same for 'Direktora javne visoke
  škole'. st. 5: 'Rektor, odnosno direktor bira se na mandat od četiri godine i može biti ponovo izabran.'
* čl. 22: institutions, 'u skladu s odredbama ovog zakona', have the right 'izabrati svoja upravna i rukovodna tijela i
  odrediti im mandat'.

Zakon o visokom obrazovanju (Narodne novine Hercegbosanske županije 9/09; no amending act found):
* čl. 56 st. 1: 'Rektora sveučilišta i ravnatelja/dekana visoke škole bira senat na temelju javnog natječaja, na mandat od
  četiri godine i mogu biti ponovo izabrani još jedanput.'
* čl. 55 st. 2, 3: who may be elected. čl. 156 st. 1 tač. a: a fine where the appointment is contrary to čl. 56.

Modelling choices.
* Situation: a public institution under the Kanton 10 law electing its rector (director), and a candidate. Framework čl. 18
  st. 1 to 4 speaks of public institutions, so private ones are left out of the situation type, for both norms alike.
* Conduct: whether the senate elects the candidate.
* 'ponovo izabrani još jedanput' allows one election after the first and excludes a third. It does not speak of consecutive
  mandates, so a break does not matter.
* The framework (`Reading`), the finding's main doubt:
  - `.possibility`, on which the theorem rests: re-election is allowed with no number. The framework counts where it means
    to (čl. 33 st. 1: 'bez mogućnosti reizbora'), and čl. 22 gives its right to the institutions, not to the canton.
  - `.notExcluded`: re-election is only not excluded, how often is left below. Then the first re-election is all it
    guarantees, and `no_collision_notExcluded` proves there is no collision anywhere.
* Kanton 10 čl. 6 tač. a lets institutions fix the mandate of their bodies; čl. 56 st. 1 is the special rule for these two
  offices. Čl. 157 st. 3 (mandates begun before the law) concerns the Sveučilište u Mostaru only; the witness has all its
  elections under 9/09.
* Whom the cantonal law governs: institutions in the canton, and those the canton (co-)founded elsewhere (čl. 1, čl. 2 st. 1);
  taken as given in the situation type. Theological institutions are outside both laws (framework čl. 65 st. 1, Kanton 10
  čl. 163). Several public founders may agree which laws apply to their institution (čl. 15 st. 5; for the Sveučilište u
  Mostaru čl. 157 st. 6). Each is an `Exception`; the witness has neither.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama
  ovog zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module
  does not decide. No clause of either act orders the norms: the Kanton 10 law does not name the framework law, and
  framework čl. 63 st. 2 leaves to the cantons only what the framework does not regulate. Hence `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0867

/-- The offices of framework čl. 18 st. 5 and Kanton 10 čl. 56 st. 1. -/
inductive Office where
  /-- Rector of a public university. -/
  | rector
  /-- Director of a public college ('ravnatelj/dekan visoke škole'). -/
  | director
  deriving Repr, DecidableEq

/-- A candidate for rector or director of a public higher education institution under the Kanton 10 law. -/
structure Candidate where
  /-- The office stood for. -/
  office : Office
  /-- How many times already elected to that office at the institution, under 9/09. -/
  elections : Nat
  /-- Meets the conditions of the office (framework čl. 18 st. 2, 4; Kanton 10 čl. 55 st. 2, 3). -/
  eligible : Bool
  /-- The institution is a theological faculty, school or academy. -/
  theological : Bool
  /-- Its public founders agreed that other laws than this one apply to it (Kanton 10 čl. 15 st. 5, čl. 157 st. 6). -/
  otherLawAgreed : Bool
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

def k10Source (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Narodne novine Hercegbosanske županije 9/09",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Candidate :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- Kanton 10 čl. 163: 'Odredbe ovog Zakona ne odnose se na teološke fakultete, visoke teološke škole i teološke akademije.' -/
def k10Theological : Exception Candidate :=
  { source := k10Source "čl. 163", holds := fun s => s.theological = true }

/-- Kanton 10 čl. 15 st. 5: 'sporazumom osnivači (suosnivači) mogu odrediti koji će se zakonski propisi primjenjivati na tu
visokoškolsku ustanovu, bez obzira na njezino sjedište'; čl. 157 st. 6 says the same for the Sveučilište u Mostaru. -/
def k10Agreement : Exception Candidate :=
  { source := k10Source "čl. 15 st. 5", holds := fun s => s.otherLawAgreed = true }

/-- Framework čl. 18 st. 5: 'Rektor, odnosno direktor bira se na mandat od četiri godine i može biti ponovo izabran.'

Conditions encoded: a rector or director of a public institution (the situation type) who meets the conditions of the
office and has been elected to it before (the elections the reading covers). Exception: čl. 65 st. 1. Allowed: election
again. -/
def framework (r : Reading) : Norm Candidate Bool :=
  { source := frameworkSource "čl. 18 st. 5"
    scope := fun s => s.eligible = true ∧ r.covers s.elections
    exceptions := [frameworkTheological]
    deontic := .permission fun _ elected => elected = true }

/-- Kanton 10 čl. 56 st. 1: 'na mandat od četiri godine i mogu biti ponovo izabrani još jedanput'.

Conditions encoded: a rector or director (the situation type) already elected twice to the office. Exceptions: čl. 163,
čl. 15 st. 5. Compliant: the person is not elected. -/
def k10Limit : Norm Candidate Bool :=
  { source := k10Source "čl. 56 st. 1"
    scope := fun s => 2 ≤ s.elections
    exceptions := [k10Theological, k10Agreement]
    deontic := .duty fun _ elected => elected = false }

/-- Witness: a full professor elected rector of a public university under the Kanton 10 law in 2018 and re-elected in 2022
(a hypothetical case), who applies in the 2026 competition and meets the conditions. -/
def witness : Candidate :=
  { office := .rector, elections := 2, eligible := true, theological := false, otherLawAgreed := false }

/-- Both norms govern the witness, whichever of the two offices it is. -/
theorem collide_third (o : Office) :
    Collide (framework .possibility) k10Limit { witness with office := o } :=
  ⟨⟨⟨rfl, show 1 ≤ 2 by decide⟩, by simp [framework, frameworkTheological, witness]⟩,
    ⟨show 2 ≤ 2 by decide, by simp [k10Limit, k10Theological, k10Agreement, witness]⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩

/-- In the witness, on the `.possibility` reading, the framework allows the senate to elect the rector a third time; Kanton
10 čl. 56 st. 1 allows one more election after the first only, so the third is unlawful there. Different legal orders and no
deferring clause: genuine. -/
theorem conflict : GenuineConflict (framework .possibility) k10Limit :=
  ⟨witness, collide_third .rector, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for the director of a public college. -/
theorem conflict_director : GenuineConflictAt (framework .possibility) k10Limit { witness with office := .director } :=
  ⟨collide_third .director, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the `.notExcluded` reading there is no collision in any situation: the framework then guarantees only the first
re-election, which the Kanton 10 law allows. -/
theorem no_collision_notExcluded (s : Candidate) : ¬ Collide (framework .notExcluded) k10Limit s := by
  intro ⟨⟨⟨_, h1⟩, _⟩, ⟨h2, _⟩, _⟩
  change s.elections = 1 at h1
  change 2 ≤ s.elections at h2
  omega

/-- Control: the first re-election collides with nothing on either reading. -/
theorem no_collision_first_reelection (r : Reading) :
    ¬ Collide (framework r) k10Limit { witness with elections := 1 } := by
  intro ⟨_, ⟨h, _⟩, _⟩
  exact absurd h (show ¬ 2 ≤ 1 by decide)

end BihLaw.Findings.Bih0867
