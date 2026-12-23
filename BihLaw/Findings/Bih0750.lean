import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0750: a temporary montage object or kiosk of up to 12 m² used for more than 90 days: no building permit needed (čl. 109 st. 1 tač. b) vs placed only on a building permit for temporary buildings (čl. 123 st. 1)

Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog
kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26; the amending laws
applied in MH-190, no consolidated text after 7/13 exists), čl. 2 st. 1 tač. 31, čl. 76 st. 1, čl. 108 st. 1, čl. 109
st. 1–4 (as 7/26 replaced the article), čl. 123 st. 1–2. Formalized in MH-771 (found by the schedule `bpk-zpug-123`,
`BihLaw/Discovery/BpkZpug123.lean`); the twin of BIH-0653 (Županija Posavska).

Modelling choices.
* Situation: an object to be placed, with the facts the two provisions test. Conduct: whether it is placed, and
  whether a building permit for temporary buildings was obtained.
* 'gotove konstrukcije površine do 12 m2' is read as qualifying the montage objects and the kiosks alike (the narrower
  permission); 'do' is inclusive.
* **The reading the finding rests on**: tač. b covers temporary montage objects too. The text sets no limit to
  permanent ones; a 'privremena građevina' is one 'montažno demontažne izvedbe' (čl. 2 st. 1 tač. 31), and čl. 76 st. 1
  provides the urban planning consent čl. 109 st. 2 asks for also 'za privremene i jednostavne građevine'. If tač. b
  meant permanent objects only, nothing would collide (`no_overlap_if_permanent_only`).
* In čl. 123 st. 1 the clause 'koji će se koristiti duže od 90 dana' is attached to the montage objects; whether it
  also limits the buildings for fairs does not matter here, the witness is not one.
* Čl. 109 st. 3 and 4 (the inspector's check on the investor's call; technical inspection and certificate afterwards)
  are duties of procedure, not conditions st. 2 sets for building without a permit; they are left out.
* Priority: one act; the conditions cross (`incomparable`). Čl. 108 st. 1 makes čl. 109 an exception to its own general
  permit duty ('osim u slučajevima iz člana 109.'), not to čl. 123; čl. 109 and čl. 123 do not name each other. That
  čl. 109 is text of 7/26 and čl. 123 of 7/13 decides nothing between provisions of one act.
-/

namespace BihLaw.Findings.Bih0750

open BihLaw

/-- An object an investor wants to place. -/
structure Object where
  /-- 'montažni objekat' or 'kiosk gotove konstrukcije' -/
  montage : Bool
  /-- 'privremeni' -/
  temporary : Bool
  /-- 'građevina za potrebe sajmova i javnih manifestacija' -/
  forFairOrEvent : Bool
  /-- the area, in dm² (12 m² = 1200 dm²) -/
  areaDm2 : Nat
  /-- the days it is to be used, counted from its placing -/
  daysOfUse : Nat
  /-- 'prethodno riješeni imovinsko-pravni odnosi o čemu postoji valjan dokaz' -/
  propertySettled : Bool
  /-- 'uredno zatražena i dobivena lokacijska informacija, odnosno urbanistička saglasnost' -/
  locationInformationOrConsent : Bool
  /-- 'napravljen odgovarajući projekat za izvođenje sa elaboratom o iskolčavanju objekta' -/
  designWithStakingStudy : Bool
  /-- 'izvršeno njegovo iskolčavanje od strane ovlaštenog organa' -/
  stakedOut : Bool

/-- What the investor does. -/
structure Course where
  placed : Bool
  /-- 'odobrenje za građenje za privremene građevine' obtained -/
  temporaryBuildingPermit : Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26",
    article }

/-- Čl. 109 st. 2: "Radovi iz prethodnog stava mogu se izvoditi bez odobrenja za građenje jedino ako su prethodno
riješeni imovinsko-pravni odnosi o čemu postoji valjan dokaz, uredno zatražena i dobivena lokacijska informacija,
odnosno urbanistička saglasnost, napravljen odgovarajući projekat za izvođenje sa elaboratom o iskolčavanju objekta i
drugog zahvata u prostoru, te izvršeno njegovo iskolčavanje od strane ovlaštenog organa." -/
def Prepared (o : Object) : Prop :=
  o.propertySettled = true ∧ o.locationInformationOrConsent = true ∧ o.designWithStakingStudy = true ∧
    o.stakedOut = true

/-- Čl. 109 st. 1 tač. b with st. 2: "Odobrenje za građenje nije potrebno za: … b) postavljanje montažnih objekata i
kioska gotove konstrukcije površine do 12 m2."

Conditions encoded: a montage object or kiosk, at most 12 m², all four conditions of st. 2. Allows: placing it without
a building permit. -/
def noPermitNeeded : Norm Object Course :=
  { source := src "čl. 109 st. 1 tač. b"
    scope := fun o => o.montage = true ∧ o.areaDm2 ≤ 1200 ∧ Prepared o
    deontic := .permission fun _ c => c.placed = true ∧ c.temporaryBuildingPermit = false }

/-- Čl. 123 st. 1: "Građevine za potrebe sajmova i javnih manifestacija, te privremeni montažni objekti koji će se
koristiti duže od 90 dana od njihovog postavljanja, mogu se postavljati samo na osnovu odobrenja za građenje za
privremene građevine."

Conditions encoded: a building for fairs or public events, or a temporary montage object to be used for more than 90
days. Compliant: it is not placed without the permit. -/
def onlyWithPermit : Norm Object Course :=
  { source := src "čl. 123 st. 1"
    scope := fun o => o.forFairOrEvent = true ∨ (o.temporary = true ∧ o.montage = true ∧ 90 < o.daysOfUse)
    deontic := .duty fun _ c => c.placed = true → c.temporaryBuildingPermit = true }

/-- A temporary kiosk of 10 m² for a season of 180 days, all conditions of čl. 109 st. 2 met. -/
def kiosk : Object :=
  { montage := true, temporary := true, forFairOrEvent := false, areaDm2 := 1000, daysOfUse := 180,
    propertySettled := true, locationInformationOrConsent := true, designWithStakingStudy := true, stakedOut := true }

theorem collide : Collide noPermitNeeded onlyWithPermit kiosk :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl (Or.inr ⟨rfl, rfl, by decide⟩),
    { placed := true, temporaryBuildingPermit := false }, ⟨rfl, rfl⟩, fun h => Bool.noConfusion (h rfl)⟩

/-- The conditions cross: the same kiosk for 60 days is under čl. 109 only, a temporary montage object of 50 m² for
180 days under čl. 123 only. -/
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

/-- The witness in words: an investor with settled property relations, a time-limited urban planning consent, a design
with the staking study and the staking done places a temporary kiosk of finished construction of 10 m² in Goražde for
a season of 180 days. It is a kiosk of up to 12 m², so under čl. 109 st. 1 tač. b no building permit is needed; it is a
temporary montage object to be used for more than 90 days, so under čl. 123 st. 1 it may be placed only on a building
permit for temporary buildings. One act, crossing conditions, no clause on priority: the collision is genuine. -/
theorem conflict : GenuineConflict noPermitNeeded onlyWithPermit :=
  ⟨kiosk, collide,
    unsettled_within_act_of_incomparable rfl incomparable.1 incomparable.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The other reading: were tač. b limited to permanent objects, no montage object (not for a fair or event) would fall
under both provisions. -/
theorem no_overlap_if_permanent_only (o : Object) (hf : o.forFairOrEvent = false) (hp : o.temporary = false) :
    ¬ onlyWithPermit.scope o := by
  rintro (h | ⟨h, _⟩)
  · rw [hf] at h; cases h
  · rw [hp] at h; cases h

end BihLaw.Findings.Bih0750
