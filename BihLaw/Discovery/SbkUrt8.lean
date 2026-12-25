import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.SbkUrt8

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/sbk-urt-8.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

SBK decree on working bodies čl. 8: when and to whom the president of a working body reports, by the kind of body and how it was set up.

* act: Uredba o načinu osnivanja i utvrđivanju visine naknade za rad radnih tijela osnovanih od strane Vlade Srednjobosanskog kantona i rukovodilaca kantonalnih organa državne službe, Službene novine Srednjobosanskog kantona 4/26; jurisdiction `canton-srednjobosanski`, rank `bylaw`;
  version: 4/26 as published (corpus/, MH-2073).
* situation: A working body, by its kind, by the act that set it up and who proposed it, and whether that was done under a special law, an international agreement or a bylaw.
* measures: .
* feature `tijelo` (`stalnoVlade` (stalna radna tijela Vlade), `povremenoVlade` (povremena radna tijela Vlade), `stalnoOrgana` (stalna radna tijela kantonalnih organa i službi), `povremenoOrgana` (povremena radna tijela kantonalnih organa i službi)): vrsta radnog tijela (čl. 8 tač. 1: "stalna radna tijela Vlade").
* feature `akt` (`poslovnik` (osnovana Poslovnikom o radu Vlade Srednjobosanskog kantona), `odlukaPremijer` (odlukom Vlade Srednjobosanskog kantona, na prijedlog premijera Srednjobosanskog kantona), `odlukaRukovodilac` (na prijedlog rukovodioca resornog kantonalnog organa ili službe)): akt o osnivanju i predlagač (čl. 8 tač. 1: "osnovana Poslovnikom o radu Vlade Srednjobosanskog kantona ili odlukom Vlade Srednjobosanskog kantona").
* feature `poseban` (yes/no): osnovano u skladu s posebnim zakonom, međunarodnim sporazumom ili podzakonskim aktom (čl. 8 tač. 2: "osnovana odlukom Vlade u skladu s posebnim zakonom, međunarodnim sporazumom ili podzakonskim aktom").
* the search runs once per feature assignment (24, `assignments`), each a threshold grid.
* gap domain: every working body: the lead-in has the presidents of working bodies hand in the report of čl. 7 (čl. 8: "Izvještaj iz člana 7. ove Uredbe podnose predsjednici radnih tijela").
* reading: Each item is read as the whole set of reports its bodies owe; items 2 and 4 name a periodic and a yearly report, which add up.
* reading: The feature 'akt' sorts the bodies of the Government; for the bodies of the cantonal authorities it has no effect.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.SbkUrt8

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Uredba o načinu osnivanja i utvrđivanju visine naknade za rad radnih tijela osnovanih od strane Vlade Srednjobosanskog kantona i rukovodilaca kantonalnih organa državne službe (Službene novine Srednjobosanskog kantona 4/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw, act := "Uredba o načinu osnivanja i utvrđivanju visine naknade za rad radnih tijela osnovanih od strane Vlade Srednjobosanskog kantona i rukovodilaca kantonalnih organa državne službe",
    gazette := "Službene novine Srednjobosanskog kantona 4/26", article }

/-- vrsta radnog tijela (čl. 8 tač. 1: "stalna radna tijela Vlade"). -/
inductive Body where
  /-- stalna radna tijela Vlade (čl. 8 tač. 1) -/
  | stalnoVlade
  /-- povremena radna tijela Vlade (čl. 8 tač. 3) -/
  | povremenoVlade
  /-- stalna radna tijela kantonalnih organa i službi (čl. 8 tač. 4) -/
  | stalnoOrgana
  /-- povremena radna tijela kantonalnih organa i službi (čl. 8 tač. 5) -/
  | povremenoOrgana
  deriving DecidableEq, Repr

/-- akt o osnivanju i predlagač (čl. 8 tač. 1: "osnovana Poslovnikom o radu Vlade Srednjobosanskog kantona ili odlukom Vlade Srednjobosanskog kantona"). -/
inductive Founding where
  /-- osnovana Poslovnikom o radu Vlade Srednjobosanskog kantona (čl. 8 tač. 1) -/
  | poslovnik
  /-- odlukom Vlade Srednjobosanskog kantona, na prijedlog premijera Srednjobosanskog kantona (čl. 8 tač. 1) -/
  | odlukaPremijer
  /-- na prijedlog rukovodioca resornog kantonalnog organa ili službe (čl. 8 tač. 2) -/
  | odlukaRukovodilac
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta radnog tijela (čl. 8 tač. 1: "stalna radna tijela Vlade") -/
  tijelo : Body
  /-- akt o osnivanju i predlagač (čl. 8 tač. 1: "osnovana Poslovnikom o radu Vlade Srednjobosanskog kantona ili odlukom Vlade Srednjobosanskog kantona") -/
  akt : Founding
  /-- osnovano u skladu s posebnim zakonom, međunarodnim sporazumom ili podzakonskim aktom (čl. 8 tač. 2: "osnovana odlukom Vlade u skladu s posebnim zakonom, međunarodnim sporazumom ili podzakonskim aktom") -/
  poseban : Bool
  deriving DecidableEq, Repr

/-- tijelo = stalnoVlade, akt = poslovnik, poseban = false -/
def a0 : Features := ⟨.stalnoVlade, .poslovnik, false⟩
/-- tijelo = stalnoVlade, akt = poslovnik, poseban = true -/
def a1 : Features := ⟨.stalnoVlade, .poslovnik, true⟩
/-- tijelo = stalnoVlade, akt = odlukaPremijer, poseban = false -/
def a2 : Features := ⟨.stalnoVlade, .odlukaPremijer, false⟩
/-- tijelo = stalnoVlade, akt = odlukaPremijer, poseban = true -/
def a3 : Features := ⟨.stalnoVlade, .odlukaPremijer, true⟩
/-- tijelo = stalnoVlade, akt = odlukaRukovodilac, poseban = false -/
def a4 : Features := ⟨.stalnoVlade, .odlukaRukovodilac, false⟩
/-- tijelo = stalnoVlade, akt = odlukaRukovodilac, poseban = true -/
def a5 : Features := ⟨.stalnoVlade, .odlukaRukovodilac, true⟩
/-- tijelo = povremenoVlade, akt = poslovnik, poseban = false -/
def a6 : Features := ⟨.povremenoVlade, .poslovnik, false⟩
/-- tijelo = povremenoVlade, akt = poslovnik, poseban = true -/
def a7 : Features := ⟨.povremenoVlade, .poslovnik, true⟩
/-- tijelo = povremenoVlade, akt = odlukaPremijer, poseban = false -/
def a8 : Features := ⟨.povremenoVlade, .odlukaPremijer, false⟩
/-- tijelo = povremenoVlade, akt = odlukaPremijer, poseban = true -/
def a9 : Features := ⟨.povremenoVlade, .odlukaPremijer, true⟩
/-- tijelo = povremenoVlade, akt = odlukaRukovodilac, poseban = false -/
def a10 : Features := ⟨.povremenoVlade, .odlukaRukovodilac, false⟩
/-- tijelo = povremenoVlade, akt = odlukaRukovodilac, poseban = true -/
def a11 : Features := ⟨.povremenoVlade, .odlukaRukovodilac, true⟩
/-- tijelo = stalnoOrgana, akt = poslovnik, poseban = false -/
def a12 : Features := ⟨.stalnoOrgana, .poslovnik, false⟩
/-- tijelo = stalnoOrgana, akt = poslovnik, poseban = true -/
def a13 : Features := ⟨.stalnoOrgana, .poslovnik, true⟩
/-- tijelo = stalnoOrgana, akt = odlukaPremijer, poseban = false -/
def a14 : Features := ⟨.stalnoOrgana, .odlukaPremijer, false⟩
/-- tijelo = stalnoOrgana, akt = odlukaPremijer, poseban = true -/
def a15 : Features := ⟨.stalnoOrgana, .odlukaPremijer, true⟩
/-- tijelo = stalnoOrgana, akt = odlukaRukovodilac, poseban = false -/
def a16 : Features := ⟨.stalnoOrgana, .odlukaRukovodilac, false⟩
/-- tijelo = stalnoOrgana, akt = odlukaRukovodilac, poseban = true -/
def a17 : Features := ⟨.stalnoOrgana, .odlukaRukovodilac, true⟩
/-- tijelo = povremenoOrgana, akt = poslovnik, poseban = false -/
def a18 : Features := ⟨.povremenoOrgana, .poslovnik, false⟩
/-- tijelo = povremenoOrgana, akt = poslovnik, poseban = true -/
def a19 : Features := ⟨.povremenoOrgana, .poslovnik, true⟩
/-- tijelo = povremenoOrgana, akt = odlukaPremijer, poseban = false -/
def a20 : Features := ⟨.povremenoOrgana, .odlukaPremijer, false⟩
/-- tijelo = povremenoOrgana, akt = odlukaPremijer, poseban = true -/
def a21 : Features := ⟨.povremenoOrgana, .odlukaPremijer, true⟩
/-- tijelo = povremenoOrgana, akt = odlukaRukovodilac, poseban = false -/
def a22 : Features := ⟨.povremenoOrgana, .odlukaRukovodilac, false⟩
/-- tijelo = povremenoOrgana, akt = odlukaRukovodilac, poseban = true -/
def a23 : Features := ⟨.povremenoOrgana, .odlukaRukovodilac, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20, a21, a22, a23], fun f => by cases f with | mk x0 x1 x2 => cases x0 <;> cases x1 <;> cases x2 <;> decide⟩

/-- the reports the president owes. -/
inductive Outcome where
  /-- godišnje Vladi -/
  | godisnjeVladi
  /-- rukovodiocu resornog kantonalnog organa ili službe -/
  | resorniIVlada
  /-- po okončanju zadatka radi kojeg je radno tijelo osnovano - Vladi -/
  | poZadatkuVladi
  /-- mjesečno rukovodiocu -/
  | mjesecnoRukovodiocu
  /-- po okončanju zadatka radi kojeg je radno tijelo osnovano - rukovodiocu -/
  | poZadatkuRukovodiocu
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 8 tač. 1, its own conditions: "za stalna radna tijela Vlade osnovana Poslovnikom o radu Vlade Srednjobosanskog kantona ili odlukom Vlade Srednjobosanskog kantona, na prijedlog premijera Srednjobosanskog kantona - godišnje Vladi, najkasnije do 15. januara naredne godine za prethodnu godinu" | "za stalna radna tijela Vlade osnovana Poslovnikom o radu Vlade Srednjobosanskog kantona ili odlukom Vlade Srednjobosanskog kantona, na prijedlog premijera Srednjobosanskog kantona - godišnje Vladi, najkasnije do 15. januara naredne godine za prethodnu godinu" -/
def c8_1 : FRule Features Outcome :=
  ⟨"čl. 8 tač. 1", [⟨fun f => decide (f.tijelo = .stalnoVlade) && decide (f.akt = .poslovnik), .always⟩, ⟨fun f => decide (f.tijelo = .stalnoVlade) && decide (f.akt = .odlukaPremijer), .always⟩], Outcome.godisnjeVladi⟩
def g8_1 : FRule Features Outcome := c8_1
/-- čl. 8 tač. 2, its own conditions: "za stalna radna tijela Vlade osnovana odlukom Vlade u skladu s posebnim zakonom, međunarodnim sporazumom ili podzakonskim aktom, na prijedlog rukovodioca resornog kantonalnog organa ili službe – mjesečno, odnosno tromjesečno, odnosno polugodišnje - rukovodiocu resornog kantonalnog organa ili službe, najkasnije do 5. radnog dana narednog mjeseca u odnosu na mjesec, odnosno tromjesečje, odnosno polugodište za koje se podnosi izvještaj, a godišnje - Vladi, najkasnije do 15. januara naredne godine za prethodnu godinu" -/
def c8_2 : FRule Features Outcome :=
  ⟨"čl. 8 tač. 2", [⟨fun f => decide (f.tijelo = .stalnoVlade) && decide (f.akt = .odlukaRukovodilac) && decide (f.poseban = true), .always⟩], Outcome.resorniIVlada⟩
def g8_2 : FRule Features Outcome := c8_2
/-- čl. 8 tač. 3, its own conditions: "za povremena radna tijela Vlade, po okončanju zadatka radi kojeg je radno tijelo osnovano - Vladi" -/
def c8_3 : FRule Features Outcome :=
  ⟨"čl. 8 tač. 3", [⟨fun f => decide (f.tijelo = .povremenoVlade), .always⟩], Outcome.poZadatkuVladi⟩
def g8_3 : FRule Features Outcome := c8_3
/-- čl. 8 tač. 4, its own conditions: "za stalna radna tijela kantonalnih organa i službi - mjesečno rukovodiocu, najkasnije do 5. radnog dana narednog mjeseca u odnosu na mjesec za koji se podnosi izvještaj, a godišnje - rukovodiocu, najkasnije do 15. januara naredne godine za prethodnu godinu" -/
def c8_4 : FRule Features Outcome :=
  ⟨"čl. 8 tač. 4", [⟨fun f => decide (f.tijelo = .stalnoOrgana), .always⟩], Outcome.mjesecnoRukovodiocu⟩
def g8_4 : FRule Features Outcome := c8_4
/-- čl. 8 tač. 5, its own conditions: "za povremena radna tijela kantonalnih organa i službi, po okončanju zadatka radi kojeg je radno tijelo osnovano - rukovodiocu" -/
def c8_5 : FRule Features Outcome :=
  ⟨"čl. 8 tač. 5", [⟨fun f => decide (f.tijelo = .povremenoOrgana), .always⟩], Outcome.poZadatkuRukovodiocu⟩
def g8_5 : FRule Features Outcome := c8_5

def rules : List (FRule Features Outcome) :=
  [g8_1, g8_2, g8_3, g8_4, g8_5]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every working body: the lead-in has the presidents of working bodies hand in the report of čl. 7. -/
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

/-- Text, a20: no two rules give different outcomes for any value. -/
theorem text_overlaps_20 : checkOverlaps (Text.schedule.at a20) = .none := by decide

/-- Text, a21: no two rules give different outcomes for any value. -/
theorem text_overlaps_21 : checkOverlaps (Text.schedule.at a21) = .none := by decide

/-- Text, a22: no two rules give different outcomes for any value. -/
theorem text_overlaps_22 : checkOverlaps (Text.schedule.at a22) = .none := by decide

/-- Text, a23: no two rules give different outcomes for any value. -/
theorem text_overlaps_23 : checkOverlaps (Text.schedule.at a23) = .none := by decide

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

/-- Text, a4: values of the domain with no outcome. -/
theorem text_gaps_4 : checkGaps (Text.schedule.at a4) Text.domain = .found [[]] := by decide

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

/-- Text, a20: every value of the domain has an outcome. -/
theorem text_gaps_20 : checkGaps (Text.schedule.at a20) Text.domain = .none := by decide

/-- Text, a21: every value of the domain has an outcome. -/
theorem text_gaps_21 : checkGaps (Text.schedule.at a21) Text.domain = .none := by decide

/-- Text, a22: every value of the domain has an outcome. -/
theorem text_gaps_22 : checkGaps (Text.schedule.at a22) Text.domain = .none := by decide

/-- Text, a23: every value of the domain has an outcome. -/
theorem text_gaps_23 : checkGaps (Text.schedule.at a23) Text.domain = .none := by decide

theorem text_reach_c8_1 : Text.g8_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c8_2 : Text.g8_2.Holds a5 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_2.cond a5) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c8_3 : Text.g8_3.Holds a6 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_3.cond a6) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c8_4 : Text.g8_4.Holds a12 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_4.cond a12) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c8_5 : Text.g8_5.Holds a18 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_5.cond a18) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.SbkUrt8
