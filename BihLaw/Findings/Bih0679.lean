import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0679: the finding that a faculty's internal unit meets the conditions to provide health care for teaching: by the cantonal Ministry (TK Zakon o zdravstvenoj zaštiti čl. 106 st. 2) vs by the Federal Ministry of Health (FBiH Zakon o zdravstvenoj zaštiti čl. 112 st. 2)

Tuzlanski kanton: Закон о здравственој заштити Тузланског кантона (Službene novine Tuzlanskog kantona 12/25, 2/26; 2/26
applied in `corpus/`, no official consolidated text). Federation: Zakon o zdravstvenoj zaštiti (Službene novine Federacije
BiH 46/10, 75/13; 75/13 does not touch čl. 112). Formalized in MH-738.

* TK čl. 106 st. 1: "Факултет здравственог усмјерења може, у складу са овим законом, основати унутрашње организацијске цјелине
  у којима се обавља здравствена дјелатност за потребе факултетске наставе." St. 2: "Испуњеност услова за обављање здравствене
  дјелатности из става (1) овог члана утврђује Министарство." St. 3 leaves the conditions to the federal minister's rulebook.
* FBiH čl. 112 st. 1: the same words as TK st. 1. St. 2: "Ispunjenost uslova za obavljanje zdravstvene djelatnosti iz
  stava 1. ovog člana utvrđuje Federalno ministarstvo."

**'Министарство' is the cantonal ministry of health** (`Reading.cantonal`). The act has no 'у даљем тексту' for it, but:
* čl. 163 st. 1–2 sets the two apart: an appeal against the rješenja of čl. 151, 154, 159, 161 and 162 goes to the
  "Федералном министарству здравства" and is lodged "путем Министарства";
* čl. 61 st. 2 writes "Министарству здравства Кантона", čl. 71 st. 4 has the Ministry's decision paid "из Буџета Кантона",
  and čl. 170 st. 5 has it watch supplementary work "на подручју Кантона";
* where the act means the federal minister it says so, in čl. 106 st. 3 itself.

**The doubt from čl. 214 st. 1.** It fines a faculty that provides health care for teaching "без одобрења надлежног органа у
складу са важећим прописима (члан 106. овог закона)". Read back into čl. 106 st. 2 it would leave the finding to whatever body the
regulations in force name, the Federal Ministry (`Reading.competentBody`), and nothing would collide
(`no_collision_competentBody`). The reading is not taken: čl. 106 st. 2 names its body; čl. 220, which lists the provisions
whose 'надлежни орган' is the body competent under the regulations in force, does not list čl. 106; and a penal description
of a missing approval does not reallocate who gives it (with čl. 106 st. 2 as written, the Ministry is that 'надлежни орган').

Why both govern, and why no rule decides. TK law governs health care in the canton (čl. 1), the federal law in the whole
Federation (čl. 1). Two legal orders and no clause by which either yields: `unsettled_of_order_ne`. No constitutional priority
clause is encoded, as in BIH-0463; the module does not decide which law should prevail.

Modelling choices. Situation: a unit of a faculty of health studies: whether it provides health care for teaching and
whether it is in the canton. Conduct: the body that makes the finding. Each text allocates the one finding to one body, so each is a
duty on who makes it.
-/

namespace BihLaw.Findings.Bih0679

open BihLaw

/-- An internal organisational unit of a faculty of health studies in the Federation. -/
structure Unit where
  /-- It provides health care for the needs of the faculty's teaching. -/
  careForTeaching : Bool
  /-- It is in Tuzlanski kanton. -/
  inCanton : Bool
  deriving Repr

/-- The bodies that could make the finding on the conditions. -/
inductive Body where
  | cantonalMinistry
  | federalMinistry
  deriving DecidableEq, Repr

/-- Whom 'Министарство' in TK čl. 106 st. 2 names. -/
inductive Reading where
  /-- the cantonal ministry of health -/
  | cantonal
  /-- the body competent under the regulations in force (after čl. 214 st. 1), under FBiH čl. 112 st. 2 the Federal
  Ministry -/
  | competentBody
  deriving DecidableEq, Repr

def Reading.body : Reading → Body
  | .cantonal => .cantonalMinistry
  | .competentBody => .federalMinistry

def tkSrc (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Закон о здравственој заштити Тузланског кантона",
    gazette := "Službene novine Tuzlanskog kantona 12/25, 2/26", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- TK čl. 106 st. 2 (quoted above). Conditions encoded: a unit of st. 1, in the canton (čl. 1). Compliant: the finding is made
by the body 'Министарство' names. -/
def cantonal (r : Reading) : Norm Unit Body :=
  { source := tkSrc "čl. 106 st. 2",
    enacted := 20250821,
    scope := fun u => u.careForTeaching = true ∧ u.inCanton = true,
    deontic := .duty fun _ b => b = r.body }

/-- FBiH čl. 112 st. 2 (quoted above). Conditions encoded: a unit of st. 1, anywhere in the Federation (čl. 1). Compliant: the
finding is made by the Federal Ministry. -/
def federal : Norm Unit Body :=
  { source := fbihSrc "čl. 112 st. 2",
    scope := fun u => u.careForTeaching = true,
    deontic := .duty fun _ b => b = .federalMinistry }

/-- Witness: a unit of a medical faculty in Tuzla that treats patients for the faculty's teaching. -/
def witness : Unit := { careForTeaching := true, inCanton := true }

theorem collide : Collide (cantonal .cantonal) federal witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨h1, h2⟩ => Body.noConfusion (show Body.cantonalMinistry = Body.federalMinistry from h1.symm.trans h2)⟩

/-- The faculty asks for the finding that the unit meets the conditions: TK čl. 106 st. 2 has the cantonal Ministry make it,
FBiH čl. 112 st. 2 the Federal Ministry, and one finding is not made by both. Two legal orders, neither yielding. -/
theorem conflict : GenuineConflict (cantonal .cantonal) federal :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- If čl. 106 st. 2 left the finding to the body competent under the regulations in force, nothing would collide. -/
theorem no_collision_competentBody (u : Unit) : ¬ Collide (cantonal .competentBody) federal u :=
  fun ⟨_, _, h⟩ => h .federalMinistry ⟨rfl, rfl⟩

/-- Control: outside the canton only the federal rule governs. -/
theorem no_collision_outside (r : Reading) (u : Unit) (h : u.inCanton = false) :
    ¬ Collide (cantonal r) federal u := by
  intro ⟨⟨⟨_, hc⟩, _⟩, _⟩
  rw [h] at hc
  exact Bool.noConfusion hc

end BihLaw.Findings.Bih0679
