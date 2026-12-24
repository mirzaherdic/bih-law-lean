import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihPz96

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-pz-96.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Porodični zakon čl. 96 st. 1 and 3: the adopter's age and the difference in age to the adoptee.

* act: Porodični zakon Federacije Bosne i Hercegovine, Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH); jurisdiction `fbih`, rank `law`;
  version: 35/05 with 31/14 and the judgment U-22/16 (32/19) applied here; the correction 41/05 was not read.
* situation: One person who wants to adopt one child, by age, by the difference in age and by whether especially justified reasons (st. 3) exist. Joint adoption (st. 2) and adoption of siblings (st. 4) are left out.
* measures: the adopter's age in years (godina; čl. 96 st. 1: "osoba koja je u životnoj dobi od 25 do 45 godina"); years the adopter is older than the adoptee (godina; čl. 96 st. 1: "koja je starija od usvojenika najmanje 18 godina").
* feature `reasons` (yes/no): especially justified reasons exist (st. 3) (čl. 96 st. 3: "Ako postoje osobno opravdani razlozi").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: st. 1 and 3 say who may adopt; who may not follows from 'samo', so a hole in the grid (under 25) is no gap.
* exception read: čl. 96 st. 1 (a contrario) does not apply where reasons = true (čl. 96 st. 3: "usvojilac može biti i osoba starija od 45 godina"): st. 3 says that also a person older than 45 may adopt where such reasons exist
* reading: Age is counted in completed years, 'od 25 do 45' including both ends.
* reading: The least difference of 18 years is not repeated in st. 3. It makes no difference: only a child up to 18 can be adopted (čl. 101, 103), so an adopter over 45 is always more than 18 years older.
* not modelled (unsupported): čl. 96 st. 3, "dobna razlika između usvojioca i usvojenika ne smije biti veća od 45 godina": the paragraph has the number 45 twice with different endpoints, which the tool cannot tell apart; the greatest difference is left out of the rule, and it only narrows the permission.
* not modelled (unsupported): čl. 96 st. 2, "ako samo jedan od njih ispunjava uvjete iz stava 1. ovog člana": two adopters at once; a condition on either of two persons.
* not modelled (unsupported): čl. 101, "do 10. godine života": an ordinal ('10. godine'), which the grid does not read as a count; compared by reading with čl. 103.
* not modelled (unsupported): čl. 103 st. 1, "do navršene 18. godine života": an ordinal; compared by reading.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihPz96

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Porodični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Porodični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- especially justified reasons exist (st. 3) (čl. 96 st. 3: "Ako postoje osobno opravdani razlozi") -/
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
  /-- može biti -/
  | may
  /-- ne može biti -/
  | mayNot
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "the adopter's age in years", unit := "godina" }, { name := "years the adopter is older than the adoptee", unit := "godina" }]

/-- čl. 96 st. 1, its own conditions: "Usvojilac može biti samo osoba koja je u životnoj dobi od 25 do 45 godina i koja je starija od usvojenika najmanje 18 godina." -/
def c96_1 : FRule Features Outcome :=
  ⟨"čl. 96 st. 1", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 25 "godina")) (.and (.atom (.cmp 0 .le 45 "godina")) (.atom (.cmp 1 .ge 18 "godina"))))⟩], Outcome.may⟩
def g96_1 : FRule Features Outcome := c96_1
/-- čl. 96 st. 1 (a contrario), its own conditions: "Usvojilac može biti samo osoba koja je u životnoj dobi od 25 do 45 godina i koja je starija od usvojenika najmanje 18 godina." -/
def c96_1_ac : FRule Features Outcome :=
  ⟨"čl. 96 st. 1 (a contrario)", [⟨fun _ => true, (.atom (.cmp 0 .gt 45 "godina"))⟩], Outcome.mayNot⟩
/-- čl. 96 st. 1 (a contrario) as the grid takes it, minus its exceptions (čl. 96 st. 3: "usvojilac može biti i osoba starija od 45 godina"). -/
def g96_1_ac : FRule Features Outcome := c96_1_ac.minus [(fun f => decide (f.reasons = true))]
/-- čl. 96 st. 3, its own conditions: "Ako postoje osobno opravdani razlozi, usvojilac može biti i osoba starija od 45 godina, ali dobna razlika između usvojioca i usvojenika ne smije biti veća od 45 godina." -/
def c96_3 : FRule Features Outcome :=
  ⟨"čl. 96 st. 3", [⟨fun f => decide (f.reasons = true), (.atom (.cmp 0 .gt 45 "godina"))⟩], Outcome.may⟩
def g96_3 : FRule Features Outcome := c96_3

def rules : List (FRule Features Outcome) :=
  [g96_1, g96_1_ac, g96_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := [{ name := "the adopter's age in years", unit := "godina" }, { name := "years the adopter is older than the adoptee", unit := "godina" }]

/-- čl. 96 st. 1, its own conditions: "Usvojilac može biti samo osoba koja je u životnoj dobi od 25 do 45 godina i koja je starija od usvojenika najmanje 18 godina." -/
def c96_1 : FRule Features Outcome :=
  ⟨"čl. 96 st. 1", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 25 "godina")) (.and (.atom (.cmp 0 .le 45 "godina")) (.atom (.cmp 1 .ge 18 "godina"))))⟩], Outcome.may⟩
def g96_1 : FRule Features Outcome := c96_1
/-- čl. 96 st. 1 (a contrario), its own conditions: "Usvojilac može biti samo osoba koja je u životnoj dobi od 25 do 45 godina i koja je starija od usvojenika najmanje 18 godina." -/
def c96_1_ac : FRule Features Outcome :=
  ⟨"čl. 96 st. 1 (a contrario)", [⟨fun _ => true, (.atom (.cmp 0 .gt 45 "godina"))⟩], Outcome.mayNot⟩
def g96_1_ac : FRule Features Outcome := c96_1_ac
/-- čl. 96 st. 3, its own conditions: "Ako postoje osobno opravdani razlozi, usvojilac može biti i osoba starija od 45 godina, ali dobna razlika između usvojioca i usvojenika ne smije biti veća od 45 godina." -/
def c96_3 : FRule Features Outcome :=
  ⟨"čl. 96 st. 3", [⟨fun f => decide (f.reasons = true), (.atom (.cmp 0 .gt 45 "godina"))⟩], Outcome.may⟩
def g96_3 : FRule Features Outcome := c96_3

def rules : List (FRule Features Outcome) :=
  [g96_1, g96_1_ac, g96_3]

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

theorem text_reach_c96_1 : Text.g96_1.Holds a0 (Logic.vecFun [25, 18]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g96_1.cond a0) = .found [[25, 18]] by decide)
    (List.Mem.head _)

theorem text_reach_c96_1_ac : Text.g96_1_ac.Holds a0 (Logic.vecFun [46, 0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g96_1_ac.cond a0) = .found [[46, 0]] by decide)
    (List.Mem.head _)

theorem text_reach_c96_3 : Text.g96_3.Holds a1 (Logic.vecFun [46, 0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g96_3.cond a1) = .found [[46, 0]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([46, 0], "čl. 96 st. 1 (a contrario)", "čl. 96 st. 3"),
      ([46, 0], "čl. 96 st. 3", "čl. 96 st. 1 (a contrario)"),
      ([46, 18], "čl. 96 st. 1 (a contrario)", "čl. 96 st. 3"),
      ([46, 18], "čl. 96 st. 3", "čl. 96 st. 1 (a contrario)")] := by decide

theorem noexc_reach_c96_1 : Noexc.g96_1.Holds a0 (Logic.vecFun [25, 18]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g96_1.cond a0) = .found [[25, 18]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c96_1_ac : Noexc.g96_1_ac.Holds a0 (Logic.vecFun [46, 0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g96_1_ac.cond a0) = .found [[46, 0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c96_3 : Noexc.g96_3.Holds a1 (Logic.vecFun [46, 0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g96_3.cond a1) = .found [[46, 0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One person who wants to adopt one child, by age, by the difference in age and by whether especially justified reasons (st. 3) exist. Joint adoption (st. 2) and adoption of siblings (st. 4) are left out. -/
structure AdopterAge where
  /-- especially justified reasons exist (st. 3) -/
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

/-- čl. 96 st. 1 (a contrario), a duty with its exceptions čl. 96 st. 3. -/
abbrev n_c96_1_ac : Norm AdopterAge Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 96 st. 1 (a contrario)") Text.c96_1_ac [(src "čl. 96 st. 3", fun f => decide (f.reasons = true))]

/-- čl. 96 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c96_3 : Norm AdopterAge Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 96 st. 3") Text.c96_3 []

/-- Without the exceptions čl. 96 st. 1 (a contrario) and čl. 96 st. 3 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c96_1_ac_c96_3 : ∀ s, ¬ Collide n_c96_1_ac n_c96_3 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.FbihPz96
