import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihPripadnostOstalo

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-pripadnost-ostalo.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o pripadnosti javnih prihoda čl. 4, 10 and 13 st. 1 tač. d-h: which level fines, natural resources, property revenue, donations and other revenue belong to.

* act: Zakon o pripadnosti javnih prihoda u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 22/06, 43/08, 22/09, 35/14, 94/15, 17/22; jurisdiction `fbih`, rank `law`;
  version: 22/06 with 22/09, 35/14, 94/15 and 17/22 applied (corpus/; 43/08 not applied, meta.json notes).
* situation: One public revenue of the kinds čl. 4, 10 and 13 list as tač. d-h, with the level of government whose regulation establishes it or who owns the resource or property.
* measures: .
* feature `vrsta` (`kazne` (novčane i druge kazne), `dobra` (prihodi od prirodnih dobara), `imovina` (prihodi od korištenja ili prodaje), `donacije` (donacije), `drugi` (drugi prihodi)): kind of revenue as čl. 4 tač. d-h list them (čl. 4: "Federaciji pripadaju prihodi, kako slijedi:").
* feature `nivo` (`fed` (Federacije), `kant` (kantona), `jls` (jedinica lokalne samouprave)): level of government whose regulation establishes the revenue, or who owns the resource or property (čl. 3 st. 1: "raspodjeljuju se između Federacije, kantona i jedinica lokalne samouprave").
* the search runs once per feature assignment (15, `assignments`), each a threshold grid.
* gap domain: every revenue of these kinds established in the Federation (čl. 1), with one of the three levels among which čl. 3 st. 1 distributes public revenues (čl. 1: "Ovim Zakonom uređuje se pripadnost javnih prihoda koji su ustanovljeni zakonima na teritoriji Federacije Bosne i Hercegovine").
* reading: The level is the one the item names: whose regulation ('u skladu sa federalnim/kantonalnim propisima/propisima jedinica lokalne samouprave', 'propisima Federacije …'), or whose ownership ('u vlasništvu …', 'federalne/kantonalne imovine'). Items g (donations) name no level and are taken as written, for every level.
* reading: Revenues established by regulations of Bosnia and Herzegovina (čl. 2 st. 1) are left out of the situation type: čl. 3 st. 1 distributes public revenues among the Federation, the cantons and the local units only, and the state-level share comes through the single account (čl. 4 tač. a, čl. 6), outside this schedule.
* reading: Contributions are outside the law (čl. 3 st. 3) and so outside the schedule.
* reading: Charges and fees (tač. c, and čl. 13 st. 1 tač. b) are searched in fbih-pripadnost-naknade.
* not modelled (unsupported): čl. 10 tač. b, "b) najviše 65,54% od poreza na dohodak uplaćenog u svakom kantonu": a share of one measure (the income tax paid in a canton), with čl. 13 st. 1 tač. a's floor for the local units: shares of one whole, not a level a kind belongs to; read under semantic and gap (BIH-0616).
* not modelled (unsupported): čl. 13 st. 1 tač. a, "a) najmanje 34,46% od poreza na dohodak uplaćenog u svakoj jedinici lokalne samouprave": a share of one measure (see čl. 10 tač. b); read under semantic (BIH-0616).
* not modelled (unsupported): čl. 4 tač. a, "a) udio prihoda sa jedinstvenog računa": a share of the single-account revenue, fixed by čl. 6 st. 1 in percentages: a share, not a kind; read under semantic (MH-695).
* not modelled (unsupported): čl. 13 st. 2, "Kantoni mogu donijeti propise kojima se jedinicama lokalne samouprave povećava udio u raspodjeli prihoda po osnovu poreza na dohodak.": a canton's power over a share; read under semantic.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihPripadnostOstalo

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o pripadnosti javnih prihoda u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 22/06, 43/08, 22/09, 35/14, 94/15, 17/22). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pripadnosti javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 22/06, 43/08, 22/09, 35/14, 94/15, 17/22", article }

/-- kind of revenue as čl. 4 tač. d-h list them (čl. 4: "Federaciji pripadaju prihodi, kako slijedi:"). -/
inductive Kind where
  /-- novčane i druge kazne (čl. 4 tač. d) -/
  | kazne
  /-- prihodi od prirodnih dobara (čl. 4 tač. e) -/
  | dobra
  /-- prihodi od korištenja ili prodaje (čl. 4 tač. f) -/
  | imovina
  /-- donacije (čl. 4 tač. g) -/
  | donacije
  /-- drugi prihodi (čl. 4 tač. h) -/
  | drugi
  deriving DecidableEq, Repr

/-- level of government whose regulation establishes the revenue, or who owns the resource or property (čl. 3 st. 1: "raspodjeljuju se između Federacije, kantona i jedinica lokalne samouprave"). -/
inductive Level where
  /-- Federacije (čl. 3 st. 1) -/
  | fed
  /-- kantona (čl. 3 st. 1) -/
  | kant
  /-- jedinica lokalne samouprave (čl. 3 st. 1) -/
  | jls
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- kind of revenue as čl. 4 tač. d-h list them (čl. 4: "Federaciji pripadaju prihodi, kako slijedi:") -/
  vrsta : Kind
  /-- level of government whose regulation establishes the revenue, or who owns the resource or property (čl. 3 st. 1: "raspodjeljuju se između Federacije, kantona i jedinica lokalne samouprave") -/
  nivo : Level
  deriving DecidableEq, Repr

/-- vrsta = kazne, nivo = fed -/
def a0 : Features := ⟨.kazne, .fed⟩
/-- vrsta = kazne, nivo = kant -/
def a1 : Features := ⟨.kazne, .kant⟩
/-- vrsta = kazne, nivo = jls -/
def a2 : Features := ⟨.kazne, .jls⟩
/-- vrsta = dobra, nivo = fed -/
def a3 : Features := ⟨.dobra, .fed⟩
/-- vrsta = dobra, nivo = kant -/
def a4 : Features := ⟨.dobra, .kant⟩
/-- vrsta = dobra, nivo = jls -/
def a5 : Features := ⟨.dobra, .jls⟩
/-- vrsta = imovina, nivo = fed -/
def a6 : Features := ⟨.imovina, .fed⟩
/-- vrsta = imovina, nivo = kant -/
def a7 : Features := ⟨.imovina, .kant⟩
/-- vrsta = imovina, nivo = jls -/
def a8 : Features := ⟨.imovina, .jls⟩
/-- vrsta = donacije, nivo = fed -/
def a9 : Features := ⟨.donacije, .fed⟩
/-- vrsta = donacije, nivo = kant -/
def a10 : Features := ⟨.donacije, .kant⟩
/-- vrsta = donacije, nivo = jls -/
def a11 : Features := ⟨.donacije, .jls⟩
/-- vrsta = drugi, nivo = fed -/
def a12 : Features := ⟨.drugi, .fed⟩
/-- vrsta = drugi, nivo = kant -/
def a13 : Features := ⟨.drugi, .kant⟩
/-- vrsta = drugi, nivo = jls -/
def a14 : Features := ⟨.drugi, .jls⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the level the revenue belongs to (the list's lead-in). -/
inductive Outcome where
  /-- Federaciji -/
  | fed
  /-- Kantonima -/
  | kant
  /-- jedinicama lokalne samouprave -/
  | jls
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 4 tač. d, its own conditions: "d) novčane i druge kazne u skladu sa federalnim propisima;" -/
def c4_d : FRule Features Outcome :=
  ⟨"čl. 4 tač. d", [⟨fun f => decide (f.vrsta = .kazne) && decide (f.nivo = .fed), .always⟩], Outcome.fed⟩
def g4_d : FRule Features Outcome := c4_d
/-- čl. 4 tač. e, its own conditions: "e) prihodi od prirodnih dobara u vlasništvu Federacije;" -/
def c4_e : FRule Features Outcome :=
  ⟨"čl. 4 tač. e", [⟨fun f => decide (f.vrsta = .dobra) && decide (f.nivo = .fed), .always⟩], Outcome.fed⟩
def g4_e : FRule Features Outcome := c4_e
/-- čl. 4 tač. f, its own conditions: "f) prihodi od korištenja ili prodaje federalne imovine;" -/
def c4_f : FRule Features Outcome :=
  ⟨"čl. 4 tač. f", [⟨fun f => decide (f.vrsta = .imovina) && decide (f.nivo = .fed), .always⟩], Outcome.fed⟩
def g4_f : FRule Features Outcome := c4_f
/-- čl. 4 tač. g, its own conditions: "g) donacije; i" -/
def c4_g : FRule Features Outcome :=
  ⟨"čl. 4 tač. g", [⟨fun f => decide (f.vrsta = .donacije), .always⟩], Outcome.fed⟩
def g4_g : FRule Features Outcome := c4_g
/-- čl. 4 tač. h, its own conditions: "h) drugi prihodi predviđeni zakonom i drugim propisima Federacije." -/
def c4_h : FRule Features Outcome :=
  ⟨"čl. 4 tač. h", [⟨fun f => decide (f.vrsta = .drugi) && decide (f.nivo = .fed), .always⟩], Outcome.fed⟩
def g4_h : FRule Features Outcome := c4_h
/-- čl. 10 tač. d, its own conditions: "d) novčane i druge kazne u skladu sa kantonalnim propisima;" -/
def c10_d : FRule Features Outcome :=
  ⟨"čl. 10 tač. d", [⟨fun f => decide (f.vrsta = .kazne) && decide (f.nivo = .kant), .always⟩], Outcome.kant⟩
def g10_d : FRule Features Outcome := c10_d
/-- čl. 10 tač. e, its own conditions: "e) prihodi od prirodnih dobara u vlasništvu kantona;" -/
def c10_e : FRule Features Outcome :=
  ⟨"čl. 10 tač. e", [⟨fun f => decide (f.vrsta = .dobra) && decide (f.nivo = .kant), .always⟩], Outcome.kant⟩
def g10_e : FRule Features Outcome := c10_e
/-- čl. 10 tač. f, its own conditions: "f) prihodi od korištenja ili prodaje kantonalne imovine;" -/
def c10_f : FRule Features Outcome :=
  ⟨"čl. 10 tač. f", [⟨fun f => decide (f.vrsta = .imovina) && decide (f.nivo = .kant), .always⟩], Outcome.kant⟩
def g10_f : FRule Features Outcome := c10_f
/-- čl. 10 tač. g, its own conditions: "g) donacije i namjenske dotacije;" -/
def c10_g : FRule Features Outcome :=
  ⟨"čl. 10 tač. g", [⟨fun f => decide (f.vrsta = .donacije), .always⟩], Outcome.kant⟩
def g10_g : FRule Features Outcome := c10_g
/-- čl. 10 tač. h, its own conditions: "h) drugi prihodi predviđeni zakonom i drugim propisima Federacije i kantona." | "h) drugi prihodi predviđeni zakonom i drugim propisima Federacije i kantona." -/
def c10_h : FRule Features Outcome :=
  ⟨"čl. 10 tač. h", [⟨fun f => decide (f.vrsta = .drugi) && decide (f.nivo = .fed), .always⟩, ⟨fun f => decide (f.vrsta = .drugi) && decide (f.nivo = .kant), .always⟩], Outcome.kant⟩
def g10_h : FRule Features Outcome := c10_h
/-- čl. 13 st. 1 tač. d, its own conditions: "d) novčane i druge kazne u skladu sa propisima jedinica lokalne samouprave;" -/
def c13_1_d : FRule Features Outcome :=
  ⟨"čl. 13 st. 1 tač. d", [⟨fun f => decide (f.vrsta = .kazne) && decide (f.nivo = .jls), .always⟩], Outcome.jls⟩
def g13_1_d : FRule Features Outcome := c13_1_d
/-- čl. 13 st. 1 tač. e, its own conditions: "e) prihodi od prirodnih dobara u vlasništvu jedinica lokalne samouprave;" -/
def c13_1_e : FRule Features Outcome :=
  ⟨"čl. 13 st. 1 tač. e", [⟨fun f => decide (f.vrsta = .dobra) && decide (f.nivo = .jls), .always⟩], Outcome.jls⟩
def g13_1_e : FRule Features Outcome := c13_1_e
/-- čl. 13 st. 1 tač. f, its own conditions: "f) prihodi od korištenja ili prodaje imovine jedinica lokalne samouprave;" -/
def c13_1_f : FRule Features Outcome :=
  ⟨"čl. 13 st. 1 tač. f", [⟨fun f => decide (f.vrsta = .imovina) && decide (f.nivo = .jls), .always⟩], Outcome.jls⟩
def g13_1_f : FRule Features Outcome := c13_1_f
/-- čl. 13 st. 1 tač. g, its own conditions: "g) donacije i namjenske dotacije;" -/
def c13_1_g : FRule Features Outcome :=
  ⟨"čl. 13 st. 1 tač. g", [⟨fun f => decide (f.vrsta = .donacije), .always⟩], Outcome.jls⟩
def g13_1_g : FRule Features Outcome := c13_1_g
/-- čl. 13 st. 1 tač. h, its own conditions: "h) drugi prihodi predviđeni zakonom i drugim propisima Federacije, kantona i jedinica lokalne samouprave.." | "h) drugi prihodi predviđeni zakonom i drugim propisima Federacije, kantona i jedinica lokalne samouprave.." | "h) drugi prihodi predviđeni zakonom i drugim propisima Federacije, kantona i jedinica lokalne samouprave.." -/
def c13_1_h : FRule Features Outcome :=
  ⟨"čl. 13 st. 1 tač. h", [⟨fun f => decide (f.vrsta = .drugi) && decide (f.nivo = .fed), .always⟩, ⟨fun f => decide (f.vrsta = .drugi) && decide (f.nivo = .kant), .always⟩, ⟨fun f => decide (f.vrsta = .drugi) && decide (f.nivo = .jls), .always⟩], Outcome.jls⟩
def g13_1_h : FRule Features Outcome := c13_1_h

def rules : List (FRule Features Outcome) :=
  [g4_d, g4_e, g4_f, g4_g, g4_h, g10_d, g10_e, g10_f, g10_g, g10_h, g13_1_d, g13_1_e, g13_1_f, g13_1_g, g13_1_h]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every revenue of these kinds established in the Federation (čl. 1), with one of the three levels among which čl. 3 st. 1 distributes public revenues. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

/-- Text, a6: no two rules give different outcomes for any value. -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) = .none := by decide

/-- Text, a7: no two rules give different outcomes for any value. -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) = .none := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

/-- Text, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) =
    .found [([], "čl. 4 tač. g", "čl. 10 tač. g"),
      ([], "čl. 4 tač. g", "čl. 13 st. 1 tač. g"),
      ([], "čl. 10 tač. g", "čl. 4 tač. g"),
      ([], "čl. 10 tač. g", "čl. 13 st. 1 tač. g"),
      ([], "čl. 13 st. 1 tač. g", "čl. 4 tač. g"),
      ([], "čl. 13 st. 1 tač. g", "čl. 10 tač. g")] := by decide

/-- Text, a10: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) =
    .found [([], "čl. 4 tač. g", "čl. 10 tač. g"),
      ([], "čl. 4 tač. g", "čl. 13 st. 1 tač. g"),
      ([], "čl. 10 tač. g", "čl. 4 tač. g"),
      ([], "čl. 10 tač. g", "čl. 13 st. 1 tač. g"),
      ([], "čl. 13 st. 1 tač. g", "čl. 4 tač. g"),
      ([], "čl. 13 st. 1 tač. g", "čl. 10 tač. g")] := by decide

/-- Text, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) =
    .found [([], "čl. 4 tač. g", "čl. 10 tač. g"),
      ([], "čl. 4 tač. g", "čl. 13 st. 1 tač. g"),
      ([], "čl. 10 tač. g", "čl. 4 tač. g"),
      ([], "čl. 10 tač. g", "čl. 13 st. 1 tač. g"),
      ([], "čl. 13 st. 1 tač. g", "čl. 4 tač. g"),
      ([], "čl. 13 st. 1 tač. g", "čl. 10 tač. g")] := by decide

/-- Text, a12: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) =
    .found [([], "čl. 4 tač. h", "čl. 10 tač. h"),
      ([], "čl. 4 tač. h", "čl. 13 st. 1 tač. h"),
      ([], "čl. 10 tač. h", "čl. 4 tač. h"),
      ([], "čl. 10 tač. h", "čl. 13 st. 1 tač. h"),
      ([], "čl. 13 st. 1 tač. h", "čl. 4 tač. h"),
      ([], "čl. 13 st. 1 tač. h", "čl. 10 tač. h")] := by decide

/-- Text, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) =
    .found [([], "čl. 10 tač. h", "čl. 13 st. 1 tač. h"),
      ([], "čl. 13 st. 1 tač. h", "čl. 10 tač. h")] := by decide

/-- Text, a14: no two rules give different outcomes for any value. -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) = .none := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

/-- Text, a4: every value of the domain has an outcome. -/
theorem text_gaps_4 : checkGaps (Text.schedule.at a4) Text.domain = .none := by decide

/-- Text, a5: every value of the domain has an outcome. -/
theorem text_gaps_5 : checkGaps (Text.schedule.at a5) Text.domain = .none := by decide

/-- Text, a6: every value of the domain has an outcome. -/
theorem text_gaps_6 : checkGaps (Text.schedule.at a6) Text.domain = .none := by decide

/-- Text, a7: every value of the domain has an outcome. -/
theorem text_gaps_7 : checkGaps (Text.schedule.at a7) Text.domain = .none := by decide

/-- Text, a8: every value of the domain has an outcome. -/
theorem text_gaps_8 : checkGaps (Text.schedule.at a8) Text.domain = .none := by decide

/-- Text, a9: every value of the domain has an outcome. -/
theorem text_gaps_9 : checkGaps (Text.schedule.at a9) Text.domain = .none := by decide

/-- Text, a10: every value of the domain has an outcome. -/
theorem text_gaps_10 : checkGaps (Text.schedule.at a10) Text.domain = .none := by decide

/-- Text, a11: every value of the domain has an outcome. -/
theorem text_gaps_11 : checkGaps (Text.schedule.at a11) Text.domain = .none := by decide

/-- Text, a12: every value of the domain has an outcome. -/
theorem text_gaps_12 : checkGaps (Text.schedule.at a12) Text.domain = .none := by decide

/-- Text, a13: every value of the domain has an outcome. -/
theorem text_gaps_13 : checkGaps (Text.schedule.at a13) Text.domain = .none := by decide

/-- Text, a14: every value of the domain has an outcome. -/
theorem text_gaps_14 : checkGaps (Text.schedule.at a14) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c4_d : Text.g4_d.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g4_d.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c4_e : Text.g4_e.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g4_e.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c4_f : Text.g4_f.Holds a6 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g4_f.cond a6) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c4_g : Text.g4_g.Holds a9 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g4_g.cond a9) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c4_h : Text.g4_h.Holds a12 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g4_h.cond a12) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c10_d : Text.g10_d.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_d.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c10_e : Text.g10_e.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_e.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c10_f : Text.g10_f.Holds a7 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_f.cond a7) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c10_g : Text.g10_g.Holds a9 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_g.cond a9) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c10_h : Text.g10_h.Holds a12 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_h.cond a12) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c13_1_d : Text.g13_1_d.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_1_d.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c13_1_e : Text.g13_1_e.Holds a5 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_1_e.cond a5) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c13_1_f : Text.g13_1_f.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_1_f.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c13_1_g : Text.g13_1_g.Holds a9 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_1_g.cond a9) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c13_1_h : Text.g13_1_h.Holds a12 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_1_h.cond a12) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One public revenue of the kinds čl. 4, 10 and 13 list as tač. d-h, with the level of government whose regulation establishes it or who owns the resource or property. -/
structure Revenue where
  /-- kind of revenue as čl. 4 tač. d-h list them -/
  vrsta : Kind
  /-- level of government whose regulation establishes the revenue, or who owns the resource or property -/
  nivo : Level
  deriving DecidableEq, Repr

/-- The measures of a `Revenue`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Revenue where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.kazne, .fed⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Revenue`. -/
def feat (s : Revenue) : Features := ⟨s.vrsta, s.nivo⟩

/-- čl. 4 tač. g, a duty with no exception written elsewhere. -/
abbrev n_c4_g : Norm Revenue Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 4 tač. g") Text.c4_g []

/-- čl. 10 tač. g, a duty with no exception written elsewhere. -/
abbrev n_c10_g : Norm Revenue Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 10 tač. g") Text.c10_g []

/-- čl. 13 st. 1 tač. g, a duty with no exception written elsewhere. -/
abbrev n_c13_1_g : Norm Revenue Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 13 st. 1 tač. g") Text.c13_1_g []

/-- čl. 4 tač. h, a duty with no exception written elsewhere. -/
abbrev n_c4_h : Norm Revenue Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 4 tač. h") Text.c4_h []

/-- čl. 10 tač. h, a duty with no exception written elsewhere. -/
abbrev n_c10_h : Norm Revenue Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 10 tač. h") Text.c10_h []

/-- čl. 13 st. 1 tač. h, a duty with no exception written elsewhere. -/
abbrev n_c13_1_h : Norm Revenue Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 13 st. 1 tač. h") Text.c13_1_h []

theorem collide_c4_g_c10_g : Collide n_c4_g n_c10_g ⟨.donacije, .fed⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

theorem collide_c4_g_c13_1_g : Collide n_c4_g n_c13_1_g ⟨.donacije, .fed⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

theorem collide_c10_g_c13_1_g : Collide n_c10_g n_c13_1_g ⟨.donacije, .fed⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

theorem collide_c4_h_c10_h : Collide n_c4_h n_c10_h ⟨.drugi, .fed⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 4 tač. h is strictly narrower than čl. 10 tač. h for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c4_h_c10_h : Settled n_c4_h n_c10_h :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.drugi, .kant⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c4_h_c10_h : ¬ GenuineConflict n_c4_h n_c10_h :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c4_h_c10_h)

theorem collide_c4_h_c13_1_h : Collide n_c4_h n_c13_1_h ⟨.drugi, .fed⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 4 tač. h is strictly narrower than čl. 13 st. 1 tač. h for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c4_h_c13_1_h : Settled n_c4_h n_c13_1_h :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.drugi, .kant⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c4_h_c13_1_h : ¬ GenuineConflict n_c4_h n_c13_1_h :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c4_h_c13_1_h)

theorem collide_c10_h_c13_1_h : Collide n_c10_h n_c13_1_h ⟨.drugi, .fed⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 10 tač. h is strictly narrower than čl. 13 st. 1 tač. h for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c10_h_c13_1_h : Settled n_c10_h n_c13_1_h :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.drugi, .jls⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c10_h_c13_1_h : ¬ GenuineConflict n_c10_h n_c13_1_h :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c10_h_c13_1_h)

end BihLaw.Discovery.FbihPripadnostOstalo
