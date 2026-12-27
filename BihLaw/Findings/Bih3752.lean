import BihLaw.Defeasible

/-!
# BIH-3752: pay of the members of the Federation's Parliament during their term: raised with the base from 480 to 540 KM on 1 January 2026 (Zakon o izvršavanju Budžeta za 2026. čl. 19 st. 2; Zakon o plaćama čl. 5, 6, 9) vs raised only to follow the cost of living (Ustav Federacije BiH čl. IV.A.14)

Formalized in MH-2475.

* Constitution čl. IV.A.14: 'Članovi oba doma bit će plaćeni kako je utvrđeno zakonom. Plaća se neće povećavati ili smanjivati tokom izbornog mandata, osim za prilagođavanje troškovima života.'
* 2026 budget execution law čl. 19 st. 2: 'Osnovica za obračun plaće u visini od 540 KM i bod za obračun plaće u iznosu od 1,0 primjenjivat će se od 1. januara 2026. godine.' The 2025 law, čl. 18
  st. 2: 480 KM and 1,0 from 1 January 2025.
* Pay law čl. 2 tač. 1: elected officials are the members of both houses; čl. 6 st. 1: basic pay is base × point × coefficient, plus 0,5 % for each year of service; čl. 9: coefficient 7,80 for a
  member; čl. 7 st. 1: pay is due to those who hold the office professionally.
* Pay law čl. 5 st. 3, 4: the base is negotiated with the union, and the budget projections, GDP and the index of consumer prices are taken into account. Nothing limits it to the last.

**The cost of living is a fact of the situation** (`priceRise`, in tenths of a per cent). The base rose by 12,5 %. `collides_iff`: the two collide exactly when prices rose by less than the base did
since the time compared. The witness takes 4,0 %, the average rise of consumer prices in BiH in 2025 over 2024 (Agencija za statistiku BiH, bulletin PRI 00 2025; no legal text and not in `corpus/`).

**Open.** From when prices are compared (the last base, or the start of the term): `collides_iff` holds for either, with the base of that time. Whether a rise for everyone paid under the law
is a rise the Constitution means: its words make no difference; if it meant only a rise decided for the members, nothing would collide (`no_conflict_if_members_only`).

The supplement for years of service is left out: it is the same share of both amounts.

**Priority.** Same legal order, two ranks: the Constitution is the norm to apply, which does not settle the pair.
-/

namespace BihLaw.Findings.Bih3752

open BihLaw

/-- A person paid under the pay law in January 2026. -/
structure Payee where
  /-- a member of one of the houses -/
  member : Bool
  /-- the term began before 1 January 2026 and still runs -/
  termRunning : Bool
  /-- the office is held professionally (pay law čl. 7) -/
  professional : Bool
  /-- the base at the time compared, KM -/
  oldBase : Nat
  /-- rise of the cost of living since then, in tenths of a per cent -/
  priceRise : Nat
  deriving Repr

def fbih (rank : Rank) (act gazette article : String) : Source := { jurisdiction := .fbih, rank, act, gazette, article }

/-- Basic pay of a member in fening, without the supplement for years of service: base (KM) × 1,0 × 7,80. -/
def basicPay (base : Nat) : Nat := base * 780

/-- 2026 budget execution law čl. 19 st. 2 with pay law čl. 6 and 9. Condition: pay is due (čl. 7). For a member the coefficient is 7,80; the situations of the finding are members only. -/
def newBase : Norm Payee Nat :=
  { source := fbih .law "Zakon o izvršavanju Budžeta Federacije Bosne i Hercegovine za 2026. godinu" "Službene novine Federacije BiH 6/26" "čl. 19 st. 2"
    scope := fun s => s.professional = true
    deontic := .duty fun s pay => s.member = true → pay = basicPay 540 }

/-- Constitution čl. IV.A.14: for a member during the term, pay is not below the earlier one and not above it by more than the cost of living rose. -/
def frozen : Norm Payee Nat :=
  { source := fbih .constitution "Ustav Federacije Bosne i Hercegovine"
      "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08" "čl. IV.A.14"
    scope := fun s => s.member = true ∧ s.termRunning = true
    deontic := .duty fun s pay => basicPay s.oldBase ≤ pay ∧ pay * 1000 ≤ basicPay s.oldBase * (1000 + s.priceRise) }

/-- A member elected in October 2022 who holds the office professionally, compared with 2025. -/
def witness : Payee := { member := true, termRunning := true, professional := true, oldBase := 480, priceRise := 40 }

/-- The witness in words: a member elected in 2022 is paid 3.744 KM a month in 2025 (480 × 7,80) and, by the base of 2026, 4.212 KM. Prices rose by 4,0 %, so the Constitution stops at 3.893,76 KM. -/
theorem conflict : GenuineConflict newBase frozen :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, by
      rintro pay ⟨h1, _, h2⟩
      have h1 := h1 rfl
      subst h1
      exact absurd h2 (by decide)⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) id id⟩

/-- For a professional member in a running term whose earlier base was not above 540 KM: a collision exactly when 540 KM is more than that base raised by the cost of living. -/
theorem collides_iff (s : Payee) (hm : s.member = true) (ht : s.termRunning = true) (hp : s.professional = true) (hb : s.oldBase ≤ 540) :
    Collide newBase frozen s ↔ s.oldBase * (1000 + s.priceRise) < 540000 := by
  have e : basicPay s.oldBase * (1000 + s.priceRise) = 780 * (s.oldBase * (1000 + s.priceRise)) := by
    rw [basicPay, Nat.mul_comm s.oldBase 780, Nat.mul_assoc]
  constructor
  · intro ⟨_, _, h⟩
    refine Nat.lt_of_not_le fun hle => h (basicPay 540) ⟨fun _ => rfl, Nat.mul_le_mul_right _ hb, ?_⟩
    rw [e]
    simp only [basicPay]
    omega
  · intro hlt
    refine ⟨Norm.applies_of_no_exceptions rfl hp, Norm.applies_of_no_exceptions rfl ⟨hm, ht⟩, ?_⟩
    rintro pay ⟨h1, _, h2⟩
    have h1 := h1 hm
    subst h1
    rw [e] at h2
    simp only [basicPay] at h2
    omega

/-- Compared with the base of 2025: a collision exactly when prices rose by less than 12,5 %. -/
theorem collides_iff_2025 (p : Nat) :
    Collide newBase frozen { witness with priceRise := p } ↔ p < 125 := by
  rw [collides_iff _ rfl rfl rfl (Nat.le_of_ble_eq_true rfl)]
  simp only [witness]
  omega

/-- The other reading: only a rise decided for the members as such. `forMembers` says whether the rise is one. -/
def frozenIfForMembers (forMembers : Prop) : Norm Payee Nat :=
  { frozen with scope := fun s => frozen.scope s ∧ forMembers }

/-- The base of 2026 is for everyone paid under the law, so on that reading nothing collides. -/
theorem no_conflict_if_members_only : ¬ GenuineConflict newBase (frozenIfForMembers False) :=
  fun ⟨_, ⟨_, h, _⟩, _⟩ => h.1.2

end BihLaw.Findings.Bih3752
