import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZpu17

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zpu-17.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o Poreznoj upravi čl. 17 st. 1–6: the tax office a taxpayer registers with, by the kind of taxpayer (legal person or organisation, entrepreneur, separate organisational unit, representative office of a foreign legal person, investment fund unit), a seat in the Federation and a place where most business is carried on.

* act: Zakon o Poreznoj upravi Federacije Bosne i Hercegovine, Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22; jurisdiction `fbih`, rank `law`;
  version: the corpus text (33/02 from the Government's register with the eight amending acts applied, MH-291; not an official consolidated text).
* situation: One taxpayer that registers under chapter VI (čl. 16 st. 1), by its kind as čl. 17 st. 1–6 name them and two yes/no facts: the seat of the legal person or organisation (for a separate unit, of the legal person it belongs to) lies in the Federation (st. 1, 3, 4), and there is a place where most of an entrepreneur's business is carried on (st. 2). Restricted to the kinds čl. 17 names, for every rule alike.
* measures: .
* feature `vrsta` (`pravno` (Pravno lice ili druga organizacija), `poduzetnik` (poduzetnik), `jedinica` (Posebna organizaciona jedinica), `predstavnistvo` (Predstavništvo stranog pravnog lica), `fond` (Jedinica investicionog fonda)): vrsta poreznog obveznika koji se registrira (čl. 17) (čl. 16 st. 1: "Porezni obveznici dužni su registrirati se kod Porezne uprave u mjestu, u roku i na način utvrđen u ovom poglavlju.").
* feature `sjediste` (yes/no): sjedište pravnog lica ili organizacije nalazi se u Federaciji (čl. 17 st. 1: "čije se sjedište nalazi u Federaciji").
* feature `vecina` (yes/no): postoji mjesto gdje se obavlja većina poslovnih aktivnosti poduzetnika (čl. 17 st. 2: "mjesta gdje se obavlja većina poslovnih aktivnosti").
* the search runs once per feature assignment (20, `assignments`), each a threshold grid.
* gap domain: every taxpayer of the kinds čl. 17 names: čl. 16 st. 1 makes every taxpayer register 'u mjestu … utvrđen u ovom poglavlju' (čl. 16 st. 1: "Porezni obveznici dužni su registrirati se kod Porezne uprave u mjestu, u roku i na način utvrđen u ovom poglavlju.").
* reading: The offices are read as exclusive (Outcomes.exact): a taxpayer registers with one tax office. The office of the legal person's seat (st. 1) and that of the seat of the legal person a separate unit belongs to (st. 4) are one value; for a unit of a legal person seated outside the Federation, st. 3's second sentence ('Sjedište tog pravnog lica ili organizacije smatrat će se da je u okviru nadležnosti Središnjeg ureda Porezne uprave') puts that seat in the Central Office's competence, which is read by hand.
* reading: The kinds are one category because each paragraph names one kind of registrant; the seat in or outside the Federation (st. 1 against st. 3) and the place of most business (st. 2's two sentences) are yes/no features.
* reading: Paragraphs carry no numbers; 'st. N' is the N-th paragraph, as norms.jsonl counts them (corpus/notes/fbih.md).
* reading: St. 2's second sentence ('U slučajevima gdje ne postoji mjesto gdje se obavlja većina poslovnih aktivnosti, registracija će se vršiti …') continues the first and speaks of the same entrepreneur; its words for the kind are 'poslovnim aktivnostima', the entrepreneur's business activities of the first sentence.
* not modelled (unsupported): čl. 17 st. 7, "o toj promjeni obavijestiti porezni ured kod kojeg je trenutno registriran": the notice of a change (seat, place of business, ownership, legal status), an event after registration, not the office of registration; read by hand with st. 8 in the record.
* not modelled (unsupported): čl. 17 st. 8, "o toj promjeni obavijestiti oba porezna ureda": the notice of a move to another office's area, a second event of st. 7's kind; read by hand: st. 8 is the narrower case of st. 7 (a change of seat or place to another office's area) and asks one more notice, which meets st. 7 too.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZpu17

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o Poreznoj upravi Federacije Bosne i Hercegovine (Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22", article }

/-- vrsta poreznog obveznika koji se registrira (čl. 17) (čl. 16 st. 1: "Porezni obveznici dužni su registrirati se kod Porezne uprave u mjestu, u roku i na način utvrđen u ovom poglavlju."). -/
inductive Vrsta where
  /-- Pravno lice ili druga organizacija (čl. 17 st. 1) -/
  | pravno
  /-- poduzetnik (čl. 17 st. 2) -/
  | poduzetnik
  /-- Posebna organizaciona jedinica (čl. 17 st. 4) -/
  | jedinica
  /-- Predstavništvo stranog pravnog lica (čl. 17 st. 5) -/
  | predstavnistvo
  /-- Jedinica investicionog fonda (čl. 17 st. 6) -/
  | fond
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta poreznog obveznika koji se registrira (čl. 17) (čl. 16 st. 1: "Porezni obveznici dužni su registrirati se kod Porezne uprave u mjestu, u roku i na način utvrđen u ovom poglavlju.") -/
  vrsta : Vrsta
  /-- sjedište pravnog lica ili organizacije nalazi se u Federaciji (čl. 17 st. 1: "čije se sjedište nalazi u Federaciji") -/
  sjediste : Bool
  /-- postoji mjesto gdje se obavlja većina poslovnih aktivnosti poduzetnika (čl. 17 st. 2: "mjesta gdje se obavlja većina poslovnih aktivnosti") -/
  vecina : Bool
  deriving DecidableEq, Repr

/-- vrsta = pravno, sjediste = false, vecina = false -/
def a0 : Features := ⟨.pravno, false, false⟩
/-- vrsta = pravno, sjediste = false, vecina = true -/
def a1 : Features := ⟨.pravno, false, true⟩
/-- vrsta = pravno, sjediste = true, vecina = false -/
def a2 : Features := ⟨.pravno, true, false⟩
/-- vrsta = pravno, sjediste = true, vecina = true -/
def a3 : Features := ⟨.pravno, true, true⟩
/-- vrsta = poduzetnik, sjediste = false, vecina = false -/
def a4 : Features := ⟨.poduzetnik, false, false⟩
/-- vrsta = poduzetnik, sjediste = false, vecina = true -/
def a5 : Features := ⟨.poduzetnik, false, true⟩
/-- vrsta = poduzetnik, sjediste = true, vecina = false -/
def a6 : Features := ⟨.poduzetnik, true, false⟩
/-- vrsta = poduzetnik, sjediste = true, vecina = true -/
def a7 : Features := ⟨.poduzetnik, true, true⟩
/-- vrsta = jedinica, sjediste = false, vecina = false -/
def a8 : Features := ⟨.jedinica, false, false⟩
/-- vrsta = jedinica, sjediste = false, vecina = true -/
def a9 : Features := ⟨.jedinica, false, true⟩
/-- vrsta = jedinica, sjediste = true, vecina = false -/
def a10 : Features := ⟨.jedinica, true, false⟩
/-- vrsta = jedinica, sjediste = true, vecina = true -/
def a11 : Features := ⟨.jedinica, true, true⟩
/-- vrsta = predstavnistvo, sjediste = false, vecina = false -/
def a12 : Features := ⟨.predstavnistvo, false, false⟩
/-- vrsta = predstavnistvo, sjediste = false, vecina = true -/
def a13 : Features := ⟨.predstavnistvo, false, true⟩
/-- vrsta = predstavnistvo, sjediste = true, vecina = false -/
def a14 : Features := ⟨.predstavnistvo, true, false⟩
/-- vrsta = predstavnistvo, sjediste = true, vecina = true -/
def a15 : Features := ⟨.predstavnistvo, true, true⟩
/-- vrsta = fond, sjediste = false, vecina = false -/
def a16 : Features := ⟨.fond, false, false⟩
/-- vrsta = fond, sjediste = false, vecina = true -/
def a17 : Features := ⟨.fond, false, true⟩
/-- vrsta = fond, sjediste = true, vecina = false -/
def a18 : Features := ⟨.fond, true, false⟩
/-- vrsta = fond, sjediste = true, vecina = true -/
def a19 : Features := ⟨.fond, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19], fun f => by cases f with | mk x0 x1 x2 => cases x0 <;> cases x1 <;> cases x2 <;> decide⟩

/-- the tax office the taxpayer registers with (čl. 17 st. 1–6). -/
inductive Outcome where
  /-- lokacija tog sjedišta -/
  | sjedista
  /-- većina poslovnih aktivnosti -/
  | aktivnosti
  /-- poslovni ili stambeni prostor -/
  | prostor
  /-- Središnjeg ureda -/
  | sredisnji
  /-- lokacija sjedišta tog predstavništva -/
  | predstavnistva
  /-- lokacija sjedišta Uprave -/
  | uprave
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 17 st. 1, its own conditions: "Pravno lice ili druga organizacija iz Federacije čije se sjedište nalazi u Federaciji registrirat će se kod poreznog ureda u čiju nadležnost spada lokacija tog sjedišta." -/
def c17_1 : FRule Features Outcome :=
  ⟨"čl. 17 st. 1", [⟨fun f => decide (f.vrsta = .pravno) && decide (f.sjediste = true), .always⟩], Outcome.sjedista⟩
def g17_1 : FRule Features Outcome := c17_1
/-- čl. 17 st. 2 sentence 1, its own conditions: "Fizičko lice koje je dužno da se registrira kao poduzetnik, u skladu sa zakonima Federacije, registrirat će se kod poreznog ureda u čiju nadležnost spada lokacija mjesta gdje se obavlja većina poslovnih aktivnosti tog fizičkog lica." -/
def c17_2_s1 : FRule Features Outcome :=
  ⟨"čl. 17 st. 2 sentence 1", [⟨fun f => decide (f.vrsta = .poduzetnik) && decide (f.vecina = true), .always⟩], Outcome.aktivnosti⟩
def g17_2_s1 : FRule Features Outcome := c17_2_s1
/-- čl. 17 st. 2 sentence 2, its own conditions: "U slučajevima gdje ne postoji mjesto gdje se obavlja većina poslovnih aktivnosti, registracija će se vršiti kod poreznog ureda u čiju nadležnost spada poslovni ili stambeni prostor iz kojeg se upravlja poslovnim aktivnostima." -/
def c17_2_s2 : FRule Features Outcome :=
  ⟨"čl. 17 st. 2 sentence 2", [⟨fun f => decide (f.vrsta = .poduzetnik) && decide (f.vecina = false), .always⟩], Outcome.prostor⟩
def g17_2_s2 : FRule Features Outcome := c17_2_s2
/-- čl. 17 st. 3, its own conditions: "Pravno lice ili organizacija iz Federacije čije se sjedište nalazi izvan Federacije registrirat će se kod Središnjeg ureda Porezne uprave." -/
def c17_3 : FRule Features Outcome :=
  ⟨"čl. 17 st. 3", [⟨fun f => decide (f.vrsta = .pravno) && decide (f.sjediste = false), .always⟩], Outcome.sredisnji⟩
def g17_3 : FRule Features Outcome := c17_3
/-- čl. 17 st. 4, its own conditions: "Posebna organizaciona jedinica pravnog lica ili organizacije iz Federacije registrirat će se kod poreznog ureda u okviru čije nadležnosti se nalazi lokacija sjedišta tog pravnog lica ili organizacije." -/
def c17_4 : FRule Features Outcome :=
  ⟨"čl. 17 st. 4", [⟨fun f => decide (f.vrsta = .jedinica), .always⟩], Outcome.sjedista⟩
def g17_4 : FRule Features Outcome := c17_4
/-- čl. 17 st. 5, its own conditions: "Predstavništvo stranog pravnog lica ili organizacije u Federaciji registrirat će se kod poreznog ureda u okviru čije se nadležnosti nalazi lokacija sjedišta tog predstavništva." -/
def c17_5 : FRule Features Outcome :=
  ⟨"čl. 17 st. 5", [⟨fun f => decide (f.vrsta = .predstavnistvo), .always⟩], Outcome.predstavnistva⟩
def g17_5 : FRule Features Outcome := c17_5
/-- čl. 17 st. 6, its own conditions: "Jedinica investicionog fonda registrirat će se kod poreznog ureda u okviru čije se nadležnosti nalazi lokacija sjedišta Uprave te jedinice investicionog fonda." -/
def c17_6 : FRule Features Outcome :=
  ⟨"čl. 17 st. 6", [⟨fun f => decide (f.vrsta = .fond), .always⟩], Outcome.uprave⟩
def g17_6 : FRule Features Outcome := c17_6

def rules : List (FRule Features Outcome) :=
  [g17_1, g17_2_s1, g17_2_s2, g17_3, g17_4, g17_5, g17_6]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every taxpayer of the kinds čl. 17 names: čl. 16 st. 1 makes every taxpayer register 'u mjestu … utvrđen u ovom poglavlju'. -/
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

/-- Text, a9: no two rules give different outcomes for any value. -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) = .none := by decide

/-- Text, a10: no two rules give different outcomes for any value. -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) = .none := by decide

/-- Text, a11: no two rules give different outcomes for any value. -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) = .none := by decide

/-- Text, a12: no two rules give different outcomes for any value. -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) = .none := by decide

/-- Text, a13: no two rules give different outcomes for any value. -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) = .none := by decide

/-- Text, a14: no two rules give different outcomes for any value. -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) = .none := by decide

/-- Text, a15: no two rules give different outcomes for any value. -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) = .none := by decide

/-- Text, a16: no two rules give different outcomes for any value. -/
theorem text_overlaps_16 : checkOverlaps (Text.schedule.at a16) = .none := by decide

/-- Text, a17: no two rules give different outcomes for any value. -/
theorem text_overlaps_17 : checkOverlaps (Text.schedule.at a17) = .none := by decide

/-- Text, a18: no two rules give different outcomes for any value. -/
theorem text_overlaps_18 : checkOverlaps (Text.schedule.at a18) = .none := by decide

/-- Text, a19: no two rules give different outcomes for any value. -/
theorem text_overlaps_19 : checkOverlaps (Text.schedule.at a19) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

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

/-- Text, a15: every value of the domain has an outcome. -/
theorem text_gaps_15 : checkGaps (Text.schedule.at a15) Text.domain = .none := by decide

/-- Text, a16: every value of the domain has an outcome. -/
theorem text_gaps_16 : checkGaps (Text.schedule.at a16) Text.domain = .none := by decide

/-- Text, a17: every value of the domain has an outcome. -/
theorem text_gaps_17 : checkGaps (Text.schedule.at a17) Text.domain = .none := by decide

/-- Text, a18: every value of the domain has an outcome. -/
theorem text_gaps_18 : checkGaps (Text.schedule.at a18) Text.domain = .none := by decide

/-- Text, a19: every value of the domain has an outcome. -/
theorem text_gaps_19 : checkGaps (Text.schedule.at a19) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c17_1 : Text.g17_1.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_1.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c17_2_s1 : Text.g17_2_s1.Holds a5 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_2_s1.cond a5) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c17_2_s2 : Text.g17_2_s2.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_2_s2.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c17_3 : Text.g17_3.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_3.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c17_4 : Text.g17_4.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_4.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c17_5 : Text.g17_5.Holds a12 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_5.cond a12) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c17_6 : Text.g17_6.Holds a16 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_6.cond a16) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihZpu17
