import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0019: recusal of the record-keeper decided as for officials under čl. 32 (čl. 34 st. 1) vs by the official conducting the procedure (čl. 34 st. 2)

Zakon o upravnom postupku Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH
3/00, …, 48/11 prečišćeni tekst, 21/18, 23/19). Rejected candidate, proved here (MH-272).

čl. 32 says who decides the recusal of the persons who conduct the procedure: the head of the
department ('šef odjeljenja') for an official of a body of the administration, the Mayor for the
head of the department, the head of the institution for an official of an institution with public
powers, the head of the competent department for the head of the institution. čl. 34 st. 1 extends
these rules 'i na izuzeće zapisničara', applied 'shodno'; čl. 34 st. 2 has the official conducting
the procedure decide the recusal of the record-keeper. For a record-keeper the two name different
persons (`collide`).

**Reading A** (`settled`, the theorem the finding names): čl. 34 st. 1 adds no norm of its own; it
widens the scope of čl. 32 ('i na') to the record-keeper. The general rule on who decides a
recusal is then čl. 32 read with čl. 34 st. 1, for officials and record-keepers alike, and čl. 34
st. 2 is the rule for record-keepers only: strictly narrower, in the same act, so *lex specialis*
settles the collision for st. 2.

**Reading B** (`settled_B`): čl. 34 st. 1 taken as a norm about the record-keeper alone has the
same scope as st. 2, and *lex specialis* cannot apply (Lean would prove the collision genuine
with `unsettled_within_act`). What reconciles them then is 'shodno': a provision applied 'shodno'
(mutatis mutandis) carries over only what fits the case it is applied to and what the referring
provisions do not settle themselves, and the next paragraph of the same article settles who
decides for the record-keeper. Encoded as st. 1 yielding to st. 2 (`yields`). This is a reading of
'shodno', not an express 'ako nije drugačije određeno'; reading A does not need it.

Either way the decision on the record-keeper's recusal belongs to the official conducting the
procedure.
-/

namespace BihLaw.Findings.Bih0019

/-- The person whose recusal is to be decided. -/
inductive Person where
  /-- 'službeno lice ovlašćeno da vodi upravni postupak' in a body of the administration. -/
  | official
  /-- 'šef odjeljenja' -/
  | headOfDepartment
  /-- 'službeno lice institucije koja ima javna ovlašćenja' -/
  | institutionOfficial
  /-- 'rukovodilac te institucije' -/
  | institutionHead
  /-- 'zapisničar' in a procedure before a body of the administration. -/
  | recorder
  /-- 'zapisničar' in a procedure before an institution with public powers. -/
  | institutionRecorder
  deriving Repr, DecidableEq

/-- Who decides the recusal. -/
inductive Decider where
  | headOfDepartment
  | mayor
  | institutionHead
  /-- 'šef nadležnog odjeljenja' -/
  | competentHeadOfDepartment
  /-- 'službeno lice koje je ovlašćeno da vodi postupak' -/
  | conductingOfficial
  deriving Repr, DecidableEq

/-- A recusal to be decided in an administrative procedure. -/
structure Recusal where
  person : Person
  deriving Repr

def isRecorder : Person → Bool
  | .recorder => true
  | .institutionRecorder => true
  | _ => false

/-- čl. 32 st. 1–3, applied to the record-keeper as to the official of the same body (čl. 34
st. 1, 'shodno'). -/
def decider32 : Person → Decider
  | .official => .headOfDepartment
  | .headOfDepartment => .mayor
  | .institutionOfficial => .institutionHead
  | .institutionHead => .competentHeadOfDepartment
  | .recorder => .headOfDepartment
  | .institutionRecorder => .institutionHead

def source (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o upravnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 3/00, 5/00, 9/02, 8/04, 25/05, 8/07, 10/07, 19/07, 2/08, 36/09, 48/11 (prečišćeni tekst), 21/18, 23/19",
    article }

/-- čl. 32 st. 1: "O izuzeću službenog lica ovlašćenog da vodi upravni postupak, odlučuje šef
odjeljenja." St. 2: "O izuzeću šefa odjeljenja odlučuje gradonačelnik." St. 3: "O izuzeću
službenog lica institucije koja ima javna ovlašćenja odlučuje rukovodilac te institucije, a o
izuzeću rukovodioca te institucije odlučuje šef nadležnog odjeljenja." čl. 34 st. 1: "Odredbe
člana 32 ovog zakona o izuzeću službenih lica shodno se primjenjuju i na izuzeće zapisničara."

Reading A. Conditions encoded: a recusal of any person čl. 32 names or čl. 34 st. 1 adds (every
`Recusal`). Compliant: the person `decider32` names decides. -/
def generalRule : Norm Recusal Decider :=
  { source := source "čl. 32 st. 1-3, čl. 34 st. 1"
    scope := fun _ => True
    deontic := .duty fun s d => d = decider32 s.person }

/-- čl. 34 st. 2: "Zaključak o izuzeću zapisničara donosi službeno lice koje je ovlašćeno da vodi
postupak."

Conditions encoded: the recusal of a record-keeper. Compliant: the official conducting the
procedure decides. -/
def recorderRule : Norm Recusal Decider :=
  { source := source "čl. 34 st. 2"
    scope := fun s => isRecorder s.person = true
    deontic := .duty fun _ d => d = .conductingOfficial }

/-- Witness: the recusal of the record-keeper in a procedure before a body of the administration.
čl. 32 st. 1 applied to it names the head of the department, čl. 34 st. 2 the official conducting
the procedure. -/
theorem collide : Collide recorderRule generalRule ⟨.recorder⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    fun d h => by
      have h₁ : d = .conductingOfficial := h.1
      have h₂ : d = .headOfDepartment := h.2
      rw [h₁] at h₂
      cases h₂⟩

/-- čl. 34 st. 2 is strictly narrower: it covers only record-keepers, the general rule also the
officials (the recusal of an official, witness). -/
theorem more_specific : MoreSpecific recorderRule generalRule :=
  ⟨fun _ _ => trivial, ⟨⟨.official⟩, trivial, fun h => Bool.false_ne_true h⟩⟩

/-- Reading A: same act, rank and legal order, čl. 34 st. 2 strictly narrower, no clause on
priority: *lex specialis* settles the collision for st. 2. The rejection of BIH-0019, proved. -/
theorem settled : Settled recorderRule generalRule :=
  settled_specialis_within_act rfl rfl rfl more_specific (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ∀ s, ¬ GenuineConflictAt recorderRule generalRule s :=
  fun _ => not_genuine_of_settled (.inl settled)

/-- Reading B: čl. 34 st. 1 as a norm about the record-keeper alone, applied 'shodno' and so
giving way to the paragraph of the same article that settles who decides for the record-keeper. -/
def recorderByReference : Norm Recusal Decider :=
  { source := source "čl. 34 st. 1"
    scope := fun s => isRecorder s.person = true
    yields := fun src => src.act = (source "").act ∧ src.article = "čl. 34 st. 2"
    deontic := .duty fun s d => d = decider32 s.person }

/-- Reading B collides too, on the same witness. -/
theorem collide_B : Collide recorderRule recorderByReference ⟨.recorder⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun d h => by
      have h₁ : d = .conductingOfficial := h.1
      have h₂ : d = .headOfDepartment := h.2
      rw [h₁] at h₂
      cases h₂⟩

/-- Reading B: the scopes are equal, so only the yielding of st. 1 ('shodno') decides, and it
decides for st. 2. -/
theorem settled_B : Settled recorderRule recorderByReference := by
  refine ⟨⟨.express, rfl, .inl ⟨rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun _ ⟨h, hn⟩ => hn h
  | posterior => exact hp.2.2.1 rfl
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · exact absurd h (by decide)
    · exact h
  | express => exact hp.elim (fun h => h) (fun h => h.1)

theorem not_genuine_B : ∀ s, ¬ GenuineConflictAt recorderRule recorderByReference s :=
  fun _ => not_genuine_of_settled (.inl settled_B)

end BihLaw.Findings.Bih0019
