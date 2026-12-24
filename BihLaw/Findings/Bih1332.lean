import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1332: textbooks for international programmes in Kanton Sarajevo: exempt from the Ministry's approval (Zakon o udžbenicima čl. 5 st. 3) vs a school may use only textbooks the Ministry approved (Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi čl. 30 st. 1)

Formalized in MH-997.

Modelling choices.
* Situation: a textbook in a primary or secondary school of the canton, both laws' subject. Conduct: the school uses it (`true`)
  or not.
* Only international programmes are modelled. For religious textbooks čl. 5 st. 3 has the Ministry verify and list them, which may
  be the approval the school law means.
* The exemption is read as a permission: čl. 5 st. 2 lets only approved textbooks be used, and st. 3 takes these out.
* `Reading` of čl. 30 st. 1: `.literal` (every textbook needs the Ministry's approval of its use; the theorem rests on it: the
  article says 'samo' and has no exception); `.takesOver` ('u skladu sa zakonom' brings in the textbook law with its exemption);
  `.consentCounts` (the Ministry's consent to the programme, school law čl. 32 st. 1, 5, is the approval of its textbooks).
* Priority: the exemption is narrower and earlier, the school law's rule general and later; no clause orders them.
-/

namespace BihLaw.Findings.Bih1332

/-- A textbook in a school of the canton. -/
structure Textbook where
  /-- It is needed for teaching in an international programme (textbook law čl. 5 st. 3). -/
  international : Bool
  /-- The Ministry consented to the programme (school law čl. 32 st. 1). -/
  programmeConsent : Bool
  /-- The Ministry approved the use of the textbook. -/
  approved : Bool
  deriving Repr

/-- What counts as the approval of school law čl. 30 st. 1. -/
inductive Reading where
  | literal
  | takesOver
  | consentCounts
  deriving Repr, DecidableEq

/-- The textbooks a school may use on each reading. -/
def Reading.usable : Reading → Textbook → Prop
  | .literal, t => t.approved = true
  | .takesOver, t => t.approved = true ∨ t.international = true
  | .consentCounts, t => t.approved = true ∨ (t.international = true ∧ t.programmeConsent = true)

/-- Textbook law čl. 5 st. 3: 'Izuzetak iz stava (2) ovog člana čine udžbenici potrebni za realiziranje nastave u okviru
međunarodnih programa …', st. 2 being: 'U osnovnim i srednjim školama koriste se samo oni udžbenici … koje odobri Ministarstvo'.

Conditions encoded: a textbook needed for an international programme. Allowed: its use, approved or not. -/
def exemption : Norm Textbook Bool :=
  { source :=
      { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o udžbenicima u Kantonu Sarajevo",
        gazette := "Službene novine Kantona Sarajevo 31/19, 34/20, 33/21", article := "čl. 5 st. 3" }
    enacted := 20190802
    scope := fun t => t.international = true
    deontic := .permission fun _ _ => True }

/-- School law čl. 30 st. 1: 'U školi se mogu koristiti samo školski udžbenici i druga nastavna sredstva čiju je upotrebu odobrilo
Ministarstvo u skladu sa zakonom i standardima i normativima i na prijedlog Instituta.'

Conditions encoded: none beyond a school of the canton. Compliant: a textbook in use is one the reading admits. (The Institute's
proposal is BIH-1331.) -/
def onlyApproved (r : Reading) : Norm Textbook Bool :=
  { source :=
      { jurisdiction := .canton "Sarajevo", rank := .law,
        act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo",
        gazette := "Službene novine Kantona Sarajevo 27/24", article := "čl. 30 st. 1" }
    enacted := 20240719
    scope := fun _ => True
    deontic := .duty fun t used => used = true → r.usable t }

/-- A foreign textbook of an international diploma programme that the grammar school runs with the Ministry's consent; nobody
submitted it for approval. -/
def witness : Textbook := { international := true, programmeConsent := true, approved := false }

theorem special (r : Reading) : PrevailsBy .specialis exemption (onlyApproved r) :=
  ⟨rfl, rfl, fun _ _ => trivial, ⟨{ witness with international := false }, trivial, fun h => Bool.noConfusion h⟩⟩

theorem later (r : Reading) : PrevailsBy .posterior (onlyApproved r) exemption :=
  ⟨rfl, rfl, (by decide :
    "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo" ≠ "Zakon o udžbenicima u Kantonu Sarajevo"),
    (by decide : 0 < 20190802), (by decide : 20190802 < 20240719)⟩

/-- In the witness the textbook law lets the school use the programme's textbook and the school law forbids it. The earlier
special law and the later general one are not settled. -/
theorem conflict : GenuineConflict exemption (onlyApproved .literal) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    ⟨true, trivial, fun h => Bool.noConfusion (h rfl)⟩⟩,
    unsettled_specialis_posterior (special _) (later _)⟩

/-- If 'u skladu sa zakonom' takes the exemption over, nothing collides. -/
theorem no_collision_takesOver (t : Textbook) : ¬ Collide exemption (onlyApproved .takesOver) t :=
  fun ⟨h, _, ⟨_, _, hn⟩⟩ => hn fun _ => .inr h.1

/-- If the consent to the programme counts, nothing collides in a programme that has it. -/
theorem no_collision_consent (t : Textbook) (hc : t.programmeConsent = true) :
    ¬ Collide exemption (onlyApproved .consentCounts) t :=
  fun ⟨h, _, ⟨_, _, hn⟩⟩ => hn fun _ => .inr ⟨h.1, hc⟩

end BihLaw.Findings.Bih1332
