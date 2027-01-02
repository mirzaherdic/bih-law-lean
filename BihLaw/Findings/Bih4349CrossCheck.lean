import BihLaw.Defeasible

/-!
# BIH-4349, cross-check (MH-3962)

Second formalization, written without reading `BihLaw.Findings.Bih4349` or the finding's explanation (`docs/method/cross-check.md`).
Written from the claim, `corpus/canton-srednjobosanski/zakon-o-socijalnoj-zastiti-zastiti-civilnih-zrtava-rata-i-zastiti-porodica-s-djecom/` and
`corpus/fbih/zakon-o-zastiti-civilnih-zrtava-rata/`.

* SBK čl. 103 st. 1: "Civilna žrtva rata, u smislu ovoga zakona, je lice kod kojeg je nastupilo tjelesno oštećenje od najmanje 60% …", st. 2
  the same percentage for an illness; st. 3 adds the killed, dead and missing. A living person below 60 % is no civilian victim of war there,
  and only "Civilne žrtve rata" have the rights of čl. 107, among them tač. 8 "na prvenstvo pri zapošljavanju". Čl. 104 (status recognised
  before) also asks for the 60 %.
* 60/23 čl. 10 st. 1 tač. a: the status from "minimalno 20% tjelesnog oštećenja"; čl. 11 st. 1 tač. j "prioritetno zapošljavanje". Čl. 18 keeps the
  money benefits for 60 % and more, so between 20 % and 59 % what is at stake is the status and the rights f) to l).
* Čl. 11 st. 3 leaves the rights f) to m) to "propisima kantona": how they are carried out, not who has them. That is a second inference;
  `status_still_collides` shows that the conflict does not rest on it.
* The time limit of čl. 20 (six months) does not bind victims of leftover war material (st. 2).
* One right or two: the canton's chapter III has the federal rights under the same names, protection of civilian victims is a shared competence
  (60/23 čl. 3), the canton may "utvrđuju, osiguravaju i proširuju obim prava utvrđenih ovim zakonom" (čl. 4) and had six months to bring
  its rules into line (čl. 56). So the cantonal rule is read as one on who gets the right in the canton at all. That is an inference, no
  clause says it; `no_collision_if_separate` is the reading of a right of the canton's own beside the federal one.
* Neither law has a clause that gives way to the other; čl. 57 of 60/23 ends only provisions of the federal law 36/99.
* The amending law 2/06 of the canton was not found: the cantonal text is that of 10/05 with the later amendments.
-/

namespace BihLaw.Findings.Bih4349CrossCheck

open BihLaw

/-- A living person with damage of the body. -/
structure Victim where
  /-- percentage of damage of the body -/
  percent : Nat
  /-- a circumstance of čl. 10 st. 1 tač. a of 60/23 and čl. 103 st. 1 of the cantonal law caused it -/
  warCircumstance : Bool
  /-- by a leftover of war material, after the war -/
  leftoverMaterial : Bool
  civilian : Bool
  citizenBiH : Bool
  /-- months of residence in the canton, so also in the Federation, at the request -/
  residenceMonths : Nat
  /-- asked within six months of 60/23 entering into force -/
  requestInTime : Bool
  sameRightElsewhere : Bool
  /-- convicted of an offence of 60/23 čl. 13 st. 1, or such proceedings are pending (st. 4) -/
  convictedOrAccused : Bool
  /-- serving a prison sentence of six months or more (60/23 čl. 14 st. 1) -/
  serving : Bool

/-- What the authority recognises. -/
structure Award where
  /-- the status of 60/23 -/
  federalStatus : Bool
  /-- priority in employment -/
  priority : Bool
  /-- the title of the cantonal law, "u smislu ovoga zakona" -/
  cantonalStatus : Bool

def cantonSource : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom",
    gazette := "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26",
    article := "čl. 103 st. 1, 2; čl. 107 tač. 8" }

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 60/23",
    article := article }

/-- čl. 103 st. 1, 2 with čl. 107: a living person below 60 % is no civilian victim of war and has none of their rights. -/
def cantonDenies : Norm Victim Award :=
  { source := cantonSource,
    scope := fun p => p.percent < 60,
    deontic := .duty fun _ a => a.federalStatus = false ∧ a.priority = false ∧ a.cantonalStatus = false }

/-- čl. 10 st. 1 tač. a with čl. 11 st. 1 tač. j: "Status civilne žrtve rata priznaje se: a) osobi kod koje je nastupilo oštećenje organizma …, od
minimalno 20% tjelesnog oštećenja usljed ratnih događaja … i eksplozije zaostalog ratnog materijala nakon završetka rata, pod uslovom da je u
momentu stradanja bila civil". Čl. 12 st. 1, 2: citizens of BiH, six months of residence. Čl. 20: the time limit. -/
def federalGives : Norm Victim Award :=
  { source := federalSource "čl. 10 st. 1 tač. a; čl. 11 st. 1 tač. j",
    enacted := 20230817,
    scope := fun p => 20 ≤ p.percent ∧ p.warCircumstance = true ∧ p.civilian = true ∧ p.citizenBiH = true ∧
      6 ≤ p.residenceMonths ∧ (p.requestInTime = true ∨ p.leftoverMaterial = true),
    exceptions := [ /- čl. 6 st. 1: "… ne može ostvarivati osoba koja isto pravo koristi ili može koristiti po osnovu drugih propisa." -/
      { source := federalSource "čl. 6 st. 1", holds := fun p => p.sameRightElsewhere = true },
      { source := federalSource "čl. 13 st. 1, 4", holds := fun p => p.convictedOrAccused = true },
      { source := federalSource "čl. 14 st. 1", holds := fun p => p.serving = true } ],
    deontic := .permission fun _ a => a.federalStatus = true ∧ a.priority = true ∧ a.cantonalStatus = false }

/-- A civilian, citizen of BiH and resident of the canton for years, hurt by a mine in 2025: 40 %. -/
def witness : Victim := ⟨40, true, true, true, true, 120, false, false, false, false⟩

theorem canton_applies : cantonDenies.applies witness := by
  exact Norm.applies_of_no_exceptions rfl (by simp [cantonDenies, witness])

theorem federal_applies : federalGives.applies witness := by
  refine ⟨by simp [federalGives, witness], ?_⟩
  intro e he
  simp only [federalGives, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl <;> simp [witness]

/-- A civilian hurt by a mine has 40 % of damage of the body. The federal law gives the status and priority in employment; under the cantonal
law the person is no civilian victim of war and has no such right. -/
theorem conflict : GenuineConflict cantonDenies federalGives :=
  ⟨witness, ⟨canton_applies, federal_applies, ⟨true, true, false⟩, ⟨rfl, rfl, rfl⟩, fun h => nomatch h.1⟩,
    unsettled_of_order_ne (fun h => nomatch h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- The federal law if čl. 11 st. 3 let the canton choose who has priority: only the status is left to it. -/
def federalStatusOnly : Norm Victim Award :=
  { federalGives with
    deontic := .permission fun _ a => a.federalStatus = true ∧ a.priority = false ∧ a.cantonalStatus = false }

/-- The status alone collides too. -/
theorem status_still_collides : GenuineConflict cantonDenies federalStatusOnly :=
  ⟨witness, ⟨canton_applies, federal_applies, ⟨true, false, false⟩, ⟨rfl, rfl, rfl⟩, fun h => nomatch h.1⟩,
    unsettled_of_order_ne (fun h => nomatch h) (fun h => h) (fun h => h)⟩

/-- The cantonal definition if it only said who bears the canton's own title ("u smislu ovoga zakona"). -/
def cantonDeniesSeparate : Norm Victim Award :=
  { cantonDenies with deontic := .duty fun _ a => a.cantonalStatus = false }

/-- Then nothing collides. -/
theorem no_collision_if_separate (p) : ¬ Collide cantonDeniesSeparate federalGives p := by
  intro ⟨_, _, a, ha, hn⟩
  exact hn ha.2.2

/-- From 60 % on the cantonal rule denies nothing. -/
theorem no_collision_from_sixty (p : Victim) (h : 60 ≤ p.percent) : ¬ Collide cantonDenies federalGives p :=
  fun hc => Nat.not_lt.2 h hc.1.1

end BihLaw.Findings.Bih4349CrossCheck
