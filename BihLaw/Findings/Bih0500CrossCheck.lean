import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0500, cross-check (MH-594)

Second formalization, written without reading `BihLaw.Findings.Bih0500` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23,
20/25):

* čl. 37 st. 1: "Svako lice koje se registrira kao PDV obveznik ima pravo na proporcionalni odbitak ulaznog
  poreza na dobra koja ima na zalihama na dan prije nego što se prvi put registrira kao PDV obveznik."
* čl. 37 st. 2 and 3: UIO determines the proportional deduction; it is taken "srazmjerno prometu dobara i usluga
  koje izvrši" with no refund. These shape the amount, not who has the right.
* čl. 32 st. 7 (general condition of every deduction): "Pravo na odbitak ulaznog poreza obveznik može ostvariti
  samo ako posjeduje: 1. fakturu izdatu od strane drugog obveznika na kojoj je iskazan PDV …; 2. dokument koji se
  odnosi na uvoz dobara …". Encoded as a condition of the law's permission.
* čl. 81: "Član 37. ovog zakona ne primjenjuje se na dobra na zalihama, koja su nabavljena prije 1.1.2006.
  godine." An exception (added after the comparison with the first module, which found it; it does not touch the
  witness).

*Reading.* The right covers all goods in stock on the day before first registration; the law sets no limit on
when they were acquired.

**Rulebook.** Pravilnik o primjeni Zakona o porezu na dodatu vrijednost (Službeni glasnik BiH 93/05 … 45/26),
čl. 77:

* st. 4: "PDV se može odbiti u skladu sa stavom (1) ovog člana pod uslovom da su dobra na zalihi: (a) bila
  isporučena od strane registriranog PDV obveznika licu koje postaje registrirani PDV obveznik ili uvezena od
  strane lica koje postaje registrirani PDV obveznik, (b) bila isporučena ili uvezena, ali ne više od 1 (jedne)
  godine prije nego što je lice postalo registrirani PDV obveznik."
* st. 7: "Lice koje se registrira kao PDV obveznik neće imati pravo na odbitak ulaznog poreza u slučaju bilo kojih
  drugih prometa osim onih definiranih stavom (1) ovog člana."

*Reading.* The deduction is allowed only if both (a) and (b) hold ("pod uslovom"); goods failing (b) give no
deduction: a prohibition.

**Witness.** A trader registers for VAT for the first time; on the day before, it holds goods bought from a
registered VAT payer on an invoice showing VAT 24 months earlier. The law allows the proportional deduction; the
rulebook forbids it (b fails).

**Priority.** A law and a bylaw of one legal order, neither yielding (čl. 37 st. 2 gives UIO the determination of
the proportional amount, not a power to narrow the goods): genuine.
-/

namespace BihLaw.Findings.Bih0500CrossCheck

open BihLaw

structure Situation where
  /-- the person registers as a VAT payer for the first time -/
  registersFirstTime : Bool
  /-- the goods are in the person's stock on the day before first registration -/
  inStockDayBefore : Bool
  /-- the person holds the supplier's VAT invoice or the import document (Zakon čl. 32 st. 7) -/
  hasInvoiceOrImportDoc : Bool
  /-- supplied by a registered VAT payer to the person, or imported by it (Pravilnik čl. 77 st. 4 (a)) -/
  fromRegisteredOrImported : Bool
  /-- whole months between the supply or import and the registration -/
  monthsBeforeRegistration : Nat
  /-- the goods were acquired before 1.1.2006 (Zakon čl. 81) -/
  acquiredBefore2006 : Bool
  deriving Repr, DecidableEq

/-- Whether the person deducts (proportionally) the input tax on those goods. -/
abbrev Conduct := Bool

def zakon (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- Zakon čl. 81: "Član 37. ovog zakona ne primjenjuje se na dobra na zalihama, koja su nabavljena prije
1.1.2006. godine." -/
def before2006 : Exception Situation :=
  { source := zakon "čl. 81", holds := fun s => s.acquiredBefore2006 = true }

/-- Zakon čl. 37 st. 1 (with čl. 32 st. 7): "Svako lice koje se registrira kao PDV obveznik ima pravo na
proporcionalni odbitak ulaznog poreza na dobra koja ima na zalihama na dan prije nego što se prvi put registrira".
Conditions: first registration, goods in stock the day before, invoice or import document. Exception: čl. 81.
Permission: deduct. -/
def lawRight : Norm Situation Conduct :=
  { source := zakon "čl. 37 st. 1",
    scope := fun s => s.registersFirstTime = true ∧ s.inStockDayBefore = true ∧ s.hasInvoiceOrImportDoc = true,
    exceptions := [before2006],
    deontic := .permission fun _ c => c = true }

/-- Pravilnik čl. 77 st. 4 with st. 7: the deduction only "pod uslovom da su dobra na zalihi: (a) … (b) bila
isporučena ili uvezena, ali ne više od 1 (jedne) godine prije nego što je lice postalo registrirani PDV obveznik".
Conditions: first registration, goods in stock, and (a) or (b) fails. Duty: no deduction. -/
def bylawLimit : Norm Situation Conduct :=
  { source := pravilnik "čl. 77 st. 4",
    scope := fun s => s.registersFirstTime = true ∧ s.inStockDayBefore = true ∧
      ¬ (s.fromRegisteredOrImported = true ∧ s.monthsBeforeRegistration ≤ 12),
    deontic := .duty fun _ c => c = false }

/-- Goods bought on a VAT invoice from a registered payer 24 months before the first registration, still in
stock. -/
def witness : Situation :=
  { registersFirstTime := true, inStockDayBefore := true, hasInvoiceOrImportDoc := true,
    fromRegisteredOrImported := true, monthsBeforeRegistration := 24, acquiredBefore2006 := false }

theorem law_applies : lawRight.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [lawRight, List.mem_singleton] at he
  subst he
  simp [before2006, witness]

theorem bylaw_applies : bylawLimit.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [bylawLimit, witness])

/-- The law allows the deduction the rulebook forbids. -/
theorem clash : Deontic.Clash lawRight.deontic bylawLimit.deontic witness :=
  ⟨true, rfl, Bool.noConfusion⟩

/-- Law and bylaw, neither yielding: no reconciling rule. -/
theorem unsettled : ¬ Settled lawRight bylawLimit ∧ ¬ Settled bylawLimit lawRight :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- Goods bought from a registered VAT payer two years before the first registration and still in stock the day
before: the law grants the proportional deduction on all such stock (čl. 37 st. 1), the rulebook only on goods
supplied in the last year (čl. 77 st. 4 (b), st. 7). Law against bylaw: genuine. -/
theorem conflict : GenuineConflict lawRight bylawLimit :=
  ⟨witness, ⟨law_applies, bylaw_applies, clash⟩, unsettled⟩

/-! ## Controls -/

/-- Goods supplied by a registered payer within the year: the rulebook allows it too, no collision. -/
theorem no_collision_within_year :
    ¬ Collide lawRight bylawLimit { witness with monthsBeforeRegistration := 12 } := by
  intro ⟨_, ⟨h, _⟩, _⟩
  exact h.2.2 ⟨rfl, by decide⟩

/-- Goods acquired before 1.1.2006 are outside čl. 37 (čl. 81): no collision. -/
theorem no_collision_before_2006 :
    ¬ Collide lawRight bylawLimit { witness with acquiredBefore2006 := true } :=
  fun ⟨⟨_, hall⟩, _⟩ => hall before2006 (List.mem_singleton.mpr rfl) rfl

end BihLaw.Findings.Bih0500CrossCheck
