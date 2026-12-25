import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2264: the responsible person on a building site who breaks safety rules and endangers life: three months to five years (čl. 325 st. 2) vs one to five years (čl. 326 st. 1)

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1623.

The law: 'Odgovorna osoba u rudniku, tvornici, radionici ili na drugom mjestu gdje se obavlja rad, koja ne postavi zaštitne naprave ili ih ne održava u ispravnom stanju ili ih u
slučaju potrebe ne stavi u rad ili uopće ne postupa po propisima ili tehničkim pravilima o zaštitnim mjerama i na taj način izazove opasnost za život ljudi ili imovinu većeg
opsega, kaznit će se kaznom zatvora od tri mjeseca do pet godina.' (čl. 325 st. 2). 'Odgovorna osoba koja pri projektiranju, upravljanju ili izvođenju gradnje ili građevinskih
radova postupi protivno propisima ili općepriznatim tehničkim pravilima i time izazove opasnost za život ili tijelo ljudi ili za imovinu većeg opsega, kaznit će se kaznom zatvora
od jedne do pet godina.' (čl. 326 st. 1).

Modelling choices.
* Situation: a responsible person (both articles) acts with intent as to the breach and the danger (negligence: up to three years in both, čl. 325 st. 3, čl. 326 st. 2).
  Grave injury, death or damage of large extent has one band for both articles (čl. 328): an exception of each.
* A building site is a place where work is done: 'na drugom mjestu gdje se obavlja rad'; the Zakon o zaštiti na radu
  (Službene novine Federacije BiH 79/20) čl. 3 st. 1 tač. c also has a 'mjesto rada' 'na privremenim i pokretnim gradilištima'.
* The rule broken. Čl. 326 names 'propisi' without a limit, but the finding does not rest on that: the witness breaks a rule of building that is itself a protective measure. The
  Uredba o uređenju gradilišta, obaveznoj dokumentaciji na gradilištu i sudionicima u građenju (Službene novine
  Federacije BiH 25a/22, 42/22, 93/22, 33/24, 59/25) čl. 8 st. 1 is such a rule: 'Izgrađene privremene građevine na gradilištu i postavljena
  oprema gradilišta moraju biti stabilni i odgovarati propisanim uslovima zaštite od požara i eksplozije, zaštite na radu …'.
* Specialty. The conditions cross: čl. 325 st. 2 covers every workplace, but only protective measures and no danger to the body alone; čl. 326 st. 1 only building, but every technical
  rule, the design included. If every breach of a building rule were one of protective measures at a workplace, čl. 326 would be the narrower rule and prevail
  (`settled_if_building_rules_protective`). Not taken: a mistake in a design made at a desk, or weak concrete that endangers those who will live in the house, breaks no
  protective measure at work.
* Building as an exception to čl. 325 st. 2, which no words lay down, would remove the conflict: `not_genuine_if_building_special`.
* One offence: the same person, the same omission, the same danger to the same workers, in one chapter. Neither article names a harm that the other leaves out.
* Mitigation (čl. 50, 51 st. 1 tač. d) brings the floor of one year down to three months, that of čl. 325 st. 2: the witness has no ground for it.
* Conduct: the punishment determined for the act. A statutory band bounds the court and leaves the choice within it to the court (čl. 49 st. 1: 'Sud će
  učinitelju krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in BIH-0096, one band is the permission
  to choose within it, the other the duty to stay within it. As two duties only, overlapping bands would not collide.
  Prison has the general minimum of 30 days (čl. 43 st. 1), written as one month; terms counted in days are not modelled.
* One offence described twice, or two (čl. 54 st. 1)? The test is in `docs/method/conflicts.md`, "Two penalty bands for one act". Were they two, each band
  would bound its own sentence: `no_collision_if_two`.
* Priority: one act, so posterior does not order the two; neither article names the other or gives way to a graver offence (as čl. 216 st. 2, 227, 270 and
  315 do).
-/

namespace BihLaw.Findings.Bih2264

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from the general minimum to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- A responsible person breaks rules with intent and so causes danger. -/
structure Case where
  /-- A mine, a factory, a workshop or another place where work is done (čl. 325 st. 2). -/
  workplace : Bool
  /-- Protective devices are not put up, kept in order or used, or other rules on protective measures are not followed (čl. 325 st. 2). -/
  protectiveBreach : Bool
  /-- In the design, direction or carrying out of building or building works (čl. 326 st. 1). -/
  building : Bool
  /-- Regulations or generally recognised technical rules are broken in it (čl. 326 st. 1). -/
  buildingRuleBreach : Bool
  /-- Danger to the life of people or to property of larger extent (both articles). -/
  dangerLifeOrProperty : Bool
  /-- Danger to the body of people (čl. 326 st. 1 only). -/
  dangerBody : Bool
  /-- Grave injury, death or property damage of large extent came of it (čl. 328). -/
  graverOutcome : Bool
  /-- The court finds particularly mitigating circumstances (čl. 50). -/
  mitigated : Bool
  deriving DecidableEq, Repr

/-- The conditions of čl. 325 st. 2. -/
def UnsafeWork (s : Case) : Prop := s.workplace = true ∧ s.protectiveBreach = true ∧ s.dangerLifeOrProperty = true

/-- The conditions of čl. 326 st. 1. -/
def UnsafeBuilding (s : Case) : Prop :=
  s.building = true ∧ s.buildingRuleBreach = true ∧ (s.dangerLifeOrProperty = true ∨ s.dangerBody = true)

/-- Čl. 328: 'Ako je krivičnim djelom iz … člana 325. … st. 1. i 2. i člana 326. … stav 1. ovog zakona neka osoba teško tjelesno ozlijeđena ili je prouzrokovana imovinska šteta
velikih razmjera …' (st. 1), '… prouzrokovana smrt jedne ili više osoba …' (st. 2). -/
def graver : Exception Case := { source := kzSource "čl. 328 st. 1, 2", holds := fun s => s.graverOutcome = true }

/-- Čl. 325 st. 2, quoted above. The court may impose three months to five years. -/
def work325 : Norm Case Punishment :=
  { source := kzSource "čl. 325 st. 2"
    scope := UnsafeWork
    exceptions := [graver]
    deontic := .permission fun _ p => prisonFromTo 3 60 p }

/-- Čl. 326 st. 1, quoted above. The court must stay within one to five years; with mitigation the floor is three months. -/
def building326 : Norm Case Punishment :=
  { source := kzSource "čl. 326 st. 1"
    scope := UnsafeBuilding
    exceptions := [graver]
    deontic := .duty fun s p => prisonFromTo (if s.mitigated then 3 else 12) 60 p }

/-- Witness: the person in charge of a building site knowingly has workers on a scaffold that is not stable and has no guard rails; nobody is hurt. -/
def witness : Case :=
  { workplace := true, protectiveBreach := true, building := true, buildingRuleBreach := true, dangerLifeOrProperty := true, dangerBody := true,
    graverOutcome := false, mitigated := false }

/-- A factory runs a press without its guard: čl. 325 only. -/
def factory : Case := { witness with building := false, buildingRuleBreach := false }

/-- A designer miscalculates a roof against the technical rules: čl. 326 only. -/
def design : Case := { witness with workplace := false, protectiveBreach := false }

theorem applies_of {n : Norm Case Punishment} {s : Case} (he : n.exceptions = [graver]) (h : n.scope s) (hg : s.graverOutcome = false) :
    n.applies s := by
  refine ⟨h, ?_⟩
  rw [he]
  intro e hm hh
  cases List.mem_singleton.1 hm
  exact Bool.noConfusion (hg.symm.trans hh)

theorem collide : Collide work325 building326 witness :=
  ⟨applies_of rfl ⟨rfl, rfl, rfl⟩ rfl, applies_of rfl ⟨rfl, rfl, Or.inl rfl⟩ rfl,
    .prison 6, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩

/-- The witness in words: the person in charge of a building site knowingly has workers on a scaffold that is not stable and has no guard rails, so their lives are in danger; nobody is
hurt and there are no mitigating circumstances. Protective devices are missing at a place of work (čl. 325 st. 2), and building works are carried out against the regulations (čl. 326
st. 1). Six months are allowed by the first and below the floor of the second. Neither article names the other, and each has cases the other lacks. -/
theorem conflict : GenuineConflict work325 building326 :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := factory) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := design) ⟨rfl, rfl, Or.inl rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The readings that would order the two articles -/

/-- Čl. 325 st. 2 if every breach of a building rule were one of protective measures at a place of work. -/
def work325Wide : Norm Case Punishment :=
  { work325 with scope := fun s => UnsafeWork s ∨ UnsafeBuilding s }

/-- Not taken: on that reading čl. 326 st. 1 is the special rule and prevails. -/
theorem settled_if_building_rules_protective : Settled building326 work325Wide :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inr h, factory, Or.inl ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Building as an exception to čl. 325 st. 2. -/
def buildingWorks : Exception Case := { source := kzSource "čl. 326", holds := UnsafeBuilding }

/-- Not taken: if čl. 326 displaced čl. 325 st. 2 wherever both are met, nothing would collide. -/
theorem not_genuine_if_building_special :
    ¬ GenuineConflict { work325 with exceptions := [graver, buildingWorks] } building326 :=
  fun ⟨_, h⟩ => not_genuine_of_defeated
    (.inl ⟨buildingWorks, List.mem_cons_of_mem _ (List.mem_cons_self ..), h.1.2.1.1⟩) h

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for `work325`. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- `work325`, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := work325.source
    scope := work325.scope
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 3 60 f.punishment }

/-- `building326`, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := building326.source
    scope := building326.scope
    deontic := .duty fun s f => f.first = false → prisonFromTo (if s.mitigated then 3 else 12) 60 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2264
