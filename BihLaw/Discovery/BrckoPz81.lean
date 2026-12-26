import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BrckoPz81

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/brcko-pz-81.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Brčko Porodični zakon čl. 81 st. 1 and 3: the adopter's age and the difference in age to the adoptee.

* act: Porodični zakon Brčko distrikta Bosne i Hercegovine, Službeni glasnik Brčko distrikta BiH 23/07; jurisdiction `brcko`, rank `law`;
  version: 23/07, not amended.
* situation: One person who wants to adopt one child, by age, by the difference in age and by whether personally justified reasons (st. 3) exist. Joint adoption (st. 2) is left out.
* measures: the adopter's age in years (godina; čl. 81 st. 1: "osoba koja je u životnoj dobi od 25 do 45 godina"); years the adopter is older than the adoptee (godina; čl. 81 st. 1: "starija od usvojenika najmanje 18 godina").
* feature `reasons` (yes/no): personally justified reasons exist (st. 3) (čl. 81 st. 3: "Ako postoje lično opravdani razlozi").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: st. 1 and 3 say who may adopt; that others may not is the sense of the list, so a hole in the grid (under 25) is no gap.
* exception read: čl. 81 st. 1 (a contrario) does not apply where reasons = true (čl. 81 st. 3: "usvojitelj može biti i osoba starija od 45 godina"): st. 3 says that also a person older than 45 may adopt where such reasons exist
* reading: Age is counted in completed years, 'od 25 do 45' including both ends.
* reading: The least difference of 18 years is not repeated in st. 3; the rule for st. 3 is encoded without it.
* not modelled (unsupported): čl. 81 st. 3, "ne smije biti veća od 45 godina": the paragraph has the number 45 twice with different endpoints, which the tool cannot tell apart; the greatest difference only narrows the permission.
* not modelled (unsupported): čl. 81 st. 2, "ako samo jedno od njih ispunjava uslove iz stava 1 ovog člana": two adopters at once; a condition on either of two persons.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BrckoPz81

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Porodični zakon Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 23/07). -/
def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Porodični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 23/07", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- personally justified reasons exist (st. 3) (čl. 81 st. 3: "Ako postoje lično opravdani razlozi") -/
  reasons : Bool
  deriving DecidableEq, Repr

/-- reasons = false -/
def a0 : Features := ⟨false⟩
/-- reasons = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- whether the person may be an adopter by age. -/
inductive Outcome where
  /-- može -/
  | may
  /-- ne može biti -/
  | mayNot
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "the adopter's age in years", unit := "godina" }, { name := "years the adopter is older than the adoptee", unit := "godina" }]

/-- čl. 81 st. 1, its own conditions: "Usvojiti može osoba koja je u životnoj dobi od 25 do 45 godina i da je starija od usvojenika najmanje 18 godina." -/
def c81_1 : FRule Features Outcome :=
  ⟨"čl. 81 st. 1", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 25 "godina")) (.and (.atom (.cmp 0 .le 45 "godina")) (.atom (.cmp 1 .ge 18 "godina"))))⟩], Outcome.may⟩
def g81_1 : FRule Features Outcome := c81_1
/-- čl. 81 st. 1 (a contrario), its own conditions: "Usvojiti može osoba koja je u životnoj dobi od 25 do 45 godina i da je starija od usvojenika najmanje 18 godina." -/
def c81_1_ac : FRule Features Outcome :=
  ⟨"čl. 81 st. 1 (a contrario)", [⟨fun _ => true, (.atom (.cmp 0 .gt 45 "godina"))⟩], Outcome.mayNot⟩
/-- čl. 81 st. 1 (a contrario) as the grid takes it, minus its exceptions (čl. 81 st. 3: "usvojitelj može biti i osoba starija od 45 godina"). -/
def g81_1_ac : FRule Features Outcome := c81_1_ac.minus [(fun f => decide (f.reasons = true))]
/-- čl. 81 st. 3, its own conditions: "Ako postoje lično opravdani razlozi usvojitelj može biti i osoba starija od 45 godina, ali dobna razllika između usvojitelja i usvojenika ne smije biti veća od 45 godina." -/
def c81_3 : FRule Features Outcome :=
  ⟨"čl. 81 st. 3", [⟨fun f => decide (f.reasons = true), (.atom (.cmp 0 .gt 45 "godina"))⟩], Outcome.may⟩
def g81_3 : FRule Features Outcome := c81_3

def rules : List (FRule Features Outcome) :=
  [g81_1, g81_1_ac, g81_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := [{ name := "the adopter's age in years", unit := "godina" }, { name := "years the adopter is older than the adoptee", unit := "godina" }]

/-- čl. 81 st. 1, its own conditions: "Usvojiti može osoba koja je u životnoj dobi od 25 do 45 godina i da je starija od usvojenika najmanje 18 godina." -/
def c81_1 : FRule Features Outcome :=
  ⟨"čl. 81 st. 1", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 25 "godina")) (.and (.atom (.cmp 0 .le 45 "godina")) (.atom (.cmp 1 .ge 18 "godina"))))⟩], Outcome.may⟩
def g81_1 : FRule Features Outcome := c81_1
/-- čl. 81 st. 1 (a contrario), its own conditions: "Usvojiti može osoba koja je u životnoj dobi od 25 do 45 godina i da je starija od usvojenika najmanje 18 godina." -/
def c81_1_ac : FRule Features Outcome :=
  ⟨"čl. 81 st. 1 (a contrario)", [⟨fun _ => true, (.atom (.cmp 0 .gt 45 "godina"))⟩], Outcome.mayNot⟩
def g81_1_ac : FRule Features Outcome := c81_1_ac
/-- čl. 81 st. 3, its own conditions: "Ako postoje lično opravdani razlozi usvojitelj može biti i osoba starija od 45 godina, ali dobna razllika između usvojitelja i usvojenika ne smije biti veća od 45 godina." -/
def c81_3 : FRule Features Outcome :=
  ⟨"čl. 81 st. 3", [⟨fun f => decide (f.reasons = true), (.atom (.cmp 0 .gt 45 "godina"))⟩], Outcome.may⟩
def g81_3 : FRule Features Outcome := c81_3

def rules : List (FRule Features Outcome) :=
  [g81_1, g81_1_ac, g81_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c81_1 : Text.g81_1.Holds a0 (Logic.vecFun [25, 18]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g81_1.cond a0) = .found [[25, 18]] by decide)
    (List.Mem.head _)

theorem text_reach_c81_1_ac : Text.g81_1_ac.Holds a0 (Logic.vecFun [46, 0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g81_1_ac.cond a0) = .found [[46, 0]] by decide)
    (List.Mem.head _)

theorem text_reach_c81_3 : Text.g81_3.Holds a1 (Logic.vecFun [46, 0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g81_3.cond a1) = .found [[46, 0]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([46, 0], "čl. 81 st. 1 (a contrario)", "čl. 81 st. 3"),
      ([46, 0], "čl. 81 st. 3", "čl. 81 st. 1 (a contrario)"),
      ([46, 18], "čl. 81 st. 1 (a contrario)", "čl. 81 st. 3"),
      ([46, 18], "čl. 81 st. 3", "čl. 81 st. 1 (a contrario)")] := by decide

theorem noexc_reach_c81_1 : Noexc.g81_1.Holds a0 (Logic.vecFun [25, 18]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g81_1.cond a0) = .found [[25, 18]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c81_1_ac : Noexc.g81_1_ac.Holds a0 (Logic.vecFun [46, 0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g81_1_ac.cond a0) = .found [[46, 0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c81_3 : Noexc.g81_3.Holds a1 (Logic.vecFun [46, 0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g81_3.cond a1) = .found [[46, 0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One person who wants to adopt one child, by age, by the difference in age and by whether personally justified reasons (st. 3) exist. Joint adoption (st. 2) is left out. -/
structure AdopterAge where
  /-- personally justified reasons exist (st. 3) -/
  reasons : Bool
  /-- the adopter's age in years, in godina -/
  age : Nat
  /-- years the adopter is older than the adoptee, in godina -/
  diff : Nat
  deriving DecidableEq, Repr

/-- The measures of a `AdopterAge`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading AdopterAge where
  measures := Text.measures
  read s i := if i = 0 then s.age else s.diff
  build x := ⟨false, x 0, x 1⟩
  read_build x i hi := by
    have : i = 0 ∨ i = 1 := by simp [Text.measures] at hi; omega
    rcases this with rfl | rfl <;> rfl

/-- The features of a `AdopterAge`. -/
def feat (s : AdopterAge) : Features := ⟨s.reasons⟩

/-- čl. 81 st. 1 (a contrario), a duty with its exceptions čl. 81 st. 3. -/
abbrev n_c81_1_ac : Norm AdopterAge Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 81 st. 1 (a contrario)") Text.c81_1_ac [(src "čl. 81 st. 3", fun f => decide (f.reasons = true))]

/-- čl. 81 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c81_3 : Norm AdopterAge Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 81 st. 3") Text.c81_3 []

/-- Without the exceptions čl. 81 st. 1 (a contrario) and čl. 81 st. 3 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c81_1_ac_c81_3 : ∀ s, ¬ Collide n_c81_1_ac n_c81_3 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.BrckoPz81
