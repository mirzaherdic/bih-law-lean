import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1583: the order of payments from the Zapadnohercegovački kanton budget in exceptional circumstances: a different list of priorities, debt included (2026 budget execution law čl. 14 st. 3) vs due debt first (canton's budget law čl. 50 st. 2; FBiH debt law čl. 30 st. 3, 4)

Formalized in MH-1109. "ZIP": Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026. godinu (Narodne novine ŽZH 28/25, 14/26).
"ZP": Zakon o proračunima u Županiji Zapadnohercegovačkoj (30/20, 41/23, 12/25, 8/26). Debt law: Zakon o dugu, zaduživanju i garancijama u
Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 45/25). Amendments applied in `corpus/`.

* ZIP čl. 14 st. 2: 'Proračun će se izvršavati prema sljedećim prioritetima: a) plaćanje obveza po kreditima i dr., b) plaće i naknade troškova
  uposlenih, c) socijalna davanja, d) tekući prijenosi, e) poticaji za poljoprivredu, f) kapitalna ulaganja, g) ostalo.' st. 3: 'U
  izuzetnim okolnostima Vlada može operativnim planovima i odlukama o plaćanjima utvrditi drugačiju listu prioriteta.'
* ZP čl. 50 st. 2: 'Plaćanje obveza temeljem duga prioritetna je obveza Županije, grada, općine i izvanproračunskog korisnika.' st. 3:
  'Ostali prioriteti plaćanja utvrđuju se zakonom odnosno odlukama o izvršavanju proračuna/financijskog plana.'
* Debt law čl. 30 st. 3: 'Dospjele obaveze za servisiranje duga Federacije u izvršavanju budžeta imaju prioritet plaćanja u odnosu na sve
  druge rashode i izdatke'; st. 4: 'Odredbe st. (1), (2) i (3) ovog člana na odgovarajući način primjenjuju kantoni, gradovi i općine.'

Modelling choices.
* Conduct: the list of priorities the Government sets, a list of the seven items.
* 'Prioritetna obveza' (ZP) is the first in the order: st. 3 calls what the execution law may set the *other* priorities.
* 'Izuzetne okolnosti' is an open term: the law gives no criteria and the Government decides. The theorems take it as a hypothesis.
* **The reading not taken**: ZIP čl. 14 st. 3 as reaching only the order of the items after debt (in the light of ZP čl. 50 st. 3). Then nothing
  collides (`apart_if_debt_kept`). The text gives no support for it: 'drugačiju listu' replaces the list of st. 2, whose first item is
  debt, and excepts nothing.

**Priority inside the canton.** ZP čl. 102: 'U slučaju da su odredbe drugih zakona i propisa u suprotnosti s ovim Zakonom, primjenjivat će se
ovaj Zakon.' ZIP čl. 63 st. 1: 'U slučaju da drugi zakoni i propisi sadrže odredbe o načinu izvršavanja Proračuna …, koje su u suprotnosti s
ovim Zakonom, primjenjivat će se odredbe ovog Zakona.' Each law overrides the other by its own words (`overrides` on both): *express* points both
ways (`circle`), so neither is settled, whatever dates and scopes say. ZIP čl. 63 st. 2 sends to ZP only what ZIP does not regulate.

**Priority against the debt law.** Another legal order. Neither provision yields, and a cantonal clause cannot displace a federal law.
-/

namespace BihLaw.Findings.Bih1583

/-- The items of ZIP čl. 14 st. 2 a) to g). -/
inductive Item where
  | debt
  | salaries
  | social
  | currentTransfers
  | agriculture
  | capital
  | other
  deriving DecidableEq, Repr

/-- The list of ZIP čl. 14 st. 2. -/
def statutory : List Item := [.debt, .salaries, .social, .currentTransfers, .agriculture, .capital, .other]

/-- A moment in the execution of the canton's budget. -/
structure Moment where
  fiscalYear : Nat
  /-- Obligations of the canton to service its debt have fallen due. -/
  debtDue : Bool
  deriving Repr

/-- The list of priorities by which the Government has payments made. -/
abbrev Order := List Item

def zipSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026. godinu",
    gazette := "Narodne novine Županije Zapadnohercegovačke 28/25, 14/26", article }

def zpSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o proračunima u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 30/20, 41/23, 12/25, 8/26", article }

/-- 'U izuzetnim okolnostima'. -/
def exceptional : OpenTerm Moment :=
  { term := "U izuzetnim okolnostima"
    source := zipSource "čl. 14 st. 3"
    decidedBy := "the Government of the canton, when it adopts the operational plans and payment decisions"
    why := "the law gives no criteria for the circumstances" }

/-- ZIP čl. 14 st. 3 (quoted above). Conditions: the execution of the 2026 budget (čl. 1); exceptional circumstances. Allowed: any list of the
seven items other than that of st. 2. Čl. 63 st. 1: overrides other laws on the execution of the budget. -/
def otherList : Norm Moment Order :=
  { source := zipSource "čl. 14 st. 3"
    enacted := 20251223
    scope := fun m => m.fiscalYear = 2026 ∧ exceptional.Holds m
    overrides := fun src => src.act ≠ "Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026. godinu"
    deontic := .permission fun _ l => l.length = 7 ∧ (∀ i ∈ statutory, i ∈ l) ∧ l ≠ statutory }

/-- ZP čl. 50 st. 2, as replaced by 8/26 (quoted above). Conditions: the canton has debt obligations to pay. Compliant: debt is first in the
order. Čl. 102: overrides other laws. -/
def debtFirstCanton : Norm Moment Order :=
  { source := zpSource "čl. 50 st. 2"
    enacted := 20260417
    scope := fun m => m.debtDue = true
    overrides := fun src => src.act ≠ "Zakon o proračunima u Županiji Zapadnohercegovačkoj"
    deontic := .duty fun _ l => l.head? = some .debt }

/-- Debt law čl. 30 st. 3 with st. 4 (quoted above). Conditions: obligations of the canton to service debt have fallen due. Compliant: they are
paid before every other expenditure. -/
def debtFirstFederal : Norm Moment Order :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 45/25", article := "čl. 30 st. 3" }
    enacted := 20250626
    scope := fun m => m.debtDue = true
    deontic := .duty fun _ l => l.head? = some .debt }

/-- Witness: in 2026 revenue breaks off, an instalment of a loan has fallen due, and the Government finds the circumstances exceptional. -/
def witness : Moment := { fiscalYear := 2026, debtDue := true }

/-- Salaries and social payments before debt. -/
def salariesFirst : Order := [.salaries, .social, .debt, .currentTransfers, .agriculture, .capital, .other]

theorem allowed : salariesFirst.length = 7 ∧ (∀ i ∈ statutory, i ∈ salariesFirst) ∧ salariesFirst ≠ statutory := by decide

theorem not_debt_first : ¬ salariesFirst.head? = some .debt := by decide

/-- An instalment of the canton's loan is due and the Government, in circumstances it finds exceptional, puts salaries and social payments
first: ZIP čl. 14 st. 3 allows that list, and the federal debt law has due debt paid before all other expenditure. Two legal orders, and
neither norm yields. -/
theorem conflict (h : Determined [exceptional] witness) : GenuineConflict otherList debtFirstFederal :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h exceptional (List.mem_singleton.2 rfl)⟩, Norm.applies_of_no_exceptions rfl rfl,
      salariesFirst, allowed, not_debt_first⟩,
    unsettled_of_order_ne (fun e => Jurisdiction.noConfusion e) (fun e => e) (fun e => e)⟩

/-- ZP čl. 102 and ZIP čl. 63 st. 1: each law prevails over the other by its own clause. -/
theorem circle : PrevailsBy .express otherList debtFirstCanton ∧ PrevailsBy .express debtFirstCanton otherList :=
  ⟨Or.inr ⟨by simp [otherList, debtFirstCanton, zpSource], rfl, rfl⟩,
    Or.inr ⟨by simp [otherList, debtFirstCanton, zipSource], rfl, rfl⟩⟩

/-- The same collision with the canton's own budget law. The priority clauses form a circle, so neither norm is settled over the other. -/
theorem conflict_cantonal (h : Determined [exceptional] witness) : GenuineConflict otherList debtFirstCanton :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h exceptional (List.mem_singleton.2 rfl)⟩, Norm.applies_of_no_exceptions rfl rfl,
      salariesFirst, allowed, not_debt_first⟩,
    fun hs => hs.2 .express circle.2, fun hs => hs.2 .express circle.1⟩

/-- The reading not taken: the Government may reorder only the items after debt. -/
def otherListAfterDebt : Norm Moment Order :=
  { otherList with
    deontic := .permission fun _ l => l.length = 7 ∧ (∀ i ∈ statutory, i ∈ l) ∧ l ≠ statutory ∧ l.head? = some .debt }

theorem apart_if_debt_kept (m : Moment) :
    ¬ Collide otherListAfterDebt debtFirstFederal m ∧ ¬ Collide otherListAfterDebt debtFirstCanton m :=
  ⟨fun ⟨_, _, _, ha, hn⟩ => hn ha.2.2.2, fun ⟨_, _, _, ha, hn⟩ => hn ha.2.2.2⟩

/-- Control: with no debt due, neither duty governs. -/
theorem apart_without_debt (m : Moment) (h : m.debtDue = false) :
    ¬ Collide otherList debtFirstFederal m ∧ ¬ Collide otherList debtFirstCanton m :=
  ⟨fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1), fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1)⟩

end BihLaw.Findings.Bih1583
