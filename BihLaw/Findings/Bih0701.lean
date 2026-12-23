import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0701: re-election of a rector or college director: elected for four years 'i može biti ponovo izabran' (Okvirni zakon o visokom obrazovanju čl. 18 st. 5) vs at most two consecutive mandates in the same institution (Zeničko-dobojski kanton Zakon o visokom obrazovanju čl. 58 st. 2)

Formalized in MH-748, on a stated reading of the framework (below), the one taken by the certified BIH-0326; the other
reading is proved to remove the collision.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09; the corpus text is 59/07
with 59/09 applied by hand; 59/09 changed only čl. 6 and čl. 61):
* čl. 18 st. 1, 3: 'Rektora javnog univerziteta bira senat na osnovu javnog konkursa.'; the same for 'Direktora javne visoke
  škole'. st. 5: 'Rektor, odnosno direktor bira se na mandat od četiri godine i može biti ponovo izabran.'
* čl. 22 indent 1: institutions, 'u skladu s odredbama ovog zakona', have the right 'izabrati svoja upravna i rukovodna
  tijela i odrediti im mandat'. čl. 63 st. 2: matters the framework does not regulate are left to the cantons.

Zakon o visokom obrazovanju (Službene novine Zeničko-dobojskog kantona 12/22, 15/24 – autentično tumačenje, 5/25, 12/26,
19/26; the amending laws applied to 12/22 in corpus, no official consolidated text):
* čl. 58 st. 1: 'Rektora javnog univerziteta i direktora javne visoke škole bira i konačno imenuje senat na osnovu javnog
  konkursa na mandat od četiri godine, i može biti ponovo izabran.' st. 2: 'Ista osoba se može imenovati na dva uzastopna
  mandata u istoj visokoškolskoj ustanovi.'
* čl. 157 st. 2: 'Tekući mandati organa rukovođenja iz stava (1) ovog člana, računaju se kao prvi mandat, i iste osobe mogu
  biti ponovo birane na iste funkcije ukoliko ispunjavaju uslove predviđene odredbama ovog zakona.'

Modelling choices.
* Situation: a public university (college) in the canton electing its rector (director), and a candidate: the mandates in
  that office at that institution held without a break up to this election (`run`; a mandate running when 12/22 entered
  into force counts as the first, čl. 157 st. 2), the mandates held there before an earlier break (`beforeBreak`), and
  whether the candidate meets the conditions of the office (framework čl. 18 st. 2, 4; ZDK čl. 57 st. 2; one flag, the
  witness meets both).
* Conduct: whether the senate elects the candidate (`Bool`).
* ZDK čl. 58 st. 2 read as a cap: two consecutive mandates and no third. St. 1 already allows re-election, so st. 2 says
  something only if it limits it; and čl. 157 st. 2 counts the running mandate 'kao prvi mandat', which matters only
  under a cap. It is written as a prohibition of a third consecutive mandate; after a break it does not apply.
* The framework reading (`Reading`), the finding's main doubt:
  - `.possibility` (the conflict rests on it): re-election is allowed with no number. The framework counts where it means
    to (čl. 33 st. 1: 'bez mogućnosti reizbora'), and čl. 22 gives its right to the institutions and only 'u skladu s
    odredbama ovog zakona'.
  - `.notExcluded`: re-election is only not excluded, how often is left below (čl. 63 st. 2). Then the first re-election
    is all it guarantees, and `no_collision_notExcluded` proves there is no collision anywhere.
* ZDK čl. 62 st. 7 (one dismissed before the end of a mandate may not hold the office again) is another rule; the witness
  completed both mandates.
* Theological institutions are outside both laws (framework čl. 65 st. 1, ZDK čl. 154 st. 1): an `Exception` of each norm.
* ZDK čl. 155 applies the framework to 'pitanja koja nisu bliže uređena ovim zakonom'; the ZDK law regulates this one, so
  čl. 155 is no clause by which it yields.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama
  ovog zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module
  does not decide (as in the certified BIH-0280, BIH-0325, BIH-0326 and BIH-0327). Two legal orders and no clause of
  either act by which one norm yields to the other: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0701

/-- The offices of framework čl. 18 st. 5 and ZDK čl. 58. -/
inductive Office where
  /-- Rector of a public university. -/
  | rector
  /-- Director of a public college (visoka škola). -/
  | director
  deriving Repr, DecidableEq

/-- A candidate for rector or director of a public higher education institution in the canton. -/
structure Candidate where
  /-- The office stood for. -/
  office : Office
  /-- Mandates in this office at this institution held without a break up to this election ('uzastopna mandata'). -/
  run : Nat
  /-- Mandates in this office at this institution held before an earlier break. -/
  beforeBreak : Nat
  /-- Meets the conditions of the office (framework čl. 18 st. 2, 4; ZDK čl. 57 st. 2). -/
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

/-- Re-elections the reading guarantees, by the number of mandates already held: any, or only the first. -/
def Reading.covers : Reading → Nat → Prop
  | .possibility, n => 1 ≤ n
  | .notExcluded, n => n = 1

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def zdkSource (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Zeničko-dobojskog kantona 12/22, 15/24 – autentično tumačenje, 5/25, 12/26, 19/26",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Candidate :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- ZDK čl. 154 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def zdkTheological : Exception Candidate :=
  { source := zdkSource "čl. 154 st. 1", holds := fun s => s.theological = true }

/-- Outside theological institutions the framework's exception does not hold. -/
theorem not_frameworkTheological {s : Candidate} (h : s.theological = false) :
    ∀ e ∈ [frameworkTheological], ¬ e.holds s := by
  intro e he
  cases List.mem_singleton.mp he
  intro (ht : s.theological = true)
  exact Bool.noConfusion (h.symm.trans ht)

/-- Outside theological institutions the cantonal law's exception does not hold. -/
theorem not_zdkTheological {s : Candidate} (h : s.theological = false) :
    ∀ e ∈ [zdkTheological], ¬ e.holds s := by
  intro e he
  cases List.mem_singleton.mp he
  intro (ht : s.theological = true)
  exact Bool.noConfusion (h.symm.trans ht)

/-- Framework čl. 18 st. 5: 'Rektor, odnosno direktor bira se na mandat od četiri godine i može biti ponovo izabran.'

Conditions encoded: a rector or director of a public institution (the situation type) who meets the conditions of the
office and has held it before (the mandates the reading covers). Exception: čl. 65. Allowed: election again. -/
def framework (r : Reading) : Norm Candidate Bool :=
  { source := frameworkSource "čl. 18 st. 5"
    scope := fun s => s.eligible = true ∧ r.covers (s.run + s.beforeBreak)
    exceptions := [frameworkTheological]
    deontic := .permission fun _ elected => elected = true }

/-- ZDK čl. 58 st. 2: 'Ista osoba se može imenovati na dva uzastopna mandata u istoj visokoškolskoj ustanovi.'

Conditions encoded: a person who has just held the office at the same institution for two consecutive mandates.
Exception: čl. 154 st. 1. Compliant: the person is not elected. -/
def zdkLimit : Norm Candidate Bool :=
  { source := zdkSource "čl. 58 st. 2"
    scope := fun s => 2 ≤ s.run
    exceptions := [zdkTheological]
    deontic := .duty fun _ elected => elected = false }

/-- Witness: a full professor elected rector of a public university in the canton in 2023 and re-elected in 2027 (a
hypothetical case; both mandates under 12/22), who applies in the 2031 competition and meets the conditions. -/
def witness : Candidate :=
  { office := .rector, run := 2, beforeBreak := 0, eligible := true, theological := false }

/-- In the witness, on the `.possibility` reading, the framework allows the senate to elect the rector for a third
mandate; ZDK čl. 58 st. 2 allows two consecutive mandates only, so the third is unlawful there. Different legal orders
and no deferring clause: genuine. -/
theorem conflict : GenuineConflict (framework .possibility) zdkLimit :=
  ⟨witness, ⟨⟨⟨rfl, show 1 ≤ 2 by decide⟩, not_frameworkTheological rfl⟩,
    ⟨show 2 ≤ 2 by decide, not_zdkTheological rfl⟩, ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for the director of a public college. -/
theorem conflict_director : GenuineConflict (framework .possibility) zdkLimit :=
  ⟨{ witness with office := .director }, ⟨⟨⟨rfl, show 1 ≤ 2 by decide⟩, not_frameworkTheological rfl⟩,
    ⟨show 2 ≤ 2 by decide, not_zdkTheological rfl⟩, ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the `.notExcluded` reading there is no collision in any situation: the framework then guarantees only the first
re-election, which the ZDK law allows. -/
theorem no_collision_notExcluded (s : Candidate) : ¬ Collide (framework .notExcluded) zdkLimit s := by
  intro ⟨⟨⟨_, h1⟩, _⟩, ⟨h2, _⟩, _⟩
  change s.run + s.beforeBreak = 1 at h1
  change 2 ≤ s.run at h2
  omega

/-- Control: the first re-election collides with nothing on either reading. -/
theorem no_collision_first_reelection (r : Reading) :
    ¬ Collide (framework r) zdkLimit { witness with run := 1 } := by
  intro ⟨_, ⟨h, _⟩, _⟩
  exact absurd h (show ¬ 2 ≤ 1 by decide)

/-- Control: a former rector of two mandates who stands again after a break is outside the ZDK limit ('uzastopna'). -/
theorem no_collision_after_break (r : Reading) :
    ¬ Collide (framework r) zdkLimit { witness with run := 0, beforeBreak := 2 } := by
  intro ⟨_, ⟨h, _⟩, _⟩
  exact absurd h (show ¬ 2 ≤ 0 by decide)

end BihLaw.Findings.Bih0701
