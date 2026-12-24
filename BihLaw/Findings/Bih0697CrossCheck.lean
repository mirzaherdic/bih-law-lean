import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0697, cross-check (MH-1105)

Second formalization, written without reading `BihLaw.Findings.Bih0697` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-1105 and the text in `corpus/`: OZ = Okvirni zakon o
osnovnom i srednjem obrazovanju u BiH (18/03), ZOŠ = Zakon o osnovnoj školi of Zeničko-dobojski kanton (3/18).

**The two starting years.** OZ čl. 16 st. 2: "Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1.
aprila navršava šest godina života". ZOŠ čl. 5 st. 3: "Obavezno obrazovanje počinje u kalendarskoj godini u kojoj
dijete do 1. marta navršava 5 godina i 6 mjeseci života". Read both as the first calendar year by whose 1 April (1
March) the child has completed the age. Read as the year in which the birthday itself falls before that day, a child
born in June would never start school under the state law, nor one born in October under the cantonal one.

**Is the state age only a minimum the canton may improve on?** OZ čl. 1 forbids lowering its "principi i standardi",
but čl. 16 st. 2 fixes the year, unlike the length of schooling in the same sentence ("ne može biti kraći od"), and
st. 4 lets a child start a year earlier only by a permission of the authorities "na inicijativu ili uz saglasnost
roditelja" and "u najboljem interesu djeteta". A general earlier start without the parents' consent is neither.
St. 3 (conditions for a nine-year school by June 2004) says nothing of the age.

**Who is bound.** OZ čl. 1 binds the cantons' authorities and the schools, and čl. 59 st. 3 had every cantonal law
aligned within six months. ZOŠ čl. 42 st. 5 makes the parents answer for the enrolment, čl. 116 st. 1 fines them.
-/

namespace BihLaw.Findings.Bih0697CrossCheck

open BihLaw

/-- One child, by the date of birth, and the decisions taken about its start of school. -/
structure Situation where
  birthYear : Nat
  /-- 1 to 12 -/
  birthMonth : Nat
  /-- 1 to 31 -/
  birthDay : Nat
  /-- the child goes to school in Zeničko-dobojski kanton (ZOŠ čl. 8 st. 1) -/
  inCanton : Bool
  /-- the authorities allowed a start one year earlier or later, on the parents' initiative or with their consent
  (OZ čl. 16 st. 4) -/
  shiftPermitted : Bool
  /-- the parent asked for an earlier start and the child was found ready (ZOŠ čl. 5 st. 4) -/
  earlierOnRequest : Bool
  /-- released for a time from enrolment on the parent's written request (ZOŠ čl. 43 st. 3) -/
  releasedOnRequest : Bool
  /-- enrolled exceptionally at nine in a school for children with difficulties (ZOŠ čl. 44) -/
  specialSchoolAtNine : Bool
  deriving DecidableEq, Repr

/-- The calendar year in which the child's compulsory education begins. -/
abbrev Conduct := Nat

/-- A day as `YYYYMMDD`; the order of these numbers is the order of the days. -/
def day (y m d : Nat) : Nat := y * 10000 + m * 100 + d

/-- The day the child completes six years. -/
def sixYears (s : Situation) : Nat := day (s.birthYear + 6) s.birthMonth s.birthDay

/-- The day the child completes five years and six months. -/
def fiveAndHalf (s : Situation) : Nat :=
  if s.birthMonth ≤ 6 then day (s.birthYear + 5) (s.birthMonth + 6) s.birthDay
  else day (s.birthYear + 6) (s.birthMonth - 6) s.birthDay

/-- `y` is the first calendar year by whose day `m`/`d` the date `t` has come. -/
def FirstYearBy (t m d y : Nat) : Prop := t ≤ day y m d ∧ ∀ z, z < y → ¬ t ≤ day z m d

def oz (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 18/03", article }

def zos (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o osnovnoj školi"
    gazette := "Službene novine Zeničko-dobojskog kantona 3/18", article }

/-- OZ čl. 16 st. 2 (quoted above); st. 1: "Osnovno obrazovanje obavezno je za svu djecu", so the article has no
condition beyond a child. Exception, st. 4: "Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja …
mogu dozvoliti jednu godinu ranijeg ili odgođenog početka obaveznog obrazovanja, ukoliko je to u najboljem interesu
djeteta." It works only through a permission given; the interest of the child is for the authorities to weigh when
they give it, so the field records the decision. -/
def stateStart : Norm Situation Conduct :=
  { source := oz "čl. 16 st. 2"
    enacted := 20030701
    scope := fun _ => True
    exceptions := [{ source := oz "čl. 16 st. 4", holds := fun s => s.shiftPermitted = true }]
    deontic := .duty fun s y => FirstYearBy (sixYears s) 4 1 y }

/-- ZOŠ čl. 5 st. 3 (quoted above), the same words in the definition of the 'školski obveznik' (čl. 3 st. 1 tač. c),
whose enrolment the parents answer for (čl. 42 st. 5: "Za upis školskih obveznika … odgovorni su roditelji"; čl. 116
st. 1: "kaznit će se za prekršaj roditelj, ako ne upiše dijete u osnovnu školu"). Exceptions ("osim u slučajevima
utvrđenim ovim zakonom"): the earlier start the parent asks for (čl. 5 st. 4), the temporary release on the parent's
written request (čl. 43 st. 3: "može se privremeno osloboditi") and the entry at nine into a school for children with
difficulties (čl. 44). -/
def cantonStart : Norm Situation Conduct :=
  { source := zos "čl. 5 st. 3"
    enacted := 20180310
    scope := fun s => s.inCanton = true
    exceptions :=
      [{ source := zos "čl. 5 st. 4", holds := fun s => s.earlierOnRequest = true },
       { source := zos "čl. 43 st. 3", holds := fun s => s.releasedOnRequest = true },
       { source := zos "čl. 44", holds := fun s => s.specialSchoolAtNine = true }]
    deontic := .duty fun s y => FirstYearBy (fiveAndHalf s) 3 1 y }

/-- No decision or request changes the child's start. -/
def Ordinary (s : Situation) : Prop :=
  s.shiftPermitted = false ∧ s.earlierOnRequest = false ∧ s.releasedOnRequest = false ∧ s.specialSchoolAtNine = false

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
  · simp [h.2.1]
  · simp [h.2.2.1]
  · simp [h.2.2.2]

/-- Every child of the canton born from 2 April to 31 August, with no decision or request about its start: the
canton's year is the year of the sixth birthday, the state's the year after. (A child born on 1 September is one too;
the bound is kept to whole months.) -/
theorem collides_april_to_august (s : Situation) (hc : s.inCanton = true) (ho : Ordinary s)
    (hd : 1 ≤ s.birthDay ∧ s.birthDay ≤ 31)
    (hb : (s.birthMonth = 4 ∧ 2 ≤ s.birthDay) ∨ (5 ≤ s.birthMonth ∧ s.birthMonth ≤ 8)) :
    Collide stateStart cantonStart s := by
  refine ⟨stateStart_applies ho, cantonStart_applies hc ho, ?_⟩
  intro y ⟨h1, h2⟩
  have a := h1.1
  have b := h2.2 (s.birthYear + 6)
  simp only [sixYears, day] at a
  simp only [fiveAndHalf, day] at b
  split at b <;> omega

/-- Born on 15 June 2020, going to school in Zenica, no permission, request or release. -/
def witness : Situation :=
  { birthYear := 2020, birthMonth := 6, birthDay := 15, inCanton := true, shiftPermitted := false
    earlierOnRequest := false, releasedOnRequest := false, specialSchoolAtNine := false }

/-- The witness is five and a half on 15 December 2025, so the canton's compulsory education begins in 2026; it is
six only on 15 June 2026, so the state law's begins in 2027. No year is both, and the parents have not asked for the
earlier start. Two legal orders, neither norm yields: genuine. -/
theorem conflict : GenuineConflict stateStart cantonStart :=
  ⟨witness,
    collides_april_to_august witness rfl ⟨rfl, rfl, rfl, rfl⟩ (by decide) (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The years of the witness: 2027 under the state law, 2026 under the cantonal one. -/
theorem witness_years : FirstYearBy (sixYears witness) 4 1 2027 ∧ FirstYearBy (fiveAndHalf witness) 3 1 2026 := by
  refine ⟨⟨by decide, ?_⟩, ⟨by decide, ?_⟩⟩
  · intro z hz h
    simp only [sixYears, witness, day] at h
    omega
  · intro z hz h
    have h' : 20251215 ≤ z * 10000 + 3 * 100 + 1 := h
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
  · simp only [fiveAndHalf, day]; split <;> omega
  · intro z hz; simp only [fiveAndHalf, day]; split <;> omega

end BihLaw.Findings.Bih0697CrossCheck
