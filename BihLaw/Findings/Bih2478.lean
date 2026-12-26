import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-2478 (rejected): carrying an unused 2026 appropriation of the Federation into 2027 for a multi-year capital project below 2.000.000 KM

Formalized in MH-1860.

"E": Zakon o izvršavanju Budžeta Federacije Bosne i Hercegovine za 2026. godinu (Službene novine Federacije BiH 6/26):
* čl. 16 st. 3: 'Aproprijacije u svrhe finansiranja višegodišnjih kapitalnih projekata, prenose se u narednu fiskalnu godinu prema iznosima i
  vremenskom rasporedu utvrđenom u Dokumentu okvirnog budžeta.'
* čl. 53: 'U slučaju da drugi zakoni i propisi sadrže odredbe o načinu izvršavanja Budžeta i pravima i obavezama korisnika budžetskih sredstava,
  koje su u suprotnosti s ovim Zakonom, primjenjuju se odredbe ovog Zakona.'

"B": Zakon o budžetima u Federaciji Bosne i Hercegovine (102/13 … 6/26):
* čl. 58 st. 1: 'Odobrene aproprijacije za fiskalnu godinu mogu se koristiti do 31. januara naredne godine.'
* čl. 58 st. 2: carry-over 'za finansiranje kapitalnih projekata iz posebnih fondova'.
* čl. 58 st. 3, 4: carry-over 'za finansiranje višegodišnjih kapitalnih ulaganja iz usvojenih programa javnih investicija, a koji su iskazani u
  tabeli pregleda višegodišnjih kapitalnih ulaganja', if the investment goes on, at the user's request, by decision of the Government.
* čl. 2 tač. 56: such an investment has 'najmanje 2.000.000 KM na nivou Federacije' and lasts 'najmanje tri godine'.
* čl. 48: unused purpose revenue and receipts go over into the next year's budget.
* čl. 105: 'U slučaju da su odredbe drugih zakona i propisa u suprotnosti sa ovim zakonom, primjenjivat će se ovaj zakon.'

**The provisions collide** (`collision`) when 'višegodišnji kapitalni projekti' of E are not only the investments B defines 'u smislu ovog
zakona'. E itself calls those 'višegodišnja kapitalna ulaganja' (čl. 2 st. 1, 4) and here writes another word.

**But E prevails.** Each law says that it applies where another is contrary to it. Between two such clauses of one order and rank only the later
counts (`docs/method/conflicts.md`, "Two laws that each claim priority"): E čl. 53 (2026) speaks of the laws it found in force, B with its clause
among them. B čl. 105 is that of 102/13; no amending law of B touched it. This is *lex posterior* applied to the clauses, an inference and no
clause. E is also the later law, and B čl. 58 st. 1, a rule for every appropriation of every year, is not narrower. So the pair is settled for E
(`settled`, `not_genuine`). The reading not taken, both clauses at full strength: `genuine_if_clauses_cancel`.

Situation: one approved, unused appropriation of the Federation. Conduct: the day on which it is used.
-/

namespace BihLaw.Findings.Bih2478

open BihLaw

/-- An approved appropriation of the federal budget, not used by the end of its fiscal year. -/
structure Appropriation where
  /-- the fiscal year for which it was approved -/
  year : Nat
  /-- for a capital project that runs over more than one year -/
  multiYearProject : Bool
  /-- the last year in which the framework budget document (DOB) sets an amount for the project -/
  plannedUntil : Nat
  capitalProject : Bool
  /-- the project is financed from a special fund -/
  specialFund : Bool
  /-- purpose revenue or receipts (B čl. 47, 48) -/
  purposeRevenue : Bool
  /-- value of the investment, KM -/
  value : Nat
  /-- its duration, years -/
  duration : Nat
  /-- in an adopted programme of public investments and in the table of multi-year capital investments -/
  inProgrammeAndTable : Bool
  /-- the investment goes on (B čl. 58 st. 3) -/
  continues : Bool
  /-- the user asked for the carry-over and the Government decided on it (B čl. 58 st. 3, 4) -/
  approvedCarryOver : Bool

def eAct : String := "Zakon o izvršavanju Budžeta Federacije Bosne i Hercegovine za 2026. godinu"
def bAct : String := "Zakon o budžetima u Federaciji Bosne i Hercegovine"

def bSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := bAct,
    gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26",
    article }

/-- E čl. 16 st. 3 with čl. 53 and 54 (quoted above).

Conditions: an appropriation of the fiscal year 2026; for a multi-year capital project; an amount for the next year in the DOB. Allows: use on
any day of the next fiscal year. Čl. 53 is the later of the two priority clauses. -/
def carryOver : Norm Appropriation Date :=
  { source := { jurisdiction := .fbih, rank := .law, act := eAct, gazette := "Službene novine Federacije BiH 6/26", article := "čl. 16 st. 3" }
    enacted := 20260125
    scope := fun a => a.year = 2026 ∧ a.capitalProject = true ∧ a.multiYearProject = true ∧ a.year + 1 ≤ a.plannedUntil
    overrides := fun src => src.act ≠ eAct
    deontic := .permission fun a day => day.Valid ∧ day.year = a.year + 1 }

/-- B čl. 58 st. 1 with its exceptions (quoted above) and čl. 105, which gives it priority over other laws, but not over E, whose own clause is
later.

Conditions: an approved appropriation for a fiscal year (the situation type). Compliant: used by 31 January of the next year. -/
def limit : Norm Appropriation Date :=
  { source := bSource "čl. 58 st. 1"
    enacted := 20140102
    scope := fun _ => True
    exceptions :=
      [ { source := bSource "čl. 58 st. 2", holds := fun a => a.capitalProject = true ∧ a.specialFund = true },
        { source := bSource "čl. 58 st. 3, 4, čl. 2 tač. 56"
          holds := fun a => 2000000 ≤ a.value ∧ 3 ≤ a.duration ∧ a.inProgrammeAndTable = true ∧ a.continues = true ∧
            a.approvedCarryOver = true },
        { source := bSource "čl. 48", holds := fun a => a.purposeRevenue = true } ]
    overrides := fun src => src.act ≠ bAct ∧ src.act ≠ eAct
    deontic := .duty fun a day => day ≤ (⟨a.year + 1, 1, 31⟩ : Date) }

/-- Part of a 2026 appropriation for a two-year project of 800.000 KM, planned in the DOB for 2027 too, paid from general revenue. -/
def witness : Appropriation :=
  { year := 2026, multiYearProject := true, plannedUntil := 2027, capitalProject := true, specialFund := false, purposeRevenue := false,
    value := 800000, duration := 2, inProgrammeAndTable := false, continues := true, approvedCarryOver := false }

/-- Used on 1 June 2027: allowed by E, too late under B. -/
theorem collision : Collide carryOver limit witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩, ⟨trivial, ?_⟩,
    ⟨⟨2027, 6, 1⟩, ⟨by decide, rfl⟩, show ¬ ((⟨2027, 6, 1⟩ : Date) ≤ ⟨2027, 1, 31⟩) by decide⟩⟩
  intro x hx h
  simp only [limit, List.mem_cons, List.not_mem_nil, or_false] at hx
  rcases hx with rfl | rfl | rfl
  · exact Bool.noConfusion h.2
  · exact absurd h.1 (by decide)
  · exact Bool.noConfusion h

theorem acts_ne : eAct ≠ bAct := by decide

/-- An appropriation for 2027: only B governs. -/
def later : Appropriation := { witness with year := 2027 }

/-- E prevails by its clause, the later one, and nothing points to B: it is the older law, and its rule is the wider one. -/
theorem settled : Settled carryOver limit := by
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

theorem not_genuine : ¬ GenuineConflict carryOver limit := fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- The reading not taken: both clauses at full strength cancel out, and the conflict is genuine. -/
theorem genuine_if_clauses_cancel : GenuineConflict carryOver { limit with overrides := fun src => src.act ≠ bAct } :=
  ⟨witness, collision, fun h => h.2 .express (Or.inr ⟨acts_ne, rfl, rfl⟩), fun h => h.2 .express (Or.inr ⟨Ne.symm acts_ne, rfl, rfl⟩)⟩

/-- Control: an investment that B carries over too, with the Government's decision, meets no limit. -/
theorem no_collision_for_large_investments (a : Appropriation)
    (h : 2000000 ≤ a.value ∧ 3 ≤ a.duration ∧ a.inProgrammeAndTable = true ∧ a.continues = true ∧ a.approvedCarryOver = true) :
    ¬ Collide carryOver limit a :=
  not_collide_of_defeated_right ⟨_, List.Mem.tail _ (List.Mem.head _), h⟩

end BihLaw.Findings.Bih2478
