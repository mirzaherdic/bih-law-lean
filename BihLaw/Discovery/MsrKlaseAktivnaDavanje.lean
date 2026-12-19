import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.MsrKlaseAktivnaDavanje

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/msr-klase-aktivna-davanje.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Pravilnik o medicinskim sredstvima (4/10, 21/22) čl. 17 st. 2 and čl. 19 (Pravila 9 and 11): the class of an active device for supplying or exchanging energy and of one for administering medicines or other substances to the body or removing them.

* act: Pravilnik o medicinskim sredstvima, Službeni glasnik BiH 4/10, 21/22; jurisdiction `state`, rank `bylaw`;
  version: 4/10 with 21/22 applied (čl. 5 st. 4 inserted and čl. 8 replaced by 21/22); not an official consolidated text.
* situation: An active medical device, by four yes/no facts: whether it is intended to supply or exchange energy (čl. 17 st. 2); whether its use is risky for patients (čl. 17 st. 2 tač. b); whether it is for administering medicines and other substances to the body or removing them (čl. 19); whether it is applied in ways that could be dangerous for the patient (čl. 19 tač. b). Independent here; which combinations occur is read by hand.
* measures: .
* feature `energija` (yes/no): aktivno sredstvo namijenjeno za dovod ili izmjenu energije (čl. 17 st. 2) (čl. 17 st. 2: "Sva aktivna medicinska sredstva koja su namijenjena za dovod ili izmjenu energije").
* feature `rizicno` (yes/no): upotreba sredstva je za bolesnike rizična (čl. 17 st. 2 tač. b) (čl. 17 st. 2 tač. b: "Medicinska sredstva čija je upotreba za bolesnike rizična").
* feature `davanje` (yes/no): aktivno sredstvo za davanje lijekova i drugih tvari u tijelo ili za njihovo odstranjivanje iz tijela (čl. 19) (čl. 19: "Aktivna medicinska sredstva za davanje lijekova i drugih tvari u tijelo ili za njihovo odstranjivanje iz tijela").
* feature `opasno` (yes/no): sredstvo se primjenjuje na načine koji bi mogli biti opasni za bolesnika (čl. 19 tač. b) (čl. 19 tač. b: "koja se primjenjuju na načine koji bi mogli biti opasni za bolesnika").
* the search runs once per feature assignment (16, `assignments`), each a threshold grid.
* no gap search: a part of the classification rules; an active device none of these rules covers is classified by Rule 12 (čl. 20, class I: every active device not covered by the earlier rules), so the act has no gap here.
* reading: The outcome is the class of risk of čl. 4 st. 1 ('Medicinska se sredstva prema stupnju rizika za korisnika klasificiraju na: a) Klasu I … d) Klasu III'), read as exclusive values (Outcomes.exact): a device is in one class, which decides the documents of its entry in the register (čl. 59–68); the manufacturer classifies it (čl. 8 st. 8: 'Proizvođač uzima u obzir sva pravila razvrstavanja').
* reading: čl. 8 st. 7 (21/22) is an express priority rule the grid does not take, because it orders outcomes, not conditions: 'U slučaju da za isto medicinsko sredstva vrijedi više pravila s obzirom na namjenu i način djelovanja koje navodi proizvođač primjenjuju se najstroža pravila koja imaju za posljedicu razvrstavanje u višu klasu' (and st. 4 for a device not meant for one part of the body). The classes rise from I to III (čl. 4 st. 1, by degree of risk). Every raw collision is reread against it: the grid's verdict ('genuine' for crossing conditions, 'settled' for a strictly narrower one) is the verdict without čl. 8 st. 7. Read here: 'više pravila' are the act's numbered rules ('PRAVILO 1' … 'PRAVILO 18', the headings of čl. 9–26), so st. 7 orders a collision between two rules and the items of one rule are read together first (their own 'osim', 'u svim drugim slučajevima' and the narrower item); the wider reading, that every item is a rule for st. 7, is weighed for each collision within one rule.
* reading: The situation type is the active device (čl. 4 st. 2 tač. c; the headings of Rules 9–12, čl. 17–20, each 'Aktivna medicinska sredstva …'); the restriction applies to every rule alike.
* reading: čl. 17 st. 2 tač. a lists five kinds of device by the energy they work with (stimulators, phototherapy, heating pads and cryosurgery, motor dermatomes and dental drills, hearing devices) without 'kao što su'; they are read as the kinds of the lead-in's devices, so tač. a covers every active device for supplying or exchanging energy, and tač. b (those whose use is risky for patients) is its narrower case, as Rule 9 of Directive 93/42/EEC has it ('unless … potentially hazardous'). On the reading that tač. a covers only its five kinds, the collisions of tač. a with other rules shrink to those kinds.
* reading: čl. 19 tač. a names only 'Odvodne i dovodne pumpe'; it is read with the lead-in as every active device for administering or removing substances, and tač. b (applied in ways that could be dangerous) as its narrower case, as Rule 11 of Directive 93/42/EEC has it. On the reading that tač. a covers only pumps, a pump applied in a dangerous way is still in both (IIa and IIb), decided within the rule by tač. b.
* not modelled (unsupported): čl. 20, "sva aktivna medicinska sredstva koja nisu obuhvaćena u ranijim pravilima": Rule 12 classifies the active devices no earlier rule covers (class I); by its words it cannot collide with an earlier rule, and its items are examples. Not on the grid (it would need every earlier rule's features as false).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.MsrKlaseAktivnaDavanje

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o medicinskim sredstvima (Službeni glasnik BiH 4/10, 21/22). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 4/10, 21/22", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- aktivno sredstvo namijenjeno za dovod ili izmjenu energije (čl. 17 st. 2) (čl. 17 st. 2: "Sva aktivna medicinska sredstva koja su namijenjena za dovod ili izmjenu energije") -/
  energija : Bool
  /-- upotreba sredstva je za bolesnike rizična (čl. 17 st. 2 tač. b) (čl. 17 st. 2 tač. b: "Medicinska sredstva čija je upotreba za bolesnike rizična") -/
  rizicno : Bool
  /-- aktivno sredstvo za davanje lijekova i drugih tvari u tijelo ili za njihovo odstranjivanje iz tijela (čl. 19) (čl. 19: "Aktivna medicinska sredstva za davanje lijekova i drugih tvari u tijelo ili za njihovo odstranjivanje iz tijela") -/
  davanje : Bool
  /-- sredstvo se primjenjuje na načine koji bi mogli biti opasni za bolesnika (čl. 19 tač. b) (čl. 19 tač. b: "koja se primjenjuju na načine koji bi mogli biti opasni za bolesnika") -/
  opasno : Bool
  deriving DecidableEq, Repr

/-- energija = false, rizicno = false, davanje = false, opasno = false -/
def a0 : Features := ⟨false, false, false, false⟩
/-- energija = false, rizicno = false, davanje = false, opasno = true -/
def a1 : Features := ⟨false, false, false, true⟩
/-- energija = false, rizicno = false, davanje = true, opasno = false -/
def a2 : Features := ⟨false, false, true, false⟩
/-- energija = false, rizicno = false, davanje = true, opasno = true -/
def a3 : Features := ⟨false, false, true, true⟩
/-- energija = false, rizicno = true, davanje = false, opasno = false -/
def a4 : Features := ⟨false, true, false, false⟩
/-- energija = false, rizicno = true, davanje = false, opasno = true -/
def a5 : Features := ⟨false, true, false, true⟩
/-- energija = false, rizicno = true, davanje = true, opasno = false -/
def a6 : Features := ⟨false, true, true, false⟩
/-- energija = false, rizicno = true, davanje = true, opasno = true -/
def a7 : Features := ⟨false, true, true, true⟩
/-- energija = true, rizicno = false, davanje = false, opasno = false -/
def a8 : Features := ⟨true, false, false, false⟩
/-- energija = true, rizicno = false, davanje = false, opasno = true -/
def a9 : Features := ⟨true, false, false, true⟩
/-- energija = true, rizicno = false, davanje = true, opasno = false -/
def a10 : Features := ⟨true, false, true, false⟩
/-- energija = true, rizicno = false, davanje = true, opasno = true -/
def a11 : Features := ⟨true, false, true, true⟩
/-- energija = true, rizicno = true, davanje = false, opasno = false -/
def a12 : Features := ⟨true, true, false, false⟩
/-- energija = true, rizicno = true, davanje = false, opasno = true -/
def a13 : Features := ⟨true, true, false, true⟩
/-- energija = true, rizicno = true, davanje = true, opasno = false -/
def a14 : Features := ⟨true, true, true, false⟩
/-- energija = true, rizicno = true, davanje = true, opasno = true -/
def a15 : Features := ⟨true, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15], fun f => by cases f with | mk x0 x1 x2 x3 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> decide⟩

/-- the class of risk the device is classified in (čl. 4 st. 1: Klasa I, IIa, IIb, III). -/
inductive Outcome where
  /-- Klasu I -/
  | klasaI
  /-- Klasu IIa -/
  | klasaIIa
  /-- Klasu IIb -/
  | klasaIIb
  /-- Klasu III -/
  | klasaIII
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 17 st. 2 tač. a, its own conditions: "a) Klasu IIa, 1) stimulatori rada mišića" -/
def c17_2_a : FRule Features Outcome :=
  ⟨"čl. 17 st. 2 tač. a", [⟨fun f => decide (f.energija = true), .always⟩], Outcome.klasaIIa⟩
def g17_2_a : FRule Features Outcome := c17_2_a
/-- čl. 17 st. 2 tač. b, its own conditions: "b) Klasu IIb, Medicinska sredstva čija je upotreba za bolesnike rizična, a djeluju na bazi:" -/
def c17_2_b : FRule Features Outcome :=
  ⟨"čl. 17 st. 2 tač. b", [⟨fun f => decide (f.energija = true) && decide (f.rizicno = true), .always⟩], Outcome.klasaIIb⟩
def g17_2_b : FRule Features Outcome := c17_2_b
/-- čl. 19 tač. a, its own conditions: "a) Klasu IIa: Odvodne i dovodne pumpe," -/
def c19_a : FRule Features Outcome :=
  ⟨"čl. 19 tač. a", [⟨fun f => decide (f.davanje = true), .always⟩], Outcome.klasaIIa⟩
def g19_a : FRule Features Outcome := c19_a
/-- čl. 19 tač. b, its own conditions: "b) Klasu IIb Medicinska sredstva za dovođenje lijekova i drugih tvari u tijelo ili njihovo odstranjivanje iz tijela, koja se primjenjuju na načine koji bi mogli biti opasni za bolesnika" -/
def c19_b : FRule Features Outcome :=
  ⟨"čl. 19 tač. b", [⟨fun f => decide (f.davanje = true) && decide (f.opasno = true), .always⟩], Outcome.klasaIIb⟩
def g19_b : FRule Features Outcome := c19_b

def rules : List (FRule Features Outcome) :=
  [g17_2_a, g17_2_b, g19_a, g19_b]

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

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 19 tač. a", "čl. 19 tač. b"),
      ([], "čl. 19 tač. b", "čl. 19 tač. a")] := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

/-- Text, a6: no two rules give different outcomes for any value. -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) = .none := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([], "čl. 19 tač. a", "čl. 19 tač. b"),
      ([], "čl. 19 tač. b", "čl. 19 tač. a")] := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

/-- Text, a9: no two rules give different outcomes for any value. -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) = .none := by decide

/-- Text, a10: no two rules give different outcomes for any value. -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) = .none := by decide

/-- Text, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) =
    .found [([], "čl. 17 st. 2 tač. a", "čl. 19 tač. b"),
      ([], "čl. 19 tač. a", "čl. 19 tač. b"),
      ([], "čl. 19 tač. b", "čl. 17 st. 2 tač. a"),
      ([], "čl. 19 tač. b", "čl. 19 tač. a")] := by decide

/-- Text, a12: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) =
    .found [([], "čl. 17 st. 2 tač. a", "čl. 17 st. 2 tač. b"),
      ([], "čl. 17 st. 2 tač. b", "čl. 17 st. 2 tač. a")] := by decide

/-- Text, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) =
    .found [([], "čl. 17 st. 2 tač. a", "čl. 17 st. 2 tač. b"),
      ([], "čl. 17 st. 2 tač. b", "čl. 17 st. 2 tač. a")] := by decide

/-- Text, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) =
    .found [([], "čl. 17 st. 2 tač. a", "čl. 17 st. 2 tač. b"),
      ([], "čl. 17 st. 2 tač. b", "čl. 17 st. 2 tač. a"),
      ([], "čl. 17 st. 2 tač. b", "čl. 19 tač. a"),
      ([], "čl. 19 tač. a", "čl. 17 st. 2 tač. b")] := by decide

/-- Text, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) =
    .found [([], "čl. 17 st. 2 tač. a", "čl. 17 st. 2 tač. b"),
      ([], "čl. 17 st. 2 tač. a", "čl. 19 tač. b"),
      ([], "čl. 17 st. 2 tač. b", "čl. 17 st. 2 tač. a"),
      ([], "čl. 17 st. 2 tač. b", "čl. 19 tač. a"),
      ([], "čl. 19 tač. a", "čl. 17 st. 2 tač. b"),
      ([], "čl. 19 tač. a", "čl. 19 tač. b"),
      ([], "čl. 19 tač. b", "čl. 17 st. 2 tač. a"),
      ([], "čl. 19 tač. b", "čl. 19 tač. a")] := by decide

theorem text_reach_c17_2_a : Text.g17_2_a.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_2_a.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c17_2_b : Text.g17_2_b.Holds a12 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_2_b.cond a12) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c19_a : Text.g19_a.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g19_a.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c19_b : Text.g19_b.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g19_b.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An active medical device, by four yes/no facts: whether it is intended to supply or exchange energy (čl. 17 st. 2); whether its use is risky for patients (čl. 17 st. 2 tač. b); whether it is for administering medicines and other substances to the body or removing them (čl. 19); whether it is applied in ways that could be dangerous for the patient (čl. 19 tač. b). Independent here; which combinations occur is read by hand. -/
structure Device where
  /-- aktivno sredstvo namijenjeno za dovod ili izmjenu energije (čl. 17 st. 2) -/
  energija : Bool
  /-- upotreba sredstva je za bolesnike rizična (čl. 17 st. 2 tač. b) -/
  rizicno : Bool
  /-- aktivno sredstvo za davanje lijekova i drugih tvari u tijelo ili za njihovo odstranjivanje iz tijela (čl. 19) -/
  davanje : Bool
  /-- sredstvo se primjenjuje na načine koji bi mogli biti opasni za bolesnika (čl. 19 tač. b) -/
  opasno : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Device`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Device where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Device`. -/
def feat (s : Device) : Features := ⟨s.energija, s.rizicno, s.davanje, s.opasno⟩

/-- čl. 19 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c19_a : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 19 tač. a") Text.c19_a []

/-- čl. 19 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c19_b : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 19 tač. b") Text.c19_b []

/-- čl. 17 st. 2 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c17_2_a : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 17 st. 2 tač. a") Text.c17_2_a []

/-- čl. 17 st. 2 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c17_2_b : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 17 st. 2 tač. b") Text.c17_2_b []

theorem collide_c19_a_c19_b : Collide n_c19_a n_c19_b ⟨false, false, true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 19 tač. b is strictly narrower than čl. 19 tač. a for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c19_a_c19_b : Settled n_c19_b n_c19_a :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c19_a_c19_b : ¬ GenuineConflict n_c19_a n_c19_b :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c19_a_c19_b)

theorem collide_c17_2_a_c19_b : Collide n_c17_2_a n_c19_b ⟨true, false, true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 17 st. 2 tač. a only, one under čl. 19 tač. b only): no
priority rule settles the collision. -/
theorem genuine_c17_2_a_c19_b : GenuineConflictAt n_c17_2_a n_c19_b ⟨true, false, true, true⟩ :=
  ⟨collide_c17_2_a_c19_b, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c17_2_a_c17_2_b : Collide n_c17_2_a n_c17_2_b ⟨true, true, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 17 st. 2 tač. b is strictly narrower than čl. 17 st. 2 tač. a for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c17_2_a_c17_2_b : Settled n_c17_2_b n_c17_2_a :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨true, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c17_2_a_c17_2_b : ¬ GenuineConflict n_c17_2_a n_c17_2_b :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c17_2_a_c17_2_b)

theorem collide_c17_2_b_c19_a : Collide n_c17_2_b n_c19_a ⟨true, true, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 17 st. 2 tač. b only, one under čl. 19 tač. a only): no
priority rule settles the collision. -/
theorem genuine_c17_2_b_c19_a : GenuineConflictAt n_c17_2_b n_c19_a ⟨true, true, true, false⟩ :=
  ⟨collide_c17_2_b_c19_a, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, true, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.MsrKlaseAktivnaDavanje
