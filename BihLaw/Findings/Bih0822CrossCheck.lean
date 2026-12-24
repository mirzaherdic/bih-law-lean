import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0822, cross-check (MH-1144)

Second formalization, written without reading `BihLaw.Findings.Bih0822` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1144 and the text in `corpus/`.

The framework law (OZ, 18/03) binds the canton: čl. 1 st. 16 obliges the education authorities of the cantons and the
schools to "primjenjivati i poštivati principe i norme utvrđene ovim zakonom", and čl. 59 st. 3 has cantonal laws brought
into line with it. The cantonal law (KS, 27/24) has no clause giving way to it, and the two are of different legal orders.

**The state's rule.** OZ čl. 12 st. 1: "Sve javne osnovne škole imaju upisno područje. Svi učenici u dobi obaveznog pohađanja
nastave upisuju se u školu u upisnom području u kojem su nastanjeni." St. 2: "Pohađanje određene škole je obavezno, osim ako
učenik ne pohađa privatnu školu ili je izuzet od pohađanja škole kao što je to predviđeno ovim zakonom." St. 3: "Na zahtjev
roditelja djeteta, nadležno ministarstvo može, u iznimnim slučajevima, dijete izuzeti od obaveze pohađanja određene škole iz
ovog člana, ako je to potrebno da bi se zaštitila prava djeteta i ako se nađe da je to najbolje u interesu djeteta."

**The canton's permission.** KS čl. 62 (heading "Školsko područje za osnovnu školu") st. 7: "U školu kao javnu ustanovu može se
upisati i učenik koji ima prebivalište na području druge općine/školskog područja na teritoriji Kantona, odnosno na
teritoriji BiH, samo uz prethodnu saglasnost Ministarstva, pri čemu prednost upisa imaju učenici koji pripadaju školskom
području škole." Nothing says when the Ministry may or must refuse consent.

**The ministry's finding.** Whether a case is exceptional and the child's rights need it is for the ministry to judge. The
model does not judge it: it asks whether the ministry *found* so ("ako se nađe"), a fact about its decision. OZ
exempts only on such a finding, KS lets a pupil enrol on a consent given for any reason or none.
-/

namespace BihLaw.Findings.Bih0822CrossCheck

open BihLaw

/-- A pupil of a regular primary school. School areas are numbered. -/
structure Situation where
  /-- "u dobi obaveznog pohađanja nastave" -/
  compulsoryAge : Bool
  /-- the area where the pupil lives ("nastanjeni", OZ) -/
  livesIn : Nat
  /-- the area of the pupil's registered residence ("prebivalište", KS) -/
  registeredIn : Nat
  /-- the parents asked for the other school -/
  parentsRequest : Bool
  /-- the area in Kanton Sarajevo for whose public school the Ministry gave prior consent, if any -/
  consentFor : Option Nat
  /-- the Ministry found the case exceptional, the exemption needed to protect the child's rights and best for the child -/
  ministryFoundNeed : Bool
  /-- places are left after the pupils of the school's own area ("prednost upisa") -/
  placesLeft : Bool

/-- The conduct: the school the pupil is enrolled in. -/
structure Conduct where
  isPublic : Bool
  area : Nat

def framework (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 18/03", article }

def ks (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 27/24", article }

/-- OZ čl. 12 st. 3 (quoted above): exempted at the parents' request, by the ministry, on its finding of need. The canton's
Ministry is the "nadležno ministarstvo", and its consent counts as the decision. -/
def exemption : Exception Situation :=
  { source := framework "čl. 12 st. 3"
    holds := fun s => s.parentsRequest = true ∧ s.consentFor.isSome = true ∧ s.ministryFoundNeed = true }

/-- OZ čl. 12 st. 1 and 2 (quoted above). Conditions: a pupil of compulsory school age. Exception: st. 3. Lawful: the school
of the area where the pupil lives, or a private school. -/
def stateNorm : Norm Situation Conduct :=
  { source := framework "čl. 12 st. 1, 2; čl. 1 st. 16"
    enacted := 20030701
    scope := fun s => s.compulsoryAge = true
    exceptions := [exemption]
    deontic := .duty fun s c => c.isPublic = false ∨ c.area = s.livesIn }

/-- KS čl. 62 st. 7 (quoted above). Conditions: the Ministry's prior consent, and places left after the pupils of the area.
Allowed: enrolment in the public school of another area than that of the pupil's registered residence, the one consented to. -/
def cantonNorm : Norm Situation Conduct :=
  { source := ks "čl. 62 st. 7"
    enacted := 20240719
    scope := fun s => s.consentFor.isSome = true ∧ s.placesLeft = true
    deontic := .permission fun s c => c.isPublic = true ∧ c.area ≠ s.registeredIn ∧ s.consentFor = some c.area }

/-- Every pupil of compulsory age for whom the Ministry consented to the school of an area where the pupil neither lives nor
is registered, without finding the need OZ čl. 12 st. 3 asks for. -/
theorem collides (s : Situation) (a : Nat) (hage : s.compulsoryAge = true) (hc : s.consentFor = some a)
    (hpl : s.placesLeft = true) (hn : s.ministryFoundNeed = false) (hl : a ≠ s.livesIn) (hr : a ≠ s.registeredIn) :
    Collide cantonNorm stateNorm s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨by simp [hc], hpl⟩, ⟨hage, ?_⟩, ⟨true, a⟩, ⟨rfl, hr, hc⟩, ?_⟩
  · intro e he
    have : e = exemption := by simpa [stateNorm] using he
    subst this
    simp [exemption, hn]
  · intro h
    rcases h with h | h
    · cases h
    · exact hl h

/-- A pupil who lives and is registered in area 1. The parents ask for the public school of area 2, near their work, and the
Ministry consents without finding an exceptional case or a need to protect the child's rights. -/
def witness : Situation :=
  { compulsoryAge := true, livesIn := 1, registeredIn := 1, parentsRequest := true, consentFor := some 2
    ministryFoundNeed := false, placesLeft := true }

/-- KS lets the school of area 2 enrol the pupil on that consent; OZ keeps the pupil in the school of area 1, since the
exemption of čl. 12 st. 3 was not made out. Different legal orders, and neither text gives way: genuine. -/
theorem conflict : GenuineConflict cantonNorm stateNorm :=
  ⟨witness, collides witness 2 rfl rfl rfl rfl (by decide) (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where the parents asked and the Ministry consented on finding the need, OZ čl. 12 st. 3 exempts the pupil and
nothing collides. -/
theorem no_collide_when_exempted (s : Situation) (hp : s.parentsRequest = true) (hc : s.consentFor.isSome = true)
    (hn : s.ministryFoundNeed = true) : ¬ Collide cantonNorm stateNorm s :=
  not_collide_of_defeated_right ⟨exemption, by simp [stateNorm], hp, hc, hn⟩

end BihLaw.Findings.Bih0822CrossCheck
