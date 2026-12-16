import BihLaw.Threshold

/-!
# BihLaw.Benchmark.Bih0050

MH-396 (Lexifina 8g), re-encoding 2 of 3: a certified permission conflict between a duty with no
threshold and a list of permitted cases, two of them bounded by **durations and a count**, encoded afresh
from the corpus text into the threshold grid's permission adapter, written before the existing modules of
BIH-0050 were opened.

Acts read (`corpus/fbih/zakon-o-radu`,
`corpus/fbih/uredba-o-postupku-prijema-u-radni-odnos-u-javnom-sektoru-u-federaciji-bosne-i-hercegovine`):
Zakon o radu (Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22,
39/24), čl. 1–24 and its special, transitional and final provisions (čl. 163–184); the Government's Uredba
o postupku prijema u radni odnos u javnom sektoru u Federaciji Bosne i Hercegovine (Službene novine
Federacije BiH 13/19, 9/21, 53/21), every article. The Uredba is the regulation čl. 20a st. 3 of the law
calls for.

Zakon čl. 1: "Ovim zakonom uređuje se zaključivanje ugovora o radu, … i druga pitanja iz radnog odnosa,
ako drugim zakonom ili međunarodnim ugovorom nije drugačije određeno."

Zakon čl. 20a st. 2: "U zavodima, agencijama, direkcijama i upravnim organizacijama pod drugim nazivom,
pravnim licima sa javnim ovlaštenjima na teritoriji Federacije …, kao i u javnim ustanovama i javnim
preduzećima čiji je osnivač Federacija, kanton, grad ili općina, te u privrednim društvima u kojima
Federacija, kanton, grad ili općina učestvuje sa više od 50% ukupnog kapitala, prijem u radni odnos vrši se
nakon provedene procedure obaveznog javnog oglašavanja za prijem u radni odnos."

Uredba čl. 4 st. 1: "Kod poslodavaca iz člana 1. stav (1) ove uredbe, prijem u radni odnos vrši se nakon
provedene procedure obaveznog javnog oglašavanja."

Uredba čl. 5: "Izuzetno od odredbe člana 4. ove uredbe, kod poslodavaca iz člana 1. stav (1) ove uredbe
prijem u radni odnos vrši se bez provedene procedure obaveznog javnog oglašavanja u slučaju: … b) prijema u
radni odnos na određeno vrijeme najdalje do šest mjeseci, jednokratno u toku jedne kalendarske godine za
konkretno radno mjesto, c) prijema u radni odnos na određeno vrijeme po programima zapošljavanja javnih
službi za zapošljavanje, koji se provode u skladu sa Zakonom o posredovanju u zapošljavanju i socijalnoj
sigurnosti nezaposlenih osoba, d) prijema u radni odnos na određeno vrijeme najdalje do 12 mjeseci ukupno,
za vrijeme proglašenog stanja prirodne ili druge nesreće ili epidemije zarazne bolesti u Federaciji, kao i
za vrijeme vanrednog stanja u Federaciji, proglašenog od strane nadležnih institucija, za konkretno radno
mjesto. e) provođenja programa zbrinjavanja viška radnika u okviru kojeg se vrši prijem u radni odnos
radnika koji je zaposlen na neodređeno vrijeme u privrednom društvu koje je zavisno, odnosno vladajuće
društvo unutar koncerna u kojem je i poslodavac koji vrši prijem u radni odnos zavisno, odnosno vladajuće
društvo."

Uredba čl. 18: "Postupci prijema u radni odnos kod poslodavaca iz člana 1. stav (1) ove uredbe, koji su
započeti prije stupanja na snagu ove uredbe, okončat će se po proceduri prijema propisanoj pravilnikom o
radu ili drugim internim aktom poslodavca."

Kept explicit:
* scope: a hiring ("prijem u radni odnos") of a person not already employed by the employer, by an employer
  of Uredba čl. 1 st. 1 (federal institutes, agencies, directorates and administrative organisations,
  legal persons with public powers conferred by federal rules, public institutions and enterprises founded
  by the Federation, companies in which the Federation holds more than 50 % of the capital), every one of
  which čl. 20a st. 2 of the law names. Situation type restrictions, the same for every norm: not an
  employer of Uredba čl. 1 st. 2 (civil service rules apply), no special regulation provides otherwise
  (Uredba čl. 1 st. 1 "osim ako posebnim propisom nije drugačije određeno") and no other law or treaty
  provides otherwise (law čl. 1); the hiring is not an amended contract of Uredba čl. 5 tač. a (an employee
  already employed by the employer, so no hiring of a person not employed by it).
* measures: whether the contract is fixed-term (0/1, "na određeno vrijeme"); its term in months, rounded
  up (0 for a contract without a term; rounding up is exact for "najdalje do šest mjeseci": a term is at
  most six months iff its rounded-up months are at most 6); the number of **earlier** hirings without
  advertisement under tač. b for the same post in the same calendar year ("jednokratno": none before);
  whether the hiring is under an employment programme of a public employment service carried out under
  the Zakon o posredovanju … (0/1, tač. c); whether it is made while a declared state of natural or other
  disaster, epidemic or emergency in the Federation lasts (0/1, tač. d); the months in total, rounded up,
  for which the post is filled without advertisement under tač. d, this contract included ("najdalje do 12
  mjeseci ukupno … za konkretno radno mjesto"); whether the hiring is under a programme for surplus workers
  of a worker employed indefinitely in a company of the same concern (0/1, tač. e); whether the hiring
  procedure began before the Uredba entered into force (0/1, čl. 18). Yes/no measures enter as 0/1 (`ge 1`).
* conduct: whether the hiring is made after the procedure of mandatory public advertisement (`true`).
* norms: law čl. 20a st. 2 and Uredba čl. 4 st. 1 as duties (advertise). Uredba čl. 5 tač. b–e as four
  **permissions** to hire without advertisement, each with its own conditions. Reading: "Izuzetno od
  odredbe člana 4. … vrši se bez provedene procedure" lifts the duty of čl. 4 in those cases and forbids
  nothing (the penal provision, čl. 17 st. 1 tač. a, fines a hiring without advertisement "osim u
  slučajevima predviđenim odredbom člana 5."); read as a permission it is weaker than a duty not to
  advertise, so no collision is invented by it.
* exceptions read article by article: Uredba čl. 5 (each of tač. b–e) is an `Exception` of čl. 4 st. 1
  ("Izuzetno od odredbe člana 4."); čl. 18 (procedures begun before the Uredba) is an `Exception` of every
  Uredba norm. In the law none limits čl. 20a st. 2: čl. 166 and 166a (contracts for temporary and
  occasional work) are no "prijem u radni odnos"; čl. 168 st. 2 (return after a public office) is no
  hiring (the rights "miruju"); čl. 173 concerns procedures for the protection of workers' rights begun
  before the law; čl. 180 st. 2 (earlier regulations until the implementing ones are adopted) is spent
  once the Uredba is in force. The transitional and final articles of 89/18 itself, which inserted
  čl. 20a, are not in the corpus and were not read.
* other provisions on the same conduct: Uredba čl. 17 st. 1 tač. a restates čl. 4 st. 1 with the cases of
  čl. 5 as a penal provision and is not encoded as a norm of its own.
* priority data: law against bylaw; the Uredba's own norms are one act (čl. 4 and čl. 5 are ordered by the
  express exception, not by specialis). Law čl. 20a st. 3 ("donijeti propis kojim će propisati postupak
  prijema u radni odnos iz stava (2)") is a delegation of the procedure, not a clause by which čl. 20a
  st. 2 yields, so no `yields` is set. Added after the comparison with the existing modules (MH-396 note):
  the Uredba's "osim ako posebnim propisom nije drugačije određeno" (čl. 1 st. 1) and the law's "ako drugim
  zakonom … nije drugačije određeno" (čl. 1) are encoded here as restrictions of the situation type (no
  such regulation provides otherwise for the hiring), not as `yields`; the `¬ Settled` proofs rest on the
  reading, which both existing modules state, that the Zakon o radu itself is no "poseban propis" for the
  Uredba (it is the general law the Uredba implements). Read otherwise, the Uredba would yield to the law
  and the pair would be settled by the express rule.
* a **constraint between measures** the grid cannot take: a fixed-term contract has a term of at least one
  day (`1 ≤ months`), a contract without a term has none (`months = 0`), and under tač. d this contract is
  part of the total (`months ≤ monthsD`). Entries are checked against it below.

Results (`search`): the grid finds 256 entries over its 256 points (`search_summary`; the equality is a
coincidence of the counts), and every entry is the law's duty against one of the four permissions, in both
orders: tač. e at 64 points, tač. c at 32, tač. b and d at 16 each; Uredba
čl. 4 st. 1 meets nothing (each case of čl. 5 is its `Exception`). The entries' points with a fixed-term
contract of 0 months are infeasible representatives (`infeasible_b`) of cells that hold real hirings
(`genuine_b`: a fixed-term contract of three months, the first on the post this year; `genuine_c`,
`genuine_d` likewise); the tač. e entry with only the surplus flag set is feasible as it stands (an
indefinite hiring, `pointE_feasible`) and is carried by `collide_of_found` to `GenuineConflictAt` (`genuine_e`;
law against bylaw, `unsettled_of_rank_ne`). A seven-month contract with no other case meets no permission
(`no_collision_sevenMonths`); a procedure begun before the Uredba defeats each permission
(`exception_begunBefore`). Repaired control: the law's duty with the Uredba's cases as its own exceptions
(as if čl. 20a st. 2 delegated them) is verified clean against the unchanged Uredba (`repaired`).
-/

namespace BihLaw.Benchmark.Bih0050

open BihLaw.Threshold
open BihLaw.Search (Stance)

-- The 256-entry list is long for the instance reduction of `decide`.
set_option maxRecDepth 100000

/-- A hiring by a public employer of Uredba čl. 1 st. 1 (restrictions in the header). Yes/no fields are
0 (no) or 1 and more (yes). -/
structure Hiring where
  /-- The contract is fixed-term ("na određeno vrijeme"). -/
  fixedTerm : Nat
  /-- The contract's term in months, rounded up (0 for a contract without a term). -/
  months : Nat
  /-- Earlier hirings without advertisement under tač. b for the same post in the same calendar year. -/
  earlierB : Nat
  /-- Under an employment programme of a public employment service (tač. c). -/
  programme : Nat
  /-- Made while a declared state of disaster, epidemic or emergency in the Federation lasts (tač. d). -/
  emergency : Nat
  /-- Months in total, rounded up, the post is filled without advertisement under tač. d, this contract
  included. -/
  monthsD : Nat
  /-- Under a programme for surplus workers of a worker employed indefinitely in the same concern (tač. e). -/
  surplus : Nat
  /-- The hiring procedure began before the Uredba entered into force (čl. 18). -/
  begunBefore : Nat
  deriving DecidableEq, Repr

def flag : String := "da/ne (0/1)"
def month : String := "mjesec (zaokruženo naviše)"
def count : String := "broj prijema"

def hirings : Reading Hiring where
  measures := [{ name := "ugovor na određeno vrijeme", unit := flag },
               { name := "trajanje ugovora", unit := month },
               { name := "raniji prijemi po tač. b na isto radno mjesto u kalendarskoj godini", unit := count },
               { name := "program zapošljavanja javne službe (tač. c)", unit := flag },
               { name := "proglašeno stanje nesreće, epidemije ili vanredno stanje (tač. d)", unit := flag },
               { name := "ukupno trajanje prijema po tač. d za radno mjesto", unit := month },
               { name := "program zbrinjavanja viška radnika u koncernu (tač. e)", unit := flag },
               { name := "postupak započet prije stupanja na snagu uredbe (čl. 18)", unit := flag }]
  read s i := match i with
    | 0 => s.fixedTerm
    | 1 => s.months
    | 2 => s.earlierB
    | 3 => s.programme
    | 4 => s.emergency
    | 5 => s.monthsD
    | 6 => s.surplus
    | 7 => s.begunBefore
    | _ => 0
  build x := ⟨x 0, x 1, x 2, x 3, x 4, x 5, x 6, x 7⟩
  read_build x i hi := by
    match i, hi with
    | 0, _ => rfl
    | 1, _ => rfl
    | 2, _ => rfl
    | 3, _ => rfl
    | 4, _ => rfl
    | 5, _ => rfl
    | 6, _ => rfl
    | 7, _ => rfl
    | n + 8, hi => simp at hi; omega

def yes (i : Nat) : Condition := .atom (.cmp i .ge 1 flag)

/-- Tač. b: fixed-term, at most six months, no earlier such hiring on the post this year. -/
def caseB : Condition :=
  .and (yes 0) (.and (.atom (.cmp 1 .le 6 month)) (.atom (.cmp 2 .lt 1 count)))
/-- Tač. c: fixed-term, under a programme of a public employment service. -/
def caseC : Condition := .and (yes 0) (yes 3)
/-- Tač. d: fixed-term, during a declared state, at most 12 months in total on the post. -/
def caseD : Condition := .and (yes 0) (.and (yes 4) (.atom (.cmp 5 .le 12 month)))
/-- Tač. e: a surplus worker of the same concern. -/
def caseE : Condition := yes 6

def zakon (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24",
    article }

def uredba (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Uredba o postupku prijema u radni odnos u javnom sektoru u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 13/19, 9/21, 53/21", article }

abbrev O := PermOutcomes.exact Bool

/-- Uredba čl. 18 (quoted in the header): a procedure begun before the Uredba is finished under the
employer's own rules. -/
def begunBefore : Exception Hiring := { source := uredba "čl. 18", holds := fun s => 1 ≤ s.begunBefore }

def excB : Exception Hiring :=
  { source := uredba "čl. 5 tač. b", holds := fun s => 1 ≤ s.fixedTerm ∧ s.months ≤ 6 ∧ s.earlierB < 1 }
def excC : Exception Hiring :=
  { source := uredba "čl. 5 tač. c", holds := fun s => 1 ≤ s.fixedTerm ∧ 1 ≤ s.programme }
def excD : Exception Hiring :=
  { source := uredba "čl. 5 tač. d", holds := fun s => 1 ≤ s.fixedTerm ∧ 1 ≤ s.emergency ∧ s.monthsD ≤ 12 }
def excE : Exception Hiring := { source := uredba "čl. 5 tač. e", holds := fun s => 1 ≤ s.surplus }

/-- Zakon čl. 20a st. 2: hiring after the mandatory public advertisement. Compliant: advertised (`true`). -/
def lawDuty : ThresholdNorm Hiring Bool Bool O.toOutcomes hirings where
  norm := { source := zakon "čl. 20a st. 2", scope := fun _ => True,
            deontic := .duty fun _ c => c = true }
  when := .always
  out := true
  applies_iff _ := ⟨fun _ => trivial, fun _ => ⟨trivial, fun _ he => nomatch he⟩⟩
  deontic_eq := rfl

/-- Uredba čl. 4 st. 1: the same duty in the Uredba, with the cases of čl. 5 and the procedures of čl. 18
as `Exception`s. Compliant: advertised (`true`). -/
def uredbaDuty : ThresholdNorm Hiring Bool Bool O.toOutcomes hirings where
  norm := { source := uredba "čl. 4 st. 1", scope := fun _ => True,
            exceptions := [excB, excC, excD, excE, begunBefore],
            deontic := .duty fun _ c => c = true }
  when := .not (.or caseB (.or caseC (.or caseD (.or caseE (yes 7)))))
  out := true
  applies_iff s := by
    simp only [Norm.applies, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false,
      forall_eq_or_imp, forall_eq, excB, excC, excD, excE, begunBefore, caseB, caseC, caseD, caseE, yes,
      Condition.Holds, Atom.Holds, Cmp.Holds, hirings, true_and, not_or]
  deontic_eq := rfl

/-- A permission of Uredba čl. 5 to hire without advertisement in one case, unless čl. 18 applies.
Allows: not advertised (`false`). -/
def perm (point : String) (c : Condition) (p : Hiring → Prop)
    (hp : ∀ s, p s ↔ c.Holds (hirings.read s)) : PermissionNorm Hiring Bool Bool O hirings where
  norm := { source := uredba point, scope := p, exceptions := [begunBefore],
            deontic := .permission fun _ c => c = false }
  when := .and c (.not (yes 7))
  out := false
  applies_iff s := by
    simp only [Norm.applies, List.mem_singleton, forall_eq, begunBefore, Condition.Holds, yes,
      Atom.Holds, Cmp.Holds, hirings, hp]
  deontic_eq := rfl

def permB := perm "čl. 5 tač. b" caseB (fun s => 1 ≤ s.fixedTerm ∧ s.months ≤ 6 ∧ s.earlierB < 1)
  (fun _ => Iff.rfl)
def permC := perm "čl. 5 tač. c" caseC (fun s => 1 ≤ s.fixedTerm ∧ 1 ≤ s.programme) (fun _ => Iff.rfl)
def permD := perm "čl. 5 tač. d" caseD (fun s => 1 ≤ s.fixedTerm ∧ 1 ≤ s.emergency ∧ s.monthsD ≤ 12)
  (fun _ => Iff.rfl)
def permE := perm "čl. 5 tač. e" caseE (fun s => 1 ≤ s.surplus) (fun _ => Iff.rfl)

def norms : List (MixedThresholdNorm Hiring Bool Bool O hirings) :=
  [lawDuty.toMixed, uredbaDuty.toMixed, permB.toMixed, permC.toMixed, permD.toMixed, permE.toMixed]

/-- The grid's entries, as the check returns them. -/
def found : List (List Nat × String × String) :=
  match checkOverlaps (mixedSchedule O hirings norms) with
  | .found es => es
  | _ => []

/-- **The search answer**: the check finds collisions (the list is `found`) … -/
theorem search : checkOverlaps (mixedSchedule O hirings norms) = .found found := by decide

/-- … with 256 entries over the 256 grid points; every entry is the law's duty against one of the four
permissions (both orders) and Uredba čl. 4 st. 1 is in none; per pair (one order) tač. e has 64 points,
tač. b 16, tač. c 32, tač. d 16; the entries for tač. e and b at their first points are among them. One
`decide`, so the grid is evaluated once for all of these facts. -/
theorem search_summary : found.length = 256 ∧
    (found.map fun e => (e.2.1, e.2.2)).eraseDups =
      [("čl. 20a st. 2", "čl. 5 tač. e"), ("čl. 5 tač. e", "čl. 20a st. 2"),
       ("čl. 20a st. 2", "čl. 5 tač. b"), ("čl. 5 tač. b", "čl. 20a st. 2"),
       ("čl. 20a st. 2", "čl. 5 tač. d"), ("čl. 5 tač. d", "čl. 20a st. 2"),
       ("čl. 20a st. 2", "čl. 5 tač. c"), ("čl. 5 tač. c", "čl. 20a st. 2")] ∧
    (found.filter fun e => e.2.1 == "čl. 20a st. 2" && e.2.2 == "čl. 5 tač. e").length = 64 ∧
    (found.filter fun e => e.2.1 == "čl. 20a st. 2" && e.2.2 == "čl. 5 tač. b").length = 16 ∧
    (found.filter fun e => e.2.1 == "čl. 20a st. 2" && e.2.2 == "čl. 5 tač. c").length = 32 ∧
    (found.filter fun e => e.2.1 == "čl. 20a st. 2" && e.2.2 == "čl. 5 tač. d").length = 16 ∧
    ([0, 0, 0, 0, 0, 0, 1, 0], "čl. 20a st. 2", "čl. 5 tač. e") ∈ found ∧
    ([1, 0, 0, 0, 0, 0, 0, 0], "čl. 20a st. 2", "čl. 5 tač. b") ∈ found := by decide

/-- The constraint between measures (header): a fixed-term contract has a term, a contract without a
term has none, and a tač. d contract is part of the tač. d total. -/
def Feasible (s : Hiring) : Prop :=
  (1 ≤ s.fixedTerm → 1 ≤ s.months) ∧ (s.fixedTerm = 0 → s.months = 0) ∧
    (1 ≤ s.fixedTerm ∧ 1 ≤ s.emergency → s.months ≤ s.monthsD)

instance (s : Hiring) : Decidable (Feasible s) := by unfold Feasible; exact inferInstance

/-- Law against bylaw, neither yielding: never settled (`unsettled_of_rank_ne`). -/
theorem unsettledB : ¬ Settled lawDuty.norm permB.norm ∧ ¬ Settled permB.norm lawDuty.norm :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)
theorem unsettledC : ¬ Settled lawDuty.norm permC.norm ∧ ¬ Settled permC.norm lawDuty.norm :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)
theorem unsettledD : ¬ Settled lawDuty.norm permD.norm ∧ ¬ Settled permD.norm lawDuty.norm :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)
theorem unsettledE : ¬ Settled lawDuty.norm permE.norm ∧ ¬ Settled permE.norm lawDuty.norm :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The tač. b entry's point (a fixed-term contract of 0 months, the grid's representative of "at most six
months") is infeasible … -/
theorem infeasible_b : ([1, 0, 0, 0, 0, 0, 0, 0], "čl. 20a st. 2", "čl. 5 tač. b") ∈ found ∧
    ¬ Feasible (hirings.build (Logic.vecFun [1, 0, 0, 0, 0, 0, 0, 0])) :=
  ⟨search_summary.2.2.2.2.2.2.2, by decide⟩

/-- **The grid entry is a collision**, carried by the library (the tač. e entry, feasible as it stands:
an indefinite hiring of a surplus worker of the same concern). -/
def pointE : Hiring := hirings.build (Logic.vecFun [0, 0, 0, 0, 0, 0, 1, 0])

theorem pointE_feasible : Feasible pointE := by decide

theorem collideE : Collide lawDuty.norm permE.norm pointE := by
  obtain ⟨a, ha, b, hb, ea, eb, hc⟩ :=
    MixedThresholdNorm.collide_of_found search search_summary.2.2.2.2.2.2.1
  simp only [norms, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at ha hb
  rcases ha with rfl | rfl | rfl | rfl | rfl | rfl <;> rcases hb with rfl | rfl | rfl | rfl | rfl | rfl <;>
    first | exact hc | (exfalso; revert ea eb; decide)

/-- **Genuine at the grid point** (tač. e). -/
theorem genuine_e : GenuineConflictAt lawDuty.norm permE.norm pointE :=
  BihLaw.Search.Candidate.genuine ⟨pointE, collideE⟩ unsettledE.1 unsettledE.2

theorem conflict : GenuineConflict lawDuty.norm permE.norm := ⟨pointE, genuine_e⟩

/-- … but its cell holds real hirings: a fixed-term contract of three months, the first on the post this
calendar year. -/
theorem genuine_b : GenuineConflictAt lawDuty.norm permB.norm ⟨1, 3, 0, 0, 0, 0, 0, 0⟩ ∧
    Feasible ⟨1, 3, 0, 0, 0, 0, 0, 0⟩ :=
  ⟨⟨(MixedThresholdNorm.collide_iff lawDuty.toMixed permB.toMixed _).2 ⟨by decide, by decide, rfl⟩,
    unsettledB.1, unsettledB.2⟩, by decide⟩

/-- Tač. c: a one-year fixed-term contract under a programme of the employment service. -/
theorem genuine_c : GenuineConflictAt lawDuty.norm permC.norm ⟨1, 12, 0, 1, 0, 0, 0, 0⟩ ∧
    Feasible ⟨1, 12, 0, 1, 0, 0, 0, 0⟩ :=
  ⟨⟨(MixedThresholdNorm.collide_iff lawDuty.toMixed permC.toMixed _).2 ⟨by decide, by decide, rfl⟩,
    unsettledC.1, unsettledC.2⟩, by decide⟩

/-- Tač. d: a six-month fixed-term contract during a declared epidemic, the first on the post. -/
theorem genuine_d : GenuineConflictAt lawDuty.norm permD.norm ⟨1, 6, 0, 0, 1, 6, 0, 0⟩ ∧
    Feasible ⟨1, 6, 0, 0, 1, 6, 0, 0⟩ :=
  ⟨⟨(MixedThresholdNorm.collide_iff lawDuty.toMixed permD.toMixed _).2 ⟨by decide, by decide, rfl⟩,
    unsettledD.1, unsettledD.2⟩, by decide⟩

/-- Outside the cases: a seven-month fixed-term contract (no permission applies). -/
theorem no_collision_sevenMonths : ∀ p ∈ [permB, permC, permD, permE],
    ¬ Collide lawDuty.norm p.norm ⟨1, 7, 0, 0, 0, 0, 0, 0⟩ := by
  intro p hp hc
  simp only [List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at hp
  rcases hp with rfl | rfl | rfl | rfl
  · exact absurd ((MixedThresholdNorm.collide_iff lawDuty.toMixed permB.toMixed _).1 hc).2.1 (by decide)
  · exact absurd ((MixedThresholdNorm.collide_iff lawDuty.toMixed permC.toMixed _).1 hc).2.1 (by decide)
  · exact absurd ((MixedThresholdNorm.collide_iff lawDuty.toMixed permD.toMixed _).1 hc).2.1 (by decide)
  · exact absurd ((MixedThresholdNorm.collide_iff lawDuty.toMixed permE.toMixed _).1 hc).2.1 (by decide)

/-- A procedure begun before the Uredba entered into force: čl. 18 defeats the permission. -/
theorem exception_begunBefore : ¬ GenuineConflictAt lawDuty.norm permB.norm ⟨1, 3, 0, 0, 0, 0, 0, 1⟩ :=
  not_genuine_of_defeated (.inr ⟨begunBefore, List.Mem.head _, show 1 ≤ 1 by decide⟩)

/-- Repaired control: the law's duty with the Uredba's cases as its own exceptions (as if čl. 20a st. 2
read "osim u slučajevima utvrđenim propisom iz stava (3)"); the Uredba unchanged. -/
def lawDutyRepaired : ThresholdNorm Hiring Bool Bool O.toOutcomes hirings where
  norm := { source := zakon "čl. 20a st. 2 (repaired)", scope := fun _ => True,
            exceptions := [excB, excC, excD, excE],
            deontic := .duty fun _ c => c = true }
  when := .not (.or caseB (.or caseC (.or caseD caseE)))
  out := true
  applies_iff s := by
    simp only [Norm.applies, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false,
      forall_eq_or_imp, forall_eq, excB, excC, excD, excE, caseB, caseC, caseD, caseE, yes,
      Condition.Holds, Atom.Holds, Cmp.Holds, hirings, true_and, not_or]
  deontic_eq := rfl

def repairedNorms : List (MixedThresholdNorm Hiring Bool Bool O hirings) :=
  [lawDutyRepaired.toMixed, uredbaDuty.toMixed, permB.toMixed, permC.toMixed, permD.toMixed, permE.toMixed]

theorem repaired_check : checkOverlaps (mixedSchedule O hirings repairedNorms) = .none := by decide

/-- The repaired schedule: no two of the norms collide in any situation, for any values. -/
theorem repaired : ∀ a ∈ repairedNorms, ∀ b ∈ repairedNorms, ∀ s, ¬ Collide a.norm b.norm s :=
  MixedThresholdNorm.noCollision repaired_check

end BihLaw.Benchmark.Bih0050
