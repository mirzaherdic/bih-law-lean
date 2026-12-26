import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-2480 (rejected): returning a purpose cash deposit from the Guarantee Fund of the Federation in 2026

Formalized in MH-1860.

"D": Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 45/25), in force 26. 6. 2025 (čl. 94:
'osmog dana od dana objavljivanja'; published 18. 6. 2025):
* čl. 50 st. 3: 'Sredstva iz Garancijskog fonda se isplaćuju isključivo novčanim odlivima po aktiviranim garancijama, povratom namjenskih novčanih
  depozita i ne mogu se koristiti u druge svrhe.'
* čl. 50 st. 2: the Fund is fed by fees, commissions, premiums, 'namjenskih novčanih depozita iz člana 6. stav (2) Zakona' and others.
* čl. 50 st. 1: the Fund is 'poseban budžetski fond sa podračunom u okviru Jedinstvenog računa Trezora Federacije'.
* čl. 51 st. 2: 'Ukupna vrijednost i struktura Garancijskog fonda utvrđuju se Zakonom o izvršenju budžeta Federacije.'

"E": Zakon o izvršavanju Budžeta Federacije Bosne i Hercegovine za 2026. godinu (6/26), in force 25. 1. 2026:
* čl. 49 st. 4: 'Iz sredstava Garancijskog fonda isplaćuju se isključivo obaveze po aktiviranim garancijama i ne mogu se koristiti u druge svrhe.'
* čl. 49 st. 1: the Fund for 2026 consists of premiums, commissions and interest; no deposit is named.
* čl. 53: 'U slučaju da drugi zakoni i propisi sadrže odredbe o načinu izvršavanja Budžeta i pravima i obavezama korisnika budžetskih sredstava,
  koje su u suprotnosti s ovim Zakonom, primjenjuju se odredbe ovog Zakona.'

**They collide on the words** (`collision`), if the deposit is among 'sredstva Garancijskog fonda' in 2026. If it is not (čl. 49 st. 1 names none), E
says nothing of it and nothing collides.

**E prevails.** It is the later law, and it alone has a priority clause; what is paid from a budget fund inside the Treasury account is a matter of
executing the budget. D is not the special law here: čl. 50 st. 3 is one rule on all payments from the Fund, as E čl. 49 st. 4 is, in nearly the same
words, and E's holds for one fiscal year only. So the pair is settled for E (`settled`, `not_genuine`), also with the clause left aside
(`settled_without_clause`). Reading not taken: the words 'povratom namjenskih novčanih depozita' cut out as a rule of their own for deposits, compared
with E in 2026 alone; then D would be the special rule (`genuine_if_deposits_have_their_own_rule`).
-/

namespace BihLaw.Findings.Bih2480

open BihLaw

/-- For what money is to leave the Fund. -/
inductive Purpose where
  | activatedGuarantee
  /-- a purpose cash deposit is returned to the canton, city or municipality that paid it in (D čl. 6 st. 2 b, čl. 50 st. 2) -/
  | depositReturn
  | other
  deriving DecidableEq, Repr

/-- A payment asked of the Guarantee Fund. -/
structure Payment where
  day : Date
  purpose : Purpose

inductive Decision where
  | paid
  | refused
  deriving DecidableEq, Repr

def dAct : String := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine"
def eAct : String := "Zakon o izvršavanju Budžeta Federacije Bosne i Hercegovine za 2026. godinu"

/-- D čl. 50 st. 3 (quoted above). Conditions: a payment from the Fund (the situation type), D in force. Allows: paying an activated guarantee or
returning a deposit; refusing is left open. D has no clause on contrary laws in general (čl. 14 st. 3 concerns health laws only). -/
def debtLaw : Norm Payment Decision :=
  { source := { jurisdiction := .fbih, rank := .law, act := dAct, gazette := "Službene novine Federacije BiH 45/25", article := "čl. 50 st. 3" }
    enacted := 20250626
    scope := fun p => (⟨2025, 6, 26⟩ : Date) ≤ p.day
    deontic := .permission fun p d => d = .refused ∨ p.purpose = .activatedGuarantee ∨ p.purpose = .depositReturn }

/-- E čl. 49 st. 4 with čl. 53 and 54 (quoted above). Conditions: a payment from the Fund, in the fiscal year 2026, E in force. Compliant: paid only
for an activated guarantee. -/
def budgetLaw : Norm Payment Decision :=
  { source := { jurisdiction := .fbih, rank := .law, act := eAct, gazette := "Službene novine Federacije BiH 6/26", article := "čl. 49 st. 4" }
    enacted := 20260125
    scope := fun p => (⟨2026, 1, 25⟩ : Date) ≤ p.day ∧ p.day ≤ (⟨2026, 12, 31⟩ : Date)
    overrides := fun src => src.act ≠ eAct
    deontic := .duty fun p d => d = .paid → p.purpose = .activatedGuarantee }

/-- On 1 June 2026 a canton that has repaid its debt asks for its deposit back. -/
def witness : Payment := { day := ⟨2026, 6, 1⟩, purpose := .depositReturn }

theorem collision : Collide budgetLaw debtLaw witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, by decide⟩, Norm.applies_of_no_exceptions rfl (show (⟨2025, 6, 26⟩ : Date) ≤ ⟨2026, 6, 1⟩ by decide),
    ⟨.paid, Or.inr (Or.inr rfl), fun h => Purpose.noConfusion (h rfl)⟩⟩

theorem acts_ne : dAct ≠ eAct := by decide

/-- A payment in September 2025: only D governs. -/
def before : Payment := { day := ⟨2025, 9, 1⟩, purpose := .activatedGuarantee }

/-- Nothing points to D: it is older, not narrower, and has no clause. -/
theorem nothing_for_debt_law (ov : Source → Prop) (β : Basis) : ¬ PrevailsBy β debtLaw { budgetLaw with overrides := ov } := by
  intro hp
  cases β with
  | specialis => exact absurd (hp.2.2.1 before (show (⟨2025, 6, 26⟩ : Date) ≤ ⟨2025, 9, 1⟩ by decide)).1 (by decide)
  | posterior => exact absurd (show 20260125 < 20250626 from hp.2.2.2.2) (by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · exact Jurisdiction.noConfusion h
    · exact h

/-- E prevails by its clause. -/
theorem settled : Settled budgetLaw debtLaw :=
  ⟨⟨.express, rfl, Or.inr ⟨acts_ne, rfl, rfl⟩⟩, nothing_for_debt_law _⟩

theorem not_genuine : ¬ GenuineConflict budgetLaw debtLaw := fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- The same if E čl. 53 does not reach the Fund: E is the later law. -/
theorem settled_without_clause : Settled { budgetLaw with overrides := fun _ => False } debtLaw :=
  ⟨⟨.posterior, rfl, rfl, rfl, Ne.symm acts_ne, by decide, by decide⟩, nothing_for_debt_law _⟩

/-- The reading not taken: a rule for deposits alone, compared with E in the months E governs. -/
def depositRule : Norm Payment Decision :=
  { debtLaw with scope := fun p => budgetLaw.scope p ∧ p.purpose = .depositReturn }

theorem genuine_if_deposits_have_their_own_rule : GenuineConflict budgetLaw depositRule :=
  ⟨witness,
    ⟨collision.1, Norm.applies_of_no_exceptions rfl ⟨collision.1.1, rfl⟩, collision.2.2⟩,
    fun h => h.2 .specialis ⟨rfl, rfl, fun _ ht => ht.1,
      { witness with purpose := .other }, collision.1.1, fun ht => Purpose.noConfusion ht.2⟩,
    fun h => h.2 .express (Or.inr ⟨acts_ne, rfl, rfl⟩)⟩

end BihLaw.Findings.Bih2480
