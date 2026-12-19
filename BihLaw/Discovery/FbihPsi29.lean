import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihPsi29

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-psi-29.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o polaganju stručnih ispita (41/18) čl. 4 st. 1 and čl. 29 st. 1–3: which parts of the professional examination a candidate sits, by the examinations already passed and the degree acquired since.

* act: Pravilnik o polaganju stručnih ispita iz oblasti arhitekture, građevinarstva, elektrotehnike, mašinstva i saobraćaja, Službene novine Federacije BiH 41/18, 77/19, 1/22, 76/22; jurisdiction `fbih`, rank `bylaw`;
  version: 41/18 with 77/19, 1/22 and 76/22 applied (čl. 29 st. 3 as replaced by 76/22); not an official consolidated text.
* situation: A candidate who applies to the Federal Ministry of Physical Planning to sit the professional examination (čl. 6), by four yes/no facts: whether, after passing the professional examination, the candidate acquired a higher degree (čl. 29 st. 1); whether the candidate passed the professional examination in a field (čl. 29 st. 2); whether the application is for another field or another department of the same field (čl. 29 st. 2); and whether the candidate passed the stručni upravni ispit, the ispit općeg znanja or a professional examination before other bodies in BiH (čl. 29 st. 3). The features are independent here; which combinations occur is read by hand (readings).
* measures: .
* feature `visaSprema` (yes/no): kandidat je poslije položenog stručnog ispita stekao viši stepen stručne spreme (čl. 29 st. 1) (čl. 29 st. 1: "Kandidat koji je poslije položenog stručnog ispita stekao viši stepen stručne spreme").
* feature `polozioOblast` (yes/no): kandidat je položio stručni ispit iz određene oblasti (čl. 29 st. 2) (čl. 29 st. 2: "Kandidat koji je položio stručni ispit iz određene oblasti").
* feature `drugaOblast` (yes/no): zahtjev je za polaganje stručnog ispita iz druge oblasti ili drugog odsjeka iste oblasti (čl. 29 st. 2) (čl. 29 st. 2: "koji podnese zahtjev za polaganje stručnog ispita iz druge oblasti ili drugog odsjeka iste oblasti").
* feature `drugiOrgani` (yes/no): kandidat je položio stručni upravni ispit, ispit općeg znanja ili stručni ispit pred drugim organima u Bosni i Hercegovini (čl. 29 st. 3) (čl. 29 st. 3: "Kandidat koji je položio stručni upravni ispit, ispit općeg znanja ili stručni ispit pred drugim organima u Bosni i Hercegovini").
* the search runs once per feature assignment (16, `assignments`), each a threshold grid.
* no gap search: čl. 4 st. 1 gives every candidate the whole examination (a written and an oral part, the oral part special and general, čl. 5 st. 1), so every assignment has an outcome and a gap search would find none.
* reading: The outcome is the scope of the examination the candidate sits on one application, read as exclusive values (Outcomes.exact): the whole examination of čl. 4 st. 1 and čl. 5 st. 1 (written part; oral part, special and general); only the special part (čl. 29 st. 1 and 2: 'polaže samo posebni dio', which čl. 26 odjeljak 3 A calls the defence of the written paper, so no general part at all); and the examination with the general part limited to the laws on spatial planning and building (čl. 29 st. 3: 'polaže opći dio ispita samo u dijelu …', which reduces only the general part and so leaves the written paper and its defence to be sat). Sitting no general part and sitting part of it exclude each other.
* reading: 'polaže' in čl. 29 st. 1–3 is read as fixing what the candidate sits (the extraction calls st. 1 and 2 permissions and st. 3 an obligation; the words are the same indicative 'polaže' in all three, without 'može'), so the schedule uses fixed outcomes, not stances. Read as three reliefs a candidate may claim cumulatively, the collisions of st. 3 with st. 1 and 2 would disappear; that reading is not in the text and is written in the finding.
* reading: čl. 29 st. 3 (76/22) covers an application 'za polaganje stručnog ispita ili stručnog ispita drugog odsjeka iste oblasti', so it does not need the feature drugaOblast: it applies to a first application and to one for another department alike.
* reading: visaSprema is one fact ('poslije položenog stručnog ispita stekao viši stepen stručne spreme'); the purpose words 'da bi mogao obavljati poslove uslovljene tim stepenom' are read as describing why such a candidate applies, not as a further condition the grid could test.
* not modelled (unsupported): čl. 27 st. 1, "Od polaganja stručnog ispita oslobađaju se doktori nauka i magistri nauka u oblasti planiranja prostora i građenja": an exemption from the whole examination decided by the Ministry on request (čl. 27 st. 2, čl. 28): a candidate exempted does not apply under čl. 6, so it is not a scope of an application; read by hand, and against the law's čl. 30 st. 3 in the record (another act).
* not modelled (unsupported): čl. 2, "sa najmanje jednom godinom radnog iskustva na poslovima i zadacima iz struke": who may sit the examination at all (degrees and one year of experience; st. 2 the commission's opinion): an admission condition, not a scope of the examination; one rule with one threshold and no other rule on the measure, read by hand.
* not modelled (unsupported): čl. 21, "ima pravo polagati popravni ispit iz općeg dijela ispita u narednom ispitnom roku": the resit of the general part after a failed one, in the next examination term: a scope of a later sitting, conditioned on the result of the first, not of the application the features describe.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihPsi29

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o polaganju stručnih ispita iz oblasti arhitekture, građevinarstva, elektrotehnike, mašinstva i saobraćaja (Službene novine Federacije BiH 41/18, 77/19, 1/22, 76/22). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o polaganju stručnih ispita iz oblasti arhitekture, građevinarstva, elektrotehnike, mašinstva i saobraćaja",
    gazette := "Službene novine Federacije BiH 41/18, 77/19, 1/22, 76/22", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- kandidat je poslije položenog stručnog ispita stekao viši stepen stručne spreme (čl. 29 st. 1) (čl. 29 st. 1: "Kandidat koji je poslije položenog stručnog ispita stekao viši stepen stručne spreme") -/
  visaSprema : Bool
  /-- kandidat je položio stručni ispit iz određene oblasti (čl. 29 st. 2) (čl. 29 st. 2: "Kandidat koji je položio stručni ispit iz određene oblasti") -/
  polozioOblast : Bool
  /-- zahtjev je za polaganje stručnog ispita iz druge oblasti ili drugog odsjeka iste oblasti (čl. 29 st. 2) (čl. 29 st. 2: "koji podnese zahtjev za polaganje stručnog ispita iz druge oblasti ili drugog odsjeka iste oblasti") -/
  drugaOblast : Bool
  /-- kandidat je položio stručni upravni ispit, ispit općeg znanja ili stručni ispit pred drugim organima u Bosni i Hercegovini (čl. 29 st. 3) (čl. 29 st. 3: "Kandidat koji je položio stručni upravni ispit, ispit općeg znanja ili stručni ispit pred drugim organima u Bosni i Hercegovini") -/
  drugiOrgani : Bool
  deriving DecidableEq, Repr

/-- visaSprema = false, polozioOblast = false, drugaOblast = false, drugiOrgani = false -/
def a0 : Features := ⟨false, false, false, false⟩
/-- visaSprema = false, polozioOblast = false, drugaOblast = false, drugiOrgani = true -/
def a1 : Features := ⟨false, false, false, true⟩
/-- visaSprema = false, polozioOblast = false, drugaOblast = true, drugiOrgani = false -/
def a2 : Features := ⟨false, false, true, false⟩
/-- visaSprema = false, polozioOblast = false, drugaOblast = true, drugiOrgani = true -/
def a3 : Features := ⟨false, false, true, true⟩
/-- visaSprema = false, polozioOblast = true, drugaOblast = false, drugiOrgani = false -/
def a4 : Features := ⟨false, true, false, false⟩
/-- visaSprema = false, polozioOblast = true, drugaOblast = false, drugiOrgani = true -/
def a5 : Features := ⟨false, true, false, true⟩
/-- visaSprema = false, polozioOblast = true, drugaOblast = true, drugiOrgani = false -/
def a6 : Features := ⟨false, true, true, false⟩
/-- visaSprema = false, polozioOblast = true, drugaOblast = true, drugiOrgani = true -/
def a7 : Features := ⟨false, true, true, true⟩
/-- visaSprema = true, polozioOblast = false, drugaOblast = false, drugiOrgani = false -/
def a8 : Features := ⟨true, false, false, false⟩
/-- visaSprema = true, polozioOblast = false, drugaOblast = false, drugiOrgani = true -/
def a9 : Features := ⟨true, false, false, true⟩
/-- visaSprema = true, polozioOblast = false, drugaOblast = true, drugiOrgani = false -/
def a10 : Features := ⟨true, false, true, false⟩
/-- visaSprema = true, polozioOblast = false, drugaOblast = true, drugiOrgani = true -/
def a11 : Features := ⟨true, false, true, true⟩
/-- visaSprema = true, polozioOblast = true, drugaOblast = false, drugiOrgani = false -/
def a12 : Features := ⟨true, true, false, false⟩
/-- visaSprema = true, polozioOblast = true, drugaOblast = false, drugiOrgani = true -/
def a13 : Features := ⟨true, true, false, true⟩
/-- visaSprema = true, polozioOblast = true, drugaOblast = true, drugiOrgani = false -/
def a14 : Features := ⟨true, true, true, false⟩
/-- visaSprema = true, polozioOblast = true, drugaOblast = true, drugiOrgani = true -/
def a15 : Features := ⟨true, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15], fun f => by cases f with | mk x0 x1 x2 x3 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> decide⟩

/-- which parts of the professional examination the candidate sits on this application. -/
inductive Outcome where
  /-- pismenog i usmenog dijela -/
  | cijeli
  /-- samo posebni dio -/
  | samoPosebni
  /-- opći dio ispita samo u dijelu -/
  | dioOpceg
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 4 st. 1, its own conditions: "Ispit se sastoji od pismenog i usmenog dijela." -/
def c4_1 : FRule Features Outcome :=
  ⟨"čl. 4 st. 1", [⟨fun _ => true, .always⟩], Outcome.cijeli⟩
def g4_1 : FRule Features Outcome := c4_1
/-- čl. 29 st. 1, its own conditions: "Kandidat koji je poslije položenog stručnog ispita stekao viši stepen stručne spreme da bi mogao obavljati poslove uslovljene tim stepenom stručne spreme, polaže samo posebni dio ispita." -/
def c29_1 : FRule Features Outcome :=
  ⟨"čl. 29 st. 1", [⟨fun f => decide (f.visaSprema = true), .always⟩], Outcome.samoPosebni⟩
def g29_1 : FRule Features Outcome := c29_1
/-- čl. 29 st. 2, its own conditions: "Kandidat koji je položio stručni ispit iz određene oblasti i koji podnese zahtjev za polaganje stručnog ispita iz druge oblasti ili drugog odsjeka iste oblasti, polaže samo posebni dio stručnog ispita." -/
def c29_2 : FRule Features Outcome :=
  ⟨"čl. 29 st. 2", [⟨fun f => decide (f.polozioOblast = true) && decide (f.drugaOblast = true), .always⟩], Outcome.samoPosebni⟩
def g29_2 : FRule Features Outcome := c29_2
/-- čl. 29 st. 3, its own conditions: "Kandidat koji je položio stručni upravni ispit, ispit općeg znanja ili stručni ispit pred drugim organima u Bosni i Hercegovini i koji podnese zahtjev ovom federalnom ministarstvu za polaganje stručnog ispita ili stručnog ispita drugog odsjeka iste oblasti polaže opći dio ispita samo u dijelu koji se odnosi na odredbe zakona iz nadležnosti ministarstva koji se odnose na oblast prostornog uređenja i građenja." -/
def c29_3 : FRule Features Outcome :=
  ⟨"čl. 29 st. 3", [⟨fun f => decide (f.drugiOrgani = true), .always⟩], Outcome.dioOpceg⟩
def g29_3 : FRule Features Outcome := c29_3

def rules : List (FRule Features Outcome) :=
  [g4_1, g29_1, g29_2, g29_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 4 st. 1", "čl. 29 st. 3"),
      ([], "čl. 29 st. 3", "čl. 4 st. 1")] := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 4 st. 1", "čl. 29 st. 3"),
      ([], "čl. 29 st. 3", "čl. 4 st. 1")] := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) =
    .found [([], "čl. 4 st. 1", "čl. 29 st. 3"),
      ([], "čl. 29 st. 3", "čl. 4 st. 1")] := by decide

/-- Text, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) =
    .found [([], "čl. 4 st. 1", "čl. 29 st. 2"),
      ([], "čl. 29 st. 2", "čl. 4 st. 1")] := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([], "čl. 4 st. 1", "čl. 29 st. 2"),
      ([], "čl. 4 st. 1", "čl. 29 st. 3"),
      ([], "čl. 29 st. 2", "čl. 4 st. 1"),
      ([], "čl. 29 st. 2", "čl. 29 st. 3"),
      ([], "čl. 29 st. 3", "čl. 4 st. 1"),
      ([], "čl. 29 st. 3", "čl. 29 st. 2")] := by decide

/-- Text, a8: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) =
    .found [([], "čl. 4 st. 1", "čl. 29 st. 1"),
      ([], "čl. 29 st. 1", "čl. 4 st. 1")] := by decide

/-- Text, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) =
    .found [([], "čl. 4 st. 1", "čl. 29 st. 1"),
      ([], "čl. 4 st. 1", "čl. 29 st. 3"),
      ([], "čl. 29 st. 1", "čl. 4 st. 1"),
      ([], "čl. 29 st. 1", "čl. 29 st. 3"),
      ([], "čl. 29 st. 3", "čl. 4 st. 1"),
      ([], "čl. 29 st. 3", "čl. 29 st. 1")] := by decide

/-- Text, a10: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) =
    .found [([], "čl. 4 st. 1", "čl. 29 st. 1"),
      ([], "čl. 29 st. 1", "čl. 4 st. 1")] := by decide

/-- Text, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) =
    .found [([], "čl. 4 st. 1", "čl. 29 st. 1"),
      ([], "čl. 4 st. 1", "čl. 29 st. 3"),
      ([], "čl. 29 st. 1", "čl. 4 st. 1"),
      ([], "čl. 29 st. 1", "čl. 29 st. 3"),
      ([], "čl. 29 st. 3", "čl. 4 st. 1"),
      ([], "čl. 29 st. 3", "čl. 29 st. 1")] := by decide

/-- Text, a12: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) =
    .found [([], "čl. 4 st. 1", "čl. 29 st. 1"),
      ([], "čl. 29 st. 1", "čl. 4 st. 1")] := by decide

/-- Text, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) =
    .found [([], "čl. 4 st. 1", "čl. 29 st. 1"),
      ([], "čl. 4 st. 1", "čl. 29 st. 3"),
      ([], "čl. 29 st. 1", "čl. 4 st. 1"),
      ([], "čl. 29 st. 1", "čl. 29 st. 3"),
      ([], "čl. 29 st. 3", "čl. 4 st. 1"),
      ([], "čl. 29 st. 3", "čl. 29 st. 1")] := by decide

/-- Text, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) =
    .found [([], "čl. 4 st. 1", "čl. 29 st. 1"),
      ([], "čl. 4 st. 1", "čl. 29 st. 2"),
      ([], "čl. 29 st. 1", "čl. 4 st. 1"),
      ([], "čl. 29 st. 2", "čl. 4 st. 1")] := by decide

/-- Text, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) =
    .found [([], "čl. 4 st. 1", "čl. 29 st. 1"),
      ([], "čl. 4 st. 1", "čl. 29 st. 2"),
      ([], "čl. 4 st. 1", "čl. 29 st. 3"),
      ([], "čl. 29 st. 1", "čl. 4 st. 1"),
      ([], "čl. 29 st. 1", "čl. 29 st. 3"),
      ([], "čl. 29 st. 2", "čl. 4 st. 1"),
      ([], "čl. 29 st. 2", "čl. 29 st. 3"),
      ([], "čl. 29 st. 3", "čl. 4 st. 1"),
      ([], "čl. 29 st. 3", "čl. 29 st. 1"),
      ([], "čl. 29 st. 3", "čl. 29 st. 2")] := by decide

theorem text_reach_c4_1 : Text.g4_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g4_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c29_1 : Text.g29_1.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g29_1.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c29_2 : Text.g29_2.Holds a6 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g29_2.cond a6) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c29_3 : Text.g29_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g29_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A candidate who applies to the Federal Ministry of Physical Planning to sit the professional examination (čl. 6), by four yes/no facts: whether, after passing the professional examination, the candidate acquired a higher degree (čl. 29 st. 1); whether the candidate passed the professional examination in a field (čl. 29 st. 2); whether the application is for another field or another department of the same field (čl. 29 st. 2); and whether the candidate passed the stručni upravni ispit, the ispit općeg znanja or a professional examination before other bodies in BiH (čl. 29 st. 3). The features are independent here; which combinations occur is read by hand (readings). -/
structure Candidate where
  /-- kandidat je poslije položenog stručnog ispita stekao viši stepen stručne spreme (čl. 29 st. 1) -/
  visaSprema : Bool
  /-- kandidat je položio stručni ispit iz određene oblasti (čl. 29 st. 2) -/
  polozioOblast : Bool
  /-- zahtjev je za polaganje stručnog ispita iz druge oblasti ili drugog odsjeka iste oblasti (čl. 29 st. 2) -/
  drugaOblast : Bool
  /-- kandidat je položio stručni upravni ispit, ispit općeg znanja ili stručni ispit pred drugim organima u Bosni i Hercegovini (čl. 29 st. 3) -/
  drugiOrgani : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Candidate`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Candidate where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Candidate`. -/
def feat (s : Candidate) : Features := ⟨s.visaSprema, s.polozioOblast, s.drugaOblast, s.drugiOrgani⟩

/-- čl. 4 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c4_1 : Norm Candidate Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 4 st. 1") Text.c4_1 []

/-- čl. 29 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c29_3 : Norm Candidate Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 29 st. 3") Text.c29_3 []

/-- čl. 29 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c29_2 : Norm Candidate Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 29 st. 2") Text.c29_2 []

/-- čl. 29 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c29_1 : Norm Candidate Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 29 st. 1") Text.c29_1 []

theorem collide_c4_1_c29_3 : Collide n_c4_1 n_c29_3 ⟨false, false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 29 st. 3 is strictly narrower than čl. 4 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c4_1_c29_3 : Settled n_c29_3 n_c4_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c4_1_c29_3 : ¬ GenuineConflict n_c4_1 n_c29_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c4_1_c29_3)

theorem collide_c4_1_c29_2 : Collide n_c4_1 n_c29_2 ⟨false, true, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 29 st. 2 is strictly narrower than čl. 4 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c4_1_c29_2 : Settled n_c29_2 n_c4_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c4_1_c29_2 : ¬ GenuineConflict n_c4_1 n_c29_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c4_1_c29_2)

theorem collide_c29_2_c29_3 : Collide n_c29_2 n_c29_3 ⟨false, true, true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 29 st. 2 only, one under čl. 29 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c29_2_c29_3 : GenuineConflictAt n_c29_2 n_c29_3 ⟨false, true, true, true⟩ :=
  ⟨collide_c29_2_c29_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c4_1_c29_1 : Collide n_c4_1 n_c29_1 ⟨true, false, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 29 st. 1 is strictly narrower than čl. 4 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c4_1_c29_1 : Settled n_c29_1 n_c4_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c4_1_c29_1 : ¬ GenuineConflict n_c4_1 n_c29_1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c4_1_c29_1)

theorem collide_c29_1_c29_3 : Collide n_c29_1 n_c29_3 ⟨true, false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 29 st. 1 only, one under čl. 29 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c29_1_c29_3 : GenuineConflictAt n_c29_1 n_c29_3 ⟨true, false, false, true⟩ :=
  ⟨collide_c29_1_c29_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihPsi29
