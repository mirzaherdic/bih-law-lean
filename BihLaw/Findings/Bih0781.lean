import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0781: School-starting age: compulsory education begins in the calendar year in which the child turns six by 1 April, one year earlier only on the parents' initiative or with their consent (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16 st. 2, 4) vs Županija Zapadnohercegovačka enrols in the first grade the children who are six by 31 August of the current year, obliges parents to enrol the child and fines a parent who does not (Zakon o odgoju i obrazovanju u osnovnoj školi čl. 44 st. 1, čl. 45 st. 1, čl. 102 st. 3)

Formalized in MH-798. The cantonal act is read in 20/17 with 11/24 applied (corpus `meta.json`).

Okvirni zakon čl. 16 st. 2: 'Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava
šest godina života i traje bez prekida …'. st. 4: 'Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja
i uz konsultacije s drugim stručnim i nadležnim institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka
obaveznog obrazovanja, ukoliko je to u najboljem interesu djeteta.'

Zakon o odgoju i obrazovanju u osnovnoj školi čl. 44 st. 1: 'U prvi razred osnovne škole upisuju se djeca koja do 31.
kolovoza tekuće godine imaju navršenih šest godina života.' st. 2: the minister's rulebook prescribes, among others,
'razloge zbog kojih se može odgoditi upis u toj godini'. čl. 45 st. 1: 'Roditelji/skrbnici su dužni u propisanom roku
upisati dijete u osnovnu školu …'. čl. 102 st. 3: a fine for the parent 'koji bez opravdanog razloga ne upiše dijete u
školu'.

Modelling choices.
* Situation: a child living in the canton, not yet enrolled in a primary school, and the calendar year `year` whose
  enrolment is in question: the date of birth, whether the competent education authority has allowed an earlier start
  (framework čl. 16 st. 4), and whether the enrolment of that year was deferred (ŽZH čl. 44 st. 2).
* Conduct: whether the child is enrolled in the first grade and begins compulsory education in `year` (`Bool`).
* Reading of framework čl. 16 st. 2 (the cut-off reading, as in BIH-0258 and BIH-0289): compulsory education begins in
  the first calendar year by whose 1 April the child has turned six. For a child whose sixth birthday falls after 1 April
  of `year` that is `year + 1`; beginning in `year` is the 'jednu godinu ranijeg … početka' of st. 4, lawful only when an
  authority allowed it. St. 4 is the `Exception`, written for every permission: its other conditions are left out, which
  only narrows the framework norm.
* The cantonal duty joins čl. 44 st. 1 (who is enrolled this year) and čl. 45 st. 1 (the parents must enrol); čl. 102
  st. 3 shows it is a duty. The 'propisani rok' says when in the year, not which children.
* čl. 44 st. 2 leaves the grounds of a deferral to a rulebook not in corpus. The deferral is an `Exception` whatever its
  ground, so the theorem does not depend on the rulebook: in the witness there is none. If that rulebook deferred every
  child born after 1 April, the collision would go away in practice; the act does not say so. The fine's 'bez opravdanog
  razloga' concerns the sanction, not the duty.
* Binding force: framework čl. 1 st. 16 ('obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom')
  and čl. 59 st. 3. Whether the State could bind the cantons in education is a constitutional question this module does
  not decide; no clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0781

/-- A child living in the canton, not yet enrolled in school, and the calendar year of the enrolment in question. -/
structure Child where
  year : Nat
  birthYear : Nat
  /-- Month (1–12) and day of birth. -/
  birthMonth : Nat
  birthDay : Nat
  /-- The competent education authority has allowed a start one year earlier (framework čl. 16 st. 4). -/
  earlyStartAllowed : Bool
  /-- The child's enrolment in `year` was deferred on a ground of the minister's rulebook (ŽZH čl. 44 st. 2). -/
  deferred : Bool
  deriving Repr

/-- The child has turned six by the given month and day of `year` (that day included). -/
def Child.sixBy (c : Child) (month day : Nat) : Prop :=
  c.birthYear + 6 < c.year ∨
    (c.birthYear + 6 = c.year ∧ (c.birthMonth < month ∨ (c.birthMonth = month ∧ c.birthDay ≤ day)))

instance (c : Child) (m d : Nat) : Decidable (c.sixBy m d) := by unfold Child.sixBy; infer_instance

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03",
    article := article }

def zzhSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o odgoju i obrazovanju u osnovnoj školi",
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24",
    article := article }

/-- Framework čl. 16 st. 4: '… mogu dozvoliti jednu godinu ranijeg ili odgođenog početka obaveznog obrazovanja …'.
Written for every permission of an earlier start. -/
def earlierStartPermitted : Exception Child :=
  { source := frameworkSource "čl. 16 st. 4"
    holds := fun c => c.earlyStartAllowed = true }

/-- Framework čl. 16 st. 2: 'Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava
šest godina života', on the cut-off reading.

Conditions encoded: the child turns six in `year`, after 1 April, so its compulsory education begins in `year + 1`.
Exception: an authority's permission of an earlier start (st. 4). Compliant: the child does not begin in `year`. -/
def frameworkStart : Norm Child Bool :=
  { source := frameworkSource "čl. 16 st. 2"
    scope := fun c => c.birthYear + 6 = c.year ∧ ¬ c.sixBy 4 1
    exceptions := [earlierStartPermitted]
    deontic := .duty fun _ enrol => enrol = false }

/-- ŽZH čl. 44 st. 2: '… razloge zbog kojih se može odgoditi upis u toj godini … propisuju se pravilnikom kojeg donosi
ministar.' Written for every deferral, whatever its ground. -/
def deferral : Exception Child :=
  { source := zzhSource "čl. 44 st. 2"
    holds := fun c => c.deferred = true }

/-- ŽZH čl. 44 st. 1 with čl. 45 st. 1: 'U prvi razred osnovne škole upisuju se djeca koja do 31. kolovoza tekuće godine
imaju navršenih šest godina života.'; 'Roditelji/skrbnici su dužni u propisanom roku upisati dijete u osnovnu školu'.

Conditions encoded: the child has turned six by 31 August of `year` (not yet enrolled: the situation type). Exception:
a deferral (st. 2). Compliant: the child is enrolled in `year`. -/
def zzhEnrolment : Norm Child Bool :=
  { source := zzhSource "čl. 44 st. 1"
    scope := fun c => c.sixBy 8 31
    exceptions := [deferral]
    deontic := .duty fun _ enrol => enrol = true }

/-- Witness: a child born on 15 May 2020 lives in Široki Brijeg. The enrolment of 2026 is in question; the parents asked
for nothing, no authority allowed an earlier start, and the enrolment was not deferred. -/
def witness : Child :=
  { year := 2026, birthYear := 2020, birthMonth := 5, birthDay := 15, earlyStartAllowed := false, deferred := false }

theorem framework_applies : frameworkStart.applies witness := by
  refine ⟨⟨rfl, by decide⟩, ?_⟩
  intro e he
  simp only [frameworkStart, List.mem_singleton] at he
  subst he
  simp [earlierStartPermitted, witness]

theorem zzh_applies : zzhEnrolment.applies witness := by
  refine ⟨by show witness.sixBy 8 31; decide, ?_⟩
  intro e he
  simp only [zzhEnrolment, List.mem_singleton] at he
  subst he
  simp [deferral, witness]

/-- In the witness both norms govern. On 1 April 2026 the child is five, so under the framework compulsory education
begins in 2027 and a start in 2026 needs a permission, which there is not. Under the cantonal law the child is six
before 31 August 2026, so the parents must enrol it in 2026. No conduct honours both. Different legal orders and no
deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkStart zzhEnrolment :=
  ⟨witness, ⟨framework_applies, zzh_applies, fun c ⟨h1, h2⟩ => by
      simp only at h1 h2; rw [h1] at h2; exact Bool.noConfusion h2⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a child born on 15 February 2020 is six by 1 April 2026; both acts begin its schooling in 2026. -/
theorem no_collision_february : ¬ Collide frameworkStart zzhEnrolment { witness with birthMonth := 2 } := by
  intro ⟨⟨⟨_, h⟩, _⟩, _⟩
  exact h (by decide)

/-- Control: a child born on 15 October 2020 turns six after 31 August 2026; the cantonal duty does not govern it. -/
theorem no_collision_october : ¬ Collide frameworkStart zzhEnrolment { witness with birthMonth := 10 } := by
  intro ⟨_, ⟨h, _⟩, _⟩
  revert h
  show ¬ Child.sixBy { witness with birthMonth := 10 } 8 31
  decide

/-- Control: with an authority's permission of an earlier start the framework norm does not govern. -/
theorem no_collision_permitted (c : Child) (h : c.earlyStartAllowed = true) :
    ¬ Collide frameworkStart zzhEnrolment c :=
  not_collide_of_defeated_left ⟨earlierStartPermitted, List.mem_singleton.mpr rfl, h⟩

/-- Control: where the enrolment was deferred the cantonal duty does not govern. -/
theorem no_collision_deferred (c : Child) (h : c.deferred = true) :
    ¬ Collide frameworkStart zzhEnrolment c :=
  not_collide_of_defeated_right ⟨deferral, List.mem_singleton.mpr rfl, h⟩

end BihLaw.Findings.Bih0781
