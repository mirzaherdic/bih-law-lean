import BihLaw.Threshold

/-!
# BihLaw.Benchmark.Bih0074

MH-378 (Lexifina 8c), re-encoding 1 of 3: a certified permission conflict encoded afresh from the
corpus text into the threshold grid's permission adapter (`BihLaw.Threshold.PermissionNorm`,
`MixedThresholdNorm`), written before the existing modules of BIH-0074 were opened.

Acts read (`corpus/state/zakon-o-javnim-nabavkama`, `corpus/state/pravilnik-o-formi-garancije-za-ozbiljnost-ponude-i-izvrsenje-ugovora`):
Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24; 59/22 and 50/24 applied in the
corpus, neither changes čl. 15 st. 2 or čl. 61) and the Agency's Pravilnik o formi garancije za
ozbiljnost ponude i izvršenje ugovora (Službeni glasnik BiH 90/14).

ZJN čl. 61 st. 2: "Ugovorni organ može zahtijevati da se ponuda garantira odgovarajućom garancijom
za ozbiljnost ponude. Garancija za ozbiljnost ponude ne može se zahtijevati ako je vrijednost
nabavke manja od 100.000,00 KM."

ZJN čl. 15 st. 2 tač. d: "Ako je javna nabavka robe, usluga ili radova podijeljena u nekoliko lotova,
procijenjena vrijednost predstavlja zbir svih takvih lotova i ona se koristi za određivanje
vrijednosnog razreda te nabavke;"

Pravilnik čl. 2 st. 2: "U slučaju da je predmet nabavke podijeljen u lotove, garancija za ozbiljnost
ponude se dostavlja za svaki lot pojedinačno, ukoliko se zahtijeva, samo ako je vrijednost lota
jednaka ili veća od 100.000,00 KM."

Kept explicit:
* scope: a tender for one lot of a procurement the contracting authority divided into lots (ZJN
  čl. 16 st. 1); that is the situation type, the same for every norm, so it changes no specialis
  relation (and specialis does not reach across ranks anyway). Two measures in fening: the
  procurement's value, which for a procurement in lots is the sum of the lots (čl. 15 st. 2 tač. d),
  and the value of the lot.
* reading of "vrijednost nabavke" in čl. 61 st. 2: the procurement's estimated value of čl. 15,
  for lots the sum (tač. d: the sum "se koristi za određivanje vrijednosnog razreda te nabavke").
  Where the law means one lot it says so (čl. 108 st. 3 "procijenjenoj vrijednosti lota").
* conduct: whether the authority requires a tender guarantee for the lot (`true`).
* čl. 61 st. 2 has two sentences, read as two norms: a **permission** (sentence 1, its own condition
  being that sentence 2 does not apply: value not "manja od" 100.000,00 KM) and a **prohibition**
  (sentence 2). Both are in one paragraph, so the floor is the permission's own condition, not an
  `Exception`.
* the Pravilnik's sentence is read as two norms too: a prohibition ("samo ako": not for a lot below
  100.000,00 KM) and, read with "ukoliko se zahtijeva", a permission for a lot of 100.000,00 KM or
  more (a reading: the sentence presupposes the guarantee may be required there; citation
  "čl. 2 st. 2 (ukoliko se zahtijeva)").
* exceptions read article by article: no article of the law or the Pravilnik carves a case out of
  čl. 61 st. 2 or čl. 2 st. 2 (searched for "garanc" and "lot": čl. 58 st. 1 tač. b, čl. 60, čl. 68
  st. 4, čl. 72 st. 4 and Pravilnik čl. 3–8 govern the form, validity and return of a guarantee,
  not whether it may be required). Pravilnik čl. 1 st. 2 ("u slučajevima i pod uslovima predviđenim
  u članu 61. Zakona") is about using the forms; it is not read as a clause by which čl. 2 st. 2
  yields to the law, so no `yields` is set.
* a **constraint between measures** the grid cannot take: a lot is worth no more than the whole
  procurement (`lot ≤ total`, from čl. 15 st. 2 tač. d). Grid entries that break it are not
  situations of the law; each is checked by hand below.

Results: the grid finds the law's permission against the Pravilnik's prohibition at 100.000,00 KM
for the procurement and 0 KM for the lot (the representative of "lot below 100.000,00 KM"), and the
Pravilnik's permission against the law's prohibition at 0 KM / 100.000,00 KM, a point that breaks
`lot ≤ total` (`infeasible`) and so is no situation at all. The first entry is carried by
`collide_of_found` to `GenuineConflictAt` (`genuine`: law against bylaw, `unsettled_of_rank_ne`);
the collision holds for every lot below 100.000,00 KM of a procurement of 100.000,00 KM or more
(`collide_everywhere`, e.g. two lots of 60.000 KM). Repaired control: the Pravilnik's threshold on the
procurement's value instead of the lot's is verified clean for every value (`repaired`).
-/

namespace BihLaw.Benchmark.Bih0074

open BihLaw.Threshold
open BihLaw.Search (Stance)

/-- A tender for one lot of a procurement divided into lots. -/
structure LotTender where
  /-- The procurement's estimated value, the sum of all lots (ZJN čl. 15 st. 2 tač. d), in fening. -/
  total : Nat
  /-- The estimated value of the lot, in fening. -/
  lot : Nat
  deriving DecidableEq, Repr

def total : Measure := { name := "procijenjena vrijednost nabavke (zbir lotova)", unit := "fening" }
def lotValue : Measure := { name := "vrijednost lota", unit := "fening" }

def tenders : Reading LotTender where
  measures := [total, lotValue]
  read s i := match i with
    | 0 => s.total
    | 1 => s.lot
    | _ => 0
  build x := ⟨x 0, x 1⟩
  read_build x i hi := by
    match i, hi with
    | 0, _ => rfl
    | 1, _ => rfl
    | n + 2, hi => simp at hi; omega

/-- 100.000,00 KM in fening. -/
def threshold : Nat := 10000000

def totalLt (k : Nat) : Condition := .atom (.cmp 0 .lt k "fening")
def lotLt (k : Nat) : Condition := .atom (.cmp 1 .lt k "fening")
def lotGe (k : Nat) : Condition := .atom (.cmp 1 .ge k "fening")

def zjn (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o formi garancije za ozbiljnost ponude i izvršenje ugovora",
    gazette := "Službeni glasnik BiH 90/14", article }

abbrev O := PermOutcomes.exact Bool

/-- ZJN čl. 61 st. 2 sentence 1 (quoted in the header), whose own condition is that sentence 2 does
not apply: the authority may require a tender guarantee unless the procurement is worth less than
100.000,00 KM. Allows: requiring it (`true`). -/
def lawPermission : PermissionNorm LotTender Bool Bool O tenders where
  norm := { source := zjn "čl. 61 st. 2",
            scope := fun s => ¬ s.total < threshold,
            deontic := .permission fun _ c => c = true }
  when := .not (totalLt threshold)
  out := true
  applies_iff _ := ⟨fun h => h.1, fun h => ⟨h, fun _ he => nomatch he⟩⟩
  deontic_eq := rfl

/-- ZJN čl. 61 st. 2 sentence 2: no tender guarantee if the procurement is worth less than
100.000,00 KM. Compliant: not requiring it (`false`). -/
def lawProhibition : ThresholdNorm LotTender Bool Bool O.toOutcomes tenders where
  norm := { source := zjn "čl. 61 st. 2 (rečenica 2)", scope := fun s => s.total < threshold,
            deontic := .duty fun _ c => c = false }
  when := totalLt threshold
  out := false
  applies_iff _ := ⟨fun h => h.1, fun h => ⟨h, fun _ he => nomatch he⟩⟩
  deontic_eq := rfl

/-- Pravilnik čl. 2 st. 2: a tender guarantee for a lot "samo ako" the lot is worth 100.000,00 KM or
more, so none for a smaller lot. Compliant: not requiring it (`false`). -/
def bylawProhibition : ThresholdNorm LotTender Bool Bool O.toOutcomes tenders where
  norm := { source := pravilnik "čl. 2 st. 2", scope := fun s => s.lot < threshold,
            deontic := .duty fun _ c => c = false }
  when := lotLt threshold
  out := false
  applies_iff _ := ⟨fun h => h.1, fun h => ⟨h, fun _ he => nomatch he⟩⟩
  deontic_eq := rfl

/-- Pravilnik čl. 2 st. 2 read with "ukoliko se zahtijeva": for a lot of 100.000,00 KM or more the
guarantee may be required. Allows: requiring it (`true`). -/
def bylawPermission : PermissionNorm LotTender Bool Bool O tenders where
  norm := { source := pravilnik "čl. 2 st. 2 (ukoliko se zahtijeva)",
            scope := fun s => threshold ≤ s.lot,
            deontic := .permission fun _ c => c = true }
  when := lotGe threshold
  out := true
  applies_iff _ := ⟨fun h => h.1, fun h => ⟨h, fun _ he => nomatch he⟩⟩
  deontic_eq := rfl

def norms : List (MixedThresholdNorm LotTender Bool Bool O tenders) :=
  [lawPermission.toMixed, lawProhibition.toMixed, bylawProhibition.toMixed, bylawPermission.toMixed]

theorem search : checkOverlaps (mixedSchedule O tenders norms) =
    .found [([0, 10000000], "čl. 61 st. 2 (rečenica 2)", "čl. 2 st. 2 (ukoliko se zahtijeva)"),
            ([0, 10000000], "čl. 2 st. 2 (ukoliko se zahtijeva)", "čl. 61 st. 2 (rečenica 2)"),
            ([10000000, 0], "čl. 61 st. 2", "čl. 2 st. 2"),
            ([10000000, 0], "čl. 2 st. 2", "čl. 61 st. 2")] := by
  decide

/-- The third entry's grid point as a situation: a procurement of 100.000,00 KM, a lot of 0 KM (the grid's
representative of every lot below 100.000,00 KM). It respects `lot ≤ total`. -/
def point : LotTender := tenders.build (Logic.vecFun [10000000, 0])

theorem point_feasible : point.lot ≤ point.total := by decide

/-- The first two entries' grid point (procurement 0 KM, lot 100.000,00 KM) breaks `lot ≤ total`: a lot worth more
than the procurement it belongs to is no situation, so that entry is not a candidate. -/
theorem infeasible : ¬ (tenders.build (Logic.vecFun [0, 10000000])).lot ≤
    (tenders.build (Logic.vecFun [0, 10000000])).total := by decide

/-- **The grid entry is a collision**, carried by the library: only the law's permission and the
Pravilnik's prohibition carry those citations. -/
theorem collide : Collide lawPermission.norm bylawProhibition.norm point := by
  obtain ⟨a, ha, b, hb, ea, eb, hc⟩ := MixedThresholdNorm.collide_of_found search
    (List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _)))
  simp only [norms, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at ha hb
  rcases ha with rfl | rfl | rfl | rfl <;> rcases hb with rfl | rfl | rfl | rfl <;>
    first | exact hc | (exfalso; revert ea eb; decide)

/-- Law against bylaw, neither yielding: never settled (`unsettled_of_rank_ne`). -/
theorem unsettled : ¬ Settled lawPermission.norm bylawProhibition.norm ∧
    ¬ Settled bylawProhibition.norm lawPermission.norm :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- **Genuine at the grid point.** -/
theorem genuine : GenuineConflictAt lawPermission.norm bylawProhibition.norm point :=
  BihLaw.Search.Candidate.genuine ⟨point, collide⟩ unsettled.1 unsettled.2

theorem conflict : GenuineConflict lawPermission.norm bylawProhibition.norm := ⟨point, genuine⟩

/-- The collision is not an artefact of the 0 KM lot: it holds for every lot below 100.000,00 KM of a
procurement of 100.000,00 KM or more, e.g. two lots of 60.000 KM. -/
theorem collide_everywhere (s : LotTender) (ht : threshold ≤ s.total) (hl : s.lot < threshold) :
    Collide lawPermission.norm bylawProhibition.norm s :=
  (MixedThresholdNorm.collide_iff lawPermission.toMixed bylawProhibition.toMixed s).2
    ⟨fun h => absurd ht (Nat.not_le.2 h), hl, rfl⟩

theorem genuine_twoLots : GenuineConflictAt lawPermission.norm bylawProhibition.norm ⟨12000000, 6000000⟩ :=
  ⟨collide_everywhere _ (by decide) (by decide), unsettled.1, unsettled.2⟩

/-- Repaired control: the Pravilnik's threshold on the procurement's value (as čl. 61 st. 2 and
čl. 15 st. 2 tač. d read), in both its norms. -/
def bylawProhibitionRepaired : ThresholdNorm LotTender Bool Bool O.toOutcomes tenders where
  norm := { source := pravilnik "čl. 2 st. 2 (repaired)", scope := fun s => s.total < threshold,
            deontic := .duty fun _ c => c = false }
  when := totalLt threshold
  out := false
  applies_iff _ := ⟨fun h => h.1, fun h => ⟨h, fun _ he => nomatch he⟩⟩
  deontic_eq := rfl

def bylawPermissionRepaired : PermissionNorm LotTender Bool Bool O tenders where
  norm := { source := pravilnik "čl. 2 st. 2 (ukoliko se zahtijeva, repaired)",
            scope := fun s => ¬ s.total < threshold,
            deontic := .permission fun _ c => c = true }
  when := .not (totalLt threshold)
  out := true
  applies_iff _ := ⟨fun h => h.1, fun h => ⟨h, fun _ he => nomatch he⟩⟩
  deontic_eq := rfl

def repairedNorms : List (MixedThresholdNorm LotTender Bool Bool O tenders) :=
  [lawPermission.toMixed, lawProhibition.toMixed, bylawProhibitionRepaired.toMixed,
    bylawPermissionRepaired.toMixed]

theorem repaired_check : checkOverlaps (mixedSchedule O tenders repairedNorms) = .none := by decide

/-- The repaired schedule: no two of the norms collide in any situation, for any values. -/
theorem repaired : ∀ a ∈ repairedNorms, ∀ b ∈ repairedNorms, ∀ s, ¬ Collide a.norm b.norm s :=
  MixedThresholdNorm.noCollision repaired_check

end BihLaw.Benchmark.Bih0074
