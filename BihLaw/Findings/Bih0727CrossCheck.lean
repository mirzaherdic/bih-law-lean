import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0727, cross-check (MH-1121)

Second formalization, written without reading `BihLaw.Findings.Bih0727` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1121 and the text in `corpus/`: OZ = Okvirni zakon o osnovnom i
srednjem obrazovanju u BiH (18/03), ZOOO = Закон о основном одгоју и образовању of Bosansko-podrinjski kanton Goražde
(5/16, 9/20, 8/23, 6/25).

**The conduct is the starting year, not the number of years deferred**, because the two laws count from different years:
OZ čl. 16 st. 2 from the year in which the child is six by 1 April, ZOOO čl. 6 st. 1 from the year in which it is six by
1 September. For a child born from 2 April to 1 September the canton's year is one earlier, so two years of deferral
under the cantonal law end where one year of deferral under the state law does (`no_clash_april_to_september`). The
conflict is that of every other child.

**Is one year the most the state law allows?** Čl. 16 st. 2 fixes the year and st. 4 is the only departure: "mogu
dozvoliti jednu godinu ranijeg ili odgođenog početka". Nothing in čl. 19 (special educational needs) moves the start; it
adapts the programme. Čl. 5 st. 2 (the child's interest) orders rights in collision; it gives no power to defer.

ZOOO čl. 49 st. 2 (temporary release from enrolment "најдуже до навршених седам, односно осам година живота") is a second
way to a late start. It is not needed here and not modelled: how long a release lasts depends on which age applies.
-/

namespace BihLaw.Findings.Bih0727CrossCheck

open BihLaw

/-- One child whose start of school the Ministry of the canton decides on. -/
structure Situation where
  birthYear : Nat
  /-- 1 to 12 -/
  birthMonth : Nat
  /-- 1 to 31 -/
  birthDay : Nat
  /-- the start of schooling falls to the Ministry of Bosansko-podrinjski kanton Goražde -/
  inCanton : Bool
  /-- the enrolment commission proposed it (ZOOO čl. 6 st. 2) -/
  commissionProposed : Bool
  /-- on the parents' initiative or with their consent (both laws) -/
  parentsAgree : Bool
  /-- other expert and competent institutions were consulted (both laws) -/
  consulted : Bool
  deriving DecidableEq, Repr

/-- The calendar year in which the child's compulsory education begins. -/
abbrev Conduct := Nat

def day (y m d : Nat) : Nat := y * 10000 + m * 100 + d

def sixYears (s : Situation) : Nat := day (s.birthYear + 6) s.birthMonth s.birthDay

/-- `y` is the first calendar year by whose day `m`/`d` the date `t` has come. -/
def FirstYearBy (t m d y : Nat) : Prop := t ≤ day y m d ∧ ∀ z, z < y → ¬ t ≤ day z m d

def oz (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 18/03", article }

def zooo (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о основном одгоју и образовању"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 5/16, 9/20, 8/23, 6/25", article }

/-- "У изузетним случајевима": no article says which cases are exceptional. -/
def exceptionalCase : OpenTerm Situation :=
  { term := "У изузетним случајевима"
    source := zooo "čl. 6 st. 2"
    decidedBy := "the Ministry of education of Bosansko-podrinjski kanton Goražde"
    why := "the law names no criteria for an exceptional case; the Ministry weighs each child's circumstances" }

/-- "уколико је то у најбољем интересу дјетета", the same words in OZ čl. 16 st. 4 ("ukoliko je to u najboljem interesu
djeteta"). -/
def bestInterest : OpenTerm Situation :=
  { term := "у најбољем интересу дјетета"
    source := zooo "čl. 6 st. 2"
    decidedBy := "the Ministry of education of Bosansko-podrinjski kanton Goražde"
    why := "what serves the child best is an assessment of the individual child" }

/-- OZ čl. 16 st. 2: "Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava šest godina
života"; st. 4: "Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz konsultacije s drugim
stručnim i nadležnim institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka obaveznog obrazovanja,
ukoliko je to u najboljem interesu djeteta." St. 4 does not free the case from st. 2, it moves the year by one, so it is
part of what complies. It binds the canton's authorities (čl. 1 st. 16) and its laws (čl. 59 st. 3). -/
def stateStart : Norm Situation Conduct :=
  { source := oz "čl. 16 st. 2, 4"
    enacted := 20030701
    scope := fun _ => True
    deontic := .duty fun s y => ∃ b, FirstYearBy (sixYears s) 4 1 b ∧
      (y = b ∨ ((y = b + 1 ∨ y + 1 = b) ∧ s.parentsAgree = true ∧ s.consulted = true ∧ bestInterest.Holds s)) }

/-- ZOOO čl. 6 st. 2: "На приједлог комисије за упис, Министарство … може на иницијативу или уз сагласност родитеља и уз
консултације с другим стручним и надлежним институцијама, дозволити једну годину ранијег или одгођеног почетка обавезног
образовања, уколико је то у најбољем интересу дјетета. У изузетним случајевима, Министарство може одобрити и двије године
одгођеног почетка обавезног образовања." The second sentence ('и двије године') is read as raising the number only, so
the conditions of the first are kept. The two years are counted from the canton's year (čl. 6 st. 1, "до 1.
септембра"). -/
def cantonTwoYears : Norm Situation Conduct :=
  { source := zooo "čl. 6 st. 2"
    enacted := 20160506
    scope := fun s => s.inCanton = true ∧ s.commissionProposed = true ∧ s.parentsAgree = true ∧ s.consulted = true ∧
      bestInterest.Holds s ∧ exceptionalCase.Holds s
    deontic := .permission fun s y => ∃ b, FirstYearBy (sixYears s) 9 1 b ∧ y = b + 2 }

theorem firstYearBy_unique {t m d y z : Nat} (hy : FirstYearBy t m d y) (hz : FirstYearBy t m d z) : y = z := by
  rcases Nat.lt_trichotomy y z with h | h | h
  · exact absurd hy.1 (hz.2 y h)
  · exact h
  · exact absurd hz.1 (hy.2 z h)

/-- A child whose starting year is the same under both laws: the two-year deferral is beyond what the state law allows,
even with the parents, the consultations and the child's interest all in its favour. -/
theorem collides_same_year (s : Situation) (b : Nat) (h4 : FirstYearBy (sixYears s) 4 1 b)
    (h9 : FirstYearBy (sixYears s) 9 1 b) (hs : cantonTwoYears.scope s) : Collide cantonTwoYears stateStart s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hs, Norm.applies_of_no_exceptions rfl trivial, b + 2, ⟨b, h9, rfl⟩, ?_⟩
  intro ⟨b', hb', h⟩
  have := firstYearBy_unique h4 hb'
  subst this
  rcases h with h | ⟨h | h, _⟩
  · have h' : @Eq Nat (b + 2) b := h
    omega
  · have h' : @Eq Nat (b + 2) (b + 1) := h
    omega
  · have h' : @Eq Nat (b + 2 + 1) b := h
    omega

/-- Born on 15 January 2020; the commission proposed a deferral, the parents asked for it, institutions were heard. -/
def witness : Situation :=
  { birthYear := 2020, birthMonth := 1, birthDay := 15, inCanton := true, commissionProposed := true
    parentsAgree := true, consulted := true }

theorem witness_year (m : Nat) (hm : m = 4 ∨ m = 9) : FirstYearBy (sixYears witness) m 1 2026 := by
  refine ⟨?_, ?_⟩
  · simp only [sixYears, witness, day]; omega
  · intro z hz; simp only [sixYears, witness, day]; omega

/-- If the Ministry finds the witness's case exceptional and the deferral in the child's best interest: the child is six
on 15 January 2026, so both laws start its schooling in 2026. The cantonal law lets the Ministry put it off to 2028; the
state law ends at 2027. Two legal orders, neither norm yields: genuine. -/
theorem conflict (h : Determined [bestInterest, exceptionalCase] witness) :
    GenuineConflict cantonTwoYears stateStart :=
  ⟨witness,
    collides_same_year witness 2026 (witness_year 4 (Or.inl rfl)) (witness_year 9 (Or.inr rfl))
      ⟨rfl, rfl, rfl, rfl, h _ (by simp), h _ (by simp)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: for a child born from 2 April to 1 September the canton's two years end where the state law's one year of
deferral does, and nothing collides. -/
theorem no_clash_april_to_september (s : Situation) (hd : 1 ≤ s.birthDay ∧ s.birthDay ≤ 31)
    (hb : (s.birthMonth = 4 ∧ 2 ≤ s.birthDay) ∨ (5 ≤ s.birthMonth ∧ s.birthMonth ≤ 8) ∨
      (s.birthMonth = 9 ∧ s.birthDay = 1)) : ¬ Collide cantonTwoYears stateStart s := by
  intro ⟨⟨⟨_, _, hp, hc, hi, _⟩, _⟩, _, y, ⟨b, h9, hy⟩, hn⟩
  have h9' : FirstYearBy (sixYears s) 9 1 (s.birthYear + 6) := by
    refine ⟨?_, ?_⟩
    · simp only [sixYears, day]; omega
    · intro z hz; simp only [sixYears, day]; omega
  have h4' : FirstYearBy (sixYears s) 4 1 (s.birthYear + 7) := by
    refine ⟨?_, ?_⟩
    · simp only [sixYears, day]; omega
    · intro z hz; simp only [sixYears, day]; omega
  have hbe := firstYearBy_unique h9 h9'
  have hy' : @Eq Nat y (s.birthYear + 7 + 1) := by rw [hy, hbe]
  exact hn ⟨s.birthYear + 7, h4', Or.inr ⟨Or.inl hy', hp, hc, hi⟩⟩

end BihLaw.Findings.Bih0727CrossCheck
