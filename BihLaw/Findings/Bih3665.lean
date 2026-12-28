import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3665: the responsible person on a building site who breaks safety rules and endangers life: three months to five years (Brčko Krivični zakon čl. 319 st. 2) vs one to five years (čl. 320 st. 1)

The Krivični zakon Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 19/20, consolidated text, with 3/24 and 14/24 applied in corpus/).
Formalized in MH-2655.

The law: 'Odgovorno lice u rudniku, tvornici, radionici ili na drugom mjestu gdje se obavlja rad, koje ne postavi zaštitne sprave ili ih ne održava u ispravnom stanju ili ih u
slučaju potrebe ne stavi u rad ili uopće ne postupa po propisima ili tehničkim pravilima o zaštitnim mjerama i na taj način izazove opasnost za život ljudi ili imovinu većeg
obima, kaznit će se kaznom zatvora od tri mjeseca do pet godina.' (čl. 319 st. 2). 'Odgovorno lice koje pri projektiranju, upravljanju ili izvođenju gradnje ili građevinskih
radova postupi protivno propisima ili općepriznatim tehničkim pravilima i time izazove opasnost za život ili tijelo ljudi ili za imovinu većeg obima, kaznit će se kaznom
zatvora od jedne do pet godina.' (čl. 320 st. 1).

Modelling choices.
* Situation: a responsible person (both articles) acts with intent as to the breach and the danger (negligence: up to three years in both, čl. 319 st. 3, čl. 320 st. 2).
  Grave injury, death, damage of large extent and the motive of hatred have one band for both articles (čl. 322 st. 1, 2): an exception of each.
* A building site is a place where work is done: 'na drugom mjestu gdje se obavlja rad'. The Zakon o sigurnosti i zaštiti zdravlja radnika na radu (Službeni glasnik Brčko
  distrikta BiH 20/13, 7/21) čl. 2 also counts the 'radno mjesto' 'na privremenim i pomičnim gradilištima'.
* The rule broken. The witness breaks a rule that is both one for building works and a protective measure: čl. 22 st. 3 of that law binds whoever carries out the works 'na
  izgradnji ili rekonstrukciji građevinskog objekta' (st. 2) to provide 'održavanje i provođenje mjera za sigurnost i zaštitu zdravlja' in line with the plan of the site; in
  the witness that plan prescribes the guard rails. If 'propisi' in čl. 320 left out every rule on protection at work, nothing would collide: `no_collision_if_protection_outside`. Not
  taken: čl. 320 says 'propisima' without a limit.
* Specialty. The conditions cross: čl. 319 st. 2 covers every workplace, but only protective measures and no danger to the body alone; čl. 320 st. 1 only building, but every
  technical rule, the design included. If every breach of a building rule were one of protective measures at a workplace, čl. 320 would be the narrower rule and prevail
  (`settled_if_building_rules_protective`). Not taken: a mistake in a design made at a desk breaks no protective measure at work.
* Building as an exception to čl. 319 st. 2, which no words lay down, would remove the conflict: `not_genuine_if_building_special`.
* One offence described twice (`docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act"): the same person, the same omission, the same danger to the
  same workers, in one chapter. Neither article names a harm that the other leaves out. Were they two: `no_collision_if_two`.
* Mitigation (čl. 50, 51 st. 1 tač. d) brings the floor of one year down to three months: the witness has no ground for it.
* Conduct: the punishment the court determines for the act. A band bounds the court and leaves the choice within it to the court (čl. 49 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): one band is the permission to choose within it, the other the duty to
  stay within it. As two duties only, overlapping bands would not collide. Prison lasts from 30 days, written as one month, to 20 years (čl. 43 st. 1).
* Priority: one act, so posterior does not order the two; neither article names the other or gives way to a graver offence; the conditions cross, so specialis does not
  order them either.
-/

namespace BihLaw.Findings.Bih3665

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- An article of the Krivični zakon. -/
def kzSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- A responsible person breaks rules with intent and so causes danger. -/
structure Case where
  /-- A mine, a factory, a workshop or another place where work is done (čl. 319 st. 2). -/
  workplace : Bool
  /-- Protective devices are not put up, kept in order or used, or other rules on protective measures are not followed (čl. 319 st. 2). -/
  protectiveBreach : Bool
  /-- In the design, direction or carrying out of building or building works (čl. 320 st. 1). -/
  building : Bool
  /-- Regulations or generally recognised technical rules are broken in it (čl. 320 st. 1). -/
  buildingRuleBreach : Bool
  /-- Danger to the life of people or to property of larger extent (both articles). -/
  dangerLifeOrProperty : Bool
  /-- Danger to the body of people (čl. 320 st. 1 only). -/
  dangerBody : Bool
  /-- Grave injury, death or property damage of large extent came of it, or it was done out of hatred (čl. 322 st. 1, 2). -/
  graverForm : Bool
  /-- The court finds particularly mitigating circumstances (čl. 50). -/
  mitigated : Bool
  deriving DecidableEq, Repr

/-- The conditions of čl. 319 st. 2. -/
def UnsafeWork (s : Case) : Prop := s.workplace = true ∧ s.protectiveBreach = true ∧ s.dangerLifeOrProperty = true

/-- The conditions of čl. 320 st. 1. -/
def UnsafeBuilding (s : Case) : Prop :=
  s.building = true ∧ s.buildingRuleBreach = true ∧ (s.dangerLifeOrProperty = true ∨ s.dangerBody = true)

/-- Čl. 322: 'Ako je krivičnim djelom iz … člana 319 … stavovi 1 i 2 i člana 320 … stav 1 ovoga zakona neko lice teško tjelesno povrijeđeno ili je prouzrokovana imovinska
šteta velikih razmjera ili su ta krivična djela počinjena iz mržnje …' (st. 1), '… prouzrokovana smrt jednog ili više lica …' (st. 2): one band for both articles. -/
def graver : Exception Case := { source := kzSource "čl. 322 st. 1, 2", holds := fun s => s.graverForm = true }

/-- Čl. 319 st. 2, quoted above. The court may impose three months to five years. -/
def work319 : Norm Case Punishment :=
  { source := kzSource "čl. 319 st. 2"
    scope := UnsafeWork
    exceptions := [graver]
    deontic := .permission fun _ p => prisonFromTo 3 60 p }

/-- Čl. 320 st. 1, quoted above. The court must stay within one to five years; with mitigation the floor is three months. -/
def building320 : Norm Case Punishment :=
  { source := kzSource "čl. 320 st. 1"
    scope := UnsafeBuilding
    exceptions := [graver]
    deontic := .duty fun s p => prisonFromTo (if s.mitigated then 3 else 12) 60 p }

/-- Witness: the person in charge of a building site knowingly has workers on a scaffold without guard rails; nobody is hurt. -/
def witness : Case :=
  { workplace := true, protectiveBreach := true, building := true, buildingRuleBreach := true, dangerLifeOrProperty := true, dangerBody := true,
    graverForm := false, mitigated := false }

/-- A factory runs a press without its guard: čl. 319 only. -/
def factory : Case := { witness with building := false, buildingRuleBreach := false }

/-- A designer miscalculates a roof against the technical rules: čl. 320 only. -/
def design : Case := { witness with workplace := false, protectiveBreach := false }

theorem applies_of {n : Norm Case Punishment} {s : Case} (he : n.exceptions = [graver]) (h : n.scope s) (hg : s.graverForm = false) :
    n.applies s := by
  refine ⟨h, ?_⟩
  rw [he]
  intro e hm hh
  cases List.mem_singleton.1 hm
  exact Bool.noConfusion (hg.symm.trans hh)

theorem collide : Collide work319 building320 witness :=
  ⟨applies_of rfl ⟨rfl, rfl, rfl⟩ rfl, applies_of rfl ⟨rfl, rfl, Or.inl rfl⟩ rfl,
    .prison 6, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩

/-- The witness in words: the person in charge of a building site knowingly has workers on a scaffold without guard rails, so their lives are in danger; nobody is
hurt and there are no mitigating circumstances. Protective devices are missing at a place of work (čl. 319 st. 2), and building works are carried out against the regulations (čl. 320
st. 1). Six months are allowed by the first and below the floor of the second. Neither article names the other, and each has cases the other lacks. -/
theorem conflict : GenuineConflict work319 building320 :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := factory) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := design) ⟨rfl, rfl, Or.inl rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The readings that would order the two articles -/

/-- Čl. 319 st. 2 if every breach of a building rule were one of protective measures at a place of work. -/
def work319Wide : Norm Case Punishment :=
  { work319 with scope := fun s => UnsafeWork s ∨ UnsafeBuilding s }

/-- Not taken: on that reading čl. 320 st. 1 is the special rule and prevails. -/
theorem settled_if_building_rules_protective : Settled building320 work319Wide :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inr h, factory, Or.inl ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Building as an exception to čl. 319 st. 2. -/
def buildingWorks : Exception Case := { source := kzSource "čl. 320", holds := UnsafeBuilding }

/-- Not taken: if čl. 320 displaced čl. 319 st. 2 wherever both are met, nothing would collide. -/
theorem not_genuine_if_building_special :
    ¬ GenuineConflict { work319 with exceptions := [graver, buildingWorks] } building320 :=
  fun ⟨_, h⟩ => not_genuine_of_defeated
    (.inl ⟨buildingWorks, List.mem_cons_of_mem _ (List.mem_cons_self ..), h.1.2.1.1⟩) h

/-- Čl. 320 st. 1 if 'propisi' left out the rules on protective measures: a breach that is also one of those is outside it. -/
def building320NoProtection : Norm Case Punishment :=
  { building320 with scope := fun s => UnsafeBuilding s ∧ s.protectiveBreach = false }

/-- Not taken: then no case would be under both. -/
theorem no_collision_if_protection_outside (s : Case) : ¬ Collide work319 building320NoProtection s :=
  fun h => Bool.noConfusion (h.1.1.2.1.symm.trans h.2.1.1.2)

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne za svako od tih
krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for `work319`. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- `work319`, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := work319.source
    scope := work319.scope
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 3 60 f.punishment }

/-- `building320`, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := building320.source
    scope := building320.scope
    deontic := .duty fun s f => f.first = false → prisonFromTo (if s.mitigated then 3 else 12) 60 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3665
