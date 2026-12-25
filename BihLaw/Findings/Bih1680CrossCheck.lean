import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1680, cross-check (MH-1506)

Second formalization, written without reading `BihLaw.Findings.Bih1680` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-1506 and the text in
`corpus/state/zakon-o-osnovama-sigurnosti-saobracaja-na-putevima-u-bosni-i-hercegovini/`.

**The texts.**

* čl. 173: "… vozač pod djelovanjem opojnih droga, ili drugih opojnih sredstava ili lijekova na kojima je označeno da se
  ne smiju upotrebljavati prije i za vrijeme vožnje, ne smije upravljati vozilom u saobraćaju na putu." The rule breached.
* čl. 235 st. 1: "Novčanom kaznom u iznosu od 100,00 KM do 300,00 KM kaznit će se za prekršaj: … 25) vozač koji upravlja
  vozilom pod djelovanjem opojnih droga ili lijekova na kojima je označeno da se ne smiju upotrebljavati prije i za vrijeme
  vožnje (član 173.);". St. 2: for tač. 25 "uz kaznu izreći će se zaštitna mjera zabrane upravljanja motornim vozilom u
  trajanju od jedan mjesec do četiri mjeseca". St. 4: two penalty points.
* čl. 42a st. 2: "Pod obijesnom vožnjom smatra se i: … 4) kada vozač upravlja vozilom s koncentracijom alkohola većom od
  1,50 g/kg, ili pod uticajem narkotika ili drugih psihoaktivnih supstanci."
* čl. 234b st. 1: "Novčanom kaznom u iznosu od 2.000,00 KM do 3.000,00 KM kaznit će se za prekršaj vozač motornog vozila
  koji krajnjom nepažnjom ozbiljno narušava sigurnost drugih učesnika u saobraćaju na način da se njegovo postupanje
  karakterizira kao obijesna vožnja (član 42a)." St. 2: "uz novčanu kaznu izreći zaštitna mjera zabrane upravljanja
  motornim vozilom u trajanju od šest mjeseci i dva kaznena boda."
* Both articles have their own st. 3 for a case that caused an accident; the norms below are those without one.

**One misdemeanour.** Čl. 42a only classes conduct ('smatra se'); the rule the driver breaches is čl. 173. Both points
punish the same driving of the same driver, so čl. 21 of the state Zakon o prekršajima has nothing to join and both
ranges bound the one fine.

**Which conditions are compared.** Alcohol, narcotics and medicines are different facts and are compared one by one.
A marked medicine (čl. 235) need not be psychoactive, and a psychoactive substance other than a narcotic (čl. 42a) need
not be a marked medicine; čl. 235 covers every 'vozilo', čl. 234b only a 'motorno vozilo'. The conditions cross. For
narcotics they do not: there čl. 234b is strictly narrower and prevails (`narcotics_settled`).

**'krajnjom nepažnjom ozbiljno narušava sigurnost'.** Čl. 42a st. 2 deems the listed cases reckless driving, and čl. 234b
defines its misdemeanour by that classification; so no further element is asked. If one were, the conflict stays
wherever it is met (`conflict_if_further_element`).

Mitigating circumstances, which under the law of the trying court may take a fine below the minimum (state Zakon o
prekršajima čl. 8 st. 2), are left out: the situation is one without them. Amounts in KM, bans in months.
-/

namespace BihLaw.Findings.Bih1680CrossCheck

open BihLaw

def zosps (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23, 46/23, 88/23, 35/26",
    article }

/-- A driver on a road, examined for one drive, without mitigating circumstances. -/
structure Situation where
  /-- the vehicle is a 'motorno vozilo' (čl. 9 tač. 30) -/
  motorVehicle : Bool
  /-- under the influence of a narcotic ('opojna droga', 'narkotik') -/
  narcotic : Bool
  /-- under the influence of a medicine marked as not to be used before and during driving -/
  markedMedicine : Bool
  /-- under the influence of a psychoactive substance other than a narcotic ('druge psihoaktivne supstance') -/
  otherPsychoactive : Bool
  /-- the misdemeanour caused a traffic accident (st. 3 of both articles) -/
  accident : Bool
  deriving Repr, DecidableEq

/-- The sanction imposed for the drive. -/
structure Sanction where
  fineKM : Nat
  banMonths : Nat
  points : Nat
  deriving Repr, DecidableEq

/-- čl. 235 st. 1, 2 and 4: 100 to 300 KM, a ban of one to four months, two points. -/
def allowed235 (c : Sanction) : Prop :=
  100 ≤ c.fineKM ∧ c.fineKM ≤ 300 ∧ 1 ≤ c.banMonths ∧ c.banMonths ≤ 4 ∧ c.points = 2

/-- čl. 234b st. 1 and 2: 2.000 to 3.000 KM, a ban of six months, two points. -/
def required234b (c : Sanction) : Prop :=
  2000 ≤ c.fineKM ∧ c.fineKM ≤ 3000 ∧ c.banMonths = 6 ∧ c.points = 2

/-- čl. 235 st. 1 tač. 25, the medicine: "vozač koji upravlja vozilom pod djelovanjem … lijekova na kojima je označeno da
se ne smiju upotrebljavati prije i za vrijeme vožnje (član 173.)", without an accident (st. 3). -/
def permit235 : Norm Situation Sanction :=
  { source := zosps "čl. 235 st. 1 tač. 25, st. 2"
    scope := fun s => s.markedMedicine = true ∧ s.accident = false
    deontic := .permission fun _ c => allowed235 c }

/-- čl. 234b st. 1 and 2 with čl. 42a st. 2 tač. 4, the substance: "vozač motornog vozila", "pod uticajem … drugih
psihoaktivnih supstanci", without an accident (st. 3). -/
def require234b : Norm Situation Sanction :=
  { source := zosps "čl. 42a st. 2 tač. 4, čl. 234b st. 1 i 2"
    scope := fun s => s.motorVehicle = true ∧ s.otherPsychoactive = true ∧ s.accident = false
    deontic := .duty fun _ c => required234b c }

/-- A car driver under the influence of a psychoactive medicine (a strong sedative) marked as not to be used before
driving, no accident. -/
def witness : Situation :=
  { motorVehicle := true, narcotic := false, markedMedicine := true, otherPsychoactive := true, accident := false }

/-- No sanction keeps to both articles. -/
theorem no_sanction_meets_both (c : Sanction) : ¬ (allowed235 c ∧ required234b c) := by
  unfold allowed235 required234b; omega

theorem collide : Collide permit235 require234b witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    ⟨100, 1, 2⟩, ?_, ?_⟩
  · show allowed235 _; unfold allowed235; decide
  · show ¬ required234b _; unfold required234b; decide

/-- A marked medicine that is not psychoactive falls under čl. 235 only. -/
theorem not_narrower_235 : ¬ MoreSpecific permit235 require234b :=
  not_moreSpecific_of (t := { witness with otherPsychoactive := false }) ⟨rfl, rfl⟩ (fun h => nomatch h.2.1)

/-- A psychoactive substance that is no marked medicine falls under čl. 234b only. -/
theorem not_narrower_234b : ¬ MoreSpecific require234b permit235 :=
  not_moreSpecific_of (t := { witness with markedMedicine := false }) ⟨rfl, rfl, rfl⟩ (fun h => nomatch h.1)

/-- The car driver under a psychoactive marked medicine falls under čl. 235 st. 1 tač. 25 (the marking) and under čl. 42a
st. 2 tač. 4 with čl. 234b (motor vehicle, psychoactive substance). Čl. 235 allows 100 KM and a month's ban; čl. 234b
requires at least 2.000 KM and six months. One act, crossing conditions, no clause on priority. -/
theorem conflict : GenuineConflict permit235 require234b :=
  ⟨witness, collide, unsettled_within_act_of_incomparable rfl not_narrower_235 not_narrower_234b
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- čl. 234b read as asking, beside the classification of čl. 42a, a further element `extra`. -/
def require234bWith (extra : Situation → Prop) : Norm Situation Sanction :=
  { require234b with scope := fun s => require234b.scope s ∧ extra s }

/-- With a further element ('krajnjom nepažnjom ozbiljno narušava sigurnost') the conflict stays, when the element is met
in the witness and can be met also by a driver whose psychoactive substance is no marked medicine. -/
theorem conflict_if_further_element (extra : Situation → Prop) (h : extra witness)
    (h' : extra { witness with markedMedicine := false }) :
    GenuineConflict permit235 (require234bWith extra) := by
  refine ⟨witness, ⟨collide.1, Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, h⟩, collide.2.2⟩,
    unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · exact not_moreSpecific_of (t := { witness with otherPsychoactive := false }) ⟨rfl, rfl⟩ (fun h => nomatch h.1.2.1)
  · exact not_moreSpecific_of (t := { witness with markedMedicine := false }) ⟨⟨rfl, rfl, rfl⟩, h'⟩
      (fun h => nomatch h.1)

/-- The narcotic alternatives of the two points. -/
def permit235Narcotic : Norm Situation Sanction :=
  { permit235 with scope := fun s => s.narcotic = true ∧ s.accident = false }

def require234bNarcotic : Norm Situation Sanction :=
  { require234b with scope := fun s => s.motorVehicle = true ∧ s.narcotic = true ∧ s.accident = false }

/-- For narcotics čl. 234b is the narrower norm (motor vehicles only) and prevails: the claim is rightly confined to
medicines. -/
theorem narcotics_settled : Settled require234bNarcotic permit235Narcotic := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.2, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  exact ⟨{ witness with motorVehicle := false, narcotic := true }, ⟨rfl, rfl⟩, fun h => nomatch h.1⟩

/-- Control: if the two points were two misdemeanours (state Zakon o prekršajima čl. 21), a fine would be fixed for
each and both ranges could be kept. The finding rests on there being one. -/
theorem no_collision_if_two : ∃ first second : Nat, (100 ≤ first ∧ first ≤ 300) ∧ (2000 ≤ second ∧ second ≤ 3000) := ⟨100, 2000, by decide⟩

end BihLaw.Findings.Bih1680CrossCheck
