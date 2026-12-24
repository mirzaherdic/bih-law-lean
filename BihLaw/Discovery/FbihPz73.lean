import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihPz73

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-pz-73.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Porodični zakon čl. 73–90: time limit for actions on maternity and paternity, by who sues for what.

* act: Porodični zakon Federacije Bosne i Hercegovine, Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH); jurisdiction `fbih`, rank `law`;
  version: 35/05 with 31/14 and the judgment U-22/16 (32/19) applied here; the correction 41/05 was not read.
* situation: One action to establish or contest maternity or paternity that has a subjective time limit, by plaintiff and claim, and by whether the child was conceived by medically assisted fertilisation without the plaintiff's written consent (čl. 90).
* measures: .
* feature `action` (`woman73` (Žena koja sebe smatra majkom djeteta), `man74` (Muškarac koji sebe smatra ocem djeteta može podnijeti tužbu radi utvrđivanja materinstva), `man76` (Muškarac koji sebe smatra ocem djeteta može podnijeti tužbu radi utvrđivanja očinstva), `woman80` (Tužbu iz stava 1. ovog člana žena može podnijeti), `claimant80` (Tužbu iz stava 3. ovog člana žena može podnijeti), `husband82` (Tužba iz st. 1. i 2. ovog člana), `mother83` (Tužba iz st. 1. i 2. ovog člana), `man84` (Tužbu radi osporavanja očinstva iz stava 1. ovog člana), `recogniser85` (Tužbu iz stava 1. ovog člana muškarac), `man87` (Tužba iz stava 1. ovog člana)): who sues for what (čl. 73: "može podnijeti tužbu radi utvrđivanja materinstva").
* feature `assisted` (yes/no): conceived by assisted fertilisation without the plaintiff's written consent (čl. 90 st. 2: "u postupku medicinski pomognute oplodnje dijete začeto sjemenom drugog muškarca, bez pisane saglasnosti muža").
* the search runs once per feature assignment (20, `assignments`), each a threshold grid.
* gap domain: the listed actions (čl. 73: "može podnijeti tužbu radi utvrđivanja materinstva").
* exception read: čl. 82 st. 3 does not apply where assisted = true (čl. 90 st. 2: "Muž majke može osporavati očinstvo djeteta rođenog u braku ili u periodu do 300 dana od prestanka braka ako je u postupku medicinski pomognute oplodnje dijete začeto sjemenom drugog muškarca"): čl. 90 opens with 'Izuzetno' (st. 1), lifts the bar of čl. 89 for this husband and gives him its own time limit in st. 3; čl. 82 is the general rule for every husband
* reading: The list of actions is the reader's, one per paragraph that sets a time limit.
* reading: čl. 90 st. 3 applies to the two plaintiffs of čl. 90 st. 1 and 2, the woman who gave birth and the mother's husband.
* not modelled (unsupported): čl. 65 st. 2, "u roku određenom u članu 74., odnosno u stavu 2. člana 76. ovog Zakona": a time limit set only by reference; compared by reading with čl. 73 (finding of MH-1254).
* not modelled (unsupported): čl. 80 st. 2, "a najkasnije do navršene 10. godine života djeteta": an ordinal, and a second limit beside the first.
* not modelled (unsupported): čl. 77 st. 2, "šest mjeseci od pravomoćnosti rješenja o nasljeđivanju": two alternative limits with different starting points.
* not modelled (unsupported): čl. 79 st. 2, "do navršene 25. godine života": an ordinal; the child's own limit.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihPz73

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Porodični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Porodični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)", article }

/-- who sues for what (čl. 73: "može podnijeti tužbu radi utvrđivanja materinstva"). -/
inductive ActionKind where
  /-- Žena koja sebe smatra majkom djeteta (čl. 73) -/
  | woman73
  /-- Muškarac koji sebe smatra ocem djeteta može podnijeti tužbu radi utvrđivanja materinstva (čl. 74) -/
  | man74
  /-- Muškarac koji sebe smatra ocem djeteta može podnijeti tužbu radi utvrđivanja očinstva (čl. 76 st. 2) -/
  | man76
  /-- Tužbu iz stava 1. ovog člana žena može podnijeti (čl. 80 st. 2) -/
  | woman80
  /-- Tužbu iz stava 3. ovog člana žena može podnijeti (čl. 80 st. 4) -/
  | claimant80
  /-- Tužba iz st. 1. i 2. ovog člana (čl. 82 st. 3) -/
  | husband82
  /-- Tužba iz st. 1. i 2. ovog člana (čl. 83 st. 3) -/
  | mother83
  /-- Tužbu radi osporavanja očinstva iz stava 1. ovog člana (čl. 84 st. 2) -/
  | man84
  /-- Tužbu iz stava 1. ovog člana muškarac (čl. 85 st. 2) -/
  | recogniser85
  /-- Tužba iz stava 1. ovog člana (čl. 87 st. 2) -/
  | man87
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- who sues for what (čl. 73: "može podnijeti tužbu radi utvrđivanja materinstva") -/
  action : ActionKind
  /-- conceived by assisted fertilisation without the plaintiff's written consent (čl. 90 st. 2: "u postupku medicinski pomognute oplodnje dijete začeto sjemenom drugog muškarca, bez pisane saglasnosti muža") -/
  assisted : Bool
  deriving DecidableEq, Repr

/-- action = woman73, assisted = false -/
def a0 : Features := ⟨.woman73, false⟩
/-- action = woman73, assisted = true -/
def a1 : Features := ⟨.woman73, true⟩
/-- action = man74, assisted = false -/
def a2 : Features := ⟨.man74, false⟩
/-- action = man74, assisted = true -/
def a3 : Features := ⟨.man74, true⟩
/-- action = man76, assisted = false -/
def a4 : Features := ⟨.man76, false⟩
/-- action = man76, assisted = true -/
def a5 : Features := ⟨.man76, true⟩
/-- action = woman80, assisted = false -/
def a6 : Features := ⟨.woman80, false⟩
/-- action = woman80, assisted = true -/
def a7 : Features := ⟨.woman80, true⟩
/-- action = claimant80, assisted = false -/
def a8 : Features := ⟨.claimant80, false⟩
/-- action = claimant80, assisted = true -/
def a9 : Features := ⟨.claimant80, true⟩
/-- action = husband82, assisted = false -/
def a10 : Features := ⟨.husband82, false⟩
/-- action = husband82, assisted = true -/
def a11 : Features := ⟨.husband82, true⟩
/-- action = mother83, assisted = false -/
def a12 : Features := ⟨.mother83, false⟩
/-- action = mother83, assisted = true -/
def a13 : Features := ⟨.mother83, true⟩
/-- action = man84, assisted = false -/
def a14 : Features := ⟨.man84, false⟩
/-- action = man84, assisted = true -/
def a15 : Features := ⟨.man84, true⟩
/-- action = recogniser85, assisted = false -/
def a16 : Features := ⟨.recogniser85, false⟩
/-- action = recogniser85, assisted = true -/
def a17 : Features := ⟨.recogniser85, true⟩
/-- action = man87, assisted = false -/
def a18 : Features := ⟨.man87, false⟩
/-- action = man87, assisted = true -/
def a19 : Features := ⟨.man87, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the length of the subjective time limit. -/
inductive Outcome where
  /-- jedne godine -/
  | y
  /-- šest mjeseci -/
  | m
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 73, its own conditions: "Žena koja sebe smatra majkom djeteta može podnijeti tužbu radi utvrđivanja materinstva u roku od jedne godine od prijema obavijesti o tome da nije pribavljena saglasnost organa starateljstva, odnosno pristanak djeteta iz člana 60. ovog Zakona, a najkasnije do navršene 18. godine života djeteta." -/
def c73 : FRule Features Outcome :=
  ⟨"čl. 73", [⟨fun f => decide (f.action = .woman73), .always⟩], Outcome.y⟩
def g73 : FRule Features Outcome := c73
/-- čl. 74, its own conditions: "Muškarac koji sebe smatra ocem djeteta može podnijeti tužbu radi utvrđivanja materinstva u roku od šest mjeseci od dana saznanja za rođenje djeteta, a najkasnije do navršene 18. godine života djeteta." -/
def c74 : FRule Features Outcome :=
  ⟨"čl. 74", [⟨fun f => decide (f.action = .man74), .always⟩], Outcome.m⟩
def g74 : FRule Features Outcome := c74
/-- čl. 76 st. 2, its own conditions: "Muškarac koji sebe smatra ocem djeteta može podnijeti tužbu radi utvrđivanja očinstva u roku od jedne godine od prijema obavještenja o tome da nije dobiven pristanak majke i djeteta, odnosno saglasnost organa starateljstva iz čl. 62. i 63. ovog Zakona, a najkasnije do navršene 18. godine života djeteta." -/
def c76_2 : FRule Features Outcome :=
  ⟨"čl. 76 st. 2", [⟨fun f => decide (f.action = .man76), .always⟩], Outcome.y⟩
def g76_2 : FRule Features Outcome := c76_2
/-- čl. 80 st. 2, its own conditions: "Tužbu iz stava 1. ovog člana žena može podnijeti u roku od šest mjeseci od saznanja za činjenicu koja isključuje njeno materinstvo, a najkasnije do navršene 10. godine života djeteta." -/
def c80_2 : FRule Features Outcome :=
  ⟨"čl. 80 st. 2", [⟨fun f => decide (f.action = .woman80), .always⟩], Outcome.m⟩
def g80_2 : FRule Features Outcome := c80_2
/-- čl. 80 st. 4, its own conditions: "Tužbu iz stava 3. ovog člana žena može podnijeti u roku od šest mjeseci od saznanja da je ona majka djeteta, a najkasnije do navršene 10. godine života djeteta." -/
def c80_4 : FRule Features Outcome :=
  ⟨"čl. 80 st. 4", [⟨fun f => decide (f.action = .claimant80), .always⟩], Outcome.m⟩
def g80_4 : FRule Features Outcome := c80_4
/-- čl. 82 st. 3, its own conditions: "Tužba iz st. 1. i 2. ovog člana može se podnijeti u roku od jedne godine od dana saznanja za činjenicu koja dovodi u sumnju očinstvo." -/
def c82_3 : FRule Features Outcome :=
  ⟨"čl. 82 st. 3", [⟨fun f => decide (f.action = .husband82), .always⟩], Outcome.y⟩
/-- čl. 82 st. 3 as the grid takes it, minus its exceptions (čl. 90 st. 2: "Muž majke može osporavati očinstvo djeteta rođenog u braku ili u periodu do 300 dana od prestanka braka ako je u postupku medicinski pomognute oplodnje dijete začeto sjemenom drugog muškarca"). -/
def g82_3 : FRule Features Outcome := c82_3.minus [(fun f => decide (f.assisted = true))]
/-- čl. 83 st. 3, its own conditions: "Tužba iz st. 1. i 2. ovog člana može se podnijeti u roku od šest mjeseci od rođenja djeteta." -/
def c83_3 : FRule Features Outcome :=
  ⟨"čl. 83 st. 3", [⟨fun f => decide (f.action = .mother83), .always⟩], Outcome.m⟩
def g83_3 : FRule Features Outcome := c83_3
/-- čl. 84 st. 2, its own conditions: "Tužbu radi osporavanja očinstva iz stava 1. ovog člana može podnijeti u roku od jedne godine od dana rođenja djeteta." -/
def c84_2 : FRule Features Outcome :=
  ⟨"čl. 84 st. 2", [⟨fun f => decide (f.action = .man84), .always⟩], Outcome.y⟩
def g84_2 : FRule Features Outcome := c84_2
/-- čl. 85 st. 2, its own conditions: "Tužbu iz stava 1. ovog člana muškarac može podnijeti u roku od šest mjeseci od dana saznanja za činjenicu koja isključuje njegovo očinstvo." -/
def c85_2 : FRule Features Outcome :=
  ⟨"čl. 85 st. 2", [⟨fun f => decide (f.action = .recogniser85), .always⟩], Outcome.m⟩
def g85_2 : FRule Features Outcome := c85_2
/-- čl. 87 st. 2, its own conditions: "Tužba iz stava 1. ovog člana može se podnijeti u roku od godinu dana od upisa priznanja očinstva u matičnu knjigu rođenih." -/
def c87_2 : FRule Features Outcome :=
  ⟨"čl. 87 st. 2", [⟨fun f => decide (f.action = .man87), .always⟩], Outcome.y⟩
def g87_2 : FRule Features Outcome := c87_2
/-- čl. 90 st. 3, its own conditions: "Tužba radi osporavanja materinstva, odnosno očinstva, može se podnijeti u roku od šest mjeseci od dana saznanja za začeće djeteta na način iz st. 1., 2. i 3. ovog člana, a najkasnije do navršene 10. godine života djeteta." | "Tužba radi osporavanja materinstva, odnosno očinstva, može se podnijeti u roku od šest mjeseci od dana saznanja za začeće djeteta na način iz st. 1., 2. i 3. ovog člana, a najkasnije do navršene 10. godine života djeteta." -/
def c90_3 : FRule Features Outcome :=
  ⟨"čl. 90 st. 3", [⟨fun f => decide (f.action = .husband82) && decide (f.assisted = true), .always⟩, ⟨fun f => decide (f.action = .woman80) && decide (f.assisted = true), .always⟩], Outcome.m⟩
def g90_3 : FRule Features Outcome := c90_3

def rules : List (FRule Features Outcome) :=
  [g73, g74, g76_2, g80_2, g80_4, g82_3, g83_3, g84_2, g85_2, g87_2, g90_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: the listed actions. -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 73, its own conditions: "Žena koja sebe smatra majkom djeteta može podnijeti tužbu radi utvrđivanja materinstva u roku od jedne godine od prijema obavijesti o tome da nije pribavljena saglasnost organa starateljstva, odnosno pristanak djeteta iz člana 60. ovog Zakona, a najkasnije do navršene 18. godine života djeteta." -/
def c73 : FRule Features Outcome :=
  ⟨"čl. 73", [⟨fun f => decide (f.action = .woman73), .always⟩], Outcome.y⟩
def g73 : FRule Features Outcome := c73
/-- čl. 74, its own conditions: "Muškarac koji sebe smatra ocem djeteta može podnijeti tužbu radi utvrđivanja materinstva u roku od šest mjeseci od dana saznanja za rođenje djeteta, a najkasnije do navršene 18. godine života djeteta." -/
def c74 : FRule Features Outcome :=
  ⟨"čl. 74", [⟨fun f => decide (f.action = .man74), .always⟩], Outcome.m⟩
def g74 : FRule Features Outcome := c74
/-- čl. 76 st. 2, its own conditions: "Muškarac koji sebe smatra ocem djeteta može podnijeti tužbu radi utvrđivanja očinstva u roku od jedne godine od prijema obavještenja o tome da nije dobiven pristanak majke i djeteta, odnosno saglasnost organa starateljstva iz čl. 62. i 63. ovog Zakona, a najkasnije do navršene 18. godine života djeteta." -/
def c76_2 : FRule Features Outcome :=
  ⟨"čl. 76 st. 2", [⟨fun f => decide (f.action = .man76), .always⟩], Outcome.y⟩
def g76_2 : FRule Features Outcome := c76_2
/-- čl. 80 st. 2, its own conditions: "Tužbu iz stava 1. ovog člana žena može podnijeti u roku od šest mjeseci od saznanja za činjenicu koja isključuje njeno materinstvo, a najkasnije do navršene 10. godine života djeteta." -/
def c80_2 : FRule Features Outcome :=
  ⟨"čl. 80 st. 2", [⟨fun f => decide (f.action = .woman80), .always⟩], Outcome.m⟩
def g80_2 : FRule Features Outcome := c80_2
/-- čl. 80 st. 4, its own conditions: "Tužbu iz stava 3. ovog člana žena može podnijeti u roku od šest mjeseci od saznanja da je ona majka djeteta, a najkasnije do navršene 10. godine života djeteta." -/
def c80_4 : FRule Features Outcome :=
  ⟨"čl. 80 st. 4", [⟨fun f => decide (f.action = .claimant80), .always⟩], Outcome.m⟩
def g80_4 : FRule Features Outcome := c80_4
/-- čl. 82 st. 3, its own conditions: "Tužba iz st. 1. i 2. ovog člana može se podnijeti u roku od jedne godine od dana saznanja za činjenicu koja dovodi u sumnju očinstvo." -/
def c82_3 : FRule Features Outcome :=
  ⟨"čl. 82 st. 3", [⟨fun f => decide (f.action = .husband82), .always⟩], Outcome.y⟩
def g82_3 : FRule Features Outcome := c82_3
/-- čl. 83 st. 3, its own conditions: "Tužba iz st. 1. i 2. ovog člana može se podnijeti u roku od šest mjeseci od rođenja djeteta." -/
def c83_3 : FRule Features Outcome :=
  ⟨"čl. 83 st. 3", [⟨fun f => decide (f.action = .mother83), .always⟩], Outcome.m⟩
def g83_3 : FRule Features Outcome := c83_3
/-- čl. 84 st. 2, its own conditions: "Tužbu radi osporavanja očinstva iz stava 1. ovog člana može podnijeti u roku od jedne godine od dana rođenja djeteta." -/
def c84_2 : FRule Features Outcome :=
  ⟨"čl. 84 st. 2", [⟨fun f => decide (f.action = .man84), .always⟩], Outcome.y⟩
def g84_2 : FRule Features Outcome := c84_2
/-- čl. 85 st. 2, its own conditions: "Tužbu iz stava 1. ovog člana muškarac može podnijeti u roku od šest mjeseci od dana saznanja za činjenicu koja isključuje njegovo očinstvo." -/
def c85_2 : FRule Features Outcome :=
  ⟨"čl. 85 st. 2", [⟨fun f => decide (f.action = .recogniser85), .always⟩], Outcome.m⟩
def g85_2 : FRule Features Outcome := c85_2
/-- čl. 87 st. 2, its own conditions: "Tužba iz stava 1. ovog člana može se podnijeti u roku od godinu dana od upisa priznanja očinstva u matičnu knjigu rođenih." -/
def c87_2 : FRule Features Outcome :=
  ⟨"čl. 87 st. 2", [⟨fun f => decide (f.action = .man87), .always⟩], Outcome.y⟩
def g87_2 : FRule Features Outcome := c87_2
/-- čl. 90 st. 3, its own conditions: "Tužba radi osporavanja materinstva, odnosno očinstva, može se podnijeti u roku od šest mjeseci od dana saznanja za začeće djeteta na način iz st. 1., 2. i 3. ovog člana, a najkasnije do navršene 10. godine života djeteta." | "Tužba radi osporavanja materinstva, odnosno očinstva, može se podnijeti u roku od šest mjeseci od dana saznanja za začeće djeteta na način iz st. 1., 2. i 3. ovog člana, a najkasnije do navršene 10. godine života djeteta." -/
def c90_3 : FRule Features Outcome :=
  ⟨"čl. 90 st. 3", [⟨fun f => decide (f.action = .husband82) && decide (f.assisted = true), .always⟩, ⟨fun f => decide (f.action = .woman80) && decide (f.assisted = true), .always⟩], Outcome.m⟩
def g90_3 : FRule Features Outcome := c90_3

def rules : List (FRule Features Outcome) :=
  [g73, g74, g76_2, g80_2, g80_4, g82_3, g83_3, g84_2, g85_2, g87_2, g90_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: the listed actions. -/
def domain : Condition := .always

end Noexc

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

theorem text_reach_c73 : Text.g73.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g73.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c74 : Text.g74.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g74.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c76_2 : Text.g76_2.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g76_2.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c80_2 : Text.g80_2.Holds a6 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g80_2.cond a6) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c80_4 : Text.g80_4.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g80_4.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c82_3 : Text.g82_3.Holds a10 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g82_3.cond a10) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c83_3 : Text.g83_3.Holds a12 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g83_3.cond a12) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c84_2 : Text.g84_2.Holds a14 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g84_2.cond a14) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c85_2 : Text.g85_2.Holds a16 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g85_2.cond a16) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c87_2 : Text.g87_2.Holds a18 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g87_2.cond a18) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c90_3 : Text.g90_3.Holds a7 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g90_3.cond a7) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) = .none := by decide

/-- Noexc, a2: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) = .none := by decide

/-- Noexc, a3: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) = .none := by decide

/-- Noexc, a4: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_4 : checkOverlaps (Noexc.schedule.at a4) = .none := by decide

/-- Noexc, a5: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_5 : checkOverlaps (Noexc.schedule.at a5) = .none := by decide

/-- Noexc, a6: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_6 : checkOverlaps (Noexc.schedule.at a6) = .none := by decide

/-- Noexc, a7: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_7 : checkOverlaps (Noexc.schedule.at a7) = .none := by decide

/-- Noexc, a8: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_8 : checkOverlaps (Noexc.schedule.at a8) = .none := by decide

/-- Noexc, a9: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_9 : checkOverlaps (Noexc.schedule.at a9) = .none := by decide

/-- Noexc, a10: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_10 : checkOverlaps (Noexc.schedule.at a10) = .none := by decide

/-- Noexc, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_11 : checkOverlaps (Noexc.schedule.at a11) =
    .found [([], "čl. 82 st. 3", "čl. 90 st. 3"),
      ([], "čl. 90 st. 3", "čl. 82 st. 3")] := by decide

/-- Noexc, a12: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_12 : checkOverlaps (Noexc.schedule.at a12) = .none := by decide

/-- Noexc, a13: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_13 : checkOverlaps (Noexc.schedule.at a13) = .none := by decide

/-- Noexc, a14: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_14 : checkOverlaps (Noexc.schedule.at a14) = .none := by decide

/-- Noexc, a15: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_15 : checkOverlaps (Noexc.schedule.at a15) = .none := by decide

/-- Noexc, a16: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_16 : checkOverlaps (Noexc.schedule.at a16) = .none := by decide

/-- Noexc, a17: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_17 : checkOverlaps (Noexc.schedule.at a17) = .none := by decide

/-- Noexc, a18: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_18 : checkOverlaps (Noexc.schedule.at a18) = .none := by decide

/-- Noexc, a19: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_19 : checkOverlaps (Noexc.schedule.at a19) = .none := by decide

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

/-- Noexc, a12: every value of the domain has an outcome. -/
theorem noexc_gaps_12 : checkGaps (Noexc.schedule.at a12) Noexc.domain = .none := by decide

/-- Noexc, a13: every value of the domain has an outcome. -/
theorem noexc_gaps_13 : checkGaps (Noexc.schedule.at a13) Noexc.domain = .none := by decide

/-- Noexc, a14: every value of the domain has an outcome. -/
theorem noexc_gaps_14 : checkGaps (Noexc.schedule.at a14) Noexc.domain = .none := by decide

/-- Noexc, a15: every value of the domain has an outcome. -/
theorem noexc_gaps_15 : checkGaps (Noexc.schedule.at a15) Noexc.domain = .none := by decide

/-- Noexc, a16: every value of the domain has an outcome. -/
theorem noexc_gaps_16 : checkGaps (Noexc.schedule.at a16) Noexc.domain = .none := by decide

/-- Noexc, a17: every value of the domain has an outcome. -/
theorem noexc_gaps_17 : checkGaps (Noexc.schedule.at a17) Noexc.domain = .none := by decide

/-- Noexc, a18: every value of the domain has an outcome. -/
theorem noexc_gaps_18 : checkGaps (Noexc.schedule.at a18) Noexc.domain = .none := by decide

/-- Noexc, a19: every value of the domain has an outcome. -/
theorem noexc_gaps_19 : checkGaps (Noexc.schedule.at a19) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c73 : Noexc.g73.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g73.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c74 : Noexc.g74.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g74.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c76_2 : Noexc.g76_2.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g76_2.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c80_2 : Noexc.g80_2.Holds a6 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g80_2.cond a6) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c80_4 : Noexc.g80_4.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g80_4.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c82_3 : Noexc.g82_3.Holds a10 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g82_3.cond a10) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c83_3 : Noexc.g83_3.Holds a12 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g83_3.cond a12) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c84_2 : Noexc.g84_2.Holds a14 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g84_2.cond a14) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c85_2 : Noexc.g85_2.Holds a16 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g85_2.cond a16) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c87_2 : Noexc.g87_2.Holds a18 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g87_2.cond a18) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c90_3 : Noexc.g90_3.Holds a7 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g90_3.cond a7) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One action to establish or contest maternity or paternity that has a subjective time limit, by plaintiff and claim, and by whether the child was conceived by medically assisted fertilisation without the plaintiff's written consent (čl. 90). -/
structure ParentageAction where
  /-- who sues for what -/
  action : ActionKind
  /-- conceived by assisted fertilisation without the plaintiff's written consent -/
  assisted : Bool
  deriving DecidableEq, Repr

/-- The measures of a `ParentageAction`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading ParentageAction where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.woman73, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `ParentageAction`. -/
def feat (s : ParentageAction) : Features := ⟨s.action, s.assisted⟩

/-- čl. 82 st. 3, a duty with its exceptions čl. 90 st. 2. -/
abbrev n_c82_3 : Norm ParentageAction Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 82 st. 3") Text.c82_3 [(src "čl. 90 st. 2", fun f => decide (f.assisted = true))]

/-- čl. 90 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c90_3 : Norm ParentageAction Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 90 st. 3") Text.c90_3 []

/-- Without the exceptions čl. 82 st. 3 and čl. 90 st. 3 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c82_3_c90_3 : ∀ s, ¬ Collide n_c82_3 n_c90_3 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.FbihPz73
