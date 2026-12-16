import BihLaw.Threshold

/-!
# BihLaw.Benchmark.Bih0127

MH-397 (Lexifina 8h), re-encoding 3 of 3: a certified permission conflict on **which documents a
notary or lawyer reports**, encoded afresh from the corpus text into the threshold grid's permission
adapter, written before the existing modules of BIH-0127 were opened.

Acts read (`corpus/state/zakon-o-sprecavanju-pranja-novca-i-finansiranja-teroristickih-aktivnosti`,
`corpus/state/pravilnik-o-provodjenju-zakona-o-sprecavanju-pranja-novca-i-finansiranja-teroristickih-aktivnosti`):
Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti (Službeni glasnik BiH 13/24),
čl. 1–5, 42–46, 101–105; the Council of Ministers' Pravilnik o provođenju Zakona o sprečavanju pranja
novca i finansiranja terorističkih aktivnosti (Službeni glasnik BiH 8/26, published 3. 2. 2026, in force
on the eighth day, čl. 48), adopted under čl. 101 st. 1 of the law: its čl. 1, 3, 33, 34 and its final
provisions čl. 46–48.

Zakon čl. 44: "Notari, advokati i advokatska društva dužni su FOO-u u roku od osam dana od dana ovjere
ili obrade, u skladu s članom 46. ovog zakona, dostaviti informacije i podatke: a) za svaki sačinjeni
kupoprodajni ugovor o prometu nekretnina u vrijednosti od 30.000 KM ili više; b) za svaki sačinjeni
ugovor o pozajmici u vrijednosti od 30.000 KM ili više; c) za svaku ispravu sačinjenu s ciljem prijenosa
prava upravljanja i raspolaganja imovinom."

Pravilnik čl. 34 st. 1: "Pored isprava iz člana 44. tač. a) i b) Zakona, notari, advokati i advokatska
društva su dužni, u smislu člana 44. tačka c), dostaviti FOO sve isprave sačinjene s ciljem prenosa prava
upravljanja i raspolaganja imovinom i to: a) isprave kojima je cilj poklon novca u iznosu ili
protivvrijednosti od 30.000 KM ili više; b) isprave kojima je cilj prenos članskog udjela u privrednim
društvima bez obzira na visinu kapitala društva; c) isprave kojima je cilj prenos prava upravljanja ili
raspolaganja imovinom privrednog društva." St. 2: "Ako postoji sumnja da se radi o pranju novca … notar
je dužan FOO dostaviti informacije i podatke prilikom preduzimanja notarske obrade isprava čiji je
predmet prenos ili sticanje vlasništva … i u svim drugim situacijama."

Kept explicit:
* scope: a notary, lawyer or law firm draws up or certifies a document whose aim is to transfer the right
  to manage and dispose of property (both norms' words). Situation type restrictions, the same for every
  norm: the document is no real-estate sale contract and no loan contract (Zakon čl. 44 tač. a, b, which
  both acts treat apart: "Pored isprava iz člana 44. tač. a) i b)"); the professional acts in a matter of
  Zakon čl. 5 st. 1 tač. o podtač. 4 (which makes notaries and lawyers obliged entities only there); the
  document was drawn up after the Pravilnik entered into force (11. 2. 2026), so neither the old law's
  cases (Zakon čl. 104 st. 2) nor the replaced Pravilnik 41/15, 24/23 (Pravilnik čl. 47) arise.
* measures: the kind of document (a category: 1 a gift of money, 2 a transfer of a membership share in a
  company, any other value another transfer); the amount of a gift of money in fening ("od 30.000 KM ili više": at
  least 3 000 000 fening); whether the property transferred is a company's (0/1, Pravilnik tač. c);
  whether the professional is a notary (0/1; 0 a lawyer or law firm).
* conduct: whether the professional reports the document to the FIU (`true`).
* norms: Zakon čl. 44 tač. c as a duty to report every such document; Pravilnik čl. 34 st. 1 tač. a–c as
  duties to report the listed documents; and, read from "i to" (the list closes "sve isprave"), Pravilnik
  čl. 34 st. 1 as a **permission** not to report a document outside the list (citation "(i to)"). That is
  the reading the finding rests on; read as an open list the Pravilnik only repeats the law.
* left outside the grid: Pravilnik čl. 34 st. 2 binds notaries only, on "sumnja" (an open term, which the
  grid answers `unsupported`). It is a duty to report, never a permission not to; the certificate below is
  at a lawyer, whom st. 2 does not bind, so it needs no determination. For notaries the grid entries are
  collisions of the two norms too, but whether st. 2 covers a given notarial deed is not searched.
* exceptions read article by article: none in either act limits the two norms. Zakon čl. 45 exempts
  lawyers representing clients from čl. 42 (suspicious transactions), not from čl. 44; Zakon čl. 43 st. 3
  lets the Council of Ministers exempt cash and non-cash transactions (čl. 43), and Pravilnik čl. 33 does
  so, not documents of čl. 44; Pravilnik čl. 46 (internal acts aligned within 90 days) defers nothing.
  The Pravilnik's "u smislu člana 44. tačka c)" names the article it implements and is no clause by which
  either norm yields; no `yields` is set.
* priority data: law against bylaw.

Results: the grid finds Zakon čl. 44 tač. c against the Pravilnik's closed list at the five grid points
outside the list (both orders, 10 entries): another transfer (kind 0 and kind 3, each with a gift amount of
0 and of 30.000 KM, which no norm reads for that kind) and a gift of money of 0 KM, each of a non-company's
property. No norm on the grid reads the profession, so the grid has one value for it, 0 (a lawyer). The
first entry is carried by `collide_of_found` to `GenuineConflictAt` (law against bylaw,
`unsettled_of_rank_ne`): `genuine`, a lawyer's document of another transfer; `genuine_smallGift`, a
lawyer's deed of a gift of 20.000 KM from a natural person, inside the cell of the gift entry
(`collide_gift`: every gift of money below 30.000 KM of a non-company's property, by a lawyer or a notary).
Repaired control: the Pravilnik's list closed by a tač. d "and every other such document" (a duty) is
verified clean (`repaired`).
-/

namespace BihLaw.Benchmark.Bih0127

open BihLaw.Threshold
open BihLaw.Search (Stance)

/-- A document a notary, lawyer or law firm draws up or certifies (restrictions in the header). Yes/no
fields are 0 (no) or 1 and more (yes). -/
structure Document where
  /-- 1: a gift of money; 2: a transfer of a membership share in a company; any other value: another
  transfer of the right to manage and dispose of property. -/
  kind : Nat
  /-- The amount of the gift of money, in fening (read only for `kind = 1`). -/
  gift : Nat
  /-- The property transferred is a company's (Pravilnik čl. 34 st. 1 tač. c). -/
  company : Nat
  /-- The professional is a notary (0: a lawyer or law firm). -/
  notary : Nat
  deriving DecidableEq, Repr

def flag : String := "da/ne (0/1)"
def category : String := "vrsta (1 poklon novca, 2 prenos članskog udjela, ostalo drugi prijenos)"
def fening : String := "fening"

def documents : Reading Document where
  measures := [{ name := "vrsta isprave", unit := category },
               { name := "iznos poklona novca", unit := fening },
               { name := "prenosi se imovina privrednog društva (čl. 34 st. 1 tač. c)", unit := flag },
               { name := "notar (0: advokat ili advokatsko društvo)", unit := flag }]
  read s i := match i with
    | 0 => s.kind
    | 1 => s.gift
    | 2 => s.company
    | 3 => s.notary
    | _ => 0
  build x := ⟨x 0, x 1, x 2, x 3⟩
  read_build x i hi := by
    match i, hi with
    | 0, _ => rfl
    | 1, _ => rfl
    | 2, _ => rfl
    | 3, _ => rfl
    | n + 4, hi => simp at hi; omega

def isKind (k : Nat) : Condition := .atom (.cmp 0 .eq k category)
def bigGift : Condition := .atom (.cmp 1 .ge 3000000 fening)
def yes (i : Nat) : Condition := .atom (.cmp i .ge 1 flag)
/-- The documents the Pravilnik lists. -/
def listed : Condition := .or (.and (isKind 1) bigGift) (.or (isKind 2) (yes 2))

def zakon (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službeni glasnik BiH 13/24", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o provođenju Zakona o sprečavanju pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službeni glasnik BiH 8/26", article }

abbrev O := PermOutcomes.exact Bool

/-- A norm of either act on the grid (no exceptions in either act): its conditions `p`, equal to the grid
condition `c`, its stance and the conduct it fixes or allows. -/
def mk (src : Source) (st : Stance) (out : Bool) (p : Document → Prop) (c : Condition)
    (hp : ∀ s, p s ↔ c.Holds (documents.read s)) : MixedThresholdNorm Document Bool Bool O documents where
  norm := { source := src, scope := p, deontic := st.deontic fun _ c => c = out }
  when := c
  stance := st
  out := out
  applies_iff s := by
    show (p s ∧ ∀ x ∈ ([] : List (Exception Document)), ¬ x.holds s) ↔ _
    simp only [List.not_mem_nil, false_implies, implies_true, and_true]
    exact hp s
  deontic_eq := rfl

/-- The Pravilnik's list as a property of the document. -/
def Listed (s : Document) : Prop := (s.kind = 1 ∧ 3000000 ≤ s.gift) ∨ s.kind = 2 ∨ 1 ≤ s.company

theorem listed_iff (s : Document) : Listed s ↔ listed.Holds (documents.read s) := by
  simp only [Listed, listed, isKind, bigGift, yes, Condition.Holds, Atom.Holds, Cmp.Holds, documents]

/-- Zakon čl. 44 tač. c: every such document is reported. -/
def lawC := mk (zakon "čl. 44 tač. c") .duty true (fun _ => True) .always (fun _ => Iff.rfl)
/-- Pravilnik čl. 34 st. 1 tač. a: a gift of money of 30.000 KM or more is reported. -/
def bylawA := mk (pravilnik "čl. 34 st. 1 tač. a") .duty true (fun s => s.kind = 1 ∧ 3000000 ≤ s.gift)
  (.and (isKind 1) bigGift) (fun _ => Iff.rfl)
/-- Pravilnik čl. 34 st. 1 tač. b: a transfer of a membership share is reported. -/
def bylawB := mk (pravilnik "čl. 34 st. 1 tač. b") .duty true (fun s => s.kind = 2) (isKind 2)
  (fun _ => Iff.rfl)
/-- Pravilnik čl. 34 st. 1 tač. c: a transfer of a company's property is reported. -/
def bylawC := mk (pravilnik "čl. 34 st. 1 tač. c") .duty true (fun s => 1 ≤ s.company) (yes 2)
  (fun _ => Iff.rfl)
/-- Pravilnik čl. 34 st. 1, "i to": a document outside the list need not be reported. Allows: not
reporting (`false`). -/
def bylawList := mk (pravilnik "čl. 34 st. 1 (i to)") .permission false (fun s => ¬ Listed s) (.not listed)
  (fun s => not_congr (listed_iff s))

def norms : List (MixedThresholdNorm Document Bool Bool O documents) := [lawC, bylawA, bylawB, bylawC, bylawList]

theorem search : checkOverlaps (mixedSchedule O documents norms) =
    .found [([0, 0, 0, 0], "čl. 44 tač. c", "čl. 34 st. 1 (i to)"),
            ([0, 0, 0, 0], "čl. 34 st. 1 (i to)", "čl. 44 tač. c"),
            ([0, 3000000, 0, 0], "čl. 44 tač. c", "čl. 34 st. 1 (i to)"),
            ([0, 3000000, 0, 0], "čl. 34 st. 1 (i to)", "čl. 44 tač. c"),
            ([1, 0, 0, 0], "čl. 44 tač. c", "čl. 34 st. 1 (i to)"),
            ([1, 0, 0, 0], "čl. 34 st. 1 (i to)", "čl. 44 tač. c"),
            ([3, 0, 0, 0], "čl. 44 tač. c", "čl. 34 st. 1 (i to)"),
            ([3, 0, 0, 0], "čl. 34 st. 1 (i to)", "čl. 44 tač. c"),
            ([3, 3000000, 0, 0], "čl. 44 tač. c", "čl. 34 st. 1 (i to)"),
            ([3, 3000000, 0, 0], "čl. 34 st. 1 (i to)", "čl. 44 tač. c")] := by decide

/-! ### Certificates -/

/-- The first grid point: a lawyer's document of another transfer of a non-company's property. -/
def point : Document := documents.build (Logic.vecFun [0, 0, 0, 0])

/-- **The grid entry is a collision**, carried by the library. -/
theorem collide : Collide lawC.norm bylawList.norm point := by
  obtain ⟨a, ha, b, hb, ea, eb, hc⟩ := MixedThresholdNorm.collide_of_found search (List.Mem.head _)
  simp only [norms, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at ha hb
  rcases ha with rfl | rfl | rfl | rfl | rfl <;> rcases hb with rfl | rfl | rfl | rfl | rfl <;>
    first | exact hc | (exfalso; revert ea eb; decide)

/-- Law against bylaw, neither yielding: never settled (`unsettled_of_rank_ne`). -/
theorem unsettled : ¬ Settled lawC.norm bylawList.norm ∧ ¬ Settled bylawList.norm lawC.norm :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- **Genuine at the grid point.** -/
theorem genuine : GenuineConflictAt lawC.norm bylawList.norm point :=
  BihLaw.Search.Candidate.genuine ⟨point, collide⟩ unsettled.1 unsettled.2

theorem conflict : GenuineConflict lawC.norm bylawList.norm := ⟨point, genuine⟩

/-- The gift cell: every gift of money below 30.000 KM of a non-company's property, by a lawyer or a
notary. -/
theorem collide_gift (s : Document) (hk : s.kind = 1) (hg : s.gift < 3000000) (hc : s.company = 0) :
    Collide lawC.norm bylawList.norm s := by
  refine (MixedThresholdNorm.collide_iff lawC bylawList s).2 ⟨trivial, ?_, rfl⟩
  simp only [bylawList, mk, listed, isKind, bigGift, yes, Condition.Holds, Atom.Holds, Cmp.Holds,
    documents]
  omega

/-- A lawyer's deed of a gift of 20.000 KM from a natural person. -/
def smallGift : Document := ⟨1, 2000000, 0, 0⟩

theorem genuine_smallGift : GenuineConflictAt lawC.norm bylawList.norm smallGift :=
  BihLaw.Search.Candidate.genuine ⟨smallGift, collide_gift smallGift rfl (by decide) rfl⟩ unsettled.1
    unsettled.2

/-! ### Repaired control: the list closed by a tač. d "and every other such document". -/

/-- Pravilnik čl. 34 st. 1 tač. d (repaired): every other document of čl. 44 tač. c is reported. -/
def bylawRest := mk (pravilnik "čl. 34 st. 1 tač. d (repaired)") .duty true (fun s => ¬ Listed s)
  (.not listed) (fun s => not_congr (listed_iff s))

def repairedNorms : List (MixedThresholdNorm Document Bool Bool O documents) :=
  [lawC, bylawA, bylawB, bylawC, bylawRest]

theorem repaired_check : checkOverlaps (mixedSchedule O documents repairedNorms) = .none := by decide

/-- The repaired list: no two of the norms collide in any situation, for any values. -/
theorem repaired : ∀ a ∈ repairedNorms, ∀ b ∈ repairedNorms, ∀ s, ¬ Collide a.norm b.norm s :=
  MixedThresholdNorm.noCollision repaired_check

end BihLaw.Benchmark.Bih0127
