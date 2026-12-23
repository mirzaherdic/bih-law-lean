import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0653: a temporary montage object or kiosk of up to 12 m² used for more than 90 days: no building permit needed (čl. 121 st. 1) vs placed only on a building permit for temporary buildings (čl. 134 st. 1)

Zakon o prostornom uređenju i građenju Županije Posavske (Narodne novine Županije Posavske 6/16, 10/19, 9/24; 6/16 with
the amending laws applied by hand in MH-163, no official consolidated text exists), čl. 2 st. 1 tač. 35, čl. 120 st. 1,
čl. 121 st. 1–3, čl. 134 st. 1–2. Formalized in MH-728 (found by the schedule `zp-zpug-134`,
`BihLaw/Discovery/ZpZpug134.lean`).

Modelling choices.
* Situation: an object to be placed, with the facts the two provisions test. Conduct: whether it is placed, and
  whether a building permit for temporary buildings was obtained.
* Čl. 121 st. 1 is formalized for its fourth indent, the only one on montage objects. 'površine do 12 m2' is read as
  qualifying the montage objects and the kiosks alike (the narrower permission); 'do' is inclusive.
* **The reading the finding rests on**: the fourth indent covers temporary montage objects too. The text sets no limit
  to permanent ones, and the act describes a 'privremena građevina' as one 'montažno demontažne izvedbe' (čl. 2 st. 1
  tač. 35), as a kiosk of finished construction is. If it meant permanent objects only, nothing would collide
  (`no_overlap_if_permanent_only`).
* Čl. 121 st. 3 (technical inspection and a decision on completion afterwards) is a later duty of the investor, not a
  condition of placing the object without a permit; it is left out.
* Priority: one act; the conditions cross (`incomparable`). Čl. 120 st. 1 makes čl. 121 an exception to its own general
  permit duty ('osim u slučajevima iz članka 121.'), not to čl. 134; čl. 121 and čl. 134 do not name each other.
-/

namespace BihLaw.Findings.Bih0653

open BihLaw

/-- An object an investor wants to place. -/
structure Object where
  /-- 'montažni objekt' or 'kiosk gotove konstrukcije' -/
  montage : Bool
  /-- 'privremeni' -/
  temporary : Bool
  /-- 'građevina za potrebe sajmova i javnih manifestacija' -/
  forFairOrEvent : Bool
  /-- the area, in dm² (12 m² = 1200 dm²) -/
  areaDm2 : Nat
  /-- the days it is to be used, counted from its placing -/
  daysOfUse : Nat
  /-- 'prethodno riješeni imovinsko-pravni odnosi, o čemu postoji valjan dokaz' -/
  propertySettled : Bool
  /-- 'uredno ishodovana dobivena lokacijska informacija, odnosno urbanistička suglasnost' -/
  locationInformationOrConsent : Bool
  /-- 'urađen odgovarajući projekt za izvođenje sa elaboratom o iskolčavanju objekta' -/
  designWithStakingStudy : Bool
  /-- 'izvršeno njegovo iskolčavanje od strane ovlaštenog organa' -/
  stakedOut : Bool

/-- What the investor does. -/
structure Course where
  placed : Bool
  /-- 'odobrenje za građenje za privremene građevine' obtained -/
  temporaryBuildingPermit : Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju Županije Posavske",
    gazette := "Narodne novine Županije Posavske 6/16, 10/19, 9/24", article }

/-- Čl. 121 st. 2: "Izgradnja objekata i radovi iz prethodnog stavka mogu se izvoditi bez odobrenja za građenje jedino
ako su prethodno riješeni imovinsko-pravni odnosi, o čemu postoji valjan dokaz, uredno ishodovana dobivena lokacijska
informacija, odnosno urbanistička suglasnost, urađen odgovarajući projekt za izvođenje sa elaboratom o iskolčavanju
objekta i drugog zahvata u prostoru te izvršeno njegovo iskolčavanje od strane ovlaštenog organa." -/
def Prepared (o : Object) : Prop :=
  o.propertySettled = true ∧ o.locationInformationOrConsent = true ∧ o.designWithStakingStudy = true ∧
    o.stakedOut = true

/-- Čl. 121 st. 1, fourth indent, with st. 2: "Odobrenje za građenje nije potrebno za: … – montažne objekte i kioske
gotove konstrukcije i površine do 12 m2".

Conditions encoded: a montage object or kiosk, at most 12 m², all four conditions of st. 2. Allows: placing it without
a building permit. -/
def noPermitNeeded : Norm Object Course :=
  { source := src "čl. 121 st. 1"
    enacted := 20160726
    scope := fun o => o.montage = true ∧ o.areaDm2 ≤ 1200 ∧ Prepared o
    deontic := .permission fun _ c => c.placed = true ∧ c.temporaryBuildingPermit = false }

/-- Čl. 134 st. 1: "Građevine za potrebe sajmova i javnih manifestacija, te privremeni montažni objekti koji će se
koristiti duže od 90 dana od njihovog postavljanja, mogu se postavljati samo na temelju odobrenja za građenje za
privremene građevine."

Conditions encoded: a building for fairs or public events, or a temporary montage object to be used for more than 90
days (the clause 'koji će se koristiti duže od 90 dana' qualifies the montage objects). Compliant: it is not placed
without the permit. -/
def onlyWithPermit : Norm Object Course :=
  { source := src "čl. 134 st. 1"
    enacted := 20160726
    scope := fun o => o.forFairOrEvent = true ∨ (o.temporary = true ∧ o.montage = true ∧ 90 < o.daysOfUse)
    deontic := .duty fun _ c => c.placed = true → c.temporaryBuildingPermit = true }

/-- A temporary kiosk of 10 m² for a season of 180 days, all conditions of čl. 121 st. 2 met. -/
def kiosk : Object :=
  { montage := true, temporary := true, forFairOrEvent := false, areaDm2 := 1000, daysOfUse := 180,
    propertySettled := true, locationInformationOrConsent := true, designWithStakingStudy := true, stakedOut := true }

theorem kiosk_small : noPermitNeeded.scope kiosk := ⟨rfl, by decide, rfl, rfl, rfl, rfl⟩

theorem kiosk_long : onlyWithPermit.scope kiosk := Or.inr ⟨rfl, rfl, by decide⟩

theorem collide : Collide noPermitNeeded onlyWithPermit kiosk :=
  ⟨Norm.applies_of_no_exceptions rfl kiosk_small, Norm.applies_of_no_exceptions rfl kiosk_long,
    { placed := true, temporaryBuildingPermit := false }, ⟨rfl, rfl⟩, fun h => Bool.noConfusion (h rfl)⟩

/-- The conditions cross: the same kiosk for 60 days is under čl. 121 only, a temporary montage object of 50 m² for
180 days under čl. 134 only. -/
theorem incomparable :
    ¬ MoreSpecific noPermitNeeded onlyWithPermit ∧ ¬ MoreSpecific onlyWithPermit noPermitNeeded := by
  constructor
  · refine not_moreSpecific_of (t := { kiosk with daysOfUse := 60 }) ⟨rfl, by decide, rfl, rfl, rfl, rfl⟩ ?_
    rintro (h | ⟨_, _, h⟩)
    · exact Bool.noConfusion h
    · exact absurd h (by decide)
  · refine not_moreSpecific_of (t := { kiosk with areaDm2 := 5000 }) (Or.inr ⟨rfl, rfl, by decide⟩) ?_
    rintro ⟨_, h, _⟩
    exact absurd h (by decide)

/-- The witness in words: an investor with settled property relations, a location information, a design with the staking
study and the staking done places a temporary kiosk of finished construction of 10 m² for a season of 180 days. It is a
montage object of up to 12 m², so under čl. 121 st. 1 no building permit is needed; it is a temporary montage object to
be used for more than 90 days, so under čl. 134 st. 1 it may be placed only on a building permit for temporary
buildings. One act, crossing conditions, no clause on priority: the collision is genuine. -/
theorem conflict : GenuineConflict noPermitNeeded onlyWithPermit :=
  ⟨kiosk, collide,
    unsettled_within_act_of_incomparable rfl incomparable.1 incomparable.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The other reading: were the fourth indent of čl. 121 limited to permanent objects, no montage object (not for a
fair or event) would fall under both provisions. -/
theorem no_overlap_if_permanent_only (o : Object) (hf : o.forFairOrEvent = false) (hp : o.temporary = false) :
    ¬ onlyWithPermit.scope o := by
  rintro (h | ⟨h, _⟩)
  · rw [hf] at h; cases h
  · rw [hp] at h; cases h

end BihLaw.Findings.Bih0653
