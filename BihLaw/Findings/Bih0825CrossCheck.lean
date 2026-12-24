import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0825, cross-check (MH-1145)

Second formalization, written without reading `BihLaw.Findings.Bih0825` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1145 and the two laws in `corpus/`.

**State framework law** (18/03):

* čl. 51 st. 1: "Svaka škola ima školski odbor."
* čl. 51 st. 3: "Članovi školskog odbora biraju se iz reda osoblja škole, osnivača škole, lokalne zajednice i
  roditelja, u skladu sa zakonom propisanom procedurom, a po principu ravnopravne zastupljenosti predstavnika
  navedenih struktura."

**Kanton Sarajevo** (27/24):

* čl. 106 st. 6: "Izuzetno iz st. (2), (3) i (4) ovog člana školski odbor škole, srednjoškolskog i školskog centra kao
  javne ustanove koju je osnovala vjerska zajednica odnosno crkva samostalno ili sa drugim pravnim ili fizičkim licem
  broji četiri člana i to: jedan predstavnik osnivača - predsjednik, jedan predstavnik Ministarstva, jedan predstavnik
  roditelja učenika škole i jedan predstavnik radnika škole."
* čl. 11 st. 3: for these schools "pitanja, koja se odnosi na izbor i imenovanje organa upravljanja i rukovođenja …
  uređuje se posebnim ugovorom koji zaključuju Vlada i vjerska zajednica ili crkva"; st. 4: "Ostale odredbe ovog zakona
  odnose se i na škole kao javne ustanove čiji je osnivač vjerska zajednica ili crkva, osim u dijelovima utvrđenim u
  stavu (3) ovog člana."

**Readings.** 'Ravnopravna zastupljenost' is taken at its weakest: each of the four named groups has at least one
member. Equal numbers would only ask more (`conflict_equal_numbers`). The state law leaves the *procedure* to the
law, not the groups. The Ministry's member is not the local community's: čl. 106 st. 2 names a member of the
Ministry and one of the municipality side by side. A contract under čl. 11 st. 3 that sets the board's composition
itself is an exception to čl. 106 st. 6; the witness has none.

**Changed after the comparison** (the blind version is commit 6784e8f13, which proved the same conflict): where a
municipality or the City founded the school together with the religious community, the founders' member is counted for
the local community too (`municipalityCoFounds`), as in the first module. It only weakens the state norm.
-/

namespace BihLaw.Findings.Bih0825CrossCheck

open BihLaw

/-- A school in Kanton Sarajevo whose board is being appointed. -/
structure Situation where
  /-- a school, secondary-school centre or school centre that is a 'javna ustanova' -/
  publicInstitution : Bool
  /-- founded by a religious community or church, alone or with another person -/
  foundedByReligiousCommunity : Bool
  /-- the 'drugo pravno lice' that founded it too is a municipality or the City -/
  municipalityCoFounds : Bool
  /-- a contract under čl. 11 st. 3 sets the composition of the board otherwise -/
  contractSetsBoard : Bool

/-- The board: how many members represent each group. -/
structure Board where
  founder : Nat
  ministry : Nat
  parents : Nat
  staff : Nat
  localCommunity : Nat

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 18/03", article }

def ks (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 27/24", article }

/-- The members who count for the local community. -/
def forCommunity (s : Situation) (b : Board) : Nat :=
  b.localCommunity + if s.municipalityCoFounds = true then b.founder else 0

/-- Each group of čl. 51 st. 3 is represented. -/
def EachRepresented (s : Situation) (b : Board) : Prop :=
  0 < b.staff ∧ 0 < b.founder ∧ 0 < forCommunity s b ∧ 0 < b.parents

/-- The stricter reading: represented, and in equal numbers. -/
def EqualNumbers (s : Situation) (b : Board) : Prop :=
  EachRepresented s b ∧ b.staff = b.founder ∧ b.founder = forCommunity s b ∧ forCommunity s b = b.parents

/-- čl. 51 st. 3, for a given meaning of 'ravnopravna zastupljenost'. 'Svaka škola' (st. 1): every school of the
situation type, without a condition. -/
def boardOf (meaning : Situation → Board → Prop) : Norm Situation Board :=
  { source := okvirni "čl. 51 st. 3"
    enacted := 20030701
    scope := fun _ => True
    deontic := .duty meaning }

def fourGroups : Norm Situation Board := boardOf EachRepresented

/-- čl. 11 st. 3, 4: the contract sets the board. -/
def contract : Exception Situation :=
  { source := ks "čl. 11 st. 3, 4", holds := fun s => s.contractSetsBoard = true }

/-- čl. 106 st. 6: four members, one each for the founder, the Ministry, the parents and the staff. -/
def religiousSchoolBoard : Norm Situation Board :=
  { source := ks "čl. 106 st. 6"
    enacted := 20240719
    scope := fun s => s.publicInstitution = true ∧ s.foundedByReligiousCommunity = true
    exceptions := [contract]
    deontic := .duty fun _ b =>
      b = { founder := 1, ministry := 1, parents := 1, staff := 1, localCommunity := 0 } }

def witness : Situation :=
  { publicInstitution := true, foundedByReligiousCommunity := true, municipalityCoFounds := false
    contractSetsBoard := false }

/-- Any meaning under which the local community has a member conflicts with čl. 106 st. 6. -/
theorem conflict_of_meaning (meaning : Situation → Board → Prop)
    (h : ∀ s b, meaning s b → 0 < forCommunity s b) :
    GenuineConflict (boardOf meaning) religiousSchoolBoard := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, ?_, ?_⟩,
    unsettled_of_order_ne (by simp [boardOf, religiousSchoolBoard, ks, okvirni]) (fun h => h) (fun h => h)⟩
  · refine ⟨by simp [religiousSchoolBoard, witness], ?_⟩
    intro e he
    simp [religiousSchoolBoard] at he
    subst he
    simp [contract, witness]
  · intro b ⟨h1, h2⟩
    have h2' : b = { founder := 1, ministry := 1, parents := 1, staff := 1, localCommunity := 0 } := h2
    have h3 := h witness b h1
    rw [h2'] at h3
    exact Nat.lt_irrefl 0 h3

/-- **Witness**: a public school in Kanton Sarajevo founded by a church alone, with no contract setting its board
otherwise. The canton fixes four members, none for the local community; the state law requires that group to be
represented on an equal footing with staff, founder and parents. No board does both. The orders differ, and no
clause of either law yields. -/
theorem conflict : GenuineConflict fourGroups religiousSchoolBoard :=
  conflict_of_meaning EachRepresented fun _ _ h => h.2.2.1

/-- The same on the stricter reading of 'ravnopravna zastupljenost'. -/
theorem conflict_equal_numbers : GenuineConflict (boardOf EqualNumbers) religiousSchoolBoard :=
  conflict_of_meaning EqualNumbers fun _ _ h => h.1.2.2.1

end BihLaw.Findings.Bih0825CrossCheck
