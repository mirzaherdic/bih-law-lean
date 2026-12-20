import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihUplata512

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-uplata-512.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o načinu uplate tač. 5.12.2-5.12.7: the account each kind of veterinary and agricultural charge of tač. 5.12.1 is paid to.

* act: Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26; jurisdiction `fbih`, rank `bylaw`;
  version: the Tax Administration of FBiH's unofficial consolidation to 84/26 (corpus/).
* situation: A payment of one of the kinds of revenue of tač. 5.12.1.
* measures: .
* feature `kind` (`r1` (1. Federalna naknada za uvjerenje o veterinarsko-zdravstvenom stanju životinja iz uvoza 722511), `r2` (2. Federalna naknada za obavezni zdravstveni pregled bilja u prometu preko teritorije Federacije 722512), `r3` (3. Federalna naknada za izvršeni veterinarsko sanitarni pregled u prometu preko teritorije Federacije 722513), `r4` (4. Federalna naknada za izvršene veterinarsko zdravstvene preglede i kontrolu u zemlji 722514), `r5` (5. Federalne takse i naknade za pokriće troškova kvaliteta poljoprivrednih proizvoda u vanjskom prometu 722411), `r6` (6. Takse za pokrivanje troškova i utvrđivanje zdravstvene ispravnosti životnih namirnica 722412), `r7` (7. Federalna naknada za obavljene obavezne kontrole pošiljki mineralnih đubriva pri uvozu u Federaciju 722419)): vrsta prihoda iz tačke 5.12.1. (čl. 5.12 st. 1: "5.12.1. Vrste javnih prihoda od naknada iz oblasti veterinarstva i poljoprivrede su:").
* feature `kantonalna` (yes/no): pregled i kontrolu obavlja kantonalna veterinarska inspekcija (čl. 5.12 st. 2: "za veterinarsko-zdravstvene preglede i kontrole koje obavlja kantonalna veterinarska inspekcija").
* the search runs once per feature assignment (14, `assignments`), each a threshold grid.
* gap domain: every payment of a kind of revenue of tačka 5.12.1.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues (čl. 5.12 st. 1: "5.12.1. Vrste javnih prihoda od naknada iz oblasti veterinarstva i poljoprivrede su:").
* reading: One payment order names one account (tač. 10.2), so two destinations for one kind clash (Outcomes.exact).
* reading: Only the payment rules ('uplaćuju se') are rules here; the distribution rules of the section are outside.
* reading: Tač. 5.12.2 and 5.12.5 pay rbr. 1 and 4 to the cantonal budget only for examinations the cantonal veterinary inspection performs ('koje obavlja', 'kada … obavljaju'): read as a condition of the rule, so the feature kantonalna is searched both ways for every kind.
* not modelled (unsupported): čl. 5.12 st. 2, "Ove prihode raspoređuje kantonalni trezor u korist: 20% iznosa na račun budžeta Federacije i 80% iznosa na račun budžeta kantona.": a distribution rule, not a payment rule; read under semantic.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihUplata512

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26", article }

/-- vrsta prihoda iz tačke 5.12.1. (čl. 5.12 st. 1: "5.12.1. Vrste javnih prihoda od naknada iz oblasti veterinarstva i poljoprivrede su:"). -/
inductive Kind where
  /-- 1. Federalna naknada za uvjerenje o veterinarsko-zdravstvenom stanju životinja iz uvoza 722511 (čl. 5.12 st. 1) -/
  | r1
  /-- 2. Federalna naknada za obavezni zdravstveni pregled bilja u prometu preko teritorije Federacije 722512 (čl. 5.12 st. 1) -/
  | r2
  /-- 3. Federalna naknada za izvršeni veterinarsko sanitarni pregled u prometu preko teritorije Federacije 722513 (čl. 5.12 st. 1) -/
  | r3
  /-- 4. Federalna naknada za izvršene veterinarsko zdravstvene preglede i kontrolu u zemlji 722514 (čl. 5.12 st. 1) -/
  | r4
  /-- 5. Federalne takse i naknade za pokriće troškova kvaliteta poljoprivrednih proizvoda u vanjskom prometu 722411 (čl. 5.12 st. 1) -/
  | r5
  /-- 6. Takse za pokrivanje troškova i utvrđivanje zdravstvene ispravnosti životnih namirnica 722412 (čl. 5.12 st. 1) -/
  | r6
  /-- 7. Federalna naknada za obavljene obavezne kontrole pošiljki mineralnih đubriva pri uvozu u Federaciju 722419 (čl. 5.12 st. 1) -/
  | r7
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta prihoda iz tačke 5.12.1. (čl. 5.12 st. 1: "5.12.1. Vrste javnih prihoda od naknada iz oblasti veterinarstva i poljoprivrede su:") -/
  kind : Kind
  /-- pregled i kontrolu obavlja kantonalna veterinarska inspekcija (čl. 5.12 st. 2: "za veterinarsko-zdravstvene preglede i kontrole koje obavlja kantonalna veterinarska inspekcija") -/
  kantonalna : Bool
  deriving DecidableEq, Repr

/-- kind = r1, kantonalna = false -/
def a0 : Features := ⟨.r1, false⟩
/-- kind = r1, kantonalna = true -/
def a1 : Features := ⟨.r1, true⟩
/-- kind = r2, kantonalna = false -/
def a2 : Features := ⟨.r2, false⟩
/-- kind = r2, kantonalna = true -/
def a3 : Features := ⟨.r2, true⟩
/-- kind = r3, kantonalna = false -/
def a4 : Features := ⟨.r3, false⟩
/-- kind = r3, kantonalna = true -/
def a5 : Features := ⟨.r3, true⟩
/-- kind = r4, kantonalna = false -/
def a6 : Features := ⟨.r4, false⟩
/-- kind = r4, kantonalna = true -/
def a7 : Features := ⟨.r4, true⟩
/-- kind = r5, kantonalna = false -/
def a8 : Features := ⟨.r5, false⟩
/-- kind = r5, kantonalna = true -/
def a9 : Features := ⟨.r5, true⟩
/-- kind = r6, kantonalna = false -/
def a10 : Features := ⟨.r6, false⟩
/-- kind = r6, kantonalna = true -/
def a11 : Features := ⟨.r6, true⟩
/-- kind = r7, kantonalna = false -/
def a12 : Features := ⟨.r7, false⟩
/-- kind = r7, kantonalna = true -/
def a13 : Features := ⟨.r7, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- where the payment rule sends the revenue (the account, or the act it defers to). -/
inductive Outcome where
  /-- javnih prihoda budžeta kantona -/
  | kant
  /-- javnih prihoda budžeta Federacije -/
  | fed
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 5.12 st. 2, its own conditions: "5.12.2. Prihodi iz tačke 5.12.1.rbr. 1 ovog pravilnika utvrđeni su u Zakonu o veterinarstvu u Bosni i Hercegovini ("Službeni glasnik BiH", broj 34/02), Odluci o veterinarskoj svjedodžbi o zdravstvenom stanju životinja i pošiljaka životinjskog podrijetla u unutrašnjem i međunarodnom prometu ("Službeni glasnik BiH", br. 33/03, 14/04 i 35/05), Zakonu o veterinarstvu ("Službene novine Federacije BiH", broj 46/00) i Pravilniku o visini i načinu raspodjele naknada za svjedodžbu o zdravstvenom stanju životinja ("Službene novine Federacije BiH", broj 55/12) a uplaćuju se na račune javnih prihoda budžeta kantona prema teritoriji kojoj pripada kantonalna veterinarska inspekcija za veterinarsko-zdravstvene preglede i kontrole koje obavlja kantonalna veterinarska inspekcija." -/
def c5d12_2 : FRule Features Outcome :=
  ⟨"čl. 5.12 st. 2", [⟨fun f => decide (f.kind = .r1) && decide (f.kantonalna = true), .always⟩], Outcome.kant⟩
def g5d12_2 : FRule Features Outcome := c5d12_2
/-- čl. 5.12 st. 3, its own conditions: "5.12.3. Prihodi iz tačke 5.12.1. rbr. 2. ovog pravilnika uplaćuju se u korist računa javnih prihoda budžeta Federacije, u skladu sa Zakonom o zaštiti bilja od bolesti i štetočina koje ugrožavaju cijelu zemlju ("Službeni glasnik BiH", broj 2/92), Zakonom o fitofarmaceutskim sredstvima ("Službeni glasnik BiH", broj 49/04) i Odlukom o visini naknade za obavezni zdravstveni pregled bilja u prometu preko teritorije Federacije Bosne i Hercegovine i visini naknade za kontrolu sredstava za zaštitu bilja pri uvozu u Federaciju Bosne i Hercegovine ("Službene novine Federacije BiH", broj 4/02)." -/
def c5d12_3 : FRule Features Outcome :=
  ⟨"čl. 5.12 st. 3", [⟨fun f => decide (f.kind = .r2), .always⟩], Outcome.fed⟩
def g5d12_3 : FRule Features Outcome := c5d12_3
/-- čl. 5.12 st. 4, its own conditions: "5.12.4. Prihodi iz tačke 5.12.1. rbr. 3 ovog pravilnika uplaćuju se u korist računa javnih prihoda budžeta Federacije, u skladu sa Zakonom o zdravstvenoj zaštiti životinja ("Službeni list SRBiH", broj 14/78) i Zakonom o veterinarstvu u Bosni i Hercegovini ("Službeni glasnik BiH", broj 34/02)." -/
def c5d12_4 : FRule Features Outcome :=
  ⟨"čl. 5.12 st. 4", [⟨fun f => decide (f.kind = .r3), .always⟩], Outcome.fed⟩
def g5d12_4 : FRule Features Outcome := c5d12_4
/-- čl. 5.12 st. 5, its own conditions: "5.12.5. Prihodi iz tačke 5.12.1. rbr. 4 ovog pravilnika utvrđeni su Zakonom o veterinarstvu u Bosni i Hercegovini ("Službeni glasnik BiH", broj 34/02), Odlukom o veterinarskoj svjedodžbi o zdravstvenom stanju životinja i pošiljaka životinjskog podrijetla u unutrašnjem i međunarodnom prometu ("Službeni glasnik BiH", br. 33/03, 14/04 i 35/05), Zakonom o veterinarstvu ("Službene novine Federacije BiH", broj 46/00) i Pravilnikom o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine ("Službene novine Federacije BiH", br. 51/11, 55/12 i 5/16) i uplaćuju se na račune javnih prihoda budžeta kantona prema teritoriji kojoj pripada kantonalna veterinarska inspekcija kada veterinarsko - zdravstveni pregled i kontrolu obavljaju nadležni kantonalni veterinarski inspektori." -/
def c5d12_5 : FRule Features Outcome :=
  ⟨"čl. 5.12 st. 5", [⟨fun f => decide (f.kind = .r4) && decide (f.kantonalna = true), .always⟩], Outcome.kant⟩
def g5d12_5 : FRule Features Outcome := c5d12_5
/-- čl. 5.12 st. 6, its own conditions: "5.12.6. Prihodi iz tačke 5.12.1. rbr. 5 i 6 ovog pravilnika uplaćuju se u korist računa javnih prihoda budžeta Federacije." | "5.12.6. Prihodi iz tačke 5.12.1. rbr. 5 i 6 ovog pravilnika uplaćuju se u korist računa javnih prihoda budžeta Federacije." -/
def c5d12_6 : FRule Features Outcome :=
  ⟨"čl. 5.12 st. 6", [⟨fun f => decide (f.kind = .r5), .always⟩, ⟨fun f => decide (f.kind = .r6), .always⟩], Outcome.fed⟩
def g5d12_6 : FRule Features Outcome := c5d12_6
/-- čl. 5.12 st. 7, its own conditions: "5.12.7. Prihodi iz tačke 5.12.1. rbr. 7 ovog pravilnika uplaćuju se u korist računa javnih prihoda budžeta Federacije, u skladu sa Zakonom o mineralnim đubrivima ("Službeni glasnik BiH", br. 46/04 i 76/11) i Pravilnikom o načinu kontrole, visini i načinu plaćanja naknade za obavljene obavezne kontrole pošiljki mineralnih đubriva pri uvozu u Federaciju ("Službene novine Federacije BiH", broj 2/10)." -/
def c5d12_7 : FRule Features Outcome :=
  ⟨"čl. 5.12 st. 7", [⟨fun f => decide (f.kind = .r7), .always⟩], Outcome.fed⟩
def g5d12_7 : FRule Features Outcome := c5d12_7

def rules : List (FRule Features Outcome) :=
  [g5d12_2, g5d12_3, g5d12_4, g5d12_5, g5d12_6, g5d12_7]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every payment of a kind of revenue of tačka 5.12.1.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues. -/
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

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: values of the domain with no outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .found [[]] := by decide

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

/-- Text, a6: values of the domain with no outcome. -/
theorem text_gaps_6 : checkGaps (Text.schedule.at a6) Text.domain = .found [[]] := by decide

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

theorem text_reach_c5d12_2 : Text.g5d12_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d12_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d12_3 : Text.g5d12_3.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d12_3.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d12_4 : Text.g5d12_4.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d12_4.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d12_5 : Text.g5d12_5.Holds a7 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d12_5.cond a7) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d12_6 : Text.g5d12_6.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d12_6.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d12_7 : Text.g5d12_7.Holds a12 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d12_7.cond a12) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihUplata512
