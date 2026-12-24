import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0821, cross-check (MH-1144)

Second formalization, written without reading `BihLaw.Findings.Bih0821` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1144 and the text in `corpus/`.

The framework law (OZ, 18/03) binds the canton: čl. 1 st. 16 obliges the education authorities of the cantons and the
schools to "primjenjivati i poštivati principe i norme utvrđene ovim zakonom", and čl. 59 st. 3 has cantonal laws brought
into line with it. The cantonal law (KS, 27/24) has no clause giving way to it, and the two are of different legal orders.

**The state's rule.** OZ čl. 16 st. 2: "Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila
navršava šest godina života". St. 4: "Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz konsultacije s drugim stručnim i
nadležnim institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka obaveznog obrazovanja, ukoliko je to u
najboljem interesu djeteta."
So a later start needs the parents' initiative or consent, whoever decides.

**The canton's release.** KS čl. 63 st. 6: "Na osnovu mišljenja komisije iz člana 64. stav (1) ovog zakona, školski obveznik
može se privremeno osloboditi upisa u redovnu školu, najdalje do navršenih sedam godina života." Čl. 64 st. 1:
"Procjenu zrelosti djeteta za polazak u osnovnu školu vrši komisija"; the director appoints it (st. 2). The parents' request or
consent is not mentioned here, though the act names it where it wants it (čl. 63 st. 4, čl. 73 st. 4). Nor does the text say
who decides.

**Which children.** An obveznik who turns six after 1 April is due under OZ only the year after, so a release of a few months
need not defer anything. The conflict is about children who are six by 1 April: they turn seven in the next calendar
year, so a release up to that day takes the whole year in which their education must begin.
-/

namespace BihLaw.Findings.Bih0821CrossCheck

open BihLaw

/-- A day as a number that keeps the order of dates; a year is 372, a month 31, so that "navršava šest godina" and "pet i
po godina" are exact sums (`years`, `months`). -/
def day (y m d : Nat) : Nat := y * 372 + (m - 1) * 31 + (d - 1)

/-- OZ čl. 16 st. 2: `y` is the calendar year "u kojoj dijete do 1. aprila navršava šest godina života": the first in which
the child is six by 1 April. -/
def StartYear (born y : Nat) : Prop :=
  born + 6 * 372 ≤ day y 4 1 ∧ day (y - 1) 4 1 < born + 6 * 372

/-- A child due for enrolment in Kanton Sarajevo. -/
structure Situation where
  born : Nat
  /-- "tekuća godina" of KS čl. 63 st. 3 -/
  year : Nat
  inCanton : Bool
  /-- the opinion of the school's enrolment commission is for release (KS čl. 63 st. 6, čl. 64 st. 1) -/
  commissionOpinion : Bool
  /-- "na inicijativu ili uz saglasnost roditelja" -/
  parentsInitiativeOrConsent : Bool
  /-- the release was granted by the competent education authority after consultations -/
  authorityAllowed : Bool

/-- The conduct: the day up to which the child is kept out of school. -/
abbrev Conduct := Nat

def framework (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 18/03", article }

def ks (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 27/24", article }

/-- OZ čl. 16 st. 2 and 4 (quoted above). Conditions: any child. Lawful: the child is not kept out beyond the end of the
calendar year of st. 2, or of the next one where st. 4's permission was given. St. 4's best-interest condition is left
out: that only widens what this norm allows. -/
def stateNorm : Norm Situation Conduct :=
  { source := framework "čl. 16 st. 2, 4; čl. 1 st. 16"
    enacted := 20030701
    scope := fun _ => True
    deontic := .duty fun s until_ => ∀ y, StartYear s.born y →
      until_ ≤ day y 12 31 ∨
        (s.parentsInitiativeOrConsent = true ∧ s.authorityAllowed = true ∧ until_ ≤ day (y + 1) 12 31) }

/-- KS čl. 63 st. 6 (quoted above). Conditions: an obveznik (čl. 63 st. 3: "do 1. marta tekuće godine navrši pet i po godina
života") in the canton, in a year from 2025 on (čl. 141), and the commission's opinion. Allowed: release up to the seventh
birthday. -/
def cantonNorm : Norm Situation Conduct :=
  { source := ks "čl. 63 st. 3, 6; čl. 64 st. 1"
    enacted := 20240719
    scope := fun s => s.inCanton = true ∧ 2025 ≤ s.year ∧ s.born + 5 * 372 + 6 * 31 ≤ day s.year 3 1 ∧
      s.commissionOpinion = true
    deontic := .permission fun s until_ => until_ ≤ s.born + 7 * 372 }

/-- Every obveznik who is six by 1 April of the current year, turned six in it, and is released on the commission's opinion
without the parents' initiative or consent: the canton allows release past the end of the year, OZ does not. -/
theorem collides (s : Situation) (hi : s.inCanton = true) (hy : 2025 ≤ s.year) (ho : s.commissionOpinion = true)
    (hp : s.parentsInitiativeOrConsent = false)
    (hfrom : day s.year 1 1 ≤ s.born + 6 * 372) (hto : s.born + 6 * 372 ≤ day s.year 4 1) :
    Collide cantonNorm stateNorm s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hi, hy, ?_, ho⟩, Norm.applies_of_no_exceptions rfl trivial,
    s.born + 7 * 372, Nat.le_refl _, ?_⟩
  · unfold day at *; omega
  · intro h
    have hs : StartYear s.born s.year := by unfold StartYear day at *; omega
    rcases h s.year hs with h | ⟨h, _⟩
    · have h' : s.born + 7 * 372 ≤ day s.year 12 31 := h
      unfold day at h' hfrom; omega
    · rw [hp] at h; cases h

/-- A child born on 10 January 2020, an obveznik in 2026. The commission is for release and even the competent authority
agrees; the parents were not asked. -/
def witness : Situation :=
  { born := day 2020 1 10, year := 2026, inCanton := true, commissionOpinion := true
    parentsInitiativeOrConsent := false, authorityAllowed := true }

/-- The child turned six on 10 January 2026: education begins in 2026 (OZ), and without the parents nobody may defer it. KS
lets the child be released until 10 January 2027. Different legal orders, and neither text gives way: genuine. -/
theorem conflict : GenuineConflict cantonNorm stateNorm :=
  ⟨witness, collides witness rfl (by decide) rfl rfl (by decide) (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Added after the comparison with the first module. The conflict does not need parents who refuse. If "osloboditi upisa" only
freed the parents from their duty, so that parents who agree keep the child home, the framework still asks for the
education authority's permission, and KS čl. 63 st. 6 asks only for the opinion of a commission the school's director
appoints. So the pair is in genuine conflict on that reading too. -/
theorem conflict_without_authority :
    GenuineConflictAt cantonNorm stateNorm
      { witness with parentsInitiativeOrConsent := true, authorityAllowed := false } := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide, rfl⟩,
    Norm.applies_of_no_exceptions rfl trivial, day 2027 1 10, by decide, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro h
  rcases h 2026 (by simp [StartYear, witness, day]) with h | ⟨_, h, _⟩
  · exact absurd h (by decide)
  · cases h

/-- Control: with the parents' consent and the authority's permission, every release KS allows such a child is within
the one year of OZ čl. 16 st. 4. -/
theorem within_deferral_with_consent (born y until_ : Nat) (h : StartYear born y) (hu : until_ ≤ born + 7 * 372) :
    until_ ≤ day (y + 1) 12 31 := by
  unfold StartYear day at *; omega

end BihLaw.Findings.Bih0821CrossCheck
