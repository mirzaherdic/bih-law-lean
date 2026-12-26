import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsZlp51

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-zlp-51.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Zakon o likvidacionom postupku čl. 51 st. 2: greatest age of the documents filed with the proposal for the shortened procedure.

* act: Zakon o likvidacionom postupku, Službeni glasnik Republike Srpske 82/19; jurisdiction `rs`, rank `law`;
  version: 82/19 as published (no amendments).
* situation: A document filed with a proposal for the shortened voluntary liquidation procedure, by its kind.
* measures: .
* feature `document` (`registerExtract` (izvod iz Registra), `directTax` (uvjerenje Poreske uprave), `indirectTax` (uvjerenje Uprave za indirektno oporezivanje), `localDues` (uvjerenje nadležnog organa jedinice lokalne samouprave), `accounts` (potvrda Centralne banke Bosne i Hercegovine)): prilog uz prijedlog (čl. 51 st. 2 tač. 3: "izvod iz Registra, koji nije stariji od 15 dana od dana podnošenja prijedloga za pokretanje skraćenog dobrovoljnog likvidacionog postupka").
* the search runs once per feature assignment (5, `assignments`), each a threshold grid.
* no gap search: the paragraph sets an age only for these five documents; for the others in the list it sets none, and that is no gap (documentation/leads/mh-2354-insolvency.md).
* reading: 'nije stariji od 15 dana' is compared as a limit, whatever the day the document was issued.
* reading: One document has one greatest age, so the two values exclude each other (Outcomes.exact).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsZlp51

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o likvidacionom postupku (Službeni glasnik Republike Srpske 82/19). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o likvidacionom postupku",
    gazette := "Službeni glasnik Republike Srpske 82/19", article }

/-- prilog uz prijedlog (čl. 51 st. 2 tač. 3: "izvod iz Registra, koji nije stariji od 15 dana od dana podnošenja prijedloga za pokretanje skraćenog dobrovoljnog likvidacionog postupka"). -/
inductive Document where
  /-- izvod iz Registra (čl. 51 st. 2 tač. 3) -/
  | registerExtract
  /-- uvjerenje Poreske uprave (čl. 51 st. 2 tač. 4) -/
  | directTax
  /-- uvjerenje Uprave za indirektno oporezivanje (čl. 51 st. 2 tač. 5) -/
  | indirectTax
  /-- uvjerenje nadležnog organa jedinice lokalne samouprave (čl. 51 st. 2 tač. 6) -/
  | localDues
  /-- potvrda Centralne banke Bosne i Hercegovine (čl. 51 st. 2 tač. 7) -/
  | accounts
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- prilog uz prijedlog (čl. 51 st. 2 tač. 3: "izvod iz Registra, koji nije stariji od 15 dana od dana podnošenja prijedloga za pokretanje skraćenog dobrovoljnog likvidacionog postupka") -/
  document : Document
  deriving DecidableEq, Repr

/-- document = registerExtract -/
def a0 : Features := ⟨.registerExtract⟩
/-- document = directTax -/
def a1 : Features := ⟨.directTax⟩
/-- document = indirectTax -/
def a2 : Features := ⟨.indirectTax⟩
/-- document = localDues -/
def a3 : Features := ⟨.localDues⟩
/-- document = accounts -/
def a4 : Features := ⟨.accounts⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the greatest age of the document on the day the proposal is filed. -/
inductive Outcome where
  /-- 15 dana -/
  | fifteen
  /-- osam dana -/
  | eight
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 51 st. 2 tač. 3, its own conditions: "izvod iz Registra, koji nije stariji od 15 dana od dana podnošenja prijedloga za pokretanje skraćenog dobrovoljnog likvidacionog postupka" -/
def c51_2_3 : FRule Features Outcome :=
  ⟨"čl. 51 st. 2 tač. 3", [⟨fun f => decide (f.document = .registerExtract), .always⟩], Outcome.fifteen⟩
def g51_2_3 : FRule Features Outcome := c51_2_3
/-- čl. 51 st. 2 tač. 4, its own conditions: "uvjerenje Poreske uprave o izmirenim direktnim poreskim obavezama, koje nije starije od 15 dana od dana podnošenja prijedloga za pokretanje skraćenog dobrovoljnog likvidacionog postupka" -/
def c51_2_4 : FRule Features Outcome :=
  ⟨"čl. 51 st. 2 tač. 4", [⟨fun f => decide (f.document = .directTax), .always⟩], Outcome.fifteen⟩
def g51_2_4 : FRule Features Outcome := c51_2_4
/-- čl. 51 st. 2 tač. 5, its own conditions: "uvjerenje Uprave za indirektno oporezivanje o izmirenim indirektnim poreskim obavezama, koje nije starije od 15 dana od dana podnošenja prijedloga za pokretanje skraćenog dobrovoljnog likvidacionog postupka" -/
def c51_2_5 : FRule Features Outcome :=
  ⟨"čl. 51 st. 2 tač. 5", [⟨fun f => decide (f.document = .indirectTax), .always⟩], Outcome.fifteen⟩
def g51_2_5 : FRule Features Outcome := c51_2_5
/-- čl. 51 st. 2 tač. 6, its own conditions: "uvjerenje nadležnog organa jedinice lokalne samouprave, na čijoj teritoriji se nalazi sjedište likvidacionog dužnika ili poslovne jedinice likvidacionog dužnika, o izmirenim obavezama prema jedinici lokalne samouprave, koje nije starije od 15 dana od dana podnošenja prijedloga za pokretanje skraćenog dobrovoljnog likvidacionog postupka" -/
def c51_2_6 : FRule Features Outcome :=
  ⟨"čl. 51 st. 2 tač. 6", [⟨fun f => decide (f.document = .localDues), .always⟩], Outcome.fifteen⟩
def g51_2_6 : FRule Features Outcome := c51_2_6
/-- čl. 51 st. 2 tač. 7, its own conditions: "potvrda Centralne banke Bosne i Hercegovine ili Agencije o stanju poslovnih računa, koja nije starija od osam dana od dana podnošenja prijedloga za pokretanje skraćenog dobrovoljnog likvidacionog postupka" -/
def c51_2_7 : FRule Features Outcome :=
  ⟨"čl. 51 st. 2 tač. 7", [⟨fun f => decide (f.document = .accounts), .always⟩], Outcome.eight⟩
def g51_2_7 : FRule Features Outcome := c51_2_7

def rules : List (FRule Features Outcome) :=
  [g51_2_3, g51_2_4, g51_2_5, g51_2_6, g51_2_7]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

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

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c51_2_3 : Text.g51_2_3.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g51_2_3.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c51_2_4 : Text.g51_2_4.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g51_2_4.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c51_2_5 : Text.g51_2_5.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g51_2_5.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c51_2_6 : Text.g51_2_6.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g51_2_6.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c51_2_7 : Text.g51_2_7.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g51_2_7.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.RsZlp51
