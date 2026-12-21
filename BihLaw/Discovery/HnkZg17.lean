import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.HnkZg17

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/hnk-zg-17.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

HNK Zakon o gradnji čl. 17 st. 2 and 4, čl. 20 st. 4: who may carry out the professional supervision of the building of a small residential building that an engineer builds for his or her own needs, by the engineer's years of experience in the profession.

* act: Zakon o gradnji, Narodne novine Hercegovačko-neretvanske županije 4/13, 16/25; jurisdiction `canton-hercegovacko-neretvanski`, rank `law`;
  version: the corpus text of 4/13 with the Zakon o dopuni 16/25 applied (čl. 17 and čl. 20 are 4/13 text, unchanged by 16/25).
* situation: A natural person who is the investor of a residential (or residential-business) building of up to 300 m2 gross area and up to P+2, built for his or her own needs, and who is a graduate engineer or engineer of the appropriate profession with the professional exam passed; the measure is his or her years of experience in the profession. The situation type is restricted so for every rule alike (the area, storeys, own needs, profession and exam are conditions of čl. 17 st. 4 and čl. 20 st. 4 that every situation meets).
* measures: godine iskustva investitora u struci (godina; čl. 17 st. 4: "ima najmanje 3 (tri) godine iskustva u struci").
* outcomes (MH-383): sets of who carries out the professional supervision of the building, lawful by membership (`PermOutcomes.oneOf`); each rule is a duty or a permission, and the clash is by stance (two duties: no common member; a permission and a duty: a member the duty does not list; two permissions: never). The values: the two ways the act gives for the professional supervision of the building of such a building: entrusted to a legal or natural person registered for supervision (čl. 17 st. 2, čl. 20 st. 1), or carried out by the investor himself or herself (čl. 17 st. 4, čl. 20 st. 4). The act knows no third way.
* no gap search: the articles name no domain of investors they undertake to decide in full beyond čl. 17 st. 2, which is the general duty for every investor; a gap search would find nothing that duty does not already cover.
* reading: The measure is the investor's experience in the profession in whole years ('najmanje 3 (tri) godine iskustva u struci'); 'najmanje' is at least (ge 3). The printed '3 (tri)' restates the count in words.
* reading: The situation type is the investor both permissions describe: a natural person building for his or her own needs a residential or residential-business building of up to 300 m2 gross area and up to P+2, a graduate engineer or engineer of the appropriate profession with the professional exam. Čl. 17 st. 4 says 'individualnog stambenog ili stambeno-poslovnog objekta', čl. 20 st. 4 'stambene ili stambeno- poslovne zgrade'; an individual residential building is one of the latter, and the type takes it. The agricultural buildings of čl. 17 st. 4 (up to 600 m2) are outside the type (čl. 20 st. 4 does not name them).
* reading: Čl. 17 st. 2 is the investor's general duty to entrust the professional supervision to registered persons ('mora'); čl. 17 st. 4 ('Izuzetno', 'može') and čl. 20 st. 4 ('može') are permissions to carry it out oneself. A permission clashes with a duty where it allows a conduct the duty does not make lawful; two permissions never clash.
* reading: The grid compares the rules' conditions within the restricted type: there čl. 17 st. 2 and čl. 20 st. 4 have the same conditions, while in the act čl. 17 st. 2 binds every investor. Each raw collision's priority verdict is reread against the articles (leads file of MH-209).
* not modelled (unsupported): čl. 82 st. 3, "osim za slučajeve iz članka 17. stavak 4. ovoga Zakona": a penal provision (the natural-person investor who does not entrust the supervision is fined, except in the cases of čl. 17 st. 4); its outcome is a fine, not who supervises, so it is not on the grid; read with the collision of čl. 17 st. 2 and čl. 20 st. 4 (leads file).
* not modelled (unsupported): čl. 17 st. 4, "ili poljoprivredne građevine čija je građevna (bruto) površina do 600 m2": the areas in m2 (300, 600) and the storeys (P+2) are not units the grid takes; the type is restricted to the residential building both permissions describe.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.HnkZg17

open BihLaw.Threshold BihLaw.Discovery
open BihLaw.Search (Stance)

/-- The source of a provision of the Zakon o gradnji (Narodne novine Hercegovačko-neretvanske županije 4/13, 16/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o gradnji",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 4/13, 16/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- who carries out the professional supervision of the building. -/
inductive Outcome where
  /-- povjeriti pravnim ili fizičkim osobama registriranim (čl. 17 st. 2: "stručni nadzor nad gradnjom investitor mora povjeriti pravnim ili fizičkim osobama registriranim za obavljanje tih djelatnosti") -/
  | povjereno
  /-- sama projektirati i obavljati stručni nadzor gradnje (čl. 17 st. 4: "može sama projektirati i obavljati stručni nadzor gradnje u okviru svoje struke") -/
  | sam
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "godine iskustva investitora u struci", unit := "godina" }]

/-- čl. 17 st. 2, its own conditions: "Projektiranje, kontrolu i nostrifikaciju projekata, gradnju i stručni nadzor nad gradnjom investitor mora povjeriti pravnim ili fizičkim osobama registriranim za obavljanje tih djelatnosti." A duty ("mora povjeriti"). -/
def c17_2 : FRule Features (Stance × List Outcome) :=
  ⟨"čl. 17 st. 2", [⟨fun _ => true, .always⟩], (.duty, [Outcome.povjereno])⟩
def g17_2 : FRule Features (Stance × List Outcome) := c17_2
/-- čl. 17 st. 4, its own conditions: "Izuzetno, fizička osoba koja je investitor individualnog stambenog ili stambeno-poslovnog objekta čija je građevna (bruto) površina do 300 m2 i katnosti do P+2, ili poljoprivredne građevine čija je građevna (bruto) površina do 600 m2, može sama projektirati i obavljati stručni nadzor gradnje u okviru svoje struke, ako je diplomirani inženjer ili inženjer odgovarajuće struke, ima najmanje 3 (tri) godine iskustva u struci i položen stručni ispit, i ako gradi za svoje potrebe." A permission ("može"). -/
def c17_4 : FRule Features (Stance × List Outcome) :=
  ⟨"čl. 17 st. 4", [⟨fun _ => true, (.atom (.cmp 0 .ge 3 "godina"))⟩], (.permission, [Outcome.sam])⟩
def g17_4 : FRule Features (Stance × List Outcome) := c17_4
/-- čl. 20 st. 4, its own conditions: "Fizička osoba koja je investitor stambene ili stambeno- poslovne zgrade čija je građevna (bruto) površina do 300 m2 i katnosti do P+2, za svoje potrebe može sama projektirati i obavljati stručni nadzor gradnje ako je diplomirani inženjer odgovarajuće struke ili inženjer odgovarajuće struke I ima položen stručni ispit." A permission ("može"). -/
def c20_4 : FRule Features (Stance × List Outcome) :=
  ⟨"čl. 20 st. 4", [⟨fun _ => true, .always⟩], (.permission, [Outcome.sam])⟩
def g20_4 : FRule Features (Stance × List Outcome) := c20_4

def rules : List (FRule Features (Stance × List Outcome)) :=
  [g17_2, g17_4, g20_4]

def schedule : FSchedule Features (Stance × List Outcome) :=
  { measures := measures, rules := rules, clash := (PermOutcomes.oneOf Outcome).clashS }

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([0], "čl. 17 st. 2", "čl. 20 st. 4"),
      ([0], "čl. 20 st. 4", "čl. 17 st. 2"),
      ([3], "čl. 17 st. 2", "čl. 17 st. 4"),
      ([3], "čl. 17 st. 2", "čl. 20 st. 4"),
      ([3], "čl. 17 st. 4", "čl. 17 st. 2"),
      ([3], "čl. 20 st. 4", "čl. 17 st. 2")] := by decide

theorem text_reach_c17_2 : Text.g17_2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c17_4 : Text.g17_4.Holds a0 (Logic.vecFun [3]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_4.cond a0) = .found [[3]] by decide)
    (List.Mem.head _)

theorem text_reach_c20_4 : Text.g20_4.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g20_4.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A natural person who is the investor of a residential (or residential-business) building of up to 300 m2 gross area and up to P+2, built for his or her own needs, and who is a graduate engineer or engineer of the appropriate profession with the professional exam passed; the measure is his or her years of experience in the profession. The situation type is restricted so for every rule alike (the area, storeys, own needs, profession and exam are conditions of čl. 17 st. 4 and čl. 20 st. 4 that every situation meets). -/
structure OwnHouseSupervision where
  /-- godine iskustva investitora u struci, in godina -/
  iskustvo : Nat
  deriving DecidableEq, Repr

/-- The measures of a `OwnHouseSupervision`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading OwnHouseSupervision where
  measures := Text.measures
  read s _ := s.iskustvo
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `OwnHouseSupervision`. -/
def feat (s : OwnHouseSupervision) : Features := ⟨⟩

/-- čl. 17 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c17_2 : Norm OwnHouseSupervision Outcome :=
  fmnorm (PermOutcomes.oneOf Outcome) reading feat (src "čl. 17 st. 2") Text.c17_2 []

/-- čl. 20 st. 4, a permission with no exception written elsewhere. -/
abbrev n_c20_4 : Norm OwnHouseSupervision Outcome :=
  fmnorm (PermOutcomes.oneOf Outcome) reading feat (src "čl. 20 st. 4") Text.c20_4 []

/-- čl. 17 st. 4, a permission with no exception written elsewhere. -/
abbrev n_c17_4 : Norm OwnHouseSupervision Outcome :=
  fmnorm (PermOutcomes.oneOf Outcome) reading feat (src "čl. 17 st. 4") Text.c17_4 []

theorem collide_c17_2_c20_4 : Collide n_c17_2 n_c20_4 ⟨0⟩ :=
  (fmcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

theorem collide_c17_2_c17_4 : Collide n_c17_2 n_c17_4 ⟨3⟩ :=
  (fmcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 17 st. 4 is strictly narrower than čl. 17 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c17_2_c17_4 : Settled n_c17_4 n_c17_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c17_2_c17_4 : ¬ GenuineConflict n_c17_2 n_c17_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c17_2_c17_4)

end BihLaw.Discovery.HnkZg17
