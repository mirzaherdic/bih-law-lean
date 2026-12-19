import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.MsrKlaseOtvori

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/msr-klase-otvori.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Pravilnik o medicinskim sredstvima (4/10, 21/22) čl. 13 (Pravilo 5): the class of an invasive device used in body orifices, by its duration, the oral cavity, ear canal or nasal cavity, and its connection to an active device.

* act: Pravilnik o medicinskim sredstvima, Službeni glasnik BiH 4/10, 21/22; jurisdiction `state`, rank `bylaw`;
  version: 4/10 with 21/22 applied (čl. 5 st. 4 inserted and čl. 8 replaced by 21/22); not an official consolidated text.
* situation: An invasive device used in natural body orifices or in openings made by surgery on the body surface, other than a surgically invasive device not intended for connection to an active device (the lead-in of čl. 13, which restricts the situation type for every rule alike), by three facts: the duration class of its use (čl. 4 st. 3); whether it is used in the oral cavity as far as the pharynx, in the ear canal up to the eardrum or in the nasal cavity (čl. 13 tač. a 2 and b 2); whether it is a surgically invasive device intended for connection to an active device of class IIa or higher (čl. 13 tač. b 3).
* measures: .
* feature `trajanje` (`prolazno` (prolazna), `kratkotrajno` (kratkotrajna), `dugotrajno` (dugotrajna)): dužina trajanja primjene u ili na ljudskom organizmu (čl. 4 st. 3) (čl. 4 st. 3: "Medicinska se sredstva prema dužini trajanja primjene u ili na ljudskom organizmu razvrstavaju na").
* feature `usna` (yes/no): sredstvo se koristi u usnoj šupljini do ždrijela, u ušnom kanalu do bubnjića ili u nosnoj šupljini (čl. 13 tač. a 2, b 2) (čl. 13 tač. a: "u usnoj šupljini do ždrijela, u ušnom kanalu do bubnjića, ili u nosnim otvorima").
* feature `kirurskoAktivno` (yes/no): kirurško invazivno sredstvo namijenjeno za povezivanje s aktivnim medicinskim sredstvom iz klase IIa ili više (čl. 13 tač. b 3) (čl. 13 tač. b: "kirurških invazivnih medicinskih pomagala koja su namijenjena za povezivanje s aktivnim medicinskim sredstvom iz klase IIa ili iz više klase").
* the search runs once per feature assignment (12, `assignments`), each a threshold grid.
* no gap search: every device of the situation type gets a class from tač. b 3 unless it is a surgically invasive device for connection to an active device of class IIa or higher, and such a device gets one from tač. a 1, b 1 or c by its duration: no assignment is without a rule (the grid shows it: every assignment has a reachable rule), so a gap search finds none.
* reading: The outcome is the class of risk of čl. 4 st. 1 ('Medicinska se sredstva prema stupnju rizika za korisnika klasificiraju na: a) Klasu I … d) Klasu III'), read as exclusive values (Outcomes.exact): a device is in one class, which decides the documents of its entry in the register (čl. 59–68); the manufacturer classifies it (čl. 8 st. 8: 'Proizvođač uzima u obzir sva pravila razvrstavanja').
* reading: čl. 8 st. 7 (21/22) is an express priority rule the grid does not take, because it orders outcomes, not conditions: 'U slučaju da za isto medicinsko sredstva vrijedi više pravila s obzirom na namjenu i način djelovanja koje navodi proizvođač primjenjuju se najstroža pravila koja imaju za posljedicu razvrstavanje u višu klasu' (and st. 4 for a device not meant for one part of the body). The classes rise from I to III (čl. 4 st. 1, by degree of risk). Every raw collision is reread against it: the grid's verdict ('genuine' for crossing conditions, 'settled' for a strictly narrower one) is the verdict without čl. 8 st. 7. Read here: 'više pravila' are the act's numbered rules ('PRAVILO 1' … 'PRAVILO 18', the headings of čl. 9–26), so st. 7 orders a collision between two rules and the items of one rule are read together first (their own 'osim', 'u svim drugim slučajevima' and the narrower item); the wider reading, that every item is a rule for st. 7, is weighed for each collision within one rule.
* reading: The duration classes of čl. 4 st. 3 are one feature with three exclusive values, as the rules use them (a transient device is not counted as short-term): 'do 30 dana' has no lower bound, so read literally every transient use is also short-term (MH-644, threshold_grid); on that reading the collisions between a rule for transient use and one for short-term use would be added, and čl. 8 st. 7 would decide those between two rules.
* reading: The places of tač. a 2 ('u usnoj šupljini do ždrijela, u ušnom kanalu do bubnjića, ili u nosnim otvorima') and tač. b 2 ('u usnoj šupljini do ždrijela, u uhu do bubnjića ili u nosnoj šupljini') are read as one fact: the words differ only in 'ušni kanal'/'uho' and 'nosni otvori'/'nosna šupljina', both bounded by the same 'do bubnjića', and neither item adds a duration. Read as two facts, the oral cavity alone would still be in both items.
* reading: Each item is one rule with its numbered alternatives (`or`): tač. a 1 or 2, tač. b 1, 2 or 3. The examples after 'kao što su' are not conditions.
* reading: tač. b 3 repeats the lead-in's subject ('invazivna medicinska sredstva koja se koriste u tjelesnim otvorima') with its own exception, so within the situation type its only condition is that the device is not a surgically invasive device intended for connection to an active device of class IIa or higher; the lead-in already left out the surgically invasive devices not intended for connection to an active device.
* not modelled (unsupported): čl. 13, "osim kirurških invazivnih medicinskih sredstava koja nisu namijenjena za povezivanje s aktivnim medicinskim sredstvom": the lead-in's exception restricts the situation type (those devices are classified by Rules 6–8, čl. 14–16); not a rule of the grid.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.MsrKlaseOtvori

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o medicinskim sredstvima (Službeni glasnik BiH 4/10, 21/22). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 4/10, 21/22", article }

/-- dužina trajanja primjene u ili na ljudskom organizmu (čl. 4 st. 3) (čl. 4 st. 3: "Medicinska se sredstva prema dužini trajanja primjene u ili na ljudskom organizmu razvrstavaju na"). -/
inductive Trajanje where
  /-- prolazna (čl. 4 st. 3 tač. a) -/
  | prolazno
  /-- kratkotrajna (čl. 4 st. 3 tač. b) -/
  | kratkotrajno
  /-- dugotrajna (čl. 4 st. 3 tač. c) -/
  | dugotrajno
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- dužina trajanja primjene u ili na ljudskom organizmu (čl. 4 st. 3) (čl. 4 st. 3: "Medicinska se sredstva prema dužini trajanja primjene u ili na ljudskom organizmu razvrstavaju na") -/
  trajanje : Trajanje
  /-- sredstvo se koristi u usnoj šupljini do ždrijela, u ušnom kanalu do bubnjića ili u nosnoj šupljini (čl. 13 tač. a 2, b 2) (čl. 13 tač. a: "u usnoj šupljini do ždrijela, u ušnom kanalu do bubnjića, ili u nosnim otvorima") -/
  usna : Bool
  /-- kirurško invazivno sredstvo namijenjeno za povezivanje s aktivnim medicinskim sredstvom iz klase IIa ili više (čl. 13 tač. b 3) (čl. 13 tač. b: "kirurških invazivnih medicinskih pomagala koja su namijenjena za povezivanje s aktivnim medicinskim sredstvom iz klase IIa ili iz više klase") -/
  kirurskoAktivno : Bool
  deriving DecidableEq, Repr

/-- trajanje = prolazno, usna = false, kirurskoAktivno = false -/
def a0 : Features := ⟨.prolazno, false, false⟩
/-- trajanje = prolazno, usna = false, kirurskoAktivno = true -/
def a1 : Features := ⟨.prolazno, false, true⟩
/-- trajanje = prolazno, usna = true, kirurskoAktivno = false -/
def a2 : Features := ⟨.prolazno, true, false⟩
/-- trajanje = prolazno, usna = true, kirurskoAktivno = true -/
def a3 : Features := ⟨.prolazno, true, true⟩
/-- trajanje = kratkotrajno, usna = false, kirurskoAktivno = false -/
def a4 : Features := ⟨.kratkotrajno, false, false⟩
/-- trajanje = kratkotrajno, usna = false, kirurskoAktivno = true -/
def a5 : Features := ⟨.kratkotrajno, false, true⟩
/-- trajanje = kratkotrajno, usna = true, kirurskoAktivno = false -/
def a6 : Features := ⟨.kratkotrajno, true, false⟩
/-- trajanje = kratkotrajno, usna = true, kirurskoAktivno = true -/
def a7 : Features := ⟨.kratkotrajno, true, true⟩
/-- trajanje = dugotrajno, usna = false, kirurskoAktivno = false -/
def a8 : Features := ⟨.dugotrajno, false, false⟩
/-- trajanje = dugotrajno, usna = false, kirurskoAktivno = true -/
def a9 : Features := ⟨.dugotrajno, false, true⟩
/-- trajanje = dugotrajno, usna = true, kirurskoAktivno = false -/
def a10 : Features := ⟨.dugotrajno, true, false⟩
/-- trajanje = dugotrajno, usna = true, kirurskoAktivno = true -/
def a11 : Features := ⟨.dugotrajno, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11], fun f => by cases f with | mk x0 x1 x2 => cases x0 <;> cases x1 <;> cases x2 <;> decide⟩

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

/-- čl. 13 tač. a, its own conditions: "a) Klasu I: 1) ako su namijenjena prolaznoj uporabi" | "2) ako se koriste u usnoj šupljini do ždrijela, u ušnom kanalu do bubnjića, ili u nosnim otvorima." -/
def c13_a : FRule Features Outcome :=
  ⟨"čl. 13 tač. a", [⟨fun f => decide (f.trajanje = .prolazno), .always⟩, ⟨fun f => decide (f.usna = true), .always⟩], Outcome.klasaI⟩
def g13_a : FRule Features Outcome := c13_a
/-- čl. 13 tač. b, its own conditions: "b) Klasu IIa: 1) ako su namijenjeni kratkotrajnoj uporabi" | "2) ako se upotrebljavaju u usnoj šupljini do ždrijela, u uhu do bubnjića ili u nosnoj šupljini" | "3) invazivna medicinska sredstva koja se koriste u tjelesnim otvorima, osim kirurških invazivnih medicinskih pomagala koja su namijenjena za povezivanje s aktivnim medicinskim sredstvom iz klase IIa ili iz više klase" -/
def c13_b : FRule Features Outcome :=
  ⟨"čl. 13 tač. b", [⟨fun f => decide (f.trajanje = .kratkotrajno), .always⟩, ⟨fun f => decide (f.usna = true), .always⟩, ⟨fun f => decide (f.kirurskoAktivno = false), .always⟩], Outcome.klasaIIa⟩
def g13_b : FRule Features Outcome := c13_b
/-- čl. 13 tač. c, its own conditions: "c) Klasa IIb: Ako su namijenjeni za dugotrajnu upotrebu" -/
def c13_c : FRule Features Outcome :=
  ⟨"čl. 13 tač. c", [⟨fun f => decide (f.trajanje = .dugotrajno), .always⟩], Outcome.klasaIIb⟩
def g13_c : FRule Features Outcome := c13_c

def rules : List (FRule Features Outcome) :=
  [g13_a, g13_b, g13_c]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([], "čl. 13 tač. a", "čl. 13 tač. b"),
      ([], "čl. 13 tač. b", "čl. 13 tač. a")] := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([], "čl. 13 tač. a", "čl. 13 tač. b"),
      ([], "čl. 13 tač. b", "čl. 13 tač. a")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 13 tač. a", "čl. 13 tač. b"),
      ([], "čl. 13 tač. b", "čl. 13 tač. a")] := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

/-- Text, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) =
    .found [([], "čl. 13 tač. a", "čl. 13 tač. b"),
      ([], "čl. 13 tač. b", "čl. 13 tač. a")] := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([], "čl. 13 tač. a", "čl. 13 tač. b"),
      ([], "čl. 13 tač. b", "čl. 13 tač. a")] := by decide

/-- Text, a8: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) =
    .found [([], "čl. 13 tač. b", "čl. 13 tač. c"),
      ([], "čl. 13 tač. c", "čl. 13 tač. b")] := by decide

/-- Text, a9: no two rules give different outcomes for any value. -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) = .none := by decide

/-- Text, a10: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) =
    .found [([], "čl. 13 tač. a", "čl. 13 tač. b"),
      ([], "čl. 13 tač. a", "čl. 13 tač. c"),
      ([], "čl. 13 tač. b", "čl. 13 tač. a"),
      ([], "čl. 13 tač. b", "čl. 13 tač. c"),
      ([], "čl. 13 tač. c", "čl. 13 tač. a"),
      ([], "čl. 13 tač. c", "čl. 13 tač. b")] := by decide

/-- Text, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) =
    .found [([], "čl. 13 tač. a", "čl. 13 tač. b"),
      ([], "čl. 13 tač. a", "čl. 13 tač. c"),
      ([], "čl. 13 tač. b", "čl. 13 tač. a"),
      ([], "čl. 13 tač. b", "čl. 13 tač. c"),
      ([], "čl. 13 tač. c", "čl. 13 tač. a"),
      ([], "čl. 13 tač. c", "čl. 13 tač. b")] := by decide

theorem text_reach_c13_a : Text.g13_a.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_a.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c13_b : Text.g13_b.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_b.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c13_c : Text.g13_c.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_c.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An invasive device used in natural body orifices or in openings made by surgery on the body surface, other than a surgically invasive device not intended for connection to an active device (the lead-in of čl. 13, which restricts the situation type for every rule alike), by three facts: the duration class of its use (čl. 4 st. 3); whether it is used in the oral cavity as far as the pharynx, in the ear canal up to the eardrum or in the nasal cavity (čl. 13 tač. a 2 and b 2); whether it is a surgically invasive device intended for connection to an active device of class IIa or higher (čl. 13 tač. b 3). -/
structure Device where
  /-- dužina trajanja primjene u ili na ljudskom organizmu (čl. 4 st. 3) -/
  trajanje : Trajanje
  /-- sredstvo se koristi u usnoj šupljini do ždrijela, u ušnom kanalu do bubnjića ili u nosnoj šupljini (čl. 13 tač. a 2, b 2) -/
  usna : Bool
  /-- kirurško invazivno sredstvo namijenjeno za povezivanje s aktivnim medicinskim sredstvom iz klase IIa ili više (čl. 13 tač. b 3) -/
  kirurskoAktivno : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Device`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Device where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.prolazno, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Device`. -/
def feat (s : Device) : Features := ⟨s.trajanje, s.usna, s.kirurskoAktivno⟩

/-- čl. 13 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c13_a : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 13 tač. a") Text.c13_a []

/-- čl. 13 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c13_b : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 13 tač. b") Text.c13_b []

/-- čl. 13 tač. c, a duty with no exception written elsewhere. -/
abbrev n_c13_c : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 13 tač. c") Text.c13_c []

theorem collide_c13_a_c13_b : Collide n_c13_a n_c13_b ⟨.prolazno, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 13 tač. a only, one under čl. 13 tač. b only): no
priority rule settles the collision. -/
theorem genuine_c13_a_c13_b : GenuineConflictAt n_c13_a n_c13_b ⟨.prolazno, false, false⟩ :=
  ⟨collide_c13_a_c13_b, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.prolazno, false, true⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.kratkotrajno, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c13_b_c13_c : Collide n_c13_b n_c13_c ⟨.dugotrajno, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 13 tač. b only, one under čl. 13 tač. c only): no
priority rule settles the collision. -/
theorem genuine_c13_b_c13_c : GenuineConflictAt n_c13_b n_c13_c ⟨.dugotrajno, false, false⟩ :=
  ⟨collide_c13_b_c13_c, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.prolazno, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.dugotrajno, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c13_a_c13_c : Collide n_c13_a n_c13_c ⟨.dugotrajno, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 13 tač. a only, one under čl. 13 tač. c only): no
priority rule settles the collision. -/
theorem genuine_c13_a_c13_c : GenuineConflictAt n_c13_a n_c13_c ⟨.dugotrajno, true, false⟩ :=
  ⟨collide_c13_a_c13_c, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.prolazno, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.dugotrajno, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.MsrKlaseOtvori
