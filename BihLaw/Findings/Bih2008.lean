import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2008: loans of the Zenica Institute for Health and Food Safety: its management board decides on them (ZDK Zakon o osnivanju Instituta čl. 20 tač. p) vs a public health institution may not borrow (FBiH Zakon o dugu čl. 14 st. 1)

Formalized in MH-1776.

Zakon o osnivanju javne ustanove Institut za zdravlje i sigurnost hrane Zenica (Službene novine Zeničko-dobojskog kantona 5/15, 10/18) čl. 20: 'Upravni
odbor obavlja sljedeće poslove i zadatke: … p) na prijedlog direktora, odlučuje o korištenju zajmova i kredita za investicijska ulaganja i
održanje tekuće likvidnosti'.

Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 45/25):
* čl. 14 st. 1: 'Vanbudžetskom fondu i javnoj zdravstvenoj ustanovi nije dozvoljeno zaduživanje, odnosno stvaranje unutrašnjeg ili vanjskog duga.'
* čl. 14 st. 2: 'Odredbe stava (1) ovog člana ne odnose se na javnu zdravstvenu ustanovu koja se prema pravilima statističke metodologije Evropske
  unije ne razvrstava u sektor opće države.'
* čl. 2 tač. 47: borrowing is a financial obligation from a credit, a loan, a financial lease or securities.
* čl. 2 tač. 20: a public health institution carries out 'zdravstvenu djelatnost u javnom interesu u skladu sa propisima o zdravstvenoj zaštiti', and
  its founder is 'Parlament Federacije, skupština kantona, gradsko ili općinsko vijeće'.

**The Institute is one.** Its founder is the canton's assembly (čl. 1). It does the work of the canton's public health institute under the Zakon o
zdravstvenoj zaštiti (čl. 2 st. 1) and succeeded that institute (čl. 3); by čl. 119 st. 1 of the Zakon o zdravstvenoj zaštiti (Službene novine
Federacije BiH 46/10, 75/13) 'Zavod za javno zdravstvo kantona je zdravstvena ustanova'. The veterinary and plant health work comes on top;
čl. 2 tač. 20 does not ask that health work be the only work.

**Two things the theorem rests on.**
* The classification of čl. 14 st. 2 (`generalGovernment`, an open term): no act in the corpus says how the Institute is classified. It has
  regular transfers from the canton's budget (čl. 14 st. 2, 3), but also sells services (čl. 15 h). If it is outside the sector the ban does not
  reach it (`no_collision_outside_sector`).
* The reading of čl. 20 p (`Reading`). `.power`: the board may take loans for the two purposes. `.internal`: čl. 20 only says which organ of the
  Institute decides, if a loan may be taken at all; then the board keeps both laws by taking none (`no_conflict_internal`). For the first: tač. p
  names the purposes for which loans are used, which a mere division of tasks would not need, and where the act wants a further condition it
  writes it (tač. i and o, the founder's consent; tač. r, the ministers' consent).

**Priority**: a canton's law and a law of the Federation, two legal orders, no clause by which either gives way. Čl. 14 st. 3 of the federal law ('U
slučaju kolizije ovog Zakona i zakona iz oblasti zdravstvene zaštite primjenjuju se odredbe ovog Zakona') and the duty to align other rules
(čl. 91) point to the federal law; across legal orders that makes the cantonal norm unlawful where it collides, and does not settle the pair.
-/

namespace BihLaw.Findings.Bih2008

inductive Purpose where
  | investment
  | liquidity
  | other
  deriving Repr, DecidableEq

/-- A loan offered to a public institution of the canton. -/
structure Loan where
  purpose : Purpose
  /-- The director proposed it to the board. -/
  directorProposed : Bool
  /-- The institution carries out health activity in the public interest under the rules on health care. -/
  healthActivity : Bool
  /-- Its founder is the Parliament, a canton's assembly or a city or municipal council. -/
  publicFounder : Bool
  deriving Repr

structure Conduct where
  borrowed : Bool
  boardDecided : Bool
  deriving Repr

inductive Reading where
  | power
  | internal
  deriving Repr, DecidableEq

def zdkSrc : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o osnivanju javne ustanove Institut za zdravlje i sigurnost hrane Zenica",
    gazette := "Službene novine Zeničko-dobojskog kantona 5/15, 10/18", article := "čl. 20 tač. p" }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/25", article := article }

/-- Čl. 14 st. 2: the statistical classification of the institution. -/
def generalGovernment : OpenTerm Loan :=
  { term := "prema pravilima statističke metodologije Evropske unije … razvrstava u sektor opće države"
    source := fbihSrc "čl. 14 st. 2"
    decidedBy := "the body that classifies institutional units under the European Union's statistical method; čl. 14 names none"
    why := "the classification follows from financial data and a statistical assessment, and no act in the corpus gives it for the Institute" }

/-- Čl. 14 st. 2 (quoted above): an institution not classified in the general government sector. -/
def outsideSector : Exception Loan :=
  { source := fbihSrc "čl. 14 st. 2", holds := fun l => ¬ generalGovernment.Holds l }

/-- Čl. 20 tač. p (quoted above). Conditions encoded: one of the two purposes and the director's proposal. On `.power` the board may take the loan;
on `.internal` a loan is taken only by the board's decision. -/
def boardDecides (r : Reading) : Norm Loan Conduct :=
  { source := zdkSrc
    enacted := 20150807
    scope := fun l => l.purpose ≠ .other ∧ l.directorProposed = true
    deontic := match r with
      | .power => .permission fun _ c => c.borrowed = true ∧ c.boardDecided = true
      | .internal => .duty fun _ c => c.borrowed = true → c.boardDecided = true }

/-- Čl. 14 st. 1 (quoted above), with čl. 2 tač. 20 and 47. Conditions encoded: a public health institution. Exception: st. 2. Compliant: no loan
is taken. -/
def noBorrowing : Norm Loan Conduct :=
  { source := fbihSrc "čl. 14 st. 1"
    enacted := 20250626
    scope := fun l => l.healthActivity = true ∧ l.publicFounder = true
    exceptions := [outsideSector]
    deontic := .duty fun _ c => c.borrowed = false }

/-- The director of the Institute proposes a bank loan to keep it liquid. -/
def witness : Loan := { purpose := .liquidity, directorProposed := true, healthActivity := true, publicFounder := true }

/-- If the Institute is classified in the general government sector (`h`), the cantonal law lets its board take the loan and the federal law forbids
it. Two legal orders, no clause by which either gives way: genuine. -/
theorem conflict (h : Determined [generalGovernment] witness) : GenuineConflict (boardDecides .power) noBorrowing := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩, ⟨⟨rfl, rfl⟩, ?_⟩,
    { borrowed := true, boardDecided := true }, ⟨rfl, rfl⟩, fun e => Bool.noConfusion e⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro e hm hh
  cases List.mem_singleton.mp hm
  exact hh (h _ (List.mem_singleton.mpr rfl))

/-- If čl. 20 only says which organ decides, the Institute keeps both laws by taking no loan. -/
theorem no_conflict_internal : ¬ GenuineConflict (boardDecides .internal) noBorrowing :=
  fun ⟨_, ⟨_, _, hc⟩, _⟩ => hc { borrowed := false, boardDecided := false } ⟨fun e => Bool.noConfusion e, rfl⟩

/-- Control: outside the general government sector čl. 14 st. 2 takes the institution out of the ban. -/
theorem no_collision_outside_sector (r : Reading) (l : Loan) (h : ¬ generalGovernment.Holds l) :
    ¬ Collide (boardDecides r) noBorrowing l :=
  not_collide_of_defeated_right ⟨outsideSector, List.mem_singleton.mpr rfl, h⟩

end BihLaw.Findings.Bih2008
