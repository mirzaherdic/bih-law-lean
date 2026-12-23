import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0930: the fees for the development and use of building land: not public revenue (HNK Zakon o prostornom uređenju čl. 66 st. 1) and public revenue of the local self-government units (FBiH Zakon o pripadnosti javnih prihoda čl. 13 st. 1 tač. b, čl. 2 st. 1)

Hercegovačko-neretvanski kanton: Zakon o prostornom uređenju (ZPU; Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14,
16/25; čl. 66 is text of 4/04). Federation: Zakon o pripadnosti javnih prihoda u Federaciji Bosne i Hercegovine (ZPJP; Službene
novine Federacije BiH 22/06, 43/08, 22/09, 35/14, 94/15, 17/22). Formalized in MH-894.

* ZPU čl. 66 st. 1: "Uređenje zemljišta za gradnju financira se sredstvima ostvarenim iz nadoknade troškova za uređenje zemljišta
  za gradnju, iz nadoknade za korištenje zemljišta za gradnju, nadoknade za pogodnosti i iz drugih sredstava koja čine fond za
  uređenje zemljišta za gradnju na različitim razinama (županijska razina i razina jedinica lokalne samouprave) i ne drži se
  javnim prihodom."
* ZPJP čl. 2 st. 1: "Javnim prihodima, u smislu ovog Zakona, smatraju se … naknade, takse, … utvrđeni zakonima i drugim propisima
  Bosne i Hercegovine, Federacije, kantona i jedinica lokalne samouprave."
* ZPJP čl. 13 st. 1 tač. b: "Pored udjela u raspodjeli prihoda iz člana 6. ovog Zakona, jedinicama lokalne samouprave pripadaju i
  drugi javni prihodi kako slijedi: … b) 100% od naknada po osnovu korištenja i uređenja zemljišta;"
* ZPJP čl. 3 st. 2: "Raspodjela ovih sredstava utvrđuje se i iskazuje u budžetu: … kantona i jedinica lokalne samouprave."

**What "ne drži se javnim prihodom" speaks of** (`Subject`). The verb is singular.
* `.means`, on which the theorem rests: the means that finance the development. They are the fees of the sentence, or the fund they
  make up ("fond" is the nearest singular noun); either way the money of the fees is what is not public revenue.
* `.development`: grammatically the sentence's subject is "uređenje zemljišta", shared with "financira se". Then the clause says that
  *developing land* is not public revenue: nobody would think works a revenue, and the clause would order nothing. It would not
  touch the fees, and nothing collides (`no_collision_if_development`).
The first is taken because it is the only one that gives the words an effect.

**Conduct** is how the finance service of the local unit treats a paid fee: as public revenue or not, and whether all of it goes to
the local unit. The fund's level (the "županijska razina") is left out of the collision: a separate fund at each level is a possible
reading, and the theorem needs only the public-revenue half. The "nadoknada za pogodnosti" is not named in ZPJP čl. 13 st. 1
tač. b and is left out too. The federal rulebook under ZPJP čl. 19 st. 2 (Pravilnik o načinu uplate, pripadnosti i raspodjele
javnih prihoda, čl. 5.11) lists both fees among the public revenues and has them paid "na račune javnih prihoda budžeta jedinica
lokalne samouprave", which confirms the reading of the federal norm; the theorem does not use it.

**Does the cantonal clause still apply?** ZPJP čl. 25: "Danom stupanja na snagu ovog Zakona na teritoriji Federacije prestaje
primjena propisa i drugih akata o finansiranju javne potrošnje i o pripadnosti javnih prihoda obuhvaćenih ovim Zakonom, koji su se
do dana stupanja na snagu ovog Zakona primjenjivali na teritoriji Federacije." It is written as an exception of the cantonal norm,
by its reading (`Repeal`):
* `.revenueActs`, on which the theorem rests: it ends the application of acts whose subject is public spending and the allocation of
  public revenue. The ZPU is an act on spatial planning; its assembly kept čl. 66 through two later amendments (4/14, 16/25).
* `.anyClause`: it also reaches a single clause on such revenue in an act on another subject. The clause stopped applying in 2006,
  and nothing collides after that (`no_collision_if_clause_ended`).

**Priority.** Two legal orders. Neither text gives way to the other. The federal law is the later and the higher, which names the
norm to apply without settling the pair (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0930

open BihLaw

/-- The fees that make up the fund of ZPU čl. 66 st. 1. -/
inductive Fee where
  /-- "nadoknada troškova za uređenje zemljišta za gradnju" / "naknada po osnovu … uređenja zemljišta" -/
  | development
  /-- "nadoknada za korištenje zemljišta za gradnju" / "naknada po osnovu korištenja … zemljišta" -/
  | use
  /-- "nadoknada za pogodnosti" -/
  | advantages
  deriving Repr, DecidableEq

/-- A fee paid in a local self-government unit of the canton. -/
structure Payment where
  fee : Fee
  /-- paid after the ZPJP entered into force -/
  after2006 : Bool
  deriving Repr

/-- How the finance service treats the payment. -/
structure Treatment where
  publicRevenue : Bool
  /-- all of it belongs to the local unit -/
  allToLocalUnit : Bool
  deriving Repr

/-- What "ne drži se javnim prihodom" speaks of. -/
inductive Subject where
  | means
  | development
  deriving Repr, DecidableEq

/-- What ZPJP čl. 25 ends. -/
inductive Repeal where
  | revenueActs
  | anyClause
  deriving Repr, DecidableEq

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o prostornom uređenju",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14, 16/25", article }

def zpjpSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pripadnosti javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 22/06, 43/08, 22/09, 35/14, 94/15, 17/22", article }

/-- ZPJP čl. 25 (quoted above), by its reading. -/
def ended (r : Repeal) : Exception Payment :=
  { source := zpjpSrc "čl. 25", holds := fun p => p.after2006 = true ∧ r = .anyClause }

/-- ZPU čl. 66 st. 1 (quoted above). Condition encoded: one of the fees that make up the fund, which every `Payment` is, if the
clause speaks of the means at all. Exception: ZPJP čl. 25, by its reading. Compliant: the fee is not treated as public revenue. -/
def notRevenue (s : Subject) (r : Repeal) : Norm Payment Treatment :=
  { source := cantonSrc "čl. 66 st. 1",
    enacted := 20040616,
    scope := fun _ => s = .means,
    exceptions := [ended r],
    deontic := .duty fun _ t => t.publicRevenue = false }

/-- ZPJP čl. 13 st. 1 tač. b with čl. 2 st. 1 (quoted above). Conditions encoded: a fee for the use or the development of land,
paid while the law is in force. Compliant: it is public revenue, all of it the local unit's. -/
def localRevenue : Norm Payment Treatment :=
  { source := zpjpSrc "čl. 13 st. 1 tač. b",
    enacted := 20060509,
    scope := fun p => (p.fee = .development ∨ p.fee = .use) ∧ p.after2006 = true,
    deontic := .duty fun _ t => t.publicRevenue = true ∧ t.allToLocalUnit = true }

/-- An investor in a municipality of the canton pays the fee for the development of building land today. -/
def witness : Payment := { fee := .development, after2006 := true }

theorem not_ended (p : Payment) : ∀ e ∈ (notRevenue .means .revenueActs).exceptions, ¬ e.holds p := by
  intro e he h
  cases he with
  | head => exact Repeal.noConfusion h.2
  | tail _ he => cases he

/-- They collide on every fee for the development or use of land paid since the federal law. -/
theorem collide_of (p : Payment) (hf : p.fee = .development ∨ p.fee = .use) (ha : p.after2006 = true) :
    Collide (notRevenue .means .revenueActs) localRevenue p := by
  refine ⟨⟨rfl, not_ended p⟩, Norm.applies_of_no_exceptions rfl ⟨hf, ha⟩, ?_⟩
  intro t ⟨h1, h2⟩
  exact Bool.noConfusion (Eq.trans (Eq.symm h1) h2.1)

/-- The witness in words: an investor pays a municipality of the canton the fee for the development of building land. ZPU čl. 66
st. 1 says that this money is not public revenue; ZPJP čl. 13 st. 1 tač. b counts it among the public revenues that belong to the
local unit. The municipality's finance service cannot treat it as both. Two legal orders; neither text gives way. -/
theorem conflict : GenuineConflict (notRevenue .means .revenueActs) localRevenue :=
  ⟨witness, collide_of witness (Or.inl rfl) rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The literal subject, not taken: a clause about the works, not the fees, collides with nothing. -/
theorem no_collision_if_development (r : Repeal) (p : Payment) : ¬ Collide (notRevenue .development r) localRevenue p :=
  fun h => Subject.noConfusion h.1.1

/-- The wide reading of ZPJP čl. 25, not taken: the clause stopped applying when the federal law entered into force. -/
theorem no_collision_if_clause_ended (s : Subject) (p : Payment) : ¬ Collide (notRevenue s .anyClause) localRevenue p :=
  fun h => h.1.2 _ (List.Mem.head _) ⟨h.2.1.1.2, rfl⟩

end BihLaw.Findings.Bih0930
