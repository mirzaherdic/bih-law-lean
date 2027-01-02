import BihLaw.Defeasible

/-!
# BIH-2559, cross-check (MH-3086)

Second formalization, written from the claim and the articles in `corpus/` without the first module.

FBiH: does the Tax Administration give a personal identification number (LIB) to an insured person who is already
registered in the unified system of Republika Srpska or of the Brčko District?

**Terms** (law, čl. 3): tač. 1 'Jedinstveni sistem' and čl. 2 'Porezna uprava' are those of the Federation; tač. 13
'Lični identifikacioni broj je jedinstveni broj koji Porezna uprava dodjeljuje svakom osiguranom licu upisanom u
Jedinstveni sistem'. A number given by another tax authority is therefore not the LIB of this law.
-/

namespace BihLaw.Findings.Bih2559CrossCheck

/-- A person whose application is before the Tax Administration of the Federation. -/
structure Case where
  /-- an 'osigurano lice' of čl. 3 tač. 8 in the procedure of registration ('U postupku registracije') -/
  registering : Bool
  /-- 'registrovan u Jedinstveni sistem Republike Srpske i Brčko Distrikta' (either of them) -/
  inOtherSystem : Bool
  /-- already holds a LIB of the Federation's Tax Administration -/
  hasLib : Bool
  /-- holds a personal number given by the tax authority of Republika Srpska or the District -/
  hasOtherNumber : Bool

/-- Whether the Tax Administration assigns a LIB. -/
abbrev Assigns := Bool

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa"
    gazette := "Službene novine Federacije BiH 73/09, 38/10, 77/10, 9/11, 1/13, 83/14, 1/15, 48/16, 25/17, 53/19, 93/19, 105/21, 20/22, 77/23, 86/26"
    article }

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa"
    gazette := "Službene novine Federacije BiH 42/09, 109/12, 86/15, 30/16, 96/21"
    article }

/-- Čl. 7 st. 5: 'LIB se ne dodjeljuje osiguranicima registrovanim u Jedinstveni sistem Republike Srpske i Brčko
Distrikta, već se ažuriraju postojeće evidencije.' It stands after st. 4, on applications entered in the system. -/
def noNumber : Norm Case Assigns :=
  { source := rulebook "čl. 7 st. 5"
    scope := fun s => s.registering = true ∧ s.inOtherSystem = true
    deontic := .duty fun _ c => c = false }

/-- Čl. 10 st. 4: 'U postupku registracije Porezna uprava svakom osiguranom licu dodjeljuje lični identifikacioni broj.
Osiguranom licu dodjeljuje se samo jedan lični identifikacioni broj.' The second sentence takes out who already has
one. -/
def oneNumberEach : Norm Case Assigns :=
  { source := law "čl. 10 st. 4"
    scope := fun s => s.registering = true
    exceptions := [⟨law "čl. 10 st. 4, second sentence", fun s => s.hasLib = true⟩]
    deontic := .duty fun _ c => c = true }

/-- Registered in Republika Srpska, now registered for the first time in the Federation, with no number at all. -/
def witness : Case := ⟨true, true, false, false⟩

/-- Every person of the other systems without a LIB is a case. -/
theorem collide_of (s : Case) (hr : s.registering = true) (ho : s.inOtherSystem = true) (hl : s.hasLib = false) :
    Collide noNumber oneNumberEach s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hr, ho⟩, ⟨hr, ?_⟩, ?_⟩
  · intro e he
    simp only [oneNumberEach, List.mem_singleton] at he
    subst he
    simp [hl]
  · intro c ⟨h1, h2⟩
    have h1' : c = false := h1
    have h2' : c = true := h2
    rw [h1'] at h2'
    cases h2'

/-- **The conflict.** A person registered in the system of Republika Srpska takes a job in the Federation and is
registered there for the first time. The rulebook says that no LIB is assigned; the law has the Tax Administration
assign one to every insured person it registers. A bylaw against its law, with no clause that orders them. -/
theorem conflict : GenuineConflict noNumber oneNumberEach :=
  ⟨witness, collide_of witness rfl rfl rfl, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- It does not matter whether the other authority gave the person a number: čl. 3 tač. 13 speaks of the number of the
Federation's Tax Administration. -/
theorem conflict_with_other_number : GenuineConflictAt noNumber oneNumberEach ⟨true, true, false, true⟩ :=
  ⟨collide_of _ rfl rfl rfl, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls: the other readings -/

/-- 'Samo jedan' read as reaching a number of another tax authority too, against čl. 3 tač. 13. -/
def oneNumberAnywhere : Norm Case Assigns :=
  { oneNumberEach with
    exceptions := [⟨law "čl. 10 st. 4, second sentence", fun s => s.hasLib = true ∨ s.hasOtherNumber = true⟩] }

/-- Even then the conflict stays for a person the other system registered without giving a number (the RS tax procedure
law čl. 30 st. 4 registers natural persons under their citizen's number or gives them a LIB). -/
theorem conflict_if_one_number_anywhere : GenuineConflict noNumber oneNumberAnywhere := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨rfl, ?_⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [oneNumberAnywhere, List.mem_singleton] at he
    subst he
    simp [witness]
  · intro c ⟨h1, h2⟩
    have h1' : c = false := h1
    have h2' : c = true := h2
    rw [h1'] at h2'
    cases h2'

/-- 'Postojeće evidencije' read as limiting st. 5 to persons who already have a record, and so a LIB, in the
Federation's system. -/
def noSecondNumber : Norm Case Assigns :=
  { noNumber with scope := fun s => s.registering = true ∧ s.inOtherSystem = true ∧ s.hasLib = true }

/-- Then nothing collides. Against it: st. 2 and 4 already say this of everyone, so st. 5 would add nothing by naming
the other two systems. -/
theorem no_conflict_if_only_recorded_persons : ¬ GenuineConflict noSecondNumber oneNumberEach := by
  intro ⟨s, hg⟩
  exact not_genuine_of_defeated (Or.inr ⟨_, List.mem_cons_self .., hg.1.1.1.2.2⟩) hg

end BihLaw.Findings.Bih2559CrossCheck
