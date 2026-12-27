import BihLaw.Defeasible

/-!
# BIH-3571, blind cross-check (MH-2535)

Independent second formalization, from the claim and the corpus text only. Čl. 186 st. 2 (trafficking in a person under 18) and
čl. 187 st. 1 (international inducing to prostitution) lay down prison ranges that do not meet. Čl. 48 st. 1 binds the court to the
'granicama koje su zakonom propisane za to krivično djelo'.
-/

namespace BihLaw.Findings.Bih3571CrossCheck

/-- The state Krivični zakon, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Krivični zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23"
    article }

/-- What is done with the victim (čl. 186 st. 2 'vrbuje, navodi, preveze, preda, sakrije ili primi'). -/
inductive Act where
  | recruits
  | induces
  | transports
  | handsOver
  | hides
  | receives
  deriving DecidableEq

/-- The purpose: the forms of exploitation of čl. 186 st. 2 and 7, or none. -/
inductive Purpose where
  | prostitution
  | otherSexual
  | forcedLabour
  | slaveryOrServitude
  | organs
  | otherExploitation
  | noExploitation
  deriving DecidableEq

/-- One person's act towards one victim. -/
structure Situation where
  act : Act
  purpose : Purpose
  victimAge : Nat
  /-- the exploitation, or the sexual services, are to take place in a state where the victim has no residence or whose national the
  victim is not (the same words in both articles) -/
  foreignThere : Bool
  /-- 'radi zarade ili druge koristi' (čl. 187 only) -/
  forGain : Bool
  /-- takes part in organising or running the services (čl. 187, last form) -/
  organises : Bool
  /-- serious harm to health, serious injury or death followed (čl. 186 st. 6) -/
  graveConsequence : Bool
  /-- 'osobito olakšavajuće okolnosti' (čl. 49 tač. b) -/
  specialMitigation : Bool

/-- Conduct: the prison sentence for the one offence, in months. Neither article has a fine. -/
abbrev Months := Nat

/-- 'najmanje deset godina'; the general maximum is twenty years (čl. 42 st. 1); with specially mitigating circumstances down to five
years (čl. 50 st. 1 tač. a). -/
def TraffickingBand (s : Situation) (m : Months) : Prop :=
  (if s.specialMitigation then 60 else 120) ≤ m ∧ m ≤ 240

/-- 'od šest mjeseci do pet godina'. Mitigation lowers only the floor; here it is dropped to the general minimum of one month. -/
def InducingBand (s : Situation) (m : Months) : Prop :=
  (if s.specialMitigation then 1 else 6) ≤ m ∧ m ≤ 60

/-- Čl. 186 st. 2: 'Ko vrbuje, navodi, preveze, preda, sakrije ili primi lice koje nije navršilo 18 godina života u svrhu
iskorištavanja prostitucijom ili drugim oblikom seksualnog iskorištavanja, prisilnim radom … u državi u kojoj to lice nema
prebivalište ili čiji nije državljanin'. No means and no gain are asked for; consent changes nothing (st. 9). St. 6 has its own
range. St. 3 (an official) has the same floor and is not modelled. -/
def trafficking : Norm Situation Months where
  source := kz "čl. 186 st. 2, čl. 48 st. 1"
  scope s := s.victimAge < 18 ∧ s.foreignThere = true ∧ s.purpose ≠ .noExploitation
  exceptions := [{ source := kz "čl. 186 st. 6", holds := fun s => s.graveConsequence = true }]
  deontic := .duty TraffickingBand

/-- Čl. 187 st. 1: 'Ko radi zarade ili druge koristi navodi, podstiče ili namamljuje drugog na pružanje seksualnih usluga ili na drugi
način omogući njegovu predaju drugome radi pružanja seksualnih usluga ili na bilo koji način učestvuje u organiziranju ili vođenju
pružanja seksualnih usluga u državi u kojoj to lice nema prebivalište ili čiji nije državljanin'. 'Drugog' has no age, and no clause
leaves the case to a graver offence. -/
def inducing : Norm Situation Months where
  source := kz "čl. 187 st. 1, čl. 48 st. 1"
  scope s := s.forGain = true ∧ s.foreignThere = true ∧ (s.purpose = .prostitution ∨ s.purpose = .otherSexual) ∧
    (s.act = .induces ∨ s.act = .recruits ∨ s.act = .handsOver ∨ s.organises = true)
  deontic := .duty InducingBand

/-- For money, someone induces a girl of sixteen to prostitution in a state whose national she is not. No grave consequence, no
specially mitigating circumstances. -/
def witness : Situation :=
  { act := .induces, purpose := .prostitution, victimAge := 16, foreignThere := true, forGain := true, organises := false
    graveConsequence := false, specialMitigation := false }

/-- Only čl. 186 st. 2: the same without any gain for the offender. The conditions so cross also when prostitution and inducing are
compared alone. -/
def withoutGain : Situation := { witness with forGain := false }

/-- Only čl. 187: the person induced is an adult. -/
def adult : Situation := { witness with victimAge := 25 }

theorem unsettled : ¬ Settled trafficking inducing ∧ ¬ Settled inducing trafficking :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := withoutGain) (by simp [trafficking, withoutGain, witness])
      (by simp [inducing, withoutGain]))
    (not_moreSpecific_of (t := adult) (by simp [inducing, adult, witness]) (by simp [trafficking, adult]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The girl of sixteen induced to prostitution abroad for money falls under both articles. One asks for at least ten years, the other
allows five at most: no sentence is in both ranges. -/
theorem conflict : GenuineConflict trafficking inducing := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ?_⟩, unsettled⟩
  · simp [trafficking, witness]
  · simp [trafficking, witness]
  · simp [inducing, witness]
  · simp [inducing]
  · intro c h
    exact absurd (Nat.le_trans h.1.1 h.2.2) (by simp [witness])

/-- Control: with specially mitigating circumstances exactly five years honours both. The witness excludes them. -/
theorem five_years_if_specially_mitigated :
    TraffickingBand { witness with specialMitigation := true } 60 ∧
      InducingBand { witness with specialMitigation := true } 60 := by
  simp [TraffickingBand, InducingBand]

/-- Čl. 186 st. 2 cut down to inducing to prostitution, with gain read into 'iskorištavanje'. -/
def gainImplied : Norm Situation Months :=
  { trafficking with scope := fun s =>
      trafficking.scope s ∧ s.act = .induces ∧ s.purpose = .prostitution ∧ s.forGain = true }

/-- Control: if exploitation by prostitution always meant gain and that limb were compared alone, čl. 186 st. 2 would be the special
rule. The text asks for gain in čl. 187 only. -/
theorem settled_if_gain_implied : Settled gainImplied inducing :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ ⟨⟨_, hf, _⟩, ha, hp, hg⟩ => ⟨hg, hf, Or.inl hp, Or.inl ha⟩,
     adult, by simp [inducing, adult, witness], by simp [gainImplied, trafficking, adult]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the act two offences (čl. 53 st. 1), each range would bound its own sentence. It is read as one: the same victim, the
same act and the same harm. -/
theorem no_collision_if_two : ∃ a b, TraffickingBand witness a ∧ InducingBand witness b :=
  ⟨120, 60, by simp [TraffickingBand, witness], by simp [InducingBand, witness]⟩

end BihLaw.Findings.Bih3571CrossCheck
