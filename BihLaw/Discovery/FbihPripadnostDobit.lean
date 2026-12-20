import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihPripadnostDobit

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-pripadnost-dobit.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o pripadnosti javnih prihoda čl. 4 tač. b and čl. 10 tač. a: which level the profit tax of each kind of taxpayer belongs to.

* act: Zakon o pripadnosti javnih prihoda u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 22/06, 43/08, 22/09, 35/14, 94/15, 17/22; jurisdiction `fbih`, rank `law`;
  version: 22/06 with 22/09, 35/14, 94/15 and 17/22 applied (corpus/; 43/08 not applied, meta.json notes).
* situation: The profit tax paid by one legal person in the Federation.
* measures: .
* feature `djelatnost` (`banke` (banaka i drugih finansijskih organizacija), `osiguranje` (društava za osiguranje i reosiguranje imovine i lica), `elektro` (iz oblasti elektroprivrede), `posta` (pošte i telekomunikacija), `igre` (iz oblasti igara na sreću i zabavnih igara), `ostala` (sva preduzeća koja nisu navedena u članu 4. stav 1. tačka b))): kind of taxpayer as čl. 4 tač. b lists them (čl. 4 tač. b: "b) 100% od poreza na dobit preduzeća, banaka i drugih finansijskih organizacija, društava za osiguranje i reosiguranje imovine i lica, pravnih lica, iz oblasti elektroprivrede, pošte i telekomunikacija i pravnih lica iz oblasti igara na sreću i zabavnih igara kojima je to jedina djelatnost;").
* feature `jedina` (yes/no): the listed activity is the taxpayer's only activity (čl. 4 tač. b: "kojima je to jedina djelatnost").
* the search runs once per feature assignment (12, `assignments`), each a threshold grid.
* gap domain: every profit tax paid in the Federation: čl. 1 says the law governs the belonging of the public revenues established by laws in the Federation, and čl. 4 tač. b and čl. 10 tač. a are its provisions on the profit tax (čl. 1: "Ovim Zakonom uređuje se pripadnost javnih prihoda koji su ustanovljeni zakonima na teritoriji Federacije Bosne i Hercegovine").
* reading: 'preduzeća' at the head of čl. 4 tač. b is read as qualified by the list that follows (MH-695): read alone, every company's profit tax would go to the Federation and čl. 10 tač. a would have no case.
* reading: 'kojima je to jedina djelatnost' is read as qualifying only the last item (gambling and entertainment games), as MH-695 and BIH-0617 read it; read as qualifying the whole list, a bank with another activity would be a canton's (not searched as a variant).
* reading: A gambling legal person whose only activity that is not is 'not listed in čl. 4 tač. b' and so is in čl. 10 tač. a: written as the second alternative of čl. 10 tač. a.
* reading: The feature jedina matters only for gambling; for the other kinds the rules do not test it, so it is searched both ways for every kind.
* not modelled (unsupported): čl. 13 st. 3, "Kantoni mogu donijeti propise kojima jedinicama lokalne samouprave ustupaju udio u raspodjeli prihoda po osnovu poreza na dobit iz člana 10. stav 1. tačka a) ovog zakona.": a canton's power to cede part of its profit tax to local units by its own regulation: a power, not a level the law fixes; read under semantic.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihPripadnostDobit

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o pripadnosti javnih prihoda u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 22/06, 43/08, 22/09, 35/14, 94/15, 17/22). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pripadnosti javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 22/06, 43/08, 22/09, 35/14, 94/15, 17/22", article }

/-- kind of taxpayer as čl. 4 tač. b lists them (čl. 4 tač. b: "b) 100% od poreza na dobit preduzeća, banaka i drugih finansijskih organizacija, društava za osiguranje i reosiguranje imovine i lica, pravnih lica, iz oblasti elektroprivrede, pošte i telekomunikacija i pravnih lica iz oblasti igara na sreću i zabavnih igara kojima je to jedina djelatnost;"). -/
inductive Activity where
  /-- banaka i drugih finansijskih organizacija (čl. 4 tač. b) -/
  | banke
  /-- društava za osiguranje i reosiguranje imovine i lica (čl. 4 tač. b) -/
  | osiguranje
  /-- iz oblasti elektroprivrede (čl. 4 tač. b) -/
  | elektro
  /-- pošte i telekomunikacija (čl. 4 tač. b) -/
  | posta
  /-- iz oblasti igara na sreću i zabavnih igara (čl. 4 tač. b) -/
  | igre
  /-- sva preduzeća koja nisu navedena u članu 4. stav 1. tačka b) (čl. 10 tač. a) -/
  | ostala
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- kind of taxpayer as čl. 4 tač. b lists them (čl. 4 tač. b: "b) 100% od poreza na dobit preduzeća, banaka i drugih finansijskih organizacija, društava za osiguranje i reosiguranje imovine i lica, pravnih lica, iz oblasti elektroprivrede, pošte i telekomunikacija i pravnih lica iz oblasti igara na sreću i zabavnih igara kojima je to jedina djelatnost;") -/
  djelatnost : Activity
  /-- the listed activity is the taxpayer's only activity (čl. 4 tač. b: "kojima je to jedina djelatnost") -/
  jedina : Bool
  deriving DecidableEq, Repr

/-- djelatnost = banke, jedina = false -/
def a0 : Features := ⟨.banke, false⟩
/-- djelatnost = banke, jedina = true -/
def a1 : Features := ⟨.banke, true⟩
/-- djelatnost = osiguranje, jedina = false -/
def a2 : Features := ⟨.osiguranje, false⟩
/-- djelatnost = osiguranje, jedina = true -/
def a3 : Features := ⟨.osiguranje, true⟩
/-- djelatnost = elektro, jedina = false -/
def a4 : Features := ⟨.elektro, false⟩
/-- djelatnost = elektro, jedina = true -/
def a5 : Features := ⟨.elektro, true⟩
/-- djelatnost = posta, jedina = false -/
def a6 : Features := ⟨.posta, false⟩
/-- djelatnost = posta, jedina = true -/
def a7 : Features := ⟨.posta, true⟩
/-- djelatnost = igre, jedina = false -/
def a8 : Features := ⟨.igre, false⟩
/-- djelatnost = igre, jedina = true -/
def a9 : Features := ⟨.igre, true⟩
/-- djelatnost = ostala, jedina = false -/
def a10 : Features := ⟨.ostala, false⟩
/-- djelatnost = ostala, jedina = true -/
def a11 : Features := ⟨.ostala, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the level the revenue belongs to (the list's lead-in). -/
inductive Outcome where
  /-- Federaciji -/
  | fed
  /-- Kantonima -/
  | kant
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 4 tač. b, its own conditions: "b) 100% od poreza na dobit preduzeća, banaka i drugih finansijskih organizacija, društava za osiguranje i reosiguranje imovine i lica, pravnih lica, iz oblasti elektroprivrede, pošte i telekomunikacija i pravnih lica iz oblasti igara na sreću i zabavnih igara kojima je to jedina djelatnost;" | "b) 100% od poreza na dobit preduzeća, banaka i drugih finansijskih organizacija, društava za osiguranje i reosiguranje imovine i lica, pravnih lica, iz oblasti elektroprivrede, pošte i telekomunikacija i pravnih lica iz oblasti igara na sreću i zabavnih igara kojima je to jedina djelatnost;" | "b) 100% od poreza na dobit preduzeća, banaka i drugih finansijskih organizacija, društava za osiguranje i reosiguranje imovine i lica, pravnih lica, iz oblasti elektroprivrede, pošte i telekomunikacija i pravnih lica iz oblasti igara na sreću i zabavnih igara kojima je to jedina djelatnost;" | "b) 100% od poreza na dobit preduzeća, banaka i drugih finansijskih organizacija, društava za osiguranje i reosiguranje imovine i lica, pravnih lica, iz oblasti elektroprivrede, pošte i telekomunikacija i pravnih lica iz oblasti igara na sreću i zabavnih igara kojima je to jedina djelatnost;" | "b) 100% od poreza na dobit preduzeća, banaka i drugih finansijskih organizacija, društava za osiguranje i reosiguranje imovine i lica, pravnih lica, iz oblasti elektroprivrede, pošte i telekomunikacija i pravnih lica iz oblasti igara na sreću i zabavnih igara kojima je to jedina djelatnost;" -/
def c4_b : FRule Features Outcome :=
  ⟨"čl. 4 tač. b", [⟨fun f => decide (f.djelatnost = .banke), .always⟩, ⟨fun f => decide (f.djelatnost = .osiguranje), .always⟩, ⟨fun f => decide (f.djelatnost = .elektro), .always⟩, ⟨fun f => decide (f.djelatnost = .posta), .always⟩, ⟨fun f => decide (f.djelatnost = .igre) && decide (f.jedina = true), .always⟩], Outcome.fed⟩
def g4_b : FRule Features Outcome := c4_b
/-- čl. 10 tač. a, its own conditions: "a) 100% od poreza na dobit koji su uplatila sva preduzeća koja nisu navedena u članu 4. stav 1. tačka b) ovog Zakona.;" | "a) 100% od poreza na dobit koji su uplatila sva preduzeća koja nisu navedena u članu 4. stav 1. tačka b) ovog Zakona.;" -/
def c10_a : FRule Features Outcome :=
  ⟨"čl. 10 tač. a", [⟨fun f => decide (f.djelatnost = .ostala), .always⟩, ⟨fun f => decide (f.djelatnost = .igre) && decide (f.jedina = false), .always⟩], Outcome.kant⟩
def g10_a : FRule Features Outcome := c10_a

def rules : List (FRule Features Outcome) :=
  [g4_b, g10_a]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every profit tax paid in the Federation: čl. 1 says the law governs the belonging of the public revenues established by laws in the Federation, and čl. 4 tač. b and čl. 10 tač. a are its provisions on the profit tax. -/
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

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c4_b : Text.g4_b.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g4_b.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c10_a : Text.g10_a.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_a.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihPripadnostDobit
