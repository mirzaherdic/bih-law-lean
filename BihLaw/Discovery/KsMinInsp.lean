import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.KsMinInsp

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/ks-min-insp.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Kanton Sarajevo law on the ministries and other administrative bodies čl. 7, 12, 17, 20, 21: which body carries out an inspection.

* act: Zakon o ministarstvima i drugim organima uprave Kantona Sarajevo, Službene novine Kantona Sarajevo 40/22; jurisdiction `canton-sarajevo`, rank `law`;
  version: 40/22 as published; no amendment found.
* situation: One inspection within the competence of Kanton Sarajevo that čl. 7, 12, 17, 20 or 21 names, by its field.
* measures: .
* feature `inspectionField` (`fire` (inspekcijskog nadzora nad sprovođenjem mjera zaštite od požara), `administrative` (poslove upravne inspekcije), `budget` (poslove budžetske inspekcije), `education` (prosvjetna inspekcija), `water` (vodna inspekcija)): oblast inspekcijskog nadzora (čl. 12 st. 1: "inspekcijskog nadzora nad sprovođenjem mjera zaštite od požara").
* the search runs once per feature assignment (5, `assignments`), each a threshold grid.
* no gap search: the act nowhere says that it lists all inspections of the canton: čl. 20 st. 2 lists those within the inspection administration, čl. 7, 12, 17 and 21 name single ones, so a domain would assume what is in question.
* reading: Each inspection is read as given to the one body named, so two bodies exclude each other (Outcomes.exact). That is a reading: the act does not say 'only', and čl. 12 st. 1 and čl. 21 st. 1 both add 'u skladu sa zakonom', which leaves the division to the FBiH law on fire protection (čl. 148, 150, 151).
* reading: 'sprovođenje mjera zaštite od požara' (čl. 12) and 'zaštita od požara' (čl. 21) are put in one field 'fire', the widest overlap the words allow.
* reading: Of the sixteen inspections of čl. 20 st. 2 only the education and the water inspection are in the grid, those a lead named; the other fourteen, and the inspections that only čl. 12 or only čl. 21 names (guard agencies, registers, guardianship, civil protection, firefighting), are named once in the act and were compared by reading.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.KsMinInsp

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o ministarstvima i drugim organima uprave Kantona Sarajevo (Službene novine Kantona Sarajevo 40/22). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o ministarstvima i drugim organima uprave Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 40/22", article }

/-- oblast inspekcijskog nadzora (čl. 12 st. 1: "inspekcijskog nadzora nad sprovođenjem mjera zaštite od požara"). -/
inductive InspectionField where
  /-- inspekcijskog nadzora nad sprovođenjem mjera zaštite od požara (čl. 12 st. 1) -/
  | fire
  /-- poslove upravne inspekcije (čl. 7) -/
  | administrative
  /-- poslove budžetske inspekcije (čl. 17) -/
  | budget
  /-- prosvjetna inspekcija (čl. 20 st. 2 tač. o) -/
  | education
  /-- vodna inspekcija (čl. 20 st. 2 tač. k) -/
  | water
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- oblast inspekcijskog nadzora (čl. 12 st. 1: "inspekcijskog nadzora nad sprovođenjem mjera zaštite od požara") -/
  inspectionField : InspectionField
  deriving DecidableEq, Repr

/-- inspectionField = fire -/
def a0 : Features := ⟨.fire⟩
/-- inspectionField = administrative -/
def a1 : Features := ⟨.administrative⟩
/-- inspectionField = budget -/
def a2 : Features := ⟨.budget⟩
/-- inspectionField = education -/
def a3 : Features := ⟨.education⟩
/-- inspectionField = water -/
def a4 : Features := ⟨.water⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the body whose tasks the inspection is. -/
inductive Outcome where
  /-- Ministarstvo unutrašnjih poslova -/
  | mup
  /-- Kantonalna uprava civilne zaštite -/
  | civilProtection
  /-- Ministarstvo pravde i uprave -/
  | justice
  /-- Ministarstvo finansija -/
  | finance
  /-- Kantonalna uprava za inspekcijske poslove -/
  | inspections
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 12 st. 1, its own conditions: "Ministarstvo unutrašnjih poslova vrši upravne i stručne poslove utvrđene ustavom, zakonom i drugim propisima, koji se odnose na ostvarivanje nadležnosti Kantona u oblasti unutrašnjih poslova i poslove inspekcijskog nadzora nad radom agencija za zaštitu ljudi i imovine i unutrašnjih zaštitarskih službi, poslove inspekcijskog nadzora nad sprovođenjem mjera zaštite od požara i poslove inspekcijskog nadzora nad radom općinskih organa uprave nadležnih za vođenje matičnih knjiga i organa starateljstva i civilnim registrom, u skladu sa zakonom i odgovarajućim provedbenim propisima." -/
def c12_1 : FRule Features Outcome :=
  ⟨"čl. 12 st. 1", [⟨fun f => decide (f.inspectionField = .fire), .always⟩], Outcome.mup⟩
def g12_1 : FRule Features Outcome := c12_1
/-- čl. 21 st. 1, its own conditions: "Kantonalna uprava civilne zaštite vrši upravne i stručne poslove utvrđene zakonom i drugim propisima, koje se odnose na ostvarivanje nadležnosti Kantona u oblasti zaštite i spašavanja, zaštite od požara i vatrogastvo i poslove inspekcije civilne zaštite, inspekcije za zaštitu od požara i inspekcije za vatrogastvo, u skladu sa zakonom." -/
def c21_1 : FRule Features Outcome :=
  ⟨"čl. 21 st. 1", [⟨fun f => decide (f.inspectionField = .fire), .always⟩], Outcome.civilProtection⟩
def g21_1 : FRule Features Outcome := c21_1
/-- čl. 7, its own conditions: "Ministarstvo pravde i uprave vrši upravne i stručne poslove utvrđene ustavom, zakonom i drugim propisima, koji se odnose na ostvarivanje nadležnosti Kantona u oblasti pravosuđa, pravobranilaštva, uprave i lokalne samouprave, poslove upravne inspekcije, poslove davanja mišljenja o usklađenosti zakona i drugih propisa koje donosi Skupština Kantona, Vlada Kantona i rukovodioci kantonalnih organa uprave, sa Evropskom konvencijom o zaštiti ljudskih prava i osnovnih sloboda i drugim instrumentima za zaštitu ljudskih prava, koji imaju pravnu snagu ustavnih odredaba, kao i druge upravne poslove koji ne spadaju u djelokrug drugog organa uprave Kantona." -/
def c7 : FRule Features Outcome :=
  ⟨"čl. 7", [⟨fun f => decide (f.inspectionField = .administrative), .always⟩], Outcome.justice⟩
def g7 : FRule Features Outcome := c7
/-- čl. 17, its own conditions: "Ministarstvo finansija vrši upravne i stručne poslove utvrđene ustavom, zakonom i drugim propisima, koji se odnose na ostvarivanje nadležnosti Kantona u oblasti finansija i poslove budžetske inspekcije." -/
def c17 : FRule Features Outcome :=
  ⟨"čl. 17", [⟨fun f => decide (f.inspectionField = .budget), .always⟩], Outcome.finance⟩
def g17 : FRule Features Outcome := c17
/-- čl. 20 st. 2 tač. o, its own conditions: "prosvjetna inspekcija" -/
def c20_2_o : FRule Features Outcome :=
  ⟨"čl. 20 st. 2 tač. o", [⟨fun f => decide (f.inspectionField = .education), .always⟩], Outcome.inspections⟩
def g20_2_o : FRule Features Outcome := c20_2_o
/-- čl. 20 st. 2 tač. k, its own conditions: "vodna inspekcija" -/
def c20_2_k : FRule Features Outcome :=
  ⟨"čl. 20 st. 2 tač. k", [⟨fun f => decide (f.inspectionField = .water), .always⟩], Outcome.inspections⟩
def g20_2_k : FRule Features Outcome := c20_2_k

def rules : List (FRule Features Outcome) :=
  [g12_1, g21_1, g7, g17, g20_2_o, g20_2_k]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([], "čl. 12 st. 1", "čl. 21 st. 1"),
      ([], "čl. 21 st. 1", "čl. 12 st. 1")] := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

theorem text_reach_c12_1 : Text.g12_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g12_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c21_1 : Text.g21_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g21_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c7 : Text.g7.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g7.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c17 : Text.g17.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c20_2_o : Text.g20_2_o.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g20_2_o.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c20_2_k : Text.g20_2_k.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g20_2_k.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One inspection within the competence of Kanton Sarajevo that čl. 7, 12, 17, 20 or 21 names, by its field. -/
structure CantonalInspection where
  /-- oblast inspekcijskog nadzora -/
  inspectionField : InspectionField
  deriving DecidableEq, Repr

/-- The measures of a `CantonalInspection`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading CantonalInspection where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.fire⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `CantonalInspection`. -/
def feat (s : CantonalInspection) : Features := ⟨s.inspectionField⟩

/-- čl. 12 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c12_1 : Norm CantonalInspection Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 12 st. 1") Text.c12_1 []

/-- čl. 21 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c21_1 : Norm CantonalInspection Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 21 st. 1") Text.c21_1 []

theorem collide_c12_1_c21_1 : Collide n_c12_1 n_c21_1 ⟨.fire⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

end BihLaw.Discovery.KsMinInsp
