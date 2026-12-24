import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0781, cross-check (MH-1135)

Second formalization, written without reading `BihLaw.Findings.Bih0781` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1135 and the text in `corpus/` of the Okvirni zakon o osnovnom i
srednjem obrazovanju u BiH (18/03, "OZ") and the Zakon o odgoju i obrazovanju u osnovnoj školi of Županija
Zapadnohercegovačka (20/17, 11/24, "ZOŠ").

The OZ binds the canton: čl. 1 st. 16 obliges the education authorities of the cantons and the schools to "primjenjivati
i poštivati principe i norme utvrđene ovim zakonom", and čl. 59 st. 3 has cantonal laws brought into line with it. No
clause of either act lets the cantonal rule prevail; the two are of different legal orders.

**The years.** OZ čl. 16 st. 2 fixes the calendar year in which compulsory education begins: the first in which the child
is six by 1 April. ZOŠ čl. 44 st. 1 enrols whoever is six by 31 August. A child who turns six from 2 April to 31 August
therefore starts a year earlier in the canton. OZ čl. 16 st. 4 allows that only on the parents' initiative or with
their consent, by a decision of the authority. ZOŠ asks for neither and fines the parent who does not enrol (čl. 102
st. 3).
-/

namespace BihLaw.Findings.Bih0781CrossCheck

open BihLaw

/-- When in the current calendar year the child turns six (or whether it did before, or will only later). -/
inductive Six where
  | beforeThisYear
  /-- 1 January to 1 April -/
  | byApril1
  /-- 2 April to 31 August -/
  | april2ToAugust31
  | afterAugust31
  deriving DecidableEq, Repr

/-- A child who has not started school, in the enrolment for the current year. -/
structure Situation where
  six : Six
  /-- the parents proposed the early start or agree to it -/
  parentsWantEarly : Bool
  /-- the education authority allowed the start one year earlier (after consultations, in the child's best interest) -/
  earlyAllowed : Bool
  /-- the enrolment is put off this year, on a reason of the minister's rulebook -/
  putOffNow : Bool
  deriving DecidableEq, Repr

/-- Whether the child is enrolled in the first grade for this year. -/
abbrev Conduct := Bool

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 18/03", article }

def zzh (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o odgoju i obrazovanju u osnovnoj školi"
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24", article }

/-- OZ čl. 16 st. 2: "Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava šest godina
života". For a child not six by 1 April of this year, compulsory education does not begin this year. The exception is
st. 4: "Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz konsultacije …, mogu dozvoliti jednu
godinu ranijeg ili odgođenog početka obaveznog obrazovanja, ukoliko je to u najboljem interesu djeteta". That an
earlier start needs this decision shows that st. 2 is not a mere minimum. -/
def startsByApril : Norm Situation Conduct :=
  { source := okvirni "čl. 16 st. 2"
    enacted := 20030701
    scope := fun s => s.six = .april2ToAugust31 ∨ s.six = .afterAugust31
    exceptions := [{ source := okvirni "čl. 16 st. 4"
                     holds := fun s => s.parentsWantEarly = true ∧ s.earlyAllowed = true }]
    deontic := .duty fun _ enrolled => enrolled = false }

/-- ZOŠ čl. 44 st. 1: "U prvi razred osnovne škole upisuju se djeca koja do 31. kolovoza tekuće godine imaju navršenih
šest godina života"; čl. 45 st. 1: "Roditelji/skrbnici su dužni u propisanom roku upisati dijete u osnovnu školu"; čl.
102 st. 3 fines the parent "koji bez opravdanog razloga ne upiše dijete u školu". Čl. 14 st. 2 has the age 'u pravilu'
from six. The exception is čl. 44 st. 2, the "razloge zbog kojih se može odgoditi upis u toj godini". -/
def enrolByAugust : Norm Situation Conduct :=
  { source := zzh "čl. 44 st. 1; čl. 45 st. 1; čl. 102 st. 3"
    enacted := 20171124
    scope := fun s => s.six ≠ .afterAugust31
    exceptions := [{ source := zzh "čl. 44 st. 2", holds := fun s => s.putOffNow = true }]
    deontic := .duty fun _ enrolled => enrolled = true }

/-- Six in June, no wish of the parents for an early start, no reason to put the enrolment off. -/
def witness : Situation :=
  { six := .april2ToAugust31, parentsWantEarly := false, earlyAllowed := false
    putOffNow := false }

/-- Witness: a child turns six in June. Under the OZ its compulsory education begins next year, as it was not six by 1
April and the parents neither proposed nor accepted an earlier start. Under the ZOŠ it is six by 31 August, so it is
enrolled this year and the parents must enrol it. -/
theorem conflict : GenuineConflict startsByApril enrolByAugust := by
  refine ⟨witness, ⟨⟨Or.inl rfl, ?_⟩, ⟨by simp [enrolByAugust, witness], ?_⟩, ?_⟩,
    unsettled_of_order_ne (by simp [startsByApril, enrolByAugust, okvirni, zzh]) id id⟩
  · intro e he
    simp only [startsByApril, List.mem_singleton] at he
    subst he
    simp [witness]
  · intro e he
    simp only [enrolByAugust, List.mem_singleton] at he
    subst he
    simp [witness]
  · intro c ⟨h₁, h₂⟩
    exact Bool.noConfusion (Eq.trans (Eq.symm h₁) h₂)

/-- Control: where the authority allowed the earlier start the parents want, nothing collides. -/
theorem no_conflict_when_allowed {s : Situation} (hp : s.parentsWantEarly = true) (ha : s.earlyAllowed = true) :
    ¬ GenuineConflictAt startsByApril enrolByAugust s :=
  not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, hp, ha⟩)

/-- Control: for a child six by 1 April the two dates agree. -/
theorem no_conflict_by_april {s : Situation} (h : s.six = .byApril1) :
    ¬ GenuineConflictAt startsByApril enrolByAugust s := by
  intro hg
  have hs := hg.1.1.1
  simp [startsByApril, h] at hs

end BihLaw.Findings.Bih0781CrossCheck
