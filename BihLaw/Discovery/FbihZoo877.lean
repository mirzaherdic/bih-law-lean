import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZoo877

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zoo-877.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o obligacionim odnosima čl. 877: what the travel organiser may claim when the traveller withdraws, by time, cause and replacement.

* act: Zakon o obligacionim odnosima, Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11; jurisdiction `fbih`, rank `law`;
  version: SFRJ text to 57/89 (ekavian edition of a Serbian Government body) with FBiH 29/03 and 42/11; the articles RBiH 2/92 and 13/93 or SRJ 31/93 reworded are left out of the corpus.
* situation: A traveller who withdraws from the whole contract of organised travel, by the time of the withdrawal, its cause and whether a replacement was found.
* measures: .
* feature `moment` (`timely` (blagovremeni odustanak), `late` (neblagovremenog odustanka), `started` (nakon početka putovanja)): when the traveller withdraws (čl. 877 st. 1: "Putnik može u svakom trenutku odustati od ugovora, potpuno ili delimično.").
* feature `cause` (yes/no): the cause is a circumstance the traveller could not avoid or remove (čl. 877 st. 4: "Organizator putovanja ima pravo samo na naknadu učinjenih troškova ako je putnik odustao od ugovora zbog okolnosti koje nije mogao izbeći ili otkloniti i koje bi, da su postojale u vreme zaključenja ugovora, predstavljale opravdan razlog da ne zaključi ugovor, kao i u slučaju ako je putnik obezbedio odgovarajuću zamenu ili je zamenu našao sam organizator.").
* feature `replaced` (yes/no): the traveller provided a replacement or the organiser found one (čl. 877 st. 4: "Organizator putovanja ima pravo samo na naknadu učinjenih troškova ako je putnik odustao od ugovora zbog okolnosti koje nije mogao izbeći ili otkloniti i koje bi, da su postojale u vreme zaključenja ugovora, predstavljale opravdan razlog da ne zaključi ugovor, kao i u slučaju ako je putnik obezbedio odgovarajuću zamenu ili je zamenu našao sam organizator.").
* the search runs once per feature assignment (12, `assignments`), each a threshold grid.
* gap domain: every withdrawal of the traveller, at any moment (čl. 877 st. 1: "Putnik može u svakom trenutku odustati od ugovora, potpuno ili delimično.").
* exception read: čl. 877 st. 3 does not apply where cause = true (čl. 877 st. 4: "zbog okolnosti koje nije mogao izbeći ili otkloniti"): st. 4 ('samo') lowers what st. 3 allows for a late withdrawal; without this st. 4 would have no effect before the journey begins
* exception read: čl. 877 st. 3 does not apply where replaced = true (čl. 877 st. 4: "ako je putnik obezbedio odgovarajuću zamenu ili je zamenu našao sam organizator"): as for the cause: st. 4 is an exception to st. 3
* reading: 'Neblagovremeni odustanak' (st. 3) is read as a withdrawal before the journey begins but too late: its percentage follows the time left until the beginning, and st. 5 has the withdrawal after it.
* reading: 'Okolnosti iz prethodnog stava' (st. 5) are the circumstances because of which the traveller withdrew, the word st. 4 uses for them. A replacement is no reason for the withdrawal, so st. 5 does not leave it out. The collision of st. 4 and 5 rests on this reading.
* reading: Administrative costs (st. 2) and costs incurred (st. 4) are read as two different sums, since one article uses two terms. The collision of st. 2 and 4 rests on this reading.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZoo877

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o obligacionim odnosima (Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima",
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11", article }

/-- when the traveller withdraws (čl. 877 st. 1: "Putnik može u svakom trenutku odustati od ugovora, potpuno ili delimično."). -/
inductive Moment where
  /-- blagovremeni odustanak (čl. 877 st. 2) -/
  | timely
  /-- neblagovremenog odustanka (čl. 877 st. 3) -/
  | late
  /-- nakon početka putovanja (čl. 877 st. 5) -/
  | started
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- when the traveller withdraws (čl. 877 st. 1: "Putnik može u svakom trenutku odustati od ugovora, potpuno ili delimično.") -/
  moment : Moment
  /-- the cause is a circumstance the traveller could not avoid or remove (čl. 877 st. 4: "Organizator putovanja ima pravo samo na naknadu učinjenih troškova ako je putnik odustao od ugovora zbog okolnosti koje nije mogao izbeći ili otkloniti i koje bi, da su postojale u vreme zaključenja ugovora, predstavljale opravdan razlog da ne zaključi ugovor, kao i u slučaju ako je putnik obezbedio odgovarajuću zamenu ili je zamenu našao sam organizator.") -/
  cause : Bool
  /-- the traveller provided a replacement or the organiser found one (čl. 877 st. 4: "Organizator putovanja ima pravo samo na naknadu učinjenih troškova ako je putnik odustao od ugovora zbog okolnosti koje nije mogao izbeći ili otkloniti i koje bi, da su postojale u vreme zaključenja ugovora, predstavljale opravdan razlog da ne zaključi ugovor, kao i u slučaju ako je putnik obezbedio odgovarajuću zamenu ili je zamenu našao sam organizator.") -/
  replaced : Bool
  deriving DecidableEq, Repr

/-- moment = timely, cause = false, replaced = false -/
def a0 : Features := ⟨.timely, false, false⟩
/-- moment = timely, cause = false, replaced = true -/
def a1 : Features := ⟨.timely, false, true⟩
/-- moment = timely, cause = true, replaced = false -/
def a2 : Features := ⟨.timely, true, false⟩
/-- moment = timely, cause = true, replaced = true -/
def a3 : Features := ⟨.timely, true, true⟩
/-- moment = late, cause = false, replaced = false -/
def a4 : Features := ⟨.late, false, false⟩
/-- moment = late, cause = false, replaced = true -/
def a5 : Features := ⟨.late, false, true⟩
/-- moment = late, cause = true, replaced = false -/
def a6 : Features := ⟨.late, true, false⟩
/-- moment = late, cause = true, replaced = true -/
def a7 : Features := ⟨.late, true, true⟩
/-- moment = started, cause = false, replaced = false -/
def a8 : Features := ⟨.started, false, false⟩
/-- moment = started, cause = false, replaced = true -/
def a9 : Features := ⟨.started, false, true⟩
/-- moment = started, cause = true, replaced = false -/
def a10 : Features := ⟨.started, true, false⟩
/-- moment = started, cause = true, replaced = true -/
def a11 : Features := ⟨.started, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11], fun f => by cases f with | mk x0 x1 x2 => cases x0 <;> cases x1 <;> cases x2 <;> decide⟩

/-- what the organiser may claim. -/
inductive Outcome where
  /-- samo na naknadu administrativnih troškova -/
  | admin
  /-- naknadu u određenom procentu ugovorene cene -/
  | share
  /-- samo na naknadu učinjenih troškova -/
  | costs
  /-- puni iznos ugovorene cene -/
  | full
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 877 st. 2, its own conditions: "Ako putnik pre početka putovanja odustane od ugovra u razumnom roku koji se određuje s obzirom na vrstu aranžmana (blagovremeni odustanak), organizator putovanja ima pravo samo na naknadu administrativnih troškova." -/
def c877_2 : FRule Features Outcome :=
  ⟨"čl. 877 st. 2", [⟨fun f => decide (f.moment = .timely), .always⟩], Outcome.admin⟩
def g877_2 : FRule Features Outcome := c877_2
/-- čl. 877 st. 3, its own conditions: "U slučaju neblagovremenog odustanka od ugovora, organizator putovanja može od putnika zahtevati naknadu u određenom procentu ugovorene cene koji se utvrđuje srazmerno vremenu preostalom do početka putovanja i koji mora biti ekonomski opravdan." -/
def c877_3 : FRule Features Outcome :=
  ⟨"čl. 877 st. 3", [⟨fun f => decide (f.moment = .late), .always⟩], Outcome.share⟩
/-- čl. 877 st. 3 as the grid takes it, minus its exceptions (čl. 877 st. 4: "zbog okolnosti koje nije mogao izbeći ili otkloniti"; čl. 877 st. 4: "ako je putnik obezbedio odgovarajuću zamenu ili je zamenu našao sam organizator"). -/
def g877_3 : FRule Features Outcome := c877_3.minus [(fun f => decide (f.cause = true)), (fun f => decide (f.replaced = true))]
/-- čl. 877 st. 4, its own conditions: "Organizator putovanja ima pravo samo na naknadu učinjenih troškova ako je putnik odustao od ugovora zbog okolnosti koje nije mogao izbeći ili otkloniti i koje bi, da su postojale u vreme zaključenja ugovora, predstavljale opravdan razlog da ne zaključi ugovor, kao i u slučaju ako je putnik obezbedio odgovarajuću zamenu ili je zamenu našao sam organizator." | "Organizator putovanja ima pravo samo na naknadu učinjenih troškova ako je putnik odustao od ugovora zbog okolnosti koje nije mogao izbeći ili otkloniti i koje bi, da su postojale u vreme zaključenja ugovora, predstavljale opravdan razlog da ne zaključi ugovor, kao i u slučaju ako je putnik obezbedio odgovarajuću zamenu ili je zamenu našao sam organizator." -/
def c877_4 : FRule Features Outcome :=
  ⟨"čl. 877 st. 4", [⟨fun f => decide (f.cause = true), .always⟩, ⟨fun f => decide (f.replaced = true), .always⟩], Outcome.costs⟩
def g877_4 : FRule Features Outcome := c877_4
/-- čl. 877 st. 5, its own conditions: "Ako putnik odustane od ugovora nakon početka putovanja, a razlog za to nisu okolnosti iz prethodnog stava ovog člana, organizator ima pravo na puni iznos ugovorene cene putovanja." -/
def c877_5 : FRule Features Outcome :=
  ⟨"čl. 877 st. 5", [⟨fun f => decide (f.moment = .started) && decide (f.cause = false), .always⟩], Outcome.full⟩
def g877_5 : FRule Features Outcome := c877_5

def rules : List (FRule Features Outcome) :=
  [g877_2, g877_3, g877_4, g877_5]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every withdrawal of the traveller, at any moment. -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 877 st. 2, its own conditions: "Ako putnik pre početka putovanja odustane od ugovra u razumnom roku koji se određuje s obzirom na vrstu aranžmana (blagovremeni odustanak), organizator putovanja ima pravo samo na naknadu administrativnih troškova." -/
def c877_2 : FRule Features Outcome :=
  ⟨"čl. 877 st. 2", [⟨fun f => decide (f.moment = .timely), .always⟩], Outcome.admin⟩
def g877_2 : FRule Features Outcome := c877_2
/-- čl. 877 st. 3, its own conditions: "U slučaju neblagovremenog odustanka od ugovora, organizator putovanja može od putnika zahtevati naknadu u određenom procentu ugovorene cene koji se utvrđuje srazmerno vremenu preostalom do početka putovanja i koji mora biti ekonomski opravdan." -/
def c877_3 : FRule Features Outcome :=
  ⟨"čl. 877 st. 3", [⟨fun f => decide (f.moment = .late), .always⟩], Outcome.share⟩
def g877_3 : FRule Features Outcome := c877_3
/-- čl. 877 st. 4, its own conditions: "Organizator putovanja ima pravo samo na naknadu učinjenih troškova ako je putnik odustao od ugovora zbog okolnosti koje nije mogao izbeći ili otkloniti i koje bi, da su postojale u vreme zaključenja ugovora, predstavljale opravdan razlog da ne zaključi ugovor, kao i u slučaju ako je putnik obezbedio odgovarajuću zamenu ili je zamenu našao sam organizator." | "Organizator putovanja ima pravo samo na naknadu učinjenih troškova ako je putnik odustao od ugovora zbog okolnosti koje nije mogao izbeći ili otkloniti i koje bi, da su postojale u vreme zaključenja ugovora, predstavljale opravdan razlog da ne zaključi ugovor, kao i u slučaju ako je putnik obezbedio odgovarajuću zamenu ili je zamenu našao sam organizator." -/
def c877_4 : FRule Features Outcome :=
  ⟨"čl. 877 st. 4", [⟨fun f => decide (f.cause = true), .always⟩, ⟨fun f => decide (f.replaced = true), .always⟩], Outcome.costs⟩
def g877_4 : FRule Features Outcome := c877_4
/-- čl. 877 st. 5, its own conditions: "Ako putnik odustane od ugovora nakon početka putovanja, a razlog za to nisu okolnosti iz prethodnog stava ovog člana, organizator ima pravo na puni iznos ugovorene cene putovanja." -/
def c877_5 : FRule Features Outcome :=
  ⟨"čl. 877 st. 5", [⟨fun f => decide (f.moment = .started) && decide (f.cause = false), .always⟩], Outcome.full⟩
def g877_5 : FRule Features Outcome := c877_5

def rules : List (FRule Features Outcome) :=
  [g877_2, g877_3, g877_4, g877_5]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every withdrawal of the traveller, at any moment. -/
def domain : Condition := .always

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 877 st. 2", "čl. 877 st. 4"),
      ([], "čl. 877 st. 4", "čl. 877 st. 2")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([], "čl. 877 st. 2", "čl. 877 st. 4"),
      ([], "čl. 877 st. 4", "čl. 877 st. 2")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 877 st. 2", "čl. 877 st. 4"),
      ([], "čl. 877 st. 4", "čl. 877 st. 2")] := by decide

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
    .found [([], "čl. 877 st. 4", "čl. 877 st. 5"),
      ([], "čl. 877 st. 5", "čl. 877 st. 4")] := by decide

/-- Text, a10: no two rules give different outcomes for any value. -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) = .none := by decide

/-- Text, a11: no two rules give different outcomes for any value. -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) = .none := by decide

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

theorem text_reach_c877_2 : Text.g877_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g877_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c877_3 : Text.g877_3.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g877_3.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c877_4 : Text.g877_4.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g877_4.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c877_5 : Text.g877_5.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g877_5.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([], "čl. 877 st. 2", "čl. 877 st. 4"),
      ([], "čl. 877 st. 4", "čl. 877 st. 2")] := by decide

/-- Noexc, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) =
    .found [([], "čl. 877 st. 2", "čl. 877 st. 4"),
      ([], "čl. 877 st. 4", "čl. 877 st. 2")] := by decide

/-- Noexc, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) =
    .found [([], "čl. 877 st. 2", "čl. 877 st. 4"),
      ([], "čl. 877 st. 4", "čl. 877 st. 2")] := by decide

/-- Noexc, a4: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_4 : checkOverlaps (Noexc.schedule.at a4) = .none := by decide

/-- Noexc, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_5 : checkOverlaps (Noexc.schedule.at a5) =
    .found [([], "čl. 877 st. 3", "čl. 877 st. 4"),
      ([], "čl. 877 st. 4", "čl. 877 st. 3")] := by decide

/-- Noexc, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_6 : checkOverlaps (Noexc.schedule.at a6) =
    .found [([], "čl. 877 st. 3", "čl. 877 st. 4"),
      ([], "čl. 877 st. 4", "čl. 877 st. 3")] := by decide

/-- Noexc, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_7 : checkOverlaps (Noexc.schedule.at a7) =
    .found [([], "čl. 877 st. 3", "čl. 877 st. 4"),
      ([], "čl. 877 st. 4", "čl. 877 st. 3")] := by decide

/-- Noexc, a8: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_8 : checkOverlaps (Noexc.schedule.at a8) = .none := by decide

/-- Noexc, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_9 : checkOverlaps (Noexc.schedule.at a9) =
    .found [([], "čl. 877 st. 4", "čl. 877 st. 5"),
      ([], "čl. 877 st. 5", "čl. 877 st. 4")] := by decide

/-- Noexc, a10: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_10 : checkOverlaps (Noexc.schedule.at a10) = .none := by decide

/-- Noexc, a11: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_11 : checkOverlaps (Noexc.schedule.at a11) = .none := by decide

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc, a2: every value of the domain has an outcome. -/
theorem noexc_gaps_2 : checkGaps (Noexc.schedule.at a2) Noexc.domain = .none := by decide

/-- Noexc, a3: every value of the domain has an outcome. -/
theorem noexc_gaps_3 : checkGaps (Noexc.schedule.at a3) Noexc.domain = .none := by decide

/-- Noexc, a4: every value of the domain has an outcome. -/
theorem noexc_gaps_4 : checkGaps (Noexc.schedule.at a4) Noexc.domain = .none := by decide

/-- Noexc, a5: every value of the domain has an outcome. -/
theorem noexc_gaps_5 : checkGaps (Noexc.schedule.at a5) Noexc.domain = .none := by decide

/-- Noexc, a6: every value of the domain has an outcome. -/
theorem noexc_gaps_6 : checkGaps (Noexc.schedule.at a6) Noexc.domain = .none := by decide

/-- Noexc, a7: every value of the domain has an outcome. -/
theorem noexc_gaps_7 : checkGaps (Noexc.schedule.at a7) Noexc.domain = .none := by decide

/-- Noexc, a8: every value of the domain has an outcome. -/
theorem noexc_gaps_8 : checkGaps (Noexc.schedule.at a8) Noexc.domain = .none := by decide

/-- Noexc, a9: every value of the domain has an outcome. -/
theorem noexc_gaps_9 : checkGaps (Noexc.schedule.at a9) Noexc.domain = .none := by decide

/-- Noexc, a10: every value of the domain has an outcome. -/
theorem noexc_gaps_10 : checkGaps (Noexc.schedule.at a10) Noexc.domain = .none := by decide

/-- Noexc, a11: every value of the domain has an outcome. -/
theorem noexc_gaps_11 : checkGaps (Noexc.schedule.at a11) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c877_2 : Noexc.g877_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g877_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c877_3 : Noexc.g877_3.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g877_3.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c877_4 : Noexc.g877_4.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g877_4.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c877_5 : Noexc.g877_5.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g877_5.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A traveller who withdraws from the whole contract of organised travel, by the time of the withdrawal, its cause and whether a replacement was found. -/
structure Withdrawal where
  /-- when the traveller withdraws -/
  moment : Moment
  /-- the cause is a circumstance the traveller could not avoid or remove -/
  cause : Bool
  /-- the traveller provided a replacement or the organiser found one -/
  replaced : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Withdrawal`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Withdrawal where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.timely, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Withdrawal`. -/
def feat (s : Withdrawal) : Features := ⟨s.moment, s.cause, s.replaced⟩

/-- čl. 877 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c877_2 : Norm Withdrawal Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 877 st. 2") Text.c877_2 []

/-- čl. 877 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c877_4 : Norm Withdrawal Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 877 st. 4") Text.c877_4 []

/-- čl. 877 st. 5, a duty with no exception written elsewhere. -/
abbrev n_c877_5 : Norm Withdrawal Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 877 st. 5") Text.c877_5 []

/-- čl. 877 st. 3, a duty with its exceptions čl. 877 st. 4, čl. 877 st. 4. -/
abbrev n_c877_3 : Norm Withdrawal Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 877 st. 3") Text.c877_3 [(src "čl. 877 st. 4", fun f => decide (f.cause = true)), (src "čl. 877 st. 4", fun f => decide (f.replaced = true))]

theorem collide_c877_2_c877_4 : Collide n_c877_2 n_c877_4 ⟨.timely, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 877 st. 2 only, one under čl. 877 st. 4 only): no
priority rule settles the collision. -/
theorem genuine_c877_2_c877_4 : GenuineConflictAt n_c877_2 n_c877_4 ⟨.timely, false, true⟩ :=
  ⟨collide_c877_2_c877_4, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.timely, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.late, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c877_4_c877_5 : Collide n_c877_4 n_c877_5 ⟨.started, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 877 st. 4 only, one under čl. 877 st. 5 only): no
priority rule settles the collision. -/
theorem genuine_c877_4_c877_5 : GenuineConflictAt n_c877_4 n_c877_5 ⟨.started, false, true⟩ :=
  ⟨collide_c877_4_c877_5, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.timely, false, true⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.started, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Without the exceptions čl. 877 st. 3 and čl. 877 st. 4 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c877_3_c877_4 : ∀ s, ¬ Collide n_c877_3 n_c877_4 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.FbihZoo877
