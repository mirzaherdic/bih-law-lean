import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0673, cross-check (MH-1103)

Second formalization, written without reading `BihLaw.Findings.Bih0673` or the finding's explanation
(`docs/method/cross-check.md`). From the claim and the texts in
`corpus/state/okvirni-zakon-o-predskolskom-odgoju-i-obrazovanju-u-bosni-i-hercegovini/` (Službeni glasnik BiH 88/07)
and `corpus/canton-tuzlanski/zakon-o-predskolskom-odgoju-i-obrazovanju/` (consolidated text 10/20 with the later
amendments applied, up to 18/25).

**State law.** čl. 36 st. 1: the governing body of a public preschool institution is the board. St. 2: its members are
chosen by public competition, by parity of the founder, the parents' council and the professional staff, "u skladu s
procedurom koja se utvrđuje propisima i aktima koje donose nadležne obrazovne vlasti i predškolske ustanove". St. 3:
"Konkurs raspisuje i provodi komisija u kojoj su po jedan predstavnik osnivača, vijeća roditelja i predškolske
ustanove, koju imenuje osnivač." čl. 3 binds the cantonal authorities and the institutions to the law's norms.

**Cantonal law.** čl. 63 st. 1 and čl. 64 st. 2 repeat st. 1 and 2. čl. 64 st. 3: "Конкурс расписује оснивач, а
проводи комисија у којој су по један представник оснивача, вијећа родитеља и предшколске установе, коју именује
оснивач." St. 6 and 7: a provisional board is named by the founder without this competition.

**The collision.** Every competition for the board of a public preschool institution in the canton: announced by the
commission (state) or by the founder (canton).

**Readings.**

* The conduct is who announces and who conducts the one competition. The commission is composed and named alike in both
  laws, but it is a body of its own: the founder names it, and only one of its three members represents the founder.
  An announcement by the founder is therefore not one by the commission.
* St. 2 leaves the procedure to the cantons' rules, but st. 3 fixes who announces and conducts, without "ako … nije
  drugačije određeno". It is not a clause giving way to the canton's law.

**Priority.** Two legal orders and no clause giving way, so no reconciling rule applies.
-/

namespace BihLaw.Findings.Bih0673CrossCheck

open BihLaw

/-- The choice of members of the governing board of a preschool institution. -/
structure Choice where
  /-- the institution is in Tuzlanski kanton -/
  inCanton : Bool
  /-- the institution is public -/
  publicInstitution : Bool
  /-- the board named is a provisional one (cantonal čl. 64 st. 6 to 8) -/
  provisionalBoard : Bool
  deriving Repr, DecidableEq

inductive Body where
  | founder
  /-- one representative each of the founder, the parents' council and the institution, named by the founder -/
  | commission
  | other
  deriving Repr, DecidableEq

/-- Who announces and who conducts the competition. -/
structure Competition where
  announcedBy : Body
  conductedBy : Body
  deriving Repr, DecidableEq

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07", article }

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Закон о предшколском одгоју и образовању",
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 5/22, 5/25, 18/25", article }

/-- čl. 36 st. 3 (with st. 1, 2): for the board of a public preschool institution, the commission announces and
conducts the competition. -/
def stateCompetition : Norm Choice Competition :=
  { source := stateSrc "čl. 36 st. 3",
    scope := fun s => s.publicInstitution = true,
    deontic := .duty fun _ c => c.announcedBy = .commission ∧ c.conductedBy = .commission }

/-- čl. 64 st. 3 (with čl. 63 st. 1, čl. 64 st. 2): for the board of a public preschool institution in the canton, the
founder announces the competition and the commission conducts it. Exception: a provisional board (st. 6, 7). -/
def cantonCompetition : Norm Choice Competition :=
  { source := cantonSrc "čl. 64 st. 3",
    scope := fun s => s.inCanton = true ∧ s.publicInstitution = true,
    exceptions := [{ source := cantonSrc "čl. 64 st. 6, 7", holds := fun s => s.provisionalBoard = true }],
    deontic := .duty fun _ c => c.announcedBy = .founder ∧ c.conductedBy = .commission }

/-- Every regular choice of the board of a public preschool institution in the canton. -/
theorem collide_of (s : Choice) (hc : s.inCanton = true) (hp : s.publicInstitution = true)
    (hr : s.provisionalBoard = false) : Collide stateCompetition cantonCompetition s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hp, ⟨⟨hc, hp⟩, ?_⟩, fun c h => ?_⟩
  · intro e he
    cases List.mem_singleton.1 he
    show ¬ s.provisionalBoard = true
    simp [hr]
  · have h1 : c.announcedBy = .commission := h.1.1
    have h2 : c.announcedBy = .founder := h.2.1
    rw [h1] at h2
    cases h2

theorem unsettled : ¬ Settled stateCompetition cantonCompetition ∧ ¬ Settled cantonCompetition stateCompetition :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The regular choice of the board of a kindergarten founded by a municipality of the canton. -/
def witness : Choice := { inCanton := true, publicInstitution := true, provisionalBoard := false }

/-- The board of a municipal kindergarten in the canton is chosen after its term ends: čl. 36 st. 3 of the state law
has the commission announce the competition, čl. 64 st. 3 of the cantonal law the founder. -/
theorem conflict : GenuineConflict stateCompetition cantonCompetition :=
  ⟨witness, collide_of witness rfl rfl rfl, unsettled⟩

end BihLaw.Findings.Bih0673CrossCheck
