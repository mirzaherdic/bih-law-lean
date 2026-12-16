import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.Zjn87

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zjn-87.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

ZJN čl. 87 st. 2–3: procedure for low-value purchases of goods, services or works.

* act: Zakon o javnim nabavkama, Službeni glasnik BiH 39/14, 59/22, 50/24; jurisdiction `state`, rank `law`;
  version: the corpus rebuild of 39/14 with 59/22 and 50/24 applied (not an official consolidated text; 50/24 rewrote čl. 108 st. 1).
* situation: A purchase, by its subject (goods or services, or works), its estimated value and the annual estimated value of purchases of the same kind.
* measures: procijenjena vrijednost nabavke (KM; čl. 87 st. 3: "čija je procijenjena vrijednost jednaka ili manja od iznosa od 6.000,00 KM"); ukupna procijenjena vrijednost istovrsnih nabavki na godišnjem nivou (KM; čl. 87 st. 3: "ni ukupna procijenjena vrijednost istovrsnih nabavki na godišnjem nivou nije veća od 10.000,00 KM").
* feature `subject` (`robaIliUsluge` (robe ili usluge), `radovi` (radova)): predmet nabavke (čl. 2 st. 1 tač. a: "ima za cilj nabavku robe, usluga ili izvođenja radova").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: čl. 87 names no domain of values it must cover (values from 50.000,00 KM go to čl. 14), so no gap search is run.
* reading: Measures in whole KM, as written; 'manja od' strict, 'jednaka ili manja od' inclusive, 'nije jednaka ili veća od' strict, 'nije veća od' inclusive.
* reading: That the annual value includes the purchase (annual ≥ value) is a constraint between two measures, which the grid does not take: the search ranges over pairs that break it too. Every grid point used as a witness is checked against it by run.py (`constraints`).
* reading: Goods and services are one value of the feature 'subject': st. 2 and st. 3 never tell them apart ('robe ili usluge', 'robe, usluga ili radova'); čl. 2 st. 1 tač. a defines the three kinds of contract. St. 3 names all three subjects, so it tests no feature.
* constraint the grid does not take (checked on every witness by `run.py`): annual ge value: the annual estimated value of purchases of the same kind includes the purchase itself (read from 'ni ukupna procijenjena vrijednost istovrsnih nabavki na godišnjem nivou'); a constraint between two measures, which the grid does not take, so every point the search uses is checked against it here.
* not modelled (unsupported): čl. 87 st. 4, "Ugovorni organ može za vrijednosti nabavke iz st. (2) i (3) ovog člana provesti jedan od postupaka iz čl. 25.-35. ovog zakona.": a permission across both paragraphs; this schedule keeps the single-procedure outcome of MH-355/MH-374, and st. 4 is modelled with set-valued outcomes in zjn-14 (MH-383), as a permission and as widening st. 2 and st. 3.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.Zjn87

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

/-- predmet nabavke (čl. 2 st. 1 tač. a: "ima za cilj nabavku robe, usluga ili izvođenja radova"). -/
inductive Subject where
  /-- robe ili usluge (čl. 87 st. 2) -/
  | robaIliUsluge
  /-- radova (čl. 87 st. 2) -/
  | radovi
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- predmet nabavke (čl. 2 st. 1 tač. a: "ima za cilj nabavku robe, usluga ili izvođenja radova") -/
  subject : Subject
  deriving DecidableEq, Repr

/-- subject = robaIliUsluge -/
def a0 : Features := ⟨.robaIliUsluge⟩
/-- subject = radovi -/
def a1 : Features := ⟨.radovi⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the procedure the paragraph makes the contracting authority use. -/
inductive Outcome where
  /-- konkurentskog zahtjeva za dostavu ponuda -/
  | konkurentskiZahtjev
  /-- direktnog sporazuma -/
  | direktniSporazum
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "procijenjena vrijednost nabavke", unit := "KM" }, { name := "ukupna procijenjena vrijednost istovrsnih nabavki na godišnjem nivou", unit := "KM" }]

/-- čl. 87 st. 2, its own conditions: "Ugovorni organ provodi postupak konkurentskog zahtjeva za dostavu ponuda u slučaju da je procijenjena vrijednost nabavke robe ili usluge manja od iznosa od 50.000,00 KM, odnosno kada je za nabavku radova procijenjena vrijednost manja od iznosa od 80.000,00 KM, pri čemu ni ukupna procijenjena vrijednost istovrsnih nabavki na godišnjem nivou nije jednaka ili veća od 50.000,00 KM za robu ili usluge" | "Ugovorni organ provodi postupak konkurentskog zahtjeva za dostavu ponuda u slučaju da je procijenjena vrijednost nabavke robe ili usluge manja od iznosa od 50.000,00 KM, odnosno kada je za nabavku radova procijenjena vrijednost manja od iznosa od 80.000,00 KM, pri čemu ni ukupna procijenjena vrijednost istovrsnih nabavki na godišnjem nivou nije jednaka ili veća od 50.000,00 KM za robu ili usluge, odnosno 80.000,00 KM za radove." -/
def c87_2 : FRule Features Outcome :=
  ⟨"čl. 87 st. 2", [⟨fun f => decide (f.subject = .robaIliUsluge), (.and (.atom (.cmp 0 .lt 50000 "KM")) (.atom (.cmp 1 .lt 50000 "KM")))⟩, ⟨fun f => decide (f.subject = .radovi), (.and (.atom (.cmp 0 .lt 80000 "KM")) (.atom (.cmp 1 .lt 80000 "KM")))⟩], Outcome.konkurentskiZahtjev⟩
def g87_2 : FRule Features Outcome := c87_2
/-- čl. 87 st. 3, its own conditions: "Ugovorni organ provodi postupak direktnog sporazuma za nabavku robe, usluga ili radova čija je procijenjena vrijednost jednaka ili manja od iznosa od 6.000,00 KM, pri čemu ni ukupna procijenjena vrijednost istovrsnih nabavki na godišnjem nivou nije veća od 10.000,00 KM." -/
def c87_3 : FRule Features Outcome :=
  ⟨"čl. 87 st. 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .le 6000 "KM")) (.atom (.cmp 1 .le 10000 "KM")))⟩], Outcome.direktniSporazum⟩
def g87_3 : FRule Features Outcome := c87_3

def rules : List (FRule Features Outcome) :=
  [g87_2, g87_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([0, 0], "čl. 87 st. 2", "čl. 87 st. 3"),
      ([0, 0], "čl. 87 st. 3", "čl. 87 st. 2")] := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([0, 0], "čl. 87 st. 2", "čl. 87 st. 3"),
      ([0, 0], "čl. 87 st. 3", "čl. 87 st. 2")] := by decide

theorem text_reach_c87_2 : Text.g87_2.Holds a0 (Logic.vecFun [0, 0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g87_2.cond a0) = .found [[0, 0]] by decide)
    (List.Mem.head _)

theorem text_reach_c87_3 : Text.g87_3.Holds a0 (Logic.vecFun [0, 0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g87_3.cond a0) = .found [[0, 0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A purchase, by its subject (goods or services, or works), its estimated value and the annual estimated value of purchases of the same kind. -/
structure Purchase where
  /-- predmet nabavke -/
  subject : Subject
  /-- procijenjena vrijednost nabavke, in KM -/
  value : Nat
  /-- ukupna procijenjena vrijednost istovrsnih nabavki na godišnjem nivou, in KM -/
  annual : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Purchase`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Purchase where
  measures := Text.measures
  read s i := if i = 0 then s.value else s.annual
  build x := ⟨.robaIliUsluge, x 0, x 1⟩
  read_build x i hi := by
    have : i = 0 ∨ i = 1 := by simp [Text.measures] at hi; omega
    rcases this with rfl | rfl <;> rfl

/-- The features of a `Purchase`. -/
def feat (s : Purchase) : Features := ⟨s.subject⟩

/-- čl. 87 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c87_2 : Norm Purchase Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 87 st. 2") Text.c87_2 []

/-- čl. 87 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c87_3 : Norm Purchase Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 87 st. 3") Text.c87_3 []

theorem collide_c87_2_c87_3 : Collide n_c87_2 n_c87_3 ⟨.robaIliUsluge, 0, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 87 st. 3 is strictly narrower than čl. 87 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c87_2_c87_3 : Settled n_c87_3 n_c87_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.robaIliUsluge, 0, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c87_2_c87_3 : ¬ GenuineConflict n_c87_2 n_c87_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c87_2_c87_3)

end BihLaw.Discovery.Zjn87
