import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0819, cross-check (MH-1144)

Second formalization, written without reading `BihLaw.Findings.Bih0819` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1144 and the text in `corpus/`.

The framework law (OZ, 18/03) binds the canton: čl. 1 st. 16 obliges the education authorities of the cantons and the
schools to "primjenjivati i poštivati principe i norme utvrđene ovim zakonom", and čl. 59 st. 3 has cantonal laws brought
into line with it. The cantonal law (KS, 27/24) has no clause giving way to it, and the two are of different legal orders.

**The years.** OZ čl. 16 st. 2: "Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava
šest godina života". KS čl. 63 st. 3: "Školskim obveznikom redovne osnovne škole smatra se dijete koje do 1. marta tekuće
godine navrši pet i po godina života." A child who turns six from 2 April to 1 September is due a year earlier in the canton.

**The way out.** OZ čl. 16 st. 4: "Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz konsultacije s drugim stručnim i
nadležnim institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka obaveznog obrazovanja, ukoliko je to u
najboljem interesu djeteta."
Without the parents' initiative or consent there is no earlier start. KS asks for neither; its only release is čl. 63 st. 6.
-/

namespace BihLaw.Findings.Bih0819CrossCheck

open BihLaw

/-- A day as a number that keeps the order of dates; a year is 372, a month 31, so that "navršava šest godina" and "pet i
po godina" are exact sums (`years`, `months`). -/
def day (y m d : Nat) : Nat := y * 372 + (m - 1) * 31 + (d - 1)

/-- OZ čl. 16 st. 2: `y` is the calendar year "u kojoj dijete do 1. aprila navršava šest godina života": the first in which
the child is six by 1 April. -/
def StartYear (born y : Nat) : Prop :=
  born + 6 * 372 ≤ day y 4 1 ∧ day (y - 1) 4 1 < born + 6 * 372

/-- KS čl. 63 st. 3: `y` is the first year in which the child is five and a half (five years, six months) by 1 March. -/
def ObveznikYear (born y : Nat) : Prop :=
  born + 5 * 372 + 6 * 31 ≤ day y 3 1 ∧ day (y - 1) 3 1 < born + 5 * 372 + 6 * 31

/-- A child whose primary schooling is to begin. Every such child is under 18 (OZ čl. 16 st. 6). -/
structure Situation where
  born : Nat
  /-- resident in Kanton Sarajevo, so on the municipality's list (KS čl. 65 st. 1) -/
  inCanton : Bool
  /-- "na inicijativu ili uz saglasnost roditelja" -/
  parentsInitiativeOrConsent : Bool
  /-- the education authority allowed another year after consulting the other institutions -/
  authorityAllowed : Bool
  /-- released from enrolment on the opinion of the school's commission (KS čl. 63 st. 6) -/
  releasedByCommission : Bool

/-- The conduct: the calendar year in which the child's compulsory education begins. -/
abbrev Conduct := Nat

def framework (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 18/03", article }

def ks (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 27/24", article }

/-- OZ čl. 16 st. 2 and 4 (quoted above). Conditions: any child (st. 1: "obavezno je za svu djecu"). Lawful: the year of
st. 2, or one year before or after it where st. 4's permission was given. St. 4's best-interest condition is left out:
that only widens what this norm allows. -/
def stateNorm : Norm Situation Conduct :=
  { source := framework "čl. 16 st. 2, 4; čl. 1 st. 16"
    enacted := 20030701
    scope := fun _ => True
    deontic := .duty fun s c =>
      StartYear s.born c ∨
        (s.parentsInitiativeOrConsent = true ∧ s.authorityAllowed = true ∧
          (StartYear s.born (c + 1) ∨ StartYear s.born (c - 1))) }

/-- KS čl. 63 st. 6: "školski obveznik može se privremeno osloboditi upisa u redovnu školu". -/
def release : Exception Situation :=
  { source := ks "čl. 63 st. 6", holds := fun s => s.releasedByCommission = true }

/-- KS čl. 63 st. 3 (quoted above); čl. 63 st. 2: "Osnovni odgoj i obrazovanje počinje upisom u prvi razred osnovne škole i
obavezno je za svu djecu"; čl. 65 st. 1: "Upis u redovnu osnovnu školu obavlja se u februaru na osnovu spiskova školskih
obveznika"; čl. 118 st. 4: "Roditelj je dužan upisati dijete u školu u skladu sa čl. 63., 65., 66. i 67."; čl. 133 st. 8
fines the parent "ako ne upiše dijete u školu". Conditions: a child in the canton who becomes an obveznik after the first
school year of the law (čl. 141: applied from the school year 2024/2025, so to the enrolments from 2025).
Exception: čl. 63 st. 6. Lawful: education begins in the year the child is an obveznik. -/
def cantonNorm : Norm Situation Conduct :=
  { source := ks "čl. 63 st. 2, 3; čl. 65 st. 1; čl. 118 st. 4; čl. 133 st. 8"
    enacted := 20240719
    scope := fun s => s.inCanton = true ∧ day 2024 3 1 < s.born + 5 * 372 + 6 * 31
    exceptions := [release]
    deontic := .duty fun s c => ObveznikYear s.born c }

/-- Every child in the canton who turns six from 2 April to 1 September of a year `y` from 2025 on, whose parents neither
asked for nor accepted an earlier start and whom no commission released: no year honours both laws. -/
theorem collides (s : Situation) (y : Nat) (hy : 2025 ≤ y) (hi : s.inCanton = true)
    (hp : s.parentsInitiativeOrConsent = false) (hr : s.releasedByCommission = false)
    (hafter : day y 4 1 < s.born + 6 * 372) (hbefore : s.born + 6 * 372 ≤ day y 9 1) :
    Collide stateNorm cantonNorm s := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, ⟨⟨hi, ?_⟩, ?_⟩, ?_⟩
  · unfold day at *; omega
  · intro e he
    have : e = release := by simpa [cantonNorm] using he
    subst this
    simp [release, hr]
  · intro c ⟨ha, hb⟩
    rcases ha with h | ⟨h, _⟩
    · unfold StartYear at h
      have hb' : ObveznikYear s.born c := hb
      unfold ObveznikYear at hb'
      unfold day at *
      omega
    · rw [hp] at h; cases h

/-- A child born on 15 June 2020, resident in Kanton Sarajevo, whose parents want school to begin when the framework law
says. -/
def witness : Situation :=
  { born := day 2020 6 15, inCanton := true, parentsInitiativeOrConsent := false, authorityAllowed := false
    releasedByCommission := false }

/-- The framework law has the child's compulsory education begin in 2027, the canton in 2026. -/
theorem witness_years : StartYear witness.born 2027 ∧ ObveznikYear witness.born 2026 := by
  simp [StartYear, ObveznikYear, witness, day]

/-- The child turns six on 15 June 2026: after 1 April 2026, so OZ čl. 16 st. 2 starts in 2027; five and a half on 15
December 2025, so an obveznik by 1 March 2026 whom the parent must enrol that year (KS). Different legal orders, and
neither text gives way: genuine. -/
theorem conflict : GenuineConflict stateNorm cantonNorm :=
  ⟨witness, collides witness 2026 (by decide) rfl rfl rfl (by decide) (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: with the parents' consent and the authority's permission, the canton's year is lawful under OZ čl. 16 st. 4. -/
theorem no_clash_with_consent :
    ∃ c, (StartYear witness.born c ∨ StartYear witness.born (c + 1)) ∧ ObveznikYear witness.born c :=
  ⟨2026, by simp [StartYear, ObveznikYear, witness, day]⟩

/-- Control: a child who is six by 1 April (10 January 2026) begins in the same year under both laws. -/
theorem same_year_when_six_by_april :
    StartYear (day 2020 1 10) 2026 ∧ ObveznikYear (day 2020 1 10) 2026 := by
  simp [StartYear, ObveznikYear, day]

end BihLaw.Findings.Bih0819CrossCheck
