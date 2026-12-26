import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZoo374

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zoo-374.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o obligacionim odnosima čl. 374, 375 and 378: the limitation period of a claim, by the parties and the kind of claim.

* act: Zakon o obligacionim odnosima, Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11; jurisdiction `fbih`, rank `law`;
  version: SFRJ text as taken over and amended to 42/11 (corpus/, ekavian copy, not a gazette page).
* situation: One claim that is not established by a final decision (čl. 379), by whether it is a mutual claim of legal persons from a contract on trade in goods and services, and by its kind. Supplies for household needs (čl. 378 st. 1 tač. 1) are left out.
* measures: .
* feature `legalPersons` (yes/no): međusobno potraživanje pravnih lica iz ugovora o prometu robe i usluga (čl. 374 st. 1: "Međusobna potraživanja pravnih lica iz ugovora o prometu robe i usluga kao i potraživanja naknade za izdatke učinjene u vezi s tim ugovorima, zastarevaju za tri godine.").
* feature `kind` (`receiver` (za upotrebu radio-prijemnika i televizijskog prijemnika), `phone` (potraživanje pošte, telegrafa i telefona), `periodical` (pretplate na povremene publikacije), `rent` (Potraživanje zakupnine), `other` (iz ugovora o prometu robe i usluga)): vrsta potraživanja (čl. 378 st. 1: "Zastarevaju za jednu godinu:").
* the search runs once per feature assignment (10, `assignments`), each a threshold grid.
* no gap search: claims outside these articles fall under the general period of čl. 371, which corpus/ lacks (meta.json 'excerpt'), so a gap would be one of the source, not of the law.
* reading: Čl. 374 st. 1 sorts by the parties and the contract, čl. 378 st. 1 tač. 2 to 4 by the creditor's service, whoever the debtor is; only tač. 1 is limited to households ('za potrebe domaćinstva'). So neither group contains the other.
* reading: One claim has one limitation period, so two periods for one claim clash.
* reading: Rent is given its own kind; čl. 375 and 374 give it the same period.
* not modelled (unsupported): čl. 378 st. 1 tač. 1, "kad je isporuka odnosno usluga izvršena za potrebe domaćinstva": supplies for household needs are left out of the situation: they are not trade between legal persons.
* not modelled (unsupported): čl. 372 st. 1, "zastarevaju za tri godine od dospelosti svakog pojedinog davanja": periodic claims of every kind; read by hand: čl. 378 is the narrower rule for its own claims.
* not modelled (unsupported): čl. 379 st. 1, "zastarevaju za deset godina, pa i ona za koja zakon inače predviđa kraći rok zastarelosti": claims established by a decision are left out of the situation; the paragraph itself says that it overrides the shorter periods.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZoo374

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o obligacionim odnosima (Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima",
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11", article }

/-- vrsta potraživanja (čl. 378 st. 1: "Zastarevaju za jednu godinu:"). -/
inductive ClaimKind where
  /-- za upotrebu radio-prijemnika i televizijskog prijemnika (čl. 378 st. 1 tač. 2) -/
  | receiver
  /-- potraživanje pošte, telegrafa i telefona (čl. 378 st. 1 tač. 3) -/
  | phone
  /-- pretplate na povremene publikacije (čl. 378 st. 1 tač. 4) -/
  | periodical
  /-- Potraživanje zakupnine (čl. 375) -/
  | rent
  /-- iz ugovora o prometu robe i usluga (čl. 374 st. 1) -/
  | other
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- međusobno potraživanje pravnih lica iz ugovora o prometu robe i usluga (čl. 374 st. 1: "Međusobna potraživanja pravnih lica iz ugovora o prometu robe i usluga kao i potraživanja naknade za izdatke učinjene u vezi s tim ugovorima, zastarevaju za tri godine.") -/
  legalPersons : Bool
  /-- vrsta potraživanja (čl. 378 st. 1: "Zastarevaju za jednu godinu:") -/
  kind : ClaimKind
  deriving DecidableEq, Repr

/-- legalPersons = false, kind = receiver -/
def a0 : Features := ⟨false, .receiver⟩
/-- legalPersons = false, kind = phone -/
def a1 : Features := ⟨false, .phone⟩
/-- legalPersons = false, kind = periodical -/
def a2 : Features := ⟨false, .periodical⟩
/-- legalPersons = false, kind = rent -/
def a3 : Features := ⟨false, .rent⟩
/-- legalPersons = false, kind = other -/
def a4 : Features := ⟨false, .other⟩
/-- legalPersons = true, kind = receiver -/
def a5 : Features := ⟨true, .receiver⟩
/-- legalPersons = true, kind = phone -/
def a6 : Features := ⟨true, .phone⟩
/-- legalPersons = true, kind = periodical -/
def a7 : Features := ⟨true, .periodical⟩
/-- legalPersons = true, kind = rent -/
def a8 : Features := ⟨true, .rent⟩
/-- legalPersons = true, kind = other -/
def a9 : Features := ⟨true, .other⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the limitation period of the claim. -/
inductive Outcome where
  /-- za tri godine -/
  | three
  /-- za jednu godinu -/
  | one
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 374 st. 1, its own conditions: "Međusobna potraživanja pravnih lica iz ugovora o prometu robe i usluga kao i potraživanja naknade za izdatke učinjene u vezi s tim ugovorima, zastarevaju za tri godine." -/
def c374_1 : FRule Features Outcome :=
  ⟨"čl. 374 st. 1", [⟨fun f => decide (f.legalPersons = true), .always⟩], Outcome.three⟩
def g374_1 : FRule Features Outcome := c374_1
/-- čl. 375, its own conditions: "Potraživanje zakupnine, bilo da je određeno da se plaća povremeno, bilo u jednom ukupnom iznosu, zastareva za tri godine." -/
def c375 : FRule Features Outcome :=
  ⟨"čl. 375", [⟨fun f => decide (f.kind = .rent), .always⟩], Outcome.three⟩
def g375 : FRule Features Outcome := c375
/-- čl. 378 st. 1 tač. 2, its own conditions: "2) potraživanje radio-stanice i radio-televizijske stanice za upotrebu radio-prijemnika i televizijskog prijemnika;" -/
def c378_1_2 : FRule Features Outcome :=
  ⟨"čl. 378 st. 1 tač. 2", [⟨fun f => decide (f.kind = .receiver), .always⟩], Outcome.one⟩
def g378_1_2 : FRule Features Outcome := c378_1_2
/-- čl. 378 st. 1 tač. 3, its own conditions: "3) potraživanje pošte, telegrafa i telefona za upotrebu telefona i poštanskih pregradaka, kao i druga njihova potraživanja koja se naplaćuju u tromesečnim ili kraćim rokovima;" -/
def c378_1_3 : FRule Features Outcome :=
  ⟨"čl. 378 st. 1 tač. 3", [⟨fun f => decide (f.kind = .phone), .always⟩], Outcome.one⟩
def g378_1_3 : FRule Features Outcome := c378_1_3
/-- čl. 378 st. 1 tač. 4, its own conditions: "4) potraživanje pretplate na povremene publikacije, računajući od isteka vremena za koje je publikacija naručena." -/
def c378_1_4 : FRule Features Outcome :=
  ⟨"čl. 378 st. 1 tač. 4", [⟨fun f => decide (f.kind = .periodical), .always⟩], Outcome.one⟩
def g378_1_4 : FRule Features Outcome := c378_1_4

def rules : List (FRule Features Outcome) :=
  [g374_1, g375, g378_1_2, g378_1_3, g378_1_4]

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

/-- Text, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) =
    .found [([], "čl. 374 st. 1", "čl. 378 st. 1 tač. 2"),
      ([], "čl. 378 st. 1 tač. 2", "čl. 374 st. 1")] := by decide

/-- Text, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) =
    .found [([], "čl. 374 st. 1", "čl. 378 st. 1 tač. 3"),
      ([], "čl. 378 st. 1 tač. 3", "čl. 374 st. 1")] := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([], "čl. 374 st. 1", "čl. 378 st. 1 tač. 4"),
      ([], "čl. 378 st. 1 tač. 4", "čl. 374 st. 1")] := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

/-- Text, a9: no two rules give different outcomes for any value. -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) = .none := by decide

theorem text_reach_c374_1 : Text.g374_1.Holds a5 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g374_1.cond a5) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c375 : Text.g375.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g375.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c378_1_2 : Text.g378_1_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g378_1_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c378_1_3 : Text.g378_1_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g378_1_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c378_1_4 : Text.g378_1_4.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g378_1_4.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One claim that is not established by a final decision (čl. 379), by whether it is a mutual claim of legal persons from a contract on trade in goods and services, and by its kind. Supplies for household needs (čl. 378 st. 1 tač. 1) are left out. -/
structure Claim where
  /-- međusobno potraživanje pravnih lica iz ugovora o prometu robe i usluga -/
  legalPersons : Bool
  /-- vrsta potraživanja -/
  kind : ClaimKind
  deriving DecidableEq, Repr

/-- The measures of a `Claim`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Claim where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, .receiver⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Claim`. -/
def feat (s : Claim) : Features := ⟨s.legalPersons, s.kind⟩

/-- čl. 374 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c374_1 : Norm Claim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 374 st. 1") Text.c374_1 []

/-- čl. 378 st. 1 tač. 2, a duty with no exception written elsewhere. -/
abbrev n_c378_1_2 : Norm Claim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 378 st. 1 tač. 2") Text.c378_1_2 []

/-- čl. 378 st. 1 tač. 3, a duty with no exception written elsewhere. -/
abbrev n_c378_1_3 : Norm Claim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 378 st. 1 tač. 3") Text.c378_1_3 []

/-- čl. 378 st. 1 tač. 4, a duty with no exception written elsewhere. -/
abbrev n_c378_1_4 : Norm Claim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 378 st. 1 tač. 4") Text.c378_1_4 []

theorem collide_c374_1_c378_1_2 : Collide n_c374_1 n_c378_1_2 ⟨true, .receiver⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 374 st. 1 only, one under čl. 378 st. 1 tač. 2 only): no
priority rule settles the collision. -/
theorem genuine_c374_1_c378_1_2 : GenuineConflictAt n_c374_1 n_c378_1_2 ⟨true, .receiver⟩ :=
  ⟨collide_c374_1_c378_1_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, .phone⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, .receiver⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c374_1_c378_1_3 : Collide n_c374_1 n_c378_1_3 ⟨true, .phone⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 374 st. 1 only, one under čl. 378 st. 1 tač. 3 only): no
priority rule settles the collision. -/
theorem genuine_c374_1_c378_1_3 : GenuineConflictAt n_c374_1 n_c378_1_3 ⟨true, .phone⟩ :=
  ⟨collide_c374_1_c378_1_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, .receiver⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, .phone⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c374_1_c378_1_4 : Collide n_c374_1 n_c378_1_4 ⟨true, .periodical⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 374 st. 1 only, one under čl. 378 st. 1 tač. 4 only): no
priority rule settles the collision. -/
theorem genuine_c374_1_c378_1_4 : GenuineConflictAt n_c374_1 n_c378_1_4 ⟨true, .periodical⟩ :=
  ⟨collide_c374_1_c378_1_4, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, .receiver⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, .periodical⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihZoo374
