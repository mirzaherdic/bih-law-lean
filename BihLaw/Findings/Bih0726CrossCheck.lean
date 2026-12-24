import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0726, cross-check (MH-1121)

Second formalization, written without reading `BihLaw.Findings.Bih0726` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1121 and the text in `corpus/`: OZ = Okvirni zakon o osnovnom i
srednjem obrazovanju u BiH (18/03), ZOOO = Закон о основном одгоју и образовању of Bosansko-podrinjski kanton Goražde
(5/16, 9/20, 8/23, 6/25).

**The two starting years.** OZ čl. 16 st. 2: "Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1.
aprila navršava šest godina života". ZOOO čl. 6 st. 1: "Обавезно образовање почиње у календарској години у којој дијете
до 1. септембра навршава шест година живота". Both are read as the first calendar year by whose 1 April (1 September)
the child has completed six years; the day itself is included in both ('do', 'до'). Read as the year in which the
birthday itself falls before that day, a child born in October would never start school under either law.

**Is the state age only a minimum the canton may improve on?** OZ čl. 1 forbids lowering its "principi i standardi", but
čl. 16 st. 2 fixes the year, unlike the length of schooling in the same sentence ("ne može biti kraći od osam godina"),
and st. 4 allows an earlier year only by permission, "na inicijativu ili uz saglasnost roditelja" and in the child's
best interest. A general earlier start that parents must obey is neither.

**Who is bound.** OZ čl. 1 st. 16 binds the cantons' authorities and the schools; čl. 59 st. 3 had every cantonal law
aligned within six months. ZOOO čl. 70 st. 10 makes the parents answer for the enrolment, čl. 106 st. 1 fines them.
-/

namespace BihLaw.Findings.Bih0726CrossCheck

open BihLaw

/-- One child, by the date of birth, and the decisions taken about its start of school. -/
structure Situation where
  birthYear : Nat
  /-- 1 to 12 -/
  birthMonth : Nat
  /-- 1 to 31 -/
  birthDay : Nat
  /-- the child goes to school in Bosansko-podrinjski kanton Goražde -/
  inCanton : Bool
  /-- the authorities allowed an earlier or deferred start, on the parents' initiative or with their consent
  (OZ čl. 16 st. 4; ZOOO čl. 6 st. 2) -/
  shiftPermitted : Bool
  /-- released for a time from enrolment on the parent's request (ZOOO čl. 49 st. 2) -/
  releasedOnRequest : Bool
  /-- enrolled exceptionally at ten in a special school or class (ZOOO čl. 50 st. 1) -/
  specialSchoolAtTen : Bool
  deriving DecidableEq, Repr

/-- The calendar year in which the child's compulsory education begins. -/
abbrev Conduct := Nat

/-- A day as `YYYYMMDD`; the order of these numbers is the order of the days. -/
def day (y m d : Nat) : Nat := y * 10000 + m * 100 + d

/-- The day the child completes six years. -/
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

/-- OZ čl. 16 st. 2 (quoted above); st. 1: "Osnovno obrazovanje obavezno je za svu djecu", so no condition beyond a
child. Exception, st. 4: "Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz konsultacije s
drugim stručnim i nadležnim institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka obaveznog
obrazovanja, ukoliko je to u najboljem interesu djeteta." The field records the permission given, for which the
authorities weigh those conditions. In force on the day of publication (čl. 61), 1 July 2003. -/
def stateStart : Norm Situation Conduct :=
  { source := oz "čl. 16 st. 2"
    enacted := 20030701
    scope := fun _ => True
    exceptions := [{ source := oz "čl. 16 st. 4", holds := fun s => s.shiftPermitted = true }]
    deontic := .duty fun s y => FirstYearBy (sixYears s) 4 1 y }

/-- ZOOO čl. 6 st. 1 (quoted above): "обавезно за сву дјецу", and "осим у случајевима утврђеним овим Законом", which are
the earlier or deferred start the Ministry allows (čl. 6 st. 2), the temporary release on the parent's request (čl. 49
st. 2: "може се привремено ослободити") and the exceptional entry at ten into a special school (čl. 50 st. 1). The
enrolment runs on the list of 'школски обвезници' (čl. 46 st. 1). 5/16 was published on 28 April 2016 and entered into
force on the eighth day after (čl. 113). -/
def cantonStart : Norm Situation Conduct :=
  { source := zooo "čl. 6 st. 1"
    enacted := 20160506
    scope := fun s => s.inCanton = true
    exceptions :=
      [{ source := zooo "čl. 6 st. 2", holds := fun s => s.shiftPermitted = true },
       { source := zooo "čl. 49 st. 2", holds := fun s => s.releasedOnRequest = true },
       { source := zooo "čl. 50 st. 1", holds := fun s => s.specialSchoolAtTen = true }]
    deontic := .duty fun s y => FirstYearBy (sixYears s) 9 1 y }

/-- No decision or request changes the child's start. -/
def Ordinary (s : Situation) : Prop :=
  s.shiftPermitted = false ∧ s.releasedOnRequest = false ∧ s.specialSchoolAtTen = false

theorem stateStart_applies {s : Situation} (h : Ordinary s) : stateStart.applies s := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [stateStart, List.mem_singleton] at he
  subst he
  simp [h.1]

theorem cantonStart_applies {s : Situation} (hc : s.inCanton = true) (h : Ordinary s) : cantonStart.applies s := by
  refine ⟨hc, ?_⟩
  intro e he
  simp only [cantonStart, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · simp [h.1]
  · simp [h.2.1]
  · simp [h.2.2]

/-- Every child of the canton born from 2 April to 1 September, with no decision or request about its start: the
canton's year is the year of the sixth birthday, the state's the year after. -/
theorem collides_april_to_september (s : Situation) (hc : s.inCanton = true) (ho : Ordinary s)
    (hd : 1 ≤ s.birthDay ∧ s.birthDay ≤ 31)
    (hb : (s.birthMonth = 4 ∧ 2 ≤ s.birthDay) ∨ (5 ≤ s.birthMonth ∧ s.birthMonth ≤ 8) ∨
      (s.birthMonth = 9 ∧ s.birthDay = 1)) :
    Collide stateStart cantonStart s := by
  refine ⟨stateStart_applies ho, cantonStart_applies hc ho, ?_⟩
  intro y ⟨h1, h2⟩
  have a := h1.1
  have b := h2.2 (s.birthYear + 6)
  simp only [sixYears, day] at a b
  omega

/-- Born on 15 June 2020, going to school in Goražde, no permission or release. -/
def witness : Situation :=
  { birthYear := 2020, birthMonth := 6, birthDay := 15, inCanton := true, shiftPermitted := false
    releasedOnRequest := false, specialSchoolAtTen := false }

/-- The witness turns six on 15 June 2026: by 1 September 2026, so the canton's compulsory education begins in 2026,
but not by 1 April 2026, so the state law's begins in 2027. No year is both, and nobody asked for an earlier start.
Two legal orders, neither norm yields: genuine. -/
theorem conflict : GenuineConflict stateStart cantonStart :=
  ⟨witness,
    collides_april_to_september witness rfl ⟨rfl, rfl, rfl⟩ (by decide) (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The years of the witness: 2027 under the state law, 2026 under the cantonal one. -/
theorem witness_years : FirstYearBy (sixYears witness) 4 1 2027 ∧ FirstYearBy (sixYears witness) 9 1 2026 := by
  refine ⟨⟨by decide, ?_⟩, ⟨by decide, ?_⟩⟩ <;>
  · intro z hz h
    simp only [sixYears, witness, day] at h
    omega

/-- Control: with a permission under OZ čl. 16 st. 4 (which needs the parents) nothing collides. -/
theorem no_collide_permitted (s : Situation) (h : s.shiftPermitted = true) : ¬ Collide stateStart cantonStart s :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, h⟩

/-- Control: a child born from January to March starts in the same year under both. -/
theorem no_clash_january_to_march (s : Situation) (hd : 1 ≤ s.birthDay ∧ s.birthDay ≤ 31)
    (hb : 1 ≤ s.birthMonth ∧ s.birthMonth ≤ 3) : ¬ Collide stateStart cantonStart s := by
  intro ⟨_, _, h⟩
  refine h (s.birthYear + 6) ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩⟩
  · simp only [sixYears, day]; omega
  · intro z hz; simp only [sixYears, day]; omega
  · simp only [sixYears, day]; omega
  · intro z hz; simp only [sixYears, day]; omega

end BihLaw.Findings.Bih0726CrossCheck
