import BihLaw.Defeasible

/-!
# BIH-2479 (rejected): a reallocation above 10% that changes the codes for interest or debt repayment

Formalized in MH-1860.

"E": Zakon o izvršavanju Budžeta Federacije Bosne i Hercegovine za 2026. godinu (Službene novine Federacije BiH 6/26):
* čl. 18 st. 1: 'Ministar finansija, na zahtjev budžetskog korisnika, jednom kvartalno donosi rješenje o preraspodjeli sredstava. Ukupan iznos
  preraspodjele sredstava na ekonomskim kodovima u toku fiskalne godine ne može biti veći od 10% ukupno odobrenih rashoda i izdataka za tog
  budžetskog korisnika.'
* čl. 18 st. 10: 'Ograničenja iz st. (1), (3), (4), (5), (6), (7) i (8) ovog člana, ne odnose se na slučaj kada se preraspodjelom sredstava
  povećavaju odnosno umanjuju ekonomski kodovi 616000 - Izdaci za kamate i 823000 - Izdaci za otplate dugova.'
* čl. 53: the law applies where other laws have contrary provisions on the execution of the budget (quoted in `Bih2478.lean`).

"B": Zakon o budžetima u Federaciji Bosne i Hercegovine (102/13 … 6/26):
* čl. 59 st. 1: 'Preraspodjela sredstava na budžetskim stavkama na zahtjev budžetskog korisnika može se izvršiti najviše do 10% ukupno odobrenih
  rashoda i izdataka za tog budžetskog korisnika na osnovu rješenja ministra finansija.'
* čl. 59 st. 2: 'Zakonom o izvršavanju budžeta regulirat će se obim i vrste rashoda za preraspodjelu.'
* čl. 59 st. 3: by exception the Government decides on a reallocation between budget users.
* čl. 59 st. 5: 'Budžetska sredstva ne mogu se preraspodijeliti, osim pod uvjetima i na način kako je utvrđeno ovim zakonom i zakonom o
  izvršavanju budžeta.'
* čl. 105: B applies where other laws are contrary to it.

**Does 'obim' in čl. 59 st. 2 let the yearly law lift the ceiling?** It is read here as the extent within it. St. 1 says 'najviše'; st. 5 asks for
the conditions of both laws ('i'); and where B leaves a limit to the yearly law it says so: st. 6, 'osim pod uvjetima propisanim zakonom o
izvršavanju budžeta'. So the provisions collide (`collision`). On the other reading nothing does (`apart_if_extent_is_left_to_the_yearly_law`).

**Either way there is no defect.** On the reading taken E prevails: its priority clause is the later one (`docs/method/conflicts.md`, "Two laws that
each claim priority"; B čl. 105 is that of 102/13, untouched since), it is the later law, and B čl. 59 st. 1, a rule for every reallocation of every
year, is not narrower (`settled`, `not_genuine`). That only the later clause counts is an inference, no clause; both at full strength:
`genuine_if_clauses_cancel`.
-/

namespace BihLaw.Findings.Bih2479

open BihLaw

/-- A federal budget user's request for a reallocation. -/
structure Request where
  /-- the fiscal year -/
  year : Nat
  /-- total approved expenses and expenditures of the user, KM -/
  approved : Nat
  /-- it raises or lowers code 616000 or 823000 -/
  changesDebtCodes : Bool
  /-- between two budget users: the Government decides (B čl. 59 st. 3) -/
  betweenUsers : Bool

def eAct : String := "Zakon o izvršavanju Budžeta Federacije Bosne i Hercegovine za 2026. godinu"
def bAct : String := "Zakon o budžetima u Federaciji Bosne i Hercegovine"

def bSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := bAct,
    gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26",
    article }

/-- E čl. 18 st. 10 with st. 1, čl. 53 and 54 (quoted above).

Conditions: the fiscal year 2026; a reallocation on the user's request, inside its budget, that changes code 616000 or 823000. Conduct: the total
amount reallocated in the year, KM. Allows: any amount up to what was approved. Čl. 53 is the later of the two priority clauses. -/
def noCeiling : Norm Request Nat :=
  { source := { jurisdiction := .fbih, rank := .law, act := eAct, gazette := "Službene novine Federacije BiH 6/26", article := "čl. 18 st. 10" }
    enacted := 20260125
    scope := fun r => r.year = 2026 ∧ r.changesDebtCodes = true ∧ r.betweenUsers = false
    overrides := fun src => src.act ≠ eAct
    deontic := .permission fun r amount => amount ≤ r.approved }

/-- B čl. 59 st. 1 with its exception in st. 3 (quoted above) and čl. 105, which gives it priority over other laws, but not over E, whose own clause
is later. Conditions: a reallocation on the user's request (the situation type). Compliant: at most 10% of the approved total. -/
def ceiling : Norm Request Nat :=
  { source := bSource "čl. 59 st. 1"
    enacted := 20140102
    scope := fun _ => True
    exceptions := [ { source := bSource "čl. 59 st. 3", holds := fun r => r.betweenUsers = true } ]
    overrides := fun src => src.act ≠ bAct ∧ src.act ≠ eAct
    deontic := .duty fun r amount => 10 * amount ≤ r.approved }

/-- A user with 100.000.000 KM approved for 2026 asks for a reallocation that raises code 823000. -/
def witness : Request := { year := 2026, approved := 100000000, changesDebtCodes := true, betweenUsers := false }

/-- 12.000.000 KM, or 12%: allowed by E, above the ceiling of B. -/
theorem collision : Collide noCeiling ceiling witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨trivial, ?_⟩,
    ⟨12000000, show 12000000 ≤ 100000000 by decide, show ¬ (10 * 12000000 ≤ 100000000) by decide⟩⟩
  intro x hx h
  simp only [ceiling, List.mem_cons, List.not_mem_nil, or_false] at hx
  subst hx
  exact Bool.noConfusion h

theorem acts_ne : eAct ≠ bAct := by decide

/-- A reallocation in 2027: only B governs. -/
def later : Request := { witness with year := 2027 }

/-- E prevails by its clause, the later one, and nothing points to B: it is the older law, and its rule is the wider one. -/
theorem settled : Settled noCeiling ceiling := by
  refine ⟨⟨.express, rfl, Or.inr ⟨Ne.symm acts_ne, rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd (hp.2.2.1 later trivial).1 (by decide)
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1.2 rfl
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · exact Jurisdiction.noConfusion h
    · exact h

theorem not_genuine : ¬ GenuineConflict noCeiling ceiling := fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- A reading not taken: both clauses at full strength cancel out, and the conflict is genuine. -/
theorem genuine_if_clauses_cancel : GenuineConflict noCeiling { ceiling with overrides := fun src => src.act ≠ bAct } :=
  ⟨witness, collision, fun h => h.2 .express (Or.inr ⟨acts_ne, rfl, rfl⟩), fun h => h.2 .express (Or.inr ⟨Ne.symm acts_ne, rfl, rfl⟩)⟩

/-- The other reading of 'obim' (B čl. 59 st. 2): the ceiling gives way where the yearly law sets another extent. Then nothing collides. -/
def ceilingUnlessYearlyLaw : Norm Request Nat :=
  { ceiling with
    exceptions := { source := bSource "čl. 59 st. 2", holds := fun r => r.year = 2026 ∧ r.changesDebtCodes = true } :: ceiling.exceptions }

theorem apart_if_extent_is_left_to_the_yearly_law (r : Request) : ¬ Collide noCeiling ceilingUnlessYearlyLaw r :=
  fun h => h.2.1.2 _ (List.Mem.head _) ⟨h.1.1.1, h.1.1.2.1⟩

end BihLaw.Findings.Bih2479
