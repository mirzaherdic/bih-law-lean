import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0657, cross-check (MH-1095)

Second formalization, written without reading `BihLaw.Findings.Bih0657` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-1095 and the text in `corpus/`: Zakon o prostornom
uređenju i građenju Županije Posavske (6/16 with 10/19 and 9/24 applied by the project).

**The text.** čl. 99 st. 2: "Fizičke osobe - obrtnici, registrirani za obavljanje djelatnosti građenja mogu se baviti
građenjem individualnih stambenih objekata korisne površine do 300 m² i stambeno poslovnih objekata korisne površine
do 300 m² i svih objekata za koje nije potrebno ishoditi odobrenje za građenje." čl. 2 st. 1 tač. 14: "Građenjem se
smatraju i radovi rekonstrukcije, dogradnje, …, izgradnje privremenih građevina i uklanjanje građevina." čl. 153
st. 6: "Poslove uklanjanja može da radi samo pravna osoba ovlaštena za poslove izvođača građevinskih radova, sukladno
članku 99. ovog Zakona."

**Reading 'građenje'.** čl. 2 st. 1 gives the terms their meaning "u ovom Zakonu", without a reservation for the
context, so 'građenje' in čl. 99 st. 2 takes in removal. čl. 160 and 167 name 'građenje' and 'uklanjanje' side by
side, which shows the act does not always keep to its definition, but čl. 99 has nothing that narrows it. On a reading
of čl. 99 st. 2 against the definition the conflict falls away (`no_collide_if_narrow`).

**Reading čl. 153 st. 6.** "samo pravna osoba" excludes a natural person. "sukladno članku 99." refers to that
article for the contractor's authorisation; it does not bring the craftsmen of its st. 2 back in, since they are not
legal persons. It is no yielding clause.

**Conditions of čl. 99.** st. 1 requires registration and the Ministry's authorisation of every contractor ("pravna i
fizička osoba registrirana …, uz uvjet da posjeduje ovlaštenje Ministarstva"; also čl. 100 st. 6), so the craftsman
of st. 2 needs both. The removal permit (čl. 153 st. 1) is the owner's duty and changes nothing in who may do the work.

**Priority.** One act, no clause on priority, crossing conditions: čl. 99 st. 2 alone covers a craftsman building a new
house, čl. 153 st. 6 alone the removal of a large building. čl. 153 is narrower by the work, čl. 99 st. 2 by the
person and the building.
-/

namespace BihLaw.Findings.Bih0657CrossCheck

open BihLaw BihLaw.Patterns

inductive Person where
  /-- "Fizičke osobe - obrtnici" -/
  | craftsman
  /-- "pravna osoba" -/
  | legalPerson
  | otherNaturalPerson
  deriving DecidableEq, Repr

inductive Building where
  /-- "individualni stambeni objekat" (čl. 2 tač. 30) -/
  | individualDwelling
  /-- "stambeno poslovni objekat" (čl. 2 tač. 31) -/
  | dwellingAndBusiness
  | other
  deriving DecidableEq, Repr

/-- The kinds of work, sorted as čl. 2 st. 1 tač. 14 needs them. -/
inductive Work where
  | newBuilding
  /-- "uklanjanje građevina" (tač. 14; defined in tač. 26: "rušenje ili demontaža građevine ili njenog dijela, …") -/
  | removal
  /-- work that is no 'građenje', e.g. design -/
  | notConstruction
  deriving DecidableEq, Repr

/-- One job on one building, and the person who would carry it out. -/
structure Situation where
  person : Person
  /-- registered "za obavljanje djelatnosti građenja" -/
  registered : Bool
  /-- "ovlaštenje Ministarstva" (čl. 99 st. 1) -/
  authorised : Bool
  building : Building
  /-- "korisna površina", in m² -/
  usableAreaM2 : Nat
  /-- "objekata za koje nije potrebno ishoditi odobrenje za građenje" (čl. 121) -/
  noPermitObject : Bool
  work : Work
  deriving DecidableEq, Repr

inductive Conduct where
  | carryOut
  | refrain
  deriving DecidableEq, Repr

def zp (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law
    act := "Zakon o prostornom uređenju i građenju Županije Posavske"
    gazette := "Narodne novine Županije Posavske 6/16, 10/19, 9/24", article }

/-- čl. 2 st. 1 tač. 14: 'građenje' includes removal. -/
def Construction (w : Work) : Prop := w = .newBuilding ∨ w = .removal

/-- The buildings of čl. 99 st. 2. -/
def CraftsmanBuilding (s : Situation) : Prop :=
  ((s.building = .individualDwelling ∨ s.building = .dwellingAndBusiness) ∧ s.usableAreaM2 ≤ 300) ∨
    s.noPermitObject = true

/-- čl. 99 st. 2 (with st. 1), for a given meaning of 'građenje'. -/
def craftsmanMay (construction : Work → Prop) : Norm Situation Conduct :=
  { source := zp "čl. 99 st. 2"
    enacted := 20160726
    scope := fun s => s.person = .craftsman ∧ s.registered = true ∧ s.authorised = true ∧
      construction s.work ∧ CraftsmanBuilding s
    deontic := .permission fun _ c => c = .carryOut }

/-- čl. 153 st. 6: removal work may be done only by a legal person authorised as a contractor. -/
def removalOnlyByLegalPerson : Norm Situation Conduct :=
  { source := zp "čl. 153 st. 6"
    enacted := 20160726
    scope := fun s => s.work = .removal
    deontic := .duty fun s c => c = .carryOut → s.person = .legalPerson ∧ s.authorised = true }

/-- A registered and authorised craftsman is to pull down a family house of 150 m² usable area. -/
def witness : Situation :=
  { person := .craftsman, registered := true, authorised := true, building := .individualDwelling
    usableAreaM2 := 150, noPermitObject := false, work := .removal }

/-- The craftsman builds such a house: only čl. 99 st. 2. -/
def newHouse : Situation := { witness with work := .newBuilding }

/-- Removal of a building of 5000 m² that is no dwelling: only čl. 153 st. 6. -/
def largeRemoval : Situation := { witness with building := .other, usableAreaM2 := 5000 }

/-- In the witness čl. 99 st. 2, read with the definition of 'građenje', lets the craftsman remove the house, and
čl. 153 st. 6 forbids it, since the craftsman is not a legal person. One act, crossing conditions, no priority
clause: genuine. -/
theorem conflict : GenuineConflict (craftsmanMay Construction) removalOnlyByLegalPerson :=
  genuine_of_one_act (s := witness)
    ⟨Norm.applies_of_no_exceptions rfl (by simp [craftsmanMay, Construction, CraftsmanBuilding, witness]),
     Norm.applies_of_no_exceptions rfl rfl,
     .carryOut, rfl, fun h => absurd (h rfl).1 (by decide)⟩
    rfl (t₁ := newHouse) (t₂ := largeRemoval)
    (by simp [craftsmanMay, Construction, CraftsmanBuilding, newHouse, witness])
    (by simp [removalOnlyByLegalPerson, newHouse])
    rfl
    (by simp [craftsmanMay, CraftsmanBuilding, largeRemoval, witness])
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were 'građenje' in čl. 99 st. 2 read without removal, against čl. 2 tač. 14, nothing would collide. -/
theorem no_collide_if_narrow (s : Situation) :
    ¬ Collide (craftsmanMay (· = .newBuilding)) removalOnlyByLegalPerson s := by
  intro h
  have h1 : s.work = .newBuilding := h.1.1.2.2.2.1
  have h2 : s.work = .removal := h.2.1.1
  rw [h1] at h2
  cases h2

/-- Control: a dwelling of 301 m² is outside čl. 99 st. 2. -/
theorem no_collide_301 :
    ¬ Collide (craftsmanMay Construction) removalOnlyByLegalPerson { witness with usableAreaM2 := 301 } := by
  intro h
  have := h.1.1.2.2.2.2
  simp [CraftsmanBuilding, witness] at this

end BihLaw.Findings.Bih0657CrossCheck
