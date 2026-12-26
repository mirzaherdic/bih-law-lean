import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZzhZor38

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zzh-zor-38.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Zapadnohercegovački kanton Zakon o radu čl. 38 st. 3–4: overtime of minors, pregnant workers and parents of young children, by the child's age and the worker's written consent.

* act: Zakon o radu, Narodne novine Županije Zapadnohercegovačke 11/17, 23/25; jurisdiction `canton-zapadnohercegovacki`, rank `law`;
  version: 11/17 with 23/25 applied by hand (MH-1884); čl. 38 is unchanged since 11/17.
* situation: A worker asked to work overtime (čl. 38 st. 1), by the worker's category of st. 3 and 4 (a minor, a pregnant worker, a mother or adoptive parent, a single parent or a person the child is entrusted to, or another worker), the age of the worker's child in completed years of life, and whether the worker gave the written statement of voluntary consent of st. 4.
* measures: dob djeteta (godina života) (godina; čl. 38 st. 3: "majci odnosno usvojitelju djeteta do tri godine života").
* feature `category` (`maloljetni` (maloljetnom radniku), `trudnica` (trudnici), `majka` (majci odnosno usvojitelju djeteta), `samohrani` (samohranom roditelju, samohranom usvojitelju i osobi kojoj je na temelju rješenja mjerodavnog tijela dijete povjereno na čuvanje i odgoj), `ostali` (radnik)): kategorija radnika iz st. 3 i 4 (čl. 38 st. 3: "Nije dozvoljen prekovremeni rad maloljetnom radniku, trudnici, majci odnosno usvojitelju djeteta").
* feature `consent` (yes/no): radnik je dao pisanu izjavu o dragovoljnom pristanku na prekovremeni rad (čl. 38 st. 4: "ako da pisanu izjavu o dragovoljnom pristanku na takav rad").
* the search runs once per feature assignment (10, `assignments`), each a threshold grid.
* no gap search: st. 3 and 4 speak of the protected categories only; the overtime of every other worker rests on st. 1, whose conditions are open terms ('više sile', 'drugim sličnim slučajevima neophodne potrebe'), so a gap search would list only the other workers, whom st. 1 governs.
* reading: The child's age in completed years of life; 'do tri godine života' and 'do šest godina života djeteta' are read inclusively ('do', as the method reads it). st. 3 and st. 4 use the same words for the same persons, so another reading of 'do' moves both alike and cannot create or remove a collision.
* reading: The categories are one enum: a worker who falls in two (a pregnant single mother) is sorted into one of them; st. 3 and st. 4 give each listed category the same treatment except the minor, whom st. 4 leaves out, so the order does not change the result. 'Majci odnosno usvojitelju' is one category, as is the list of single parents and persons the child is entrusted to.
* reading: The outcome is whether the worker may work overtime: a prohibition (st. 3, 'Nije dozvoljen') and a permission (st. 4, 'može raditi prekovremeno') of the same overtime clash (Outcomes.exact).
* reading: The text is that of the FBiH Zakon o radu čl. 38 (schedule fbih-zor-38); its collision, BIH-0055, was rejected as settled by lex specialis: st. 4 speaks of the same persons with one condition more. The Kanton 10 law has the same text (schedule k10-zor-38, same verdict).
* not modelled (unsupported): čl. 38 st. 1, "U slučaju više sile (požar, potres, poplava) i iznenadnog povećanja opsega posla, kao i u drugim sličnim slučajevima neophodne potrebe, radnik je, na zahtjev poslodavca, obvezan raditi dulje od punog radnog vremena (prekovremeni rad), a najviše do osam sati tjedno.": the duty to work overtime on the employer's request under open terms ('više sile', 'neophodne potrebe') and its weekly ceiling ('najviše do osam sati tjedno'): another measure (weekly hours) than the child's age, and a duty whose conditions the grid cannot decide; whether st. 3 is an exception to it is read by hand, not searched.
* not modelled (unsupported): čl. 38 st. 2, "Ako prekovremeni rad radnika traje dulje od tri tjedna neprekidno ili više od 10 tjedana tijekom kalendarske godine, o prekovremenom radu poslodavac obavještava mjerodavnu inspekciju rada.": a duty to inform the inspectorate after three weeks without a break or ten weeks in a year: another conduct (a notice), counted in weeks, which cannot clash with the allowance or prohibition of overtime.
* not modelled (unsupported): čl. 38 st. 5, "Inspekcija rada zabranit će prekovremeni rad uveden suprotno stavku (1) do (4) ovoga članka.": the inspectorate's duty to forbid overtime introduced against st. 1–4: it follows the outcome of the other paragraphs and adds no condition.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZzhZor38

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o radu (Narodne novine Županije Zapadnohercegovačke 11/17, 23/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Županije Zapadnohercegovačke 11/17, 23/25", article }

/-- kategorija radnika iz st. 3 i 4 (čl. 38 st. 3: "Nije dozvoljen prekovremeni rad maloljetnom radniku, trudnici, majci odnosno usvojitelju djeteta"). -/
inductive Category where
  /-- maloljetnom radniku (čl. 38 st. 3) -/
  | maloljetni
  /-- trudnici (čl. 38 st. 3) -/
  | trudnica
  /-- majci odnosno usvojitelju djeteta (čl. 38 st. 3) -/
  | majka
  /-- samohranom roditelju, samohranom usvojitelju i osobi kojoj je na temelju rješenja mjerodavnog tijela dijete povjereno na čuvanje i odgoj (čl. 38 st. 3) -/
  | samohrani
  /-- radnik (čl. 38 st. 1) -/
  | ostali
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- kategorija radnika iz st. 3 i 4 (čl. 38 st. 3: "Nije dozvoljen prekovremeni rad maloljetnom radniku, trudnici, majci odnosno usvojitelju djeteta") -/
  category : Category
  /-- radnik je dao pisanu izjavu o dragovoljnom pristanku na prekovremeni rad (čl. 38 st. 4: "ako da pisanu izjavu o dragovoljnom pristanku na takav rad") -/
  consent : Bool
  deriving DecidableEq, Repr

/-- category = maloljetni, consent = false -/
def a0 : Features := ⟨.maloljetni, false⟩
/-- category = maloljetni, consent = true -/
def a1 : Features := ⟨.maloljetni, true⟩
/-- category = trudnica, consent = false -/
def a2 : Features := ⟨.trudnica, false⟩
/-- category = trudnica, consent = true -/
def a3 : Features := ⟨.trudnica, true⟩
/-- category = majka, consent = false -/
def a4 : Features := ⟨.majka, false⟩
/-- category = majka, consent = true -/
def a5 : Features := ⟨.majka, true⟩
/-- category = samohrani, consent = false -/
def a6 : Features := ⟨.samohrani, false⟩
/-- category = samohrani, consent = true -/
def a7 : Features := ⟨.samohrani, true⟩
/-- category = ostali, consent = false -/
def a8 : Features := ⟨.ostali, false⟩
/-- category = ostali, consent = true -/
def a9 : Features := ⟨.ostali, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- whether the worker may work overtime. -/
inductive Outcome where
  /-- Nije dozvoljen prekovremeni rad -/
  | zabranjen
  /-- može raditi prekovremeno -/
  | dozvoljen
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "dob djeteta (godina života)", unit := "godina" }]

/-- čl. 38 st. 3, its own conditions: "Nije dozvoljen prekovremeni rad maloljetnom radniku" | "Nije dozvoljen prekovremeni rad maloljetnom radniku, trudnici" | "Nije dozvoljen prekovremeni rad maloljetnom radniku, trudnici, majci odnosno usvojitelju djeteta do tri godine života" | "Nije dozvoljen prekovremeni rad maloljetnom radniku, trudnici, majci odnosno usvojitelju djeteta do tri godine života, kao i samohranom roditelju, samohranom usvojitelju i osobi kojoj je na temelju rješenja mjerodavnog tijela dijete povjereno na čuvanje i odgoj, do šest godina života djeteta." -/
def c38_3 : FRule Features Outcome :=
  ⟨"čl. 38 st. 3", [⟨fun f => decide (f.category = .maloljetni), .always⟩, ⟨fun f => decide (f.category = .trudnica), .always⟩, ⟨fun f => decide (f.category = .majka), (.atom (.cmp 0 .le 3 "godina"))⟩, ⟨fun f => decide (f.category = .samohrani), (.atom (.cmp 0 .le 6 "godina"))⟩], Outcome.zabranjen⟩
def g38_3 : FRule Features Outcome := c38_3
/-- čl. 38 st. 4, its own conditions: "Trudnica, majka, odnosno usvojitelj djeteta do tri godine života, kao i samohrani roditelj, samohrani usvojitelj i osoba kojoj je na temelju rješenja mjerodavnog tijela dijete povjereno na čuvanje i odgoj, do šest godina života djeteta, može raditi prekovremeno ako da pisanu izjavu o dragovoljnom pristanku na takav rad." | "Trudnica, majka, odnosno usvojitelj djeteta do tri godine života, kao i samohrani roditelj, samohrani usvojitelj i osoba kojoj je na temelju rješenja mjerodavnog tijela dijete povjereno na čuvanje i odgoj, do šest godina života djeteta, može raditi prekovremeno ako da pisanu izjavu o dragovoljnom pristanku na takav rad." | "Trudnica, majka, odnosno usvojitelj djeteta do tri godine života, kao i samohrani roditelj, samohrani usvojitelj i osoba kojoj je na temelju rješenja mjerodavnog tijela dijete povjereno na čuvanje i odgoj, do šest godina života djeteta, može raditi prekovremeno ako da pisanu izjavu o dragovoljnom pristanku na takav rad." -/
def c38_4 : FRule Features Outcome :=
  ⟨"čl. 38 st. 4", [⟨fun f => decide (f.category = .trudnica) && decide (f.consent = true), .always⟩, ⟨fun f => decide (f.category = .majka) && decide (f.consent = true), (.atom (.cmp 0 .le 3 "godina"))⟩, ⟨fun f => decide (f.category = .samohrani) && decide (f.consent = true), (.atom (.cmp 0 .le 6 "godina"))⟩], Outcome.dozvoljen⟩
def g38_4 : FRule Features Outcome := c38_4

def rules : List (FRule Features Outcome) :=
  [g38_3, g38_4]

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
    .found [([0], "čl. 38 st. 3", "čl. 38 st. 4"),
      ([0], "čl. 38 st. 4", "čl. 38 st. 3")] := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) =
    .found [([0], "čl. 38 st. 3", "čl. 38 st. 4"),
      ([0], "čl. 38 st. 4", "čl. 38 st. 3")] := by decide

/-- Text, a6: no two rules give different outcomes for any value. -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) = .none := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([0], "čl. 38 st. 3", "čl. 38 st. 4"),
      ([0], "čl. 38 st. 4", "čl. 38 st. 3")] := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

/-- Text, a9: no two rules give different outcomes for any value. -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) = .none := by decide

theorem text_reach_c38_3 : Text.g38_3.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g38_3.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c38_4 : Text.g38_4.Holds a3 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g38_4.cond a3) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A worker asked to work overtime (čl. 38 st. 1), by the worker's category of st. 3 and 4 (a minor, a pregnant worker, a mother or adoptive parent, a single parent or a person the child is entrusted to, or another worker), the age of the worker's child in completed years of life, and whether the worker gave the written statement of voluntary consent of st. 4. -/
structure OvertimeRequest where
  /-- kategorija radnika iz st. 3 i 4 -/
  category : Category
  /-- radnik je dao pisanu izjavu o dragovoljnom pristanku na prekovremeni rad -/
  consent : Bool
  /-- dob djeteta (godina života), in godina -/
  childAge : Nat
  deriving DecidableEq, Repr

/-- The measures of a `OvertimeRequest`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading OvertimeRequest where
  measures := Text.measures
  read s _ := s.childAge
  build x := ⟨.maloljetni, false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `OvertimeRequest`. -/
def feat (s : OvertimeRequest) : Features := ⟨s.category, s.consent⟩

/-- čl. 38 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c38_3 : Norm OvertimeRequest Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 38 st. 3") Text.c38_3 []

/-- čl. 38 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c38_4 : Norm OvertimeRequest Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 38 st. 4") Text.c38_4 []

theorem collide_c38_3_c38_4 : Collide n_c38_3 n_c38_4 ⟨.trudnica, true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 38 st. 4 is strictly narrower than čl. 38 st. 3 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c38_3_c38_4 : Settled n_c38_4 n_c38_3 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.maloljetni, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c38_3_c38_4 : ¬ GenuineConflict n_c38_3 n_c38_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c38_3_c38_4)

end BihLaw.Discovery.ZzhZor38
