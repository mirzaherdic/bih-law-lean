import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BihZssi35

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bih-zssi-35.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State law on conflict of interest čl. 35 st. 3 and 5: fine for a public office-holder's breach, by the provision breached.

* act: Zakon o sprečavanju sukoba interesa u institucijama na nivou Bosne i Hercegovine, Službeni glasnik BiH 18/24; jurisdiction `state`, rank `law`;
  version: 18/24 as published (no amending act found, MH-1779).
* situation: A breach of one provision of the law by a public office-holder, by the provision breached. One provision of each kind stands for its like: čl. 8 st. 1; čl. 9 st. 2 (named by both paragraphs, as are čl. 15 st. 4, 7 and čl. 16 st. 1, 4, 5); čl. 10.
* measures: .
* feature `breached` (`cl8` (Nosilac javne funkcije dužan je podnijeti ostavku na svaku od nespojivih i nedozvoljenih funkcija i poslova), `cl9` (Nosiocu javne funkcije zabranjeno je preduzimanje bilo koje službene radnje), `cl15` (Poklon vrijednosti iznad 300 KM nosilac javne funkcije ne može zadržati), `cl16` (podnijeti izvještaj o finansijskom stanju i imovini), `cl10` (nosilac javne funkcije dužan je konkretan posao ustupiti drugom zakonom ovlaštenom licu)): prekršena odredba (čl. 35 st. 3: "Novčanu kaznu u iznosu od 1.000 KM Komisija izriče za povredu odredbi iz člana 8. stav (1), člana 9. stav (2), člana 15. st. (4), (5) i (7) i člana 16. st. (1), (4) i (5) ovog zakona.").
* the search runs once per feature assignment (5, `assignments`), each a threshold grid.
* no gap search: the provisions listed stand for groups of provisions; which breaches have no fine (čl. 5) is answered by čl. 35 st. 2 (warning), read by hand.
* reading: A breach of čl. 9 st. 2 is a breach of čl. 9: st. 5 names whole articles. Whether st. 3, which names paragraphs, is the special rule for them is not decided here (the finding's explanation).
* reading: The amounts exclude each other: 1.000 KM lies below the range of st. 5.
* not modelled (unsupported): čl. 35 st. 11, "Komisija može izreći novčanu kaznu u iznosu do 20.000 KM": a ceiling for one who goes on with the breach after a sanction, not a fine fixed by the provision breached; read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BihZssi35

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o sprečavanju sukoba interesa u institucijama na nivou Bosne i Hercegovine (Službeni glasnik BiH 18/24). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o sprečavanju sukoba interesa u institucijama na nivou Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 18/24", article }

/-- prekršena odredba (čl. 35 st. 3: "Novčanu kaznu u iznosu od 1.000 KM Komisija izriče za povredu odredbi iz člana 8. stav (1), člana 9. stav (2), člana 15. st. (4), (5) i (7) i člana 16. st. (1), (4) i (5) ovog zakona."). -/
inductive Breached where
  /-- Nosilac javne funkcije dužan je podnijeti ostavku na svaku od nespojivih i nedozvoljenih funkcija i poslova (čl. 8 st. 1) -/
  | cl8
  /-- Nosiocu javne funkcije zabranjeno je preduzimanje bilo koje službene radnje (čl. 9 st. 2) -/
  | cl9
  /-- Poklon vrijednosti iznad 300 KM nosilac javne funkcije ne može zadržati (čl. 15 st. 4) -/
  | cl15
  /-- podnijeti izvještaj o finansijskom stanju i imovini (čl. 16 st. 1) -/
  | cl16
  /-- nosilac javne funkcije dužan je konkretan posao ustupiti drugom zakonom ovlaštenom licu (čl. 10 st. 2) -/
  | cl10
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- prekršena odredba (čl. 35 st. 3: "Novčanu kaznu u iznosu od 1.000 KM Komisija izriče za povredu odredbi iz člana 8. stav (1), člana 9. stav (2), člana 15. st. (4), (5) i (7) i člana 16. st. (1), (4) i (5) ovog zakona.") -/
  breached : Breached
  deriving DecidableEq, Repr

/-- breached = cl8 -/
def a0 : Features := ⟨.cl8⟩
/-- breached = cl9 -/
def a1 : Features := ⟨.cl9⟩
/-- breached = cl15 -/
def a2 : Features := ⟨.cl15⟩
/-- breached = cl16 -/
def a3 : Features := ⟨.cl16⟩
/-- breached = cl10 -/
def a4 : Features := ⟨.cl10⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the fine the Commission imposes. -/
inductive Outcome where
  /-- u iznosu od 1.000 KM -/
  | fixed
  /-- u iznosu od 5.000 KM do 15.000 KM -/
  | range
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 35 st. 3, its own conditions: "Novčanu kaznu u iznosu od 1.000 KM Komisija izriče za povredu odredbi iz člana 8. stav (1), člana 9. stav (2), člana 15. st. (4), (5) i (7) i člana 16. st. (1), (4) i (5) ovog zakona." | "Novčanu kaznu u iznosu od 1.000 KM Komisija izriče za povredu odredbi iz člana 8. stav (1), člana 9. stav (2), člana 15. st. (4), (5) i (7) i člana 16. st. (1), (4) i (5) ovog zakona." | "Novčanu kaznu u iznosu od 1.000 KM Komisija izriče za povredu odredbi iz člana 8. stav (1), člana 9. stav (2), člana 15. st. (4), (5) i (7) i člana 16. st. (1), (4) i (5) ovog zakona." | "Novčanu kaznu u iznosu od 1.000 KM Komisija izriče za povredu odredbi iz člana 8. stav (1), člana 9. stav (2), člana 15. st. (4), (5) i (7) i člana 16. st. (1), (4) i (5) ovog zakona." -/
def c35_3 : FRule Features Outcome :=
  ⟨"čl. 35 st. 3", [⟨fun f => decide (f.breached = .cl8), .always⟩, ⟨fun f => decide (f.breached = .cl9), .always⟩, ⟨fun f => decide (f.breached = .cl15), .always⟩, ⟨fun f => decide (f.breached = .cl16), .always⟩], Outcome.fixed⟩
def g35_3 : FRule Features Outcome := c35_3
/-- čl. 35 st. 5, its own conditions: "Novčanu kaznu u iznosu od 5.000 KM do 15.000 KM Komisija izriče nosiocu javne funkcije za povredu odredbi iz čl. 6, 7, 9, 10, 11, 12, 13, 14, 15. i 16. ovog zakona." | "Novčanu kaznu u iznosu od 5.000 KM do 15.000 KM Komisija izriče nosiocu javne funkcije za povredu odredbi iz čl. 6, 7, 9, 10, 11, 12, 13, 14, 15. i 16. ovog zakona." | "Novčanu kaznu u iznosu od 5.000 KM do 15.000 KM Komisija izriče nosiocu javne funkcije za povredu odredbi iz čl. 6, 7, 9, 10, 11, 12, 13, 14, 15. i 16. ovog zakona." | "Novčanu kaznu u iznosu od 5.000 KM do 15.000 KM Komisija izriče nosiocu javne funkcije za povredu odredbi iz čl. 6, 7, 9, 10, 11, 12, 13, 14, 15. i 16. ovog zakona." -/
def c35_5 : FRule Features Outcome :=
  ⟨"čl. 35 st. 5", [⟨fun f => decide (f.breached = .cl9), .always⟩, ⟨fun f => decide (f.breached = .cl10), .always⟩, ⟨fun f => decide (f.breached = .cl15), .always⟩, ⟨fun f => decide (f.breached = .cl16), .always⟩], Outcome.range⟩
def g35_5 : FRule Features Outcome := c35_5

def rules : List (FRule Features Outcome) :=
  [g35_3, g35_5]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 35 st. 3", "čl. 35 st. 5"),
      ([], "čl. 35 st. 5", "čl. 35 st. 3")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([], "čl. 35 st. 3", "čl. 35 st. 5"),
      ([], "čl. 35 st. 5", "čl. 35 st. 3")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 35 st. 3", "čl. 35 st. 5"),
      ([], "čl. 35 st. 5", "čl. 35 st. 3")] := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

theorem text_reach_c35_3 : Text.g35_3.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g35_3.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c35_5 : Text.g35_5.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g35_5.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A breach of one provision of the law by a public office-holder, by the provision breached. One provision of each kind stands for its like: čl. 8 st. 1; čl. 9 st. 2 (named by both paragraphs, as are čl. 15 st. 4, 7 and čl. 16 st. 1, 4, 5); čl. 10. -/
structure Breach where
  /-- prekršena odredba -/
  breached : Breached
  deriving DecidableEq, Repr

/-- The measures of a `Breach`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Breach where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.cl8⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Breach`. -/
def feat (s : Breach) : Features := ⟨s.breached⟩

/-- čl. 35 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c35_3 : Norm Breach Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 35 st. 3") Text.c35_3 []

/-- čl. 35 st. 5, a duty with no exception written elsewhere. -/
abbrev n_c35_5 : Norm Breach Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 35 st. 5") Text.c35_5 []

theorem collide_c35_3_c35_5 : Collide n_c35_3 n_c35_5 ⟨.cl9⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 35 st. 3 only, one under čl. 35 st. 5 only): no
priority rule settles the collision. -/
theorem genuine_c35_3_c35_5 : GenuineConflictAt n_c35_3 n_c35_5 ⟨.cl9⟩ :=
  ⟨collide_c35_3_c35_5, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.cl8⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.cl10⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.BihZssi35
