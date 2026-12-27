import BihLaw.Findings.Bih3415

/-!
# BIH-3416: customs declaration with false data that causes a loss of duties: 150 to 200 % of the loss (ZPIO čl. 119 st. 3 to 5) vs 1.500 to 50.000 KM for a legal person (ZCP čl. 12 st. 1 tač. a): settled for ZCP

Formalized in MH-2419. **Rejected**: ZPIO čl. 108 st. 3 leaves customs misdemeanours to the special law; the reasons, the doubts and the texts of čl. 2 st. 2, 103 and 108 are in
`BihLaw/Findings/Bih3415.lean`.

* ZPIO čl. 119 st. 3: 'Ako prekršaj iz stava (1) ovog člana prouzrokuje ekonomsku štetu UIO ili nametne ekonomski rizik javnim prihodima, smatrat će se teškim prekršajem.' St. 4:
  'Osnovica sankcije bit će iznos prouzrokovane ekonomske štete.' St. 5: 'od 150% do 200% od osnovice za sankciju'.
* ZCP čl. 12 st. 1: 'Novčanom kaznom u iznosu od 1.500,00 KM do 50.000,00 KM kaznit će se za prekršaj pravno lice ili drugo lice ako: a) u carinskoj deklaraciji neistinito, netačno
  ili nepotpuno navede podatke o količini, kvalitetu, vrsti, tarifnoj oznaci, vrijednosti ili porijeklu robe ili drugi podatak za obračun dažbina …, ako to prouzrokuje ili bi moglo
  prouzrokovati plaćanje uvoznih dažbina u manjem iznosu'.

The damage is counted in import duties. What ZPIO fines for value added tax or excise lost through the same declaration is no customs misdemeanour and is not decided here.
-/

namespace BihLaw.Findings.Bih3416

open BihLaw BihLaw.Findings.Bih3415

/-- False data in a return or customs declaration. -/
structure Case where
  offender : Offender
  /-- In a customs declaration; false: in a return for another indirect tax. -/
  customsDeclaration : Bool
  inaccurate : Bool
  /-- The data serve to compute the duties or to classify the goods. -/
  relevantData : Bool
  /-- Import duties were or could have been paid in a smaller amount. -/
  lessDuties : Bool
  /-- The economic damage, in KM. -/
  damage : Nat
  /-- Economic risk to public revenue. -/
  risk : Bool
  /-- ZPIO čl. 104 st. 2, 3. -/
  excused : Bool
  /-- ZPIO čl. 112: half of the fine. -/
  halved : Bool
  deriving Repr

/-- ZPIO čl. 119 st. 1, 3. Conditions: a return or customs document (both values of `customsDeclaration`); inaccurate; damage or risk; not excused. -/
def scope119 (c : Case) : Prop := c.inaccurate = true ∧ (0 < c.damage ∨ c.risk = true) ∧ c.excused = false

/-- ZCP čl. 12 st. 1 tač. a. Conditions: legal or other person; customs declaration; inaccurate relevant data; less duties paid, or possibly so. -/
def scope12 (c : Case) : Prop :=
  c.offender = .legalPerson ∧ c.customsDeclaration = true ∧ c.inaccurate = true ∧ c.relevantData = true ∧ c.lessDuties = true

/-- 150 to 200 % of the damage; half of it under čl. 112. -/
def zpio : Norm Case FineKM :=
  zpioFine "čl. 119 st. 3-5" scope119 fun c f =>
    if c.halved then 75 * c.damage ≤ 100 * f ∧ 100 * f ≤ 100 * c.damage else 150 * c.damage ≤ 100 * f ∧ 100 * f ≤ 200 * c.damage
def zcp : Norm Case FineKM := zcpFine "čl. 12 st. 1 tač. a" scope12 1500 50000

/-- The rejection. -/
theorem settled : Settled zcp zpio :=
  settled_by_cl108 (t := ⟨.legalPerson, false, true, true, false, 100000, false, false, false⟩)
    ⟨rfl, Or.inl (by decide), rfl⟩ (fun h => Bool.noConfusion h.2.1)

theorem not_genuine : ¬ GenuineConflict zcp zpio := not_genuine_of_cl108 settled

/-- An importing firm declares too low a value; 100.000 KM of import duties go unpaid. -/
def witness : Case := ⟨.legalPerson, true, true, true, true, 100000, false, false, false⟩

/-- Reading not taken: at least 150.000 KM against at most 50.000 KM. -/
theorem conflict_if_no_cl108 : GenuineConflict zcp (withoutCl108 zpio) :=
  genuine_without_cl108 (s := witness)
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl (by decide), rfl⟩,
      fun f ⟨h, h'⟩ => by
        have h' : 150 * 100000 ≤ 100 * f := h'.1
        exact absurd (Nat.le_trans h' (Nat.mul_le_mul_left 100 h.2)) (by decide : ¬ 150 * 100000 ≤ 100 * 50000)⟩

/-- The same reading, with čl. 103 st. 3 (where ZPIO's fine is the greater one, as in the witness). -/
theorem no_conflict_if_gravest_rule : ¬ GenuineConflict (underGravestRule (withoutCl108 zpio) zcp) (withoutCl108 zpio) :=
  no_conflict_if_gravest _ _

end BihLaw.Findings.Bih3416
