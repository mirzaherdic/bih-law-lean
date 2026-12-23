import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1064: Who appoints the director of a public primary school in a state of war or immediate danger of war: the school board (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 52 st. 1) vs the Government of Srednjobosanski kanton, where the Assembly is the founder (Zakon o osnovnoj školi čl. 75 st. 6)

Formalized in MH-918. The cantonal act is read in 11/01 with 17/04 applied (corpus `meta.json`); čl. 6–12 and 92–99 are
missing from the source, so nothing here rests on a rule being absent.

Okvirni zakon čl. 52 st. 1: 'Direktora javne škole imenuje školski odbor, po proceduri koja se bliže uređuje zakonima
entiteta, kantona, Brčko Distrikta BiH i općim aktima škole.' čl. 29 st. 2: 'Javne škole osnivaju nadležni organi vlasti'.

SBK čl. 75 st. 3: 'Direktora osnovne škole kojoj je osnivač Skupština Kantona imenuje i razrješava upravni odbor, uz
prethodnu saglasnost Ministarstva.' st. 6: 'Izuzetno, za vrijeme ratnog stanja ili neposredne ratne opasnosti, direktora
osnovne škole čiji je osnivač Skupština Kantona imenuje Vlada Kantona.' čl. 71: the 'upravni odbor' is the school's
governing organ, the framework's 'školski odbor' (čl. 51; its st. 4 says 'upravnog školskog odbora').

Modelling choices.
* Situation: a primary school in Srednjobosanski kanton whose director is to be appointed. Conduct: the organ that
  appoints. An appointment is one act of one organ (the reading of BIH-0292 and BIH-0553, certified).
* A school the Assembly founded is a public school (framework čl. 29 st. 2), so the witness is both.
* 'imenuje Vlada Kantona' gives the appointment to the Government in place of the board of st. 3: a duty as to who appoints.
* 'po proceduri koja se bliže uređuje zakonima … kantona' leaves the procedure to the canton, not the appointing organ,
  which čl. 52 st. 1 names itself; čl. 50 is the general clause on organs and procedures.
* 'Izuzetno' makes st. 6 an exception to SBK čl. 75 st. 3, not to the framework law, which has none for war and nowhere
  suspends itself. State or entity law on war and defence is not in corpus; if a provision there moves the
  appointment to the executive, it could order the two norms. The module does not encode what it has not read.
* An acting director (čl. 76, 78 st. 3) is another office and is outside the situation.
* Binding force: framework čl. 1 st. 16 ('obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom')
  and čl. 59 st. 3. Whether the State could bind the cantons in education is a constitutional question this module does
  not decide; no clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1064

/-- A primary school in Srednjobosanski kanton whose director is to be appointed. -/
structure School where
  /-- A public school ('javne škole'). -/
  isPublic : Bool
  /-- 'čiji je osnivač Skupština Kantona'. -/
  foundedByAssembly : Bool
  /-- 'za vrijeme ratnog stanja'. -/
  stateOfWar : Bool
  /-- 'ili neposredne ratne opasnosti'. -/
  immediateDangerOfWar : Bool
  deriving Repr

/-- The organ that appoints the director. -/
inductive Appointer where
  /-- 'školski odbor' (framework), 'upravni odbor' (SBK). -/
  | schoolBoard
  /-- 'Vlada Kantona'. -/
  | government
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03",
    article := article }

def sbkSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o osnovnoj školi",
    gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04",
    article := article }

/-- Framework čl. 52 st. 1: 'Direktora javne škole imenuje školski odbor'.

Conditions encoded: a public school. Compliant: the school board appoints. -/
def framework : Norm School Appointer :=
  (fixes (frameworkSource "čl. 52 st. 1") (fun s => s.isPublic = true) Appointer.schoolBoard).toNorm

/-- SBK čl. 75 st. 6: 'Izuzetno, za vrijeme ratnog stanja ili neposredne ratne opasnosti, direktora osnovne škole čiji je
osnivač Skupština Kantona imenuje Vlada Kantona.'

Conditions encoded: founded by the Assembly; a state of war or immediate danger of war. Compliant: the Government
appoints. -/
def sbkGovernment : Norm School Appointer :=
  (fixes (sbkSource "čl. 75 st. 6")
    (fun s => s.foundedByAssembly = true ∧ (s.stateOfWar = true ∨ s.immediateDangerOfWar = true))
    Appointer.government).toNorm

/-- Witness: a public primary school in Travnik founded by the Assembly of the Canton; the director's term ends while a
state of war is declared. -/
def witness : School :=
  { isPublic := true, foundedByAssembly := true, stateOfWar := true, immediateDangerOfWar := false }

/-- In the witness both norms govern: the school is public, and the Assembly founded it and there is a state of war. The
framework makes the board the appointing organ, the cantonal law the Government. One appointment, one appointing organ:
no conduct honours both. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict framework sbkGovernment :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩,
      fun _ ⟨h1, h2⟩ => Appointer.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: in peace the cantonal exception does not govern; the board appoints (čl. 75 st. 3), as the framework has
it. -/
theorem no_collision_in_peace (s : School) (h1 : s.stateOfWar = false) (h2 : s.immediateDangerOfWar = false) :
    ¬ Collide framework sbkGovernment s := by
  intro ⟨_, ⟨⟨_, h⟩, _⟩, _⟩
  rcases h with h | h
  · rw [h1] at h; exact Bool.noConfusion h
  · rw [h2] at h; exact Bool.noConfusion h

end BihLaw.Findings.Bih1064
