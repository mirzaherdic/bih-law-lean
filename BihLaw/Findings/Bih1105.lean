import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1105: Board of a public primary school: members chosen from staff, founder, local community and parents 'po principu ravnopravne zastupljenosti predstavnika navedenih struktura' (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 51 st. 3) vs Hercegovačko-neretvanski kanton chooses them from the employees, the founder and the parents, with no member for the local community (Zakon o osnovnom odgoju i obrazovanju čl. 104 st. 3, čl. 104a st. 4)

Formalized in MH-925. **The cantonal text is unofficial**: the consolidation to 7/16 of the Zavod za školstvo Mostar with 7/22 from the Assembly's
minutes (corpus `meta.json`). No gazette page was found.

**Rejected**: čl. 104a st. 4 fixes the composition 'sukladno Okvirnom zakonu', an express clause that gives way to the
framework law (`settled`, `no_conflict_deferring`).

Okvirni zakon čl. 51 st. 3: 'Članovi školskog odbora biraju se iz reda osoblja škole, osnivača škole, lokalne zajednice i
roditelja, u skladu sa zakonom propisanom procedurom, a po principu ravnopravne zastupljenosti predstavnika navedenih
struktura.'

HNK čl. 104 st. 1: 'Školski odbor može imati od pet (5) do trinaest (13) članova.' st. 3: 'Članovi školskog odbora biraju se
iz reda djelatnika osnovne škole, osnivača i roditelja učenika, a postupak izbora, omjer broja članova i način rada uređuje
se detaljnije statusom i drugim općim aktom osnovne škole.' čl. 104a st. 2: 'Sastav Školskog odbora mora održavati
nacionalnu strukturu učenika i roditelja, školskog osoblja i lokalne zajednice u skladu s Okvirnim zakonom.' st. 4:
'Članovi Školskog odbora su iz reda osnivača, zaposlenika škole i roditelja učenika, sukladno Okvirnom zakonu, Statusu
škole i imenuju se aktom osnivača.' čl. 8 st. 2 defines 'Okvirni zakon' as the state framework law.

Modelling choices.
* Situation: a public primary school of the canton whose board is appointed; `municipal` says whether a municipality
  founded it. Conduct: the board's composition, the members who represent each group.
* 'po principu ravnopravne zastupljenosti' is read as MH-489 decided (BIH-0259 and five others): every group represented,
  none more than one member ahead. A municipal founder's members are counted for the local community too, which only
  weakens the framework norm (as in BIH-0785).
* **The reading of 'sukladno Okvirnom zakonu' decides** (`Reading`).
  - `deferring` (taken): the clause stands in the sentence that names the groups and binds the founder's act of
    appointment to the framework law, so where that law asks for one more group it governs. St. 2 of the same article
    counts the local community among those the board reflects. čl. 104 st. 3 has no such words, but it is the same rule of
    the same act on the same boards, which čl. 104a st. 4 restates with the clause: the founder appoints under both.
  - `closedList`: the clause adds nothing and the three groups are a closed list; then the laws collide
    (`conflict_closedList`).
* Binding force: framework čl. 1 st. 16 ('obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom')
  and čl. 59 st. 3. Whether the State could bind the cantons in education is a constitutional question this module does
  not decide.
-/

namespace BihLaw.Findings.Bih1105

/-- A public primary school of Hercegovačko-neretvanski kanton whose board is appointed. -/
structure School where
  /-- A municipality founded it (HNK čl. 17 st. 1), not the canton's Government (st. 3). -/
  municipal : Bool
  deriving Repr

/-- The board's composition: the members who represent each group. -/
structure Board where
  staff : Nat
  founder : Nat
  parents : Nat
  community : Nat
  deriving Repr

def Board.size (b : Board) : Nat := b.staff + b.founder + b.parents + b.community

/-- The members who count for the local community: its own and a municipal founder's. -/
def localMembers (s : School) (b : Board) : Nat :=
  b.community + (if s.municipal = true then b.founder else 0)

/-- Every group is represented and none is more than one member ahead of another (MH-489). -/
def balanced (xs : List Nat) : Prop := (∀ x ∈ xs, 1 ≤ x) ∧ ∀ x ∈ xs, ∀ y ∈ xs, x ≤ y + 1

instance (xs : List Nat) : Decidable (balanced xs) := by unfold balanced; infer_instance

/-- The two readings of 'sukladno Okvirnom zakonu' in HNK čl. 104a st. 4. -/
inductive Reading where
  /-- The composition gives way to the framework law. -/
  | deferring
  /-- The three groups are a closed list whatever the framework law says. -/
  | closedList
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03",
    article := article }

def hnkSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o osnovnom odgoju i obrazovanju",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 5/00, 4/04, 5/04, 1/14, 7/16, 7/22",
    article := article }

/-- Framework čl. 51 st. 3: 'Članovi školskog odbora biraju se iz reda osoblja škole, osnivača škole, lokalne zajednice i
roditelja … po principu ravnopravne zastupljenosti predstavnika navedenih struktura.'

Conditions encoded: every school (čl. 51 st. 1). Compliant: the four groups are represented in a balanced way. -/
def frameworkBoard : Norm School Board :=
  { source := frameworkSource "čl. 51 st. 3"
    scope := fun _ => True
    deontic := .duty fun s b => balanced [b.staff, b.founder, localMembers s b, b.parents] }

/-- HNK čl. 104a st. 4 with čl. 104 st. 1 and 3: 'Članovi Školskog odbora su iz reda osnivača, zaposlenika škole i roditelja
učenika, sukladno Okvirnom zakonu, Statusu škole i imenuju se aktom osnivača.'

Conditions encoded: every public school of the canton. Compliant: five to thirteen members, none for the local community.
`yields`, on the `deferring` reading: 'sukladno Okvirnom zakonu'. -/
def hnkBoard (r : Reading) : Norm School Board :=
  { source := hnkSource "čl. 104a st. 4"
    scope := fun _ => True
    yields := fun src => r = .deferring ∧ src.act = (frameworkSource "").act
    deontic := .duty fun _ b => 5 ≤ b.size ∧ b.size ≤ 13 ∧ b.community = 0 }

/-- A public primary school the canton's Government founded. -/
def witness : School := { municipal := false }

/-- The two lists of groups, taken by themselves, cannot both be met in that school. -/
theorem collide (r : Reading) : Collide frameworkBoard (hnkBoard r) witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro b ⟨h1, _, _, h2⟩
  have h3 := h1.1 (localMembers witness b) (by simp)
  simp [localMembers, witness, h2] at h3

/-- The rejection: 'sukladno Okvirnom zakonu' makes the framework law prevail by an express clause, and no rule points the
other way. -/
theorem settled : Settled frameworkBoard (hnkBoard .deferring) := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by unfold SameOrder; decide)
  | posterior => exact absurd hp.1 (by unfold SameOrder; decide)
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by unfold SameOrder; decide)
    · exact absurd h (by decide)
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

theorem no_conflict_deferring : ¬ GenuineConflict frameworkBoard (hnkBoard .deferring) :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- The candidate's claim, on the reading not taken: with the clause given no effect the collision is genuine. -/
theorem conflict_closedList : GenuineConflict frameworkBoard (hnkBoard .closedList) :=
  ⟨witness, collide _, unsettled_of_order_ne (by decide) (fun h => h) (fun h => by cases h.1)⟩

/-- Control: in a school a municipality founded, a board of the three groups honours both laws on either reading. -/
theorem no_collision_municipal (r : Reading) : ¬ Collide frameworkBoard (hnkBoard r) { municipal := true } := by
  intro ⟨_, _, hc⟩
  exact hc ⟨2, 2, 1, 0⟩ ⟨show balanced [2, 2, 2, 1] by decide, by decide, by decide, rfl⟩

end BihLaw.Findings.Bih1105
