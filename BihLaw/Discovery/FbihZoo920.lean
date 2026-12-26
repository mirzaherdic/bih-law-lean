import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZoo920

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zoo-920.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o obligacionim odnosima čl. 920, 949 st. 2 and 950: what the insurer owes when the death of the insured was caused intentionally.

* act: Zakon o obligacionim odnosima, Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11; jurisdiction `fbih`, rank `law`;
  version: SFRJ text to 57/89 (ekavian edition of a Serbian Government body) with FBiH 29/03 and 42/11; the articles RBiH 2/92 and 13/93 or SRJ 31/93 reworded are left out of the corpus.
* situation: The death of a person whose life is insured, caused intentionally, by who caused it and whether three yearly premiums had been paid.
* measures: .
* feature `cause` (`suicide` (samoubistvo), `beneficiary` (namerno izazvao smrt osiguraniku)): who caused the death (čl. 920: "Ako je ugovarač osiguranja, osiguranik ili korisnik izazvao osigurani slučaj namerno ili prevarom, osiguravač nije obavezan ni na kakva davanja").
* feature `threePremiums` (yes/no): at least three yearly premiums had been paid (čl. 950: "Osiguravač se oslobađa obaveze da korisniku isplati osiguranu svotu ako je ovaj namerno izazvao smrt osiguraniku, ali je dužan, ako su dotle bile uplaćene bar tri godišnje premije, isplatiti matematičku rezervu ugovora").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: The chapter names no domain in which every death must have an outcome of its own; only overlaps are searched..
* reading: Only a suicide within three years of the conclusion of the contract is in the situation: čl. 949 st. 2 names no other.
* reading: A suicide is read as an insured event the insured caused intentionally, so čl. 920 takes it by its words. Čl. 920 stands in the common provisions for all insurance, čl. 949 and 950 in the chapter on insurance of persons: they are lex specialis to it.
* not modelled (unsupported): čl. 949 st. 1, "nije obuhvaćen rizik samoubistva osiguranika ako se desilo u prvoj godini osiguranja": says that the risk is not covered, not what is owed; an ordinal ('prva godina') is no count; read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZoo920

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o obligacionim odnosima (Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima",
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11", article }

/-- who caused the death (čl. 920: "Ako je ugovarač osiguranja, osiguranik ili korisnik izazvao osigurani slučaj namerno ili prevarom, osiguravač nije obavezan ni na kakva davanja"). -/
inductive DeathCause where
  /-- samoubistvo (čl. 949 st. 2) -/
  | suicide
  /-- namerno izazvao smrt osiguraniku (čl. 950) -/
  | beneficiary
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- who caused the death (čl. 920: "Ako je ugovarač osiguranja, osiguranik ili korisnik izazvao osigurani slučaj namerno ili prevarom, osiguravač nije obavezan ni na kakva davanja") -/
  cause : DeathCause
  /-- at least three yearly premiums had been paid (čl. 950: "Osiguravač se oslobađa obaveze da korisniku isplati osiguranu svotu ako je ovaj namerno izazvao smrt osiguraniku, ali je dužan, ako su dotle bile uplaćene bar tri godišnje premije, isplatiti matematičku rezervu ugovora") -/
  threePremiums : Bool
  deriving DecidableEq, Repr

/-- cause = suicide, threePremiums = false -/
def a0 : Features := ⟨.suicide, false⟩
/-- cause = suicide, threePremiums = true -/
def a1 : Features := ⟨.suicide, true⟩
/-- cause = beneficiary, threePremiums = false -/
def a2 : Features := ⟨.beneficiary, false⟩
/-- cause = beneficiary, threePremiums = true -/
def a3 : Features := ⟨.beneficiary, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- what the insurer owes. -/
inductive Outcome where
  /-- nije obavezan ni na kakva davanja -/
  | nothing
  /-- matematičku rezervu ugovora -/
  | reserve
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 920, its own conditions: "Ako je ugovarač osiguranja, osiguranik ili korisnik izazvao osigurani slučaj namerno ili prevarom, osiguravač nije obavezan ni na kakva davanja" | "Ako je ugovarač osiguranja, osiguranik ili korisnik izazvao osigurani slučaj namerno ili prevarom, osiguravač nije obavezan ni na kakva davanja" -/
def c920 : FRule Features Outcome :=
  ⟨"čl. 920", [⟨fun f => decide (f.cause = .suicide), .always⟩, ⟨fun f => decide (f.cause = .beneficiary), .always⟩], Outcome.nothing⟩
def g920 : FRule Features Outcome := c920
/-- čl. 949 st. 2, its own conditions: "U slučaju da se samoubistvo dogodilo u roku od tri godine od dana zaključenja ugovora osiguravač nije dužan da isplati korisniku osiguranu svotu, nego samo matematičku rezervu ugovora." -/
def c949_2 : FRule Features Outcome :=
  ⟨"čl. 949 st. 2", [⟨fun f => decide (f.cause = .suicide), .always⟩], Outcome.reserve⟩
def g949_2 : FRule Features Outcome := c949_2
/-- čl. 950, its own conditions: "Osiguravač se oslobađa obaveze da korisniku isplati osiguranu svotu ako je ovaj namerno izazvao smrt osiguraniku, ali je dužan, ako su dotle bile uplaćene bar tri godišnje premije, isplatiti matematičku rezervu ugovora" -/
def c950 : FRule Features Outcome :=
  ⟨"čl. 950", [⟨fun f => decide (f.cause = .beneficiary) && decide (f.threePremiums = true), .always⟩], Outcome.reserve⟩
def g950 : FRule Features Outcome := c950

def rules : List (FRule Features Outcome) :=
  [g920, g949_2, g950]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([], "čl. 920", "čl. 949 st. 2"),
      ([], "čl. 949 st. 2", "čl. 920")] := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 920", "čl. 949 st. 2"),
      ([], "čl. 949 st. 2", "čl. 920")] := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 920", "čl. 950"),
      ([], "čl. 950", "čl. 920")] := by decide

theorem text_reach_c920 : Text.g920.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g920.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c949_2 : Text.g949_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g949_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c950 : Text.g950.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g950.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- The death of a person whose life is insured, caused intentionally, by who caused it and whether three yearly premiums had been paid. -/
structure IntendedDeath where
  /-- who caused the death -/
  cause : DeathCause
  /-- at least three yearly premiums had been paid -/
  threePremiums : Bool
  deriving DecidableEq, Repr

/-- The measures of a `IntendedDeath`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading IntendedDeath where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.suicide, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `IntendedDeath`. -/
def feat (s : IntendedDeath) : Features := ⟨s.cause, s.threePremiums⟩

/-- čl. 920, a duty with no exception written elsewhere. -/
abbrev n_c920 : Norm IntendedDeath Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 920") Text.c920 []

/-- čl. 949 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c949_2 : Norm IntendedDeath Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 949 st. 2") Text.c949_2 []

/-- čl. 950, a duty with no exception written elsewhere. -/
abbrev n_c950 : Norm IntendedDeath Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 950") Text.c950 []

theorem collide_c920_c949_2 : Collide n_c920 n_c949_2 ⟨.suicide, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 949 st. 2 is strictly narrower than čl. 920 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c920_c949_2 : Settled n_c949_2 n_c920 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.beneficiary, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c920_c949_2 : ¬ GenuineConflict n_c920 n_c949_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c920_c949_2)

theorem collide_c920_c950 : Collide n_c920 n_c950 ⟨.beneficiary, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 950 is strictly narrower than čl. 920 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c920_c950 : Settled n_c950 n_c920 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.suicide, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c920_c950 : ¬ GenuineConflict n_c920 n_c950 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c920_c950)

end BihLaw.Discovery.FbihZoo920
