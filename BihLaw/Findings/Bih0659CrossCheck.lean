import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0659, cross-check (MH-1103)

Second formalization, written without reading `BihLaw.Findings.Bih0659` or the finding's explanation
(`docs/method/cross-check.md`). From the claim and the texts in
`corpus/state/okvirni-zakon-o-osnovnom-i-srednjem-obrazovanju-u-bosni-i-hercegovini/` (Službeni glasnik BiH 18/03)
and `corpus/canton-tuzlanski/zakon-o-osnovnom-odgoju-i-obrazovanju/` (consolidated text 10/20 with the later
amendments applied; čl. 21 st. 4 to 6 as worded by 5/25).

**State law.** čl. 12 st. 1: every pupil of compulsory age enrols in the school of the enrolment area of residence.
St. 2: "Pohađanje određene škole je obavezno, osim ako učenik ne pohađa privatnu školu ili je izuzet od pohađanja
škole kao što je to predviđeno ovim zakonom." St. 3: "Na zahtjev roditelja djeteta, nadležno ministarstvo može, u
iznimnim slučajevima, dijete izuzeti od obaveze pohađanja određene škole iz ovog člana, ako je to potrebno da bi se
zaštitila prava djeteta i ako se nađe da je to najbolje u interesu djeteta." The two conditions are joined by 'i'.

**Cantonal law.** čl. 21 st. 4: "Iznimno, s ciljem osiguranja najboljeg interesa djeteta, Ministarstvo može, na
zahtjev roditelja, dati suglasnost za upis djeteta u školu izvan školskog područja …, sukladno stavku (5)". St. 5: "…
može dati radi zaštite prava djeteta ili ako nađe da je to u najboljem interesu djeteta, pod uvjetom da se obje škole
nalaze na području Kantona i da škola za koju se odobrava upis raspolaže prostornim i svim drugim kapacitetima".
St. 6: best interest "podrazumijeva" extended stay in a preschool institution, "udaljenost mjesta uposlenja
roditelja", free activities and "postojanje drugih specifičnih razloga za koje Ministarstvo procijeni …". The two
grounds are joined by 'ili'.

**The collision.** The parents ask for a school near their workplace. The canton's Ministry may consent on that ground
alone; the state law forbids the exemption unless it is also needed to protect the child's rights.

**Readings.**

* The conduct is the Ministry's answer: whether it exempts the child from the area school (the canton's "suglasnost za
  upis … izvan školskog područja" is that exemption).
* State open terms: "u iznimnim slučajevima", "potrebno da bi se zaštitila prava djeteta", "najbolje u interesu
  djeteta". The theorem assumes only that the second is **not** met in the witness: a finding that the shorter way
  to the parents' work is convenient, but that no right of the child needs protecting.
* One could argue that whatever is in the child's best interest also protects a right of the child (to have that
  interest considered). Then st. 3's first condition would add nothing to the second; the article states both, joined
  by 'i', so each is read as a condition of its own.
* The canton's "Iznimno" introduces the exception to st. 3 of its own article and refers to st. 5 for the grounds; it
  is no further ground. Were it read as the state's "iznimni slučajevi", the conflict would stand, since the theorem
  does not need that term to fail.
* St. 6 defines the best interest of st. 5, so the listed circumstances are facts of the case, and only "drugi
  specifični razlozi" is an open term.

**Priority.** Two legal orders and no clause giving way, so no reconciling rule applies.
-/

namespace BihLaw.Findings.Bih0659CrossCheck

open BihLaw

/-- A request for a primary school outside the pupil's school area. -/
structure Request where
  /-- the pupil lives in Tuzlanski kanton -/
  inCanton : Bool
  /-- the pupil is of the age of compulsory attendance -/
  compulsoryAge : Bool
  /-- the school asked for is private (no enrolment area) -/
  privateSchool : Bool
  /-- the parents requested the exemption -/
  parentsRequest : Bool
  /-- both schools are in the canton (st. 5) -/
  bothSchoolsInCanton : Bool
  /-- the school asked for has the room and other capacity (st. 5) -/
  capacity : Bool
  /-- st. 6: the child stays in the extended stay of a preschool institution -/
  extendedStay : Bool
  /-- st. 6: the distance of the parents' workplace speaks for the other school -/
  parentsWorkplace : Bool
  /-- st. 6: the child takes part in free out-of-class activities -/
  activities : Bool
  deriving Repr, DecidableEq

/-- What the Ministry answers. -/
structure Answer where
  exempts : Bool
  deriving Repr, DecidableEq

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03", article }

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Закон о основном одгоју и образовању",
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 8/21, 11/21, 22/21, 5/22, 6/22 – presuda Ustavnog suda FBiH U-31/21, 10/22, 11/22, 9/23 – presuda Ustavnog suda FBiH U-25/22, 12/23, 5/25",
    article }

def exceptionalCase : OpenTerm Request :=
  { term := "u iznimnim slučajevima", source := stateSrc "čl. 12 st. 3",
    decidedBy := "nadležno ministarstvo",
    why := "the law does not say which cases are exceptional" }

def neededForRights : OpenTerm Request :=
  { term := "potrebno da bi se zaštitila prava djeteta", source := stateSrc "čl. 12 st. 3",
    decidedBy := "nadležno ministarstvo",
    why := "the law does not say which rights, or when an exemption is needed to protect them" }

def bestForChild : OpenTerm Request :=
  { term := "ako se nađe da je to najbolje u interesu djeteta", source := stateSrc "čl. 12 st. 3",
    decidedBy := "nadležno ministarstvo",
    why := "an assessment of the single child's interest" }

def cantonRights : OpenTerm Request :=
  { term := "radi zaštite prava djeteta", source := cantonSrc "čl. 21 st. 5",
    decidedBy := "Ministarstvo obrazovanja i nauke Tuzlanskog kantona",
    why := "the law does not say which rights, or when the consent protects them" }

def otherReasons : OpenTerm Request :=
  { term := "postojanje drugih specifičnih razloga za koje Ministarstvo procijeni da su u najboljem interesu djeteta",
    source := cantonSrc "čl. 21 st. 6",
    decidedBy := "Ministarstvo obrazovanja i nauke Tuzlanskog kantona",
    why := "left to the Ministry's assessment" }

/-- čl. 21 st. 6: what the child's best interest of st. 5 means. -/
def cantonBestInterest (s : Request) : Prop :=
  s.extendedStay = true ∨ s.parentsWorkplace = true ∨ s.activities = true ∨ otherReasons.Holds s

/-- čl. 12 st. 1 to 3: a pupil of compulsory age, not enrolling in a private school, attends the area school; the
ministry may exempt only on the parents' request, in exceptional cases, if needed to protect the child's rights
**and** found best in the child's interest. -/
def stateLimit : Norm Request Answer :=
  { source := stateSrc "čl. 12 st. 2, 3",
    scope := fun s => s.compulsoryAge = true ∧ s.privateSchool = false,
    deontic := .duty fun s a => a.exempts = true →
      s.parentsRequest = true ∧ exceptionalCase.Holds s ∧ neededForRights.Holds s ∧ bestForChild.Holds s }

/-- čl. 21 st. 4 to 6: on the request of the parents of a pupil bound to attend, the Ministry may consent to a public
school (st. 8 leaves private ones out) outside the area, to protect the child's rights **or** in the child's best
interest, both schools being in the canton and the school asked for having the capacity. -/
def cantonConsent : Norm Request Answer :=
  { source := cantonSrc "čl. 21 st. 4, 5, 6",
    scope := fun s => s.inCanton = true ∧ s.compulsoryAge = true ∧ s.privateSchool = false ∧
      s.parentsRequest = true ∧ s.bothSchoolsInCanton = true ∧ s.capacity = true ∧
      (cantonRights.Holds s ∨ cantonBestInterest s),
    deontic := .permission fun _ a => a.exempts = true }

/-- Wherever the cantonal law allows the consent and it is not needed to protect the child's rights, the state law
forbids it. -/
theorem collide_of (s : Request) (h : cantonConsent.scope s) (hr : ¬ neededForRights.Holds s) :
    Collide cantonConsent stateLimit s :=
  ⟨Norm.applies_of_no_exceptions rfl h,
   Norm.applies_of_no_exceptions rfl ⟨h.2.1, h.2.2.1⟩,
   ⟨true⟩, rfl, fun hd => hr (hd rfl).2.2.1⟩

theorem unsettled : ¬ Settled cantonConsent stateLimit ∧ ¬ Settled stateLimit cantonConsent :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The parents of a first-grade pupil in the canton ask for the public school next to their workplace, which has
room; no other circumstance of st. 6 is present. -/
def witness : Request :=
  { inCanton := true, compulsoryAge := true, privateSchool := false, parentsRequest := true,
    bothSchoolsInCanton := true, capacity := true, extendedStay := false, parentsWorkplace := true,
    activities := false }

/-- The request of `witness`, if the exemption is not needed to protect the child's rights: čl. 21 st. 4 to 6 let the
Ministry consent because of the parents' workplace; čl. 12 st. 3 of the state law does not. -/
theorem conflict (hr : ¬ neededForRights.Holds witness) : GenuineConflict cantonConsent stateLimit :=
  ⟨witness, collide_of witness ⟨rfl, rfl, rfl, rfl, rfl, rfl, Or.inr (Or.inr (Or.inl rfl))⟩ hr, unsettled⟩

/-- Control: where all three state terms are met on the parents' request, the consent is lawful under both. -/
theorem no_collide_when_met (s : Request) (hp : s.parentsRequest = true)
    (h : Determined [exceptionalCase, neededForRights, bestForChild] s) :
    ¬ Collide cantonConsent stateLimit s := by
  intro ⟨_, _, _, _, hn⟩
  exact hn fun _ => ⟨hp, h _ (by simp), h _ (by simp), h _ (by simp)⟩

end BihLaw.Findings.Bih0659CrossCheck
