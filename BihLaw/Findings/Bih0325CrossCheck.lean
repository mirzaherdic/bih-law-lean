import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0325, cross-check (MH-572)

Second formalization, written without reading `BihLaw.Findings.Bih0325` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07,
59/09):

* čl. 33 st. 1: "Period na koji se bira akademsko osoblje na univerzitetu je: … docent na period od pet
  godina s mogućnošću ponovnog izbora; vanredni profesor na period od šest godina s mogućnošću ponovnog
  izbora; …".
* čl. 33 st. 3: "Period na koji se bira akademsko osoblje na visokoj školi je: … predavač visoke škole na
  period od pet godina s mogućnošću ponovnog izbora; …".
* čl. 33 st. 4: "Nakon isteka tog perioda visokoškolska ustanova dužna je zaključiti novi ugovor o radu sa
  svakim članom akademskog osoblja koji je izabran u isto ili više akademsko zvanje."
* čl. 10 st. 1: "Visokoškolske ustanove u Bosni i Hercegovini su univerziteti i visoke škole."
* čl. 63 st. 1: RS laws in the field are to be harmonized with the act.
* čl. 65 st. 1: "Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije."

*Reading.* "s mogućnošću ponovnog izbora" names no number of re-elections, while the same paragraph writes
limits where it wants them ("bez mogućnosti reizbora" for the asistent and the lektor, "isključivo ako
postigne stepen trećeg ciklusa" for the viši asistent). Each new election is again "na period od pet
godina s mogućnošću ponovnog izbora", so the re-election is allowed whatever the number of earlier ones. This
is the claim's reading ("unlimited"); the alternative, that čl. 63 st. 2 ("Sva pitanja … koja nisu regulirana
ovim zakonom regulirat će se zakonima na nivou Republike Srpske i kantona") leaves the number to the entity,
needs the number to be a question the act does not regulate, which the paragraph's own limits for other
titles speak against. The permission is encoded on the claim's reading.

**RS law.** Zakon o visokom obrazovanju (Službeni glasnik Republike Srpske 67/20, 107/24):

* čl. 88 st. 1: "Period na koji se bira akademsko osoblje u naučno-nastavno, umjetničko-nastavno i nastavno
  zvanje je: 1) docent – na period od pet godina, sa mogućnošću jednog ponovnog izbora, 2) vanredni profesor
  – na period od šest godina, sa mogućnošću jednog ponovnog izbora, … 4) predavač visoke škole – na period od
  pet godina, sa mogućnošću najviše dva ponovna izbora, …".
* čl. 98 st. 1: "U slučaju da nastavnik ili saradnik ne bude izabran u isto ili više zvanje, prestaje mu radni
  odnos."
* čl. 150 st. 1: "Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i teološke
  akademije."

*Reading.* "jednog ponovnog izbora" and "najviše dva ponovna izbora" are caps: a docent or vanredni profesor
already re-elected once, or a predavač visoke škole already re-elected twice, may not be re-elected to the same
title, and if not elected to a higher one the employment ends (čl. 98 st. 1). The prohibition is read from the
number in čl. 88 (for the predavač from 'najviše'), so it is written as a duty.

**Conduct.** Whether the person is re-elected to the same title.

The RS transitional čl. 138 st. 1 (titles acquired under the earlier law kept until the period ends) does not
touch the count; the witness is a person elected and re-elected under the RS law in force.
-/

namespace BihLaw.Findings.Bih0325CrossCheck

open BihLaw

inductive Title where
  | docent
  | vanredniProfesor
  | predavacVisokeSkole
  | other
  deriving Repr, DecidableEq

/-- A decision on re-electing a member of the academic staff to the same title at the end of the election
period. -/
structure Situation where
  /-- a higher-education institution in BiH (Okvirni zakon čl. 10 st. 1) -/
  higherEducationInstitution : Bool
  /-- a university (čl. 10 st. 2) -/
  university : Bool
  /-- a visoka škola (čl. 10 st. 3) -/
  visokaSkola : Bool
  /-- an institution under the RS law (RS čl. 1) -/
  inRS : Bool
  /-- a theological faculty, school or academy (Okvirni zakon čl. 65, RS čl. 150) -/
  theological : Bool
  /-- the title held -/
  title : Title
  /-- re-elections to this title the person has already had -/
  priorReelections : Nat
  /-- the decision is on re-election to the same title -/
  reelectionDecision : Bool
  deriving Repr, DecidableEq

structure Conduct where
  reelect : Bool
  deriving Repr, DecidableEq

def ozvo (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def zvoRS (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 67/20, 107/24", article }

def stateTheological : Exception Situation :=
  { source := ozvo "čl. 65 st. 1", holds := fun s => s.theological = true }

def rsTheological : Exception Situation :=
  { source := zvoRS "čl. 150 st. 1", holds := fun s => s.theological = true }

/-- Okvirni zakon čl. 33 st. 1 (docent, vanredni profesor "na univerzitetu") and st. 3 (predavač visoke škole
"na visokoj školi"): "s mogućnošću ponovnog izbora", with no limit on the number. Conditions: a
higher-education institution, a decision on re-election to the same title, the title and the matching kind
of institution. Exception: čl. 65 st. 1. -/
def stateReelection : Norm Situation Conduct :=
  { source := ozvo "čl. 33 st. 1, 3",
    scope := fun s => s.higherEducationInstitution = true ∧ s.reelectionDecision = true ∧
      ((s.university = true ∧ (s.title = .docent ∨ s.title = .vanredniProfesor)) ∨
        (s.visokaSkola = true ∧ s.title = .predavacVisokeSkole)),
    exceptions := [stateTheological],
    deontic := .permission fun _ c => c.reelect = true }

/-- The cap of RS čl. 88 st. 1 tač. 1, 2 and 4 for the title. -/
def rsCap : Title → Nat
  | .docent => 1
  | .vanredniProfesor => 1
  | .predavacVisokeSkole => 2
  | .other => 0

/-- RS čl. 88 st. 1 tač. 1, 2, 4 with čl. 98 st. 1: a docent or vanredni profesor "sa mogućnošću jednog
ponovnog izbora", a predavač visoke škole "sa mogućnošću najviše dva ponovna izbora"; once the cap is
reached the person is not re-elected to the same title. Conditions: an RS institution, a decision on
re-election, one of the three titles, the cap already used. Exception: čl. 150 st. 1. -/
def rsCapDuty : Norm Situation Conduct :=
  { source := zvoRS "čl. 88 st. 1 tač. 1, 2, 4; čl. 98 st. 1",
    scope := fun s => s.inRS = true ∧ s.higherEducationInstitution = true ∧
      s.reelectionDecision = true ∧
      (s.title = .docent ∨ s.title = .vanredniProfesor ∨ s.title = .predavacVisokeSkole) ∧
      rsCap s.title ≤ s.priorReelections,
    exceptions := [rsTheological],
    deontic := .duty fun _ c => c.reelect = false }

/-- A docent of a (non-theological) RS university, re-elected once, whose second period ends. -/
def witness : Situation :=
  { higherEducationInstitution := true, university := true, visokaSkola := false, inRS := true,
    theological := false, title := .docent, priorReelections := 1, reelectionDecision := true }

/-- A vanredni profesor of an RS university, re-elected once. -/
def witnessAssociate : Situation := { witness with title := .vanredniProfesor }

/-- A predavač visoke škole of an RS visoka škola, re-elected twice. -/
def witnessLecturer : Situation :=
  { higherEducationInstitution := true, university := false, visokaSkola := true, inRS := true,
    theological := false, title := .predavacVisokeSkole, priorReelections := 2,
    reelectionDecision := true }

theorem state_applies (s : Situation) (h : stateReelection.scope s) (ht : s.theological = false) :
    stateReelection.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [stateReelection, List.mem_singleton] at he
  subst he
  simp [stateTheological, ht]

theorem rs_applies (s : Situation) (h : rsCapDuty.scope s) (ht : s.theological = false) :
    rsCapDuty.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [rsCapDuty, List.mem_singleton] at he
  subst he
  simp [rsTheological, ht]

/-- Re-electing is allowed by the Okvirni zakon and forbidden by the RS law, in any situation. -/
theorem clash (s : Situation) : Deontic.Clash stateReelection.deontic rsCapDuty.deontic s :=
  ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩

theorem unsettled : ¬ Settled stateReelection rsCapDuty ∧ ¬ Settled rsCapDuty stateReelection :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: a docent of an RS university who has had one re-election. The Okvirni zakon allows a
further re-election ("s mogućnošću ponovnog izbora"); the RS law has used up "jednog ponovnog izbora" and
forbids it. Different legal orders, neither yielding: genuine. -/
theorem conflict : GenuineConflict stateReelection rsCapDuty :=
  ⟨witness,
    ⟨state_applies witness ⟨rfl, rfl, Or.inl ⟨rfl, Or.inl rfl⟩⟩ rfl,
      rs_applies witness ⟨rfl, rfl, rfl, Or.inl rfl, by decide⟩ rfl, clash witness⟩,
    unsettled⟩

/-- The same for a vanredni profesor re-elected once. -/
theorem conflict_associate : GenuineConflictAt stateReelection rsCapDuty witnessAssociate :=
  ⟨⟨state_applies _ ⟨rfl, rfl, Or.inl ⟨rfl, Or.inr rfl⟩⟩ rfl,
      rs_applies _ ⟨rfl, rfl, rfl, Or.inr (Or.inl rfl), by decide⟩ rfl, clash _⟩,
    unsettled⟩

/-- The same for a predavač visoke škole re-elected twice (Okvirni zakon čl. 33 st. 3, RS čl. 88 st. 1
tač. 4). -/
theorem conflict_lecturer : GenuineConflictAt stateReelection rsCapDuty witnessLecturer :=
  ⟨⟨state_applies _ ⟨rfl, rfl, Or.inr ⟨rfl, rfl⟩⟩ rfl,
      rs_applies _ ⟨rfl, rfl, rfl, Or.inr (Or.inr rfl), by decide⟩ rfl, clash _⟩,
    unsettled⟩

/-- Control: a docent not yet re-elected is outside the RS cap, so there is no collision there. -/
theorem no_collision_first_reelection :
    ¬ Collide stateReelection rsCapDuty { witness with priorReelections := 0 } := by
  intro ⟨_, ⟨⟨_, _, _, _, h⟩, _⟩, _⟩
  exact absurd h (by decide)

end BihLaw.Findings.Bih0325CrossCheck
