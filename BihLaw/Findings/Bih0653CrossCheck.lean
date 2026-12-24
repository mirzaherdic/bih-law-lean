import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0653, cross-check (MH-1095)

Second formalization, written without reading `BihLaw.Findings.Bih0653` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-1095 and the text in `corpus/`: Zakon o prostornom
uređenju i građenju Županije Posavske (6/16 with 10/19 and 9/24 applied by the project).

**The text.** čl. 121 st. 1: "Odobrenje za građenje nije potrebno za: … – montažne objekte i kioske gotove
konstrukcije i površine do 12 m2". st. 2: they may be built without a permit "jedino ako su prethodno riješeni
imovinsko-pravni odnosi, o čemu postoji valjan dokaz, uredno ishodovana dobivena lokacijska informacija, odnosno
urbanistička suglasnost, urađen odgovarajući projekt za izvođenje sa elaboratom o iskolčavanju … te izvršeno njegovo
iskolčavanje". čl. 134 st. 1: "Građevine za potrebe sajmova i javnih manifestacija, te privremeni montažni objekti
koji će se koristiti duže od 90 dana od njihovog postavljanja, mogu se postavljati samo na temelju odobrenja za
građenje za privremene građevine."

**Reading.** "gotove konstrukcije i površine do 12 m2" is taken to qualify the montage objects as well as the kiosks,
the narrower reading. In čl. 134 the 90 days qualify the montage objects, not the buildings for fairs. čl. 2 tač. 35
defines a temporary building as "montažno demontažne izvedbe … sa jasno definiranim ograničenim rokom upotrebe";
čl. 121 says nothing of the time of use, so temporary and lasting objects both fall under it.

**Priority.** One act and no clause on priority. čl. 120 st. 1 ("samo na temelju pravomoćnog odobrenja za građenje …,
osim u slučajevima iz članka 121. ovog Zakona") carves čl. 121 out of its own duty only; čl. 134 has a duty of its own
('samo na temelju') and no such exception, and čl. 121 does not say "bez obzira na članak 134". The conditions cross:
čl. 121 alone covers a small lasting object, čl. 134 alone a large temporary one. Neither is the special rule.
-/

namespace BihLaw.Findings.Bih0653CrossCheck

open BihLaw BihLaw.Patterns

/-- One object to be placed on a site. -/
structure Situation where
  /-- "montažne objekte i kioske" -/
  montageOrKiosk : Bool
  /-- "gotove konstrukcije" -/
  readyMade : Bool
  /-- "površine do 12 m2", in dm² -/
  areaDm2 : Nat
  /-- "privremeni" (čl. 134 st. 1; čl. 2 tač. 35) -/
  temporary : Bool
  /-- days of intended use from the placing -/
  daysOfUse : Nat
  /-- "za potrebe sajmova i javnih manifestacija" -/
  forFairOrPublicEvent : Bool
  /-- čl. 121 st. 2: property relations settled, with valid proof -/
  propertySettled : Bool
  /-- čl. 121 st. 2: location information or planning consent obtained -/
  locationInfoOrConsent : Bool
  /-- čl. 121 st. 2: project for execution with the setting-out report -/
  projectDone : Bool
  /-- čl. 121 st. 2: set out by the authorised body -/
  setOut : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | placeWithPermit
  | placeWithoutPermit
  | doNotPlace
  deriving DecidableEq, Repr

def zp (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law
    act := "Zakon o prostornom uređenju i građenju Županije Posavske"
    gazette := "Narodne novine Županije Posavske 6/16, 10/19, 9/24", article }

/-- čl. 121 st. 2, all four preconditions of building without a permit. -/
def Preconditions (s : Situation) : Prop :=
  s.propertySettled = true ∧ s.locationInfoOrConsent = true ∧ s.projectDone = true ∧ s.setOut = true

/-- čl. 121 st. 1 al. 4 with st. 2: a ready-made montage object or kiosk of up to 12 m² may be placed without a
building permit once the preconditions of st. 2 are met. -/
def noPermitNeeded : Norm Situation Conduct :=
  { source := zp "čl. 121 st. 1 al. 4"
    enacted := 20160726
    scope := fun s => s.montageOrKiosk = true ∧ s.readyMade = true ∧ s.areaDm2 ≤ 1200 ∧ Preconditions s
    deontic := .permission fun _ c => c = .placeWithoutPermit }

/-- čl. 134 st. 1: a building for a fair or public event, or a temporary montage object to be used for more than 90
days, may be placed only on the basis of a building permit for temporary buildings. -/
def temporaryNeedsPermit : Norm Situation Conduct :=
  { source := zp "čl. 134 st. 1"
    enacted := 20160726
    scope := fun s => s.forFairOrPublicEvent = true ∨
      (s.temporary = true ∧ s.montageOrKiosk = true ∧ 90 < s.daysOfUse)
    deontic := .duty fun _ c => c ≠ .placeWithoutPermit }

/-- A temporary ready-made kiosk of 10 m², to stand for 180 days, with every precondition of čl. 121 st. 2 met. -/
def witness : Situation :=
  { montageOrKiosk := true, readyMade := true, areaDm2 := 1000, temporary := true, daysOfUse := 180
    forFairOrPublicEvent := false, propertySettled := true, locationInfoOrConsent := true, projectDone := true
    setOut := true }

/-- The same kiosk meant to stay for good: only čl. 121. -/
def lasting : Situation := { witness with temporary := false }

/-- A temporary montage hall of 200 m² for 180 days: only čl. 134. -/
def largeHall : Situation := { witness with areaDm2 := 20000 }

/-- In the witness čl. 121 lets the kiosk be placed without a permit and čl. 134 forbids exactly that, since it is a
temporary montage object used for more than 90 days. One act, crossing conditions, no priority clause: genuine. -/
theorem conflict : GenuineConflict noPermitNeeded temporaryNeedsPermit :=
  genuine_of_one_act (s := witness)
    ⟨Norm.applies_of_no_exceptions rfl (by simp [noPermitNeeded, Preconditions, witness]),
     Norm.applies_of_no_exceptions rfl (by simp [temporaryNeedsPermit, witness]),
     .placeWithoutPermit, rfl, fun h => h rfl⟩
    rfl (t₁ := lasting) (t₂ := largeHall)
    (by simp [noPermitNeeded, Preconditions, lasting, witness])
    (by simp [temporaryNeedsPermit, lasting, witness])
    (by simp [temporaryNeedsPermit, largeHall, witness])
    (by simp [noPermitNeeded, largeHall, witness])
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: a kiosk used for exactly 90 days needs no permit under čl. 134. -/
theorem no_collide_90_days : ¬ Collide noPermitNeeded temporaryNeedsPermit { witness with daysOfUse := 90 } := by
  intro h
  have := h.2.1.1
  simp [temporaryNeedsPermit, witness] at this

/-- Control: without the preconditions of čl. 121 st. 2 nothing is allowed without a permit. -/
theorem no_collide_without_preconditions :
    ¬ Collide noPermitNeeded temporaryNeedsPermit { witness with setOut := false } := by
  intro h
  have := h.1.1
  simp [noPermitNeeded, Preconditions, witness] at this

/-- Control: had čl. 134 the exception čl. 120 st. 1 has ("osim u slučajevima iz članka 121."), nothing would
collide. -/
theorem repaired (s : Situation) :
    ¬ Collide noPermitNeeded
      { temporaryNeedsPermit with exceptions := [⟨zp "čl. 121 st. 1 al. 4", noPermitNeeded.scope⟩] } s :=
  fun h => h.2.1.2 _ (List.Mem.head _) h.1.1

end BihLaw.Findings.Bih0653CrossCheck
