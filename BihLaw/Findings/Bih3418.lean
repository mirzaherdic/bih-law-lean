import BihLaw.Findings.Bih3415

/-!
# BIH-3418: import duties refunded on untrue statements: 50 to 200 % of the refund (ZPIO čl. 117 st. 4) vs 2.000 to 10.000 KM for a legal person (ZCP čl. 26 st. 1): settled for ZCP

Formalized in MH-2419. **Rejected**, on the two grounds of BIH-3417. The texts of čl. 2 st. 2, 103 and 108 are in `BihLaw/Findings/Bih3415.lean`, that of čl. 6 in `Bih3417.lean`.

* ZPIO čl. 117 st. 1: 'Prekršaj indireknih poreza je nepropisno sticanje povrata proisteklih iz pravila za svaki indirektni porez.' St. 2: the base is the refund. St. 3, 4: 50 % of a
  base under 1.000 KM; 100 to 150 % of a base over 1.000 KM; 150 to 200 % of any base with concealment, false means or irregular books.
* ZCP čl. 26 st. 1: 'Novčanom kaznom u iznosu od 2.000,00 KM do 10.000,00 KM kaznit će se za prekršaj pravno lice ili drugo lice ako neistinitim prikazivanjem činjenica ostvari povrat ili
  otpust dažbina (čl. od 262. do 265. ZCPBiH).' 'Dažbine' are import and export duties (čl. 2 tač. b, c), not value added tax.

**Čl. 108 st. 3** settles the pair even if čl. 117 reached import duties. **Čl. 6**: 'svaki indirektni porez' does not name import and export duties, so čl. 117 does not reach them.
-/

namespace BihLaw.Findings.Bih3418

open BihLaw BihLaw.Findings.Bih3415

/-- Money or a debt given up by the Authority. -/
structure Case where
  offender : Offender
  /-- Of import or export duties; false: of another indirect tax. -/
  duties : Bool
  /-- A refund was paid ('povrat'). -/
  refunded : Bool
  /-- A debt was remitted ('otpust'). -/
  remitted : Bool
  /-- Obtained contrary to the rules. -/
  improper : Bool
  /-- Obtained by presenting facts untruthfully. -/
  byUntruth : Bool
  /-- The amount obtained, in KM. -/
  amount : Nat
  /-- A ground of čl. 117 st. 3 tač. c. -/
  grave : Bool
  /-- ZPIO čl. 104 st. 2, 3. -/
  excused : Bool
  /-- ZPIO čl. 112: half of the fine. -/
  halved : Bool
  deriving Repr

/-- ZPIO čl. 117 st. 1, read as widely as the candidate did. Conditions: a refund, of any indirect tax, duties included; improper; not excused. -/
def scope117 (c : Case) : Prop := c.refunded = true ∧ c.improper = true ∧ c.excused = false

/-- ZCP čl. 26 st. 1. Conditions: legal or other person; refund or remission; of duties; by untrue presentation of facts. -/
def scope26 (c : Case) : Prop :=
  c.offender = .legalPerson ∧ (c.refunded = true ∨ c.remitted = true) ∧ c.duties = true ∧ c.byUntruth = true

/-- The percentages of čl. 117 st. 4, lowest and highest. A base of exactly 1.000 KM is in no class of st. 3; it is put with the lighter one. -/
def percent (c : Case) : Nat × Nat := if c.grave then (150, 200) else if 1000 < c.amount then (100, 150) else (50, 50)

/-- The fine within these percentages; doubled before the comparison where čl. 112 halves it. -/
def fine117 (c : Case) (f : FineKM) : Prop :=
  (percent c).1 * c.amount ≤ (if c.halved then 200 else 100) * f ∧ (if c.halved then 200 else 100) * f ≤ (percent c).2 * c.amount

def zpio : Norm Case FineKM := zpioFine "čl. 117 st. 4" scope117 fine117
def zcp : Norm Case FineKM := zcpFine "čl. 26 st. 1" scope26 2000 10000

/-- The rejection, by čl. 108 st. 3. -/
theorem settled : Settled zcp zpio :=
  settled_by_cl108 (t := ⟨.legalPerson, false, true, false, true, true, 50000, false, false, false⟩)
    ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2.1)

theorem not_genuine : ¬ GenuineConflict zcp zpio := not_genuine_of_cl108 settled

/-- Čl. 117 with the definition of čl. 6: import and export duties are not named. -/
def zpioCl6 : Norm Case FineKM := zpioFine "čl. 117 st. 4" (fun c => scope117 c ∧ c.duties = false) fine117

/-- The second ground, by čl. 6 alone (čl. 108 st. 3 left out): no case falls under both. -/
theorem no_collision_by_cl6 (c : Case) : ¬ Collide zcp (withoutCl108 zpioCl6) c :=
  fun h => Bool.noConfusion (h.1.1.2.2.1.symm.trans h.2.1.1.2)

/-- By untrue statements a firm obtains a refund of 50.000 KM of import duties. -/
def witness : Case := ⟨.legalPerson, true, true, false, true, true, 50000, false, false, false⟩

/-- Reading not taken: neither čl. 6 nor čl. 108 st. 3 takes the case out. At least 50.000 KM against at most 10.000 KM. -/
theorem conflict_if_no_cl6_no_cl108 : GenuineConflict zcp (withoutCl108 zpio) :=
  genuine_without_cl108 (s := witness)
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      fun f ⟨h, h'⟩ => by
        have h' : 100 * 50000 ≤ 100 * f := h'.1
        exact absurd (Nat.le_trans h' (Nat.mul_le_mul_left 100 h.2)) (by decide : ¬ 100 * 50000 ≤ 100 * 10000)⟩

/-- The same reading, with čl. 103 st. 3 (where ZPIO's fine is the greater one, as in the witness). -/
theorem no_conflict_if_gravest_rule : ¬ GenuineConflict (underGravestRule (withoutCl108 zpio) zcp) (withoutCl108 zpio) :=
  no_conflict_if_gravest _ _

end BihLaw.Findings.Bih3418
