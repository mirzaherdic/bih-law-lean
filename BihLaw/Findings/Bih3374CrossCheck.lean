import BihLaw.Defeasible

/-!
# BIH-3374, blind cross-check (MH-2493)

Written from the claim and the corpus text, before the first formalization was opened.

* Zakon o udruženjima i fondacijama čl. 11 st. 1: 'Udruženje mogu osnovati najmanje tri fizička odnosno pravna lica koja su državljani Bosne i Hercegovine, ili stranci koji su
  stalno nastanjeni ili borave duže od jedne godine na teritoriji Federacije sami ili zajedno s građanima Federacije.' A foreigner needs one of the two: settled, or here
  longer than a year. A stay of exactly one year is not enough.
* It is read as a closed list: who is not in it may not found. An inference from 'mogu osnovati … koja su'; čl. 20 st. 1 opens foundations to 'domaćih odnosno stranih' persons without
  a word on residence, so the difference is meant. `no_collision_if_list_open` is the other reading.
* Whether every founder must be in the list or three such founders are enough is not said. The witness is outside on both readings (`conflict_if_three_suffice`).
* Čl. 31 names čl. 14, 22 and 28 as what the register checks, not čl. 11. That bears on how the rule is enforced, not on what it says.
* State Zakon o strancima (88/15, 34/21, 63/23) čl. 11 st. 2: 'Stranci mogu osnivati udruženja prema propisima kojima se uređuje osnivanje …'. It sends back to these rules and lifts nothing.
* Convention čl. 11 st. 1: 'Svako ima pravo na slobodu mirnog okupljanja i udruživanja s drugima'. St. 2: no limit 'izuzev na način propisan zakonom i koji je neohodan u
  demokratskom društvu' for a listed aim. Covenant čl. 22 st. 1 and 2 say the same of 'Svako lice'.
* Priority: Ustav BiH čl. II st. 2 puts the Convention above all other laws, Ustav FBiH čl. VII.3 every treaty in force above the Federation's legislation. That names the norm to
  apply and settles nothing: the law is of another legal order.
* That the rule is fixed does not prove that it is unnecessary: a legislator may draw a clear line. So the theorem has the open term as a hypothesis.
-/

namespace BihLaw.Findings.Bih3374CrossCheck

open BihLaw

/-- A natural person wants to found an association of the Federation with others who want it too. -/
structure Case where
  /-- 'državljani Bosne i Hercegovine' -/
  citizen : Bool
  /-- 'stalno nastanjeni … na teritoriji Federacije' -/
  settled : Bool
  /-- days of stay on the territory of the Federation; a year is 365 -/
  daysInFederation : Nat
  /-- how many of the other founders are in the list of čl. 11 st. 1 -/
  othersInList : Nat
  /-- the association is meant for political activity -/
  political : Bool
  /-- under the jurisdiction of BiH and on its territory (Convention čl. 1, Covenant čl. 2 st. 1) -/
  underJurisdiction : Bool
  soldierOrPolice : Bool
  stateAdministration : Bool
  /-- a derogation declared in a public emergency covers the case -/
  derogation : Bool

inductive Conduct where
  | foundAssociation
  /-- a foundation (čl. 20), or nothing -/
  | other
  deriving DecidableEq

/-- Čl. 11 st. 1: a citizen, or a foreigner settled in the Federation or staying there 'duže od jedne godine'. -/
def InList (s : Case) : Prop := s.citizen = true ∨ s.settled = true ∨ 365 < s.daysInFederation

def associationsLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o udruženjima i fondacijama", gazette := "Službene novine Federacije BiH 45/02", article }

def convention (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda"
    gazette := "Službeni glasnik BiH 6/99 (publication of the Convention with its protocols; text not read, see notes); text read: Council of Europe / European Court of Human Rights, Bosnian translation"
    article }

def covenant (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Međunarodni pakt o građanskim i političkim pravima"
    gazette := "Službeni list SFRJ – Međunarodni ugovori 7/71 (binds BiH by succession; Ustav BiH, Aneks I tač. 7; issue not read, see notes); text read: UN Mission in Kosovo, Bosnian translation"
    article }

/-- Convention čl. 11 st. 2: a limit must be 'propisan zakonom' and 'neohodan [sic] u demokratskom društvu' for one of the listed aims. -/
def necessary : OpenTerm Case :=
  { term := "neohodan u demokratskom društvu", source := convention "čl. 11 st. 2"
    decidedBy := "the court that reviews the refusal of entry in the register; the Constitutional Court of BiH; the European Court of Human Rights"
    why := "Whether the bar on founders with a shorter stay serves a listed aim and is proportionate to it is weighed on the facts; the text gives no measure." }

/-- Covenant čl. 22 st. 2: only limits 'predviđenih zakonom a koja su potrebna u demokratskom društvu' for one of the listed aims. -/
def needed : OpenTerm Case :=
  { term := "potrebna u demokratskom društvu", source := covenant "čl. 22 st. 2"
    decidedBy := "the court that reviews the refusal of entry in the register; the Constitutional Court of BiH; the European Court of Human Rights"
    why := "Whether the bar on founders with a shorter stay serves a listed aim and is proportionate to it is weighed on the facts; the text gives no measure." }

/-- Ustav BiH čl. II st. 2: 'Ovi akti imaju prioritet nad svim ostalim zakonima.' -/
def overLaws (src : Source) : Prop := src.rank ≠ .constitution

/-- Ustav FBiH čl. VII.3: 'U slučaju nesaglasnosti međunarodnog ugovora, odnosno sporazuma i zakonodavstva, preovladava međunarodni ugovor, odnosno sporazum.' -/
def overFederationLaws (src : Source) : Prop := src.jurisdiction = .fbih ∧ src.rank ≠ .constitution

/-- Convention čl. 11 st. 2, second sentence; Covenant čl. 22 st. 2, second sentence: lawful limits on the armed forces and the police; the Convention adds the state administration. -/
def servants (src : Source) (administration : Bool) : Exception Case :=
  { source := src, holds := fun s => s.soldierOrPolice = true ∨ (administration = true ∧ s.stateAdministration = true) }

/-- Convention čl. 15 st. 1 and Covenant čl. 4 st. 1: a derogation in a public emergency. -/
def emergency (src : Source) : Exception Case := { source := src, holds := fun s => s.derogation = true }

/-- Convention čl. 16: nothing in čl. 10, 11 and 14 prevents the state 'da ograničavaju političku djelatnost stranaca'. The Covenant has no such article. -/
def politicalAliens : Exception Case := { source := convention "čl. 16", holds := fun s => s.citizen = false ∧ s.political = true }

/-- Convention čl. 11 st. 1: 'Svako ima pravo na slobodu … udruživanja s drugima'; founding an association is its first use. Čl. 1: it is owed to all 'pod svojom jurisdikcijom'. -/
def foundConvention : Norm Case Conduct where
  source := convention "čl. 11 st. 1"
  scope s := s.underJurisdiction = true
  exceptions := [⟨convention "čl. 11 st. 2", necessary.Holds⟩, servants (convention "čl. 11 st. 2") true, emergency (convention "čl. 15 st. 1"), politicalAliens]
  outranks := overLaws
  deontic := .permission fun _ c => c = .foundAssociation

/-- Covenant čl. 22 st. 1: 'Svako lice ima pravo da se slobodno udruži sa drugim licima'. Čl. 2 st. 1: to all 'na njihovoj teritoriji' and under their jurisdiction. -/
def foundCovenant : Norm Case Conduct where
  source := covenant "čl. 22 st. 1"
  scope s := s.underJurisdiction = true
  exceptions := [⟨covenant "čl. 22 st. 2", needed.Holds⟩, servants (covenant "čl. 22 st. 2") false, emergency (covenant "čl. 4 st. 1")]
  outranks := overFederationLaws
  deontic := .permission fun _ c => c = .foundAssociation

/-- Associations law čl. 11 st. 1: a person outside the list may not found an association. -/
def foundersList : Norm Case Conduct where
  source := associationsLaw "čl. 11 st. 1"
  enacted := 20020928
  scope s := ¬ InList s
  deontic := .duty fun _ c => c ≠ .foundAssociation

/-- A foreigner eight months in the Federation on a temporary stay, with two others in the same position; a chess club, not political. -/
def witness : Case := ⟨false, false, 240, 0, false, true, false, false, false⟩

theorem ban_applies : foundersList.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [foundersList, InList, witness])

theorem convention_applies (h : ¬ necessary.Holds witness) : foundConvention.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [foundConvention, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | he
  · exact h
  · rcases he with rfl | rfl | rfl <;> simp [servants, emergency, politicalAliens, witness]

theorem covenant_applies (h : ¬ needed.Holds witness) : foundCovenant.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [foundCovenant, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | he
  · exact h
  · rcases he with rfl | rfl <;> simp [servants, emergency, witness]

/-- No rule points to a Federation law over a treaty that yields to nothing. -/
theorem no_priority_of_law {a b : Norm Case Conduct} (hj : b.source.jurisdiction ≠ a.source.jurisdiction)
    (hy : ¬ b.yields a.source) (ho : ¬ a.outranks b.source) (hf : a.source.jurisdiction = .fbih) {β : Basis} :
    ¬ PrevailsBy β a b := by
  intro h
  cases β with
  | specialis => exact hj h.1.symm
  | posterior => exact hj h.1.symm
  | superior =>
    rcases h.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact hj h.symm
    · rw [hf] at h; cases h
    · exact ho h
  | express =>
    rcases h with h | ⟨_, h, _⟩
    · exact hy h
    · exact hj h.symm

/-- The witness lives lawfully in the Federation for eight months, is not settled and no citizen, and wants to found a chess club with two others like that. Both treaties give
everyone in the country the freedom to do so; the law keeps founding to citizens and to foreigners settled or longer than a year here. Hypothesis: the bar is not necessary in this case. -/
theorem conflict (h : ¬ necessary.Holds witness) : GenuineConflict foundConvention foundersList :=
  ⟨witness, ⟨convention_applies h, ban_applies, .foundAssociation, rfl, fun hc => hc rfl⟩,
    unsettled_of_order_ne (by simp [foundConvention, convention, foundersList, associationsLaw]) id id⟩

/-- The same against the Covenant. -/
theorem conflict_covenant (h : ¬ needed.Holds witness) : GenuineConflict foundCovenant foundersList :=
  ⟨witness, ⟨covenant_applies h, ban_applies, .foundAssociation, rfl, fun hc => hc rfl⟩,
    unsettled_of_order_ne (by simp [foundCovenant, covenant, foundersList, associationsLaw]) id id⟩

theorem prevails (h : ¬ necessary.Holds witness) : Prevails foundConvention foundersList witness := by
  refine ⟨convention_applies h, ban_applies, ⟨.superior, Or.inr (Or.inr (by simp [foundConvention, overLaws, foundersList, associationsLaw])), id⟩, ?_⟩
  exact fun β hp => no_priority_of_law (by simp [foundConvention, convention, foundersList, associationsLaw]) id id rfl hp

theorem covenant_prevails (h : ¬ needed.Holds witness) : Prevails foundCovenant foundersList witness := by
  refine ⟨covenant_applies h, ban_applies, ⟨.superior, Or.inr (Or.inr (by simp [foundCovenant, overFederationLaws, foundersList, associationsLaw])), id⟩, ?_⟩
  exact fun β hp => no_priority_of_law (by simp [foundCovenant, covenant, foundersList, associationsLaw]) id id rfl hp

/-! ## Controls: the other readings -/

/-- Where the limit is necessary, the freedom gives way and nothing collides. -/
theorem no_collision_if_necessary {s : Case} (h : necessary.Holds s) : ¬ Collide foundConvention foundersList s :=
  not_collide_of_defeated_left ⟨⟨convention "čl. 11 st. 2", necessary.Holds⟩, by simp [foundConvention], h⟩

theorem no_collision_if_needed {s : Case} (h : needed.Holds s) : ¬ Collide foundCovenant foundersList s :=
  not_collide_of_defeated_left ⟨⟨covenant "čl. 22 st. 2", needed.Holds⟩, by simp [foundCovenant], h⟩

/-- Were a clear line drawn by a law enough by itself, whatever its effect in the single case, nothing would collide anywhere. -/
theorem no_collision_if_fixed_line_enough (s : Case) :
    ¬ Collide { foundConvention with exceptions := ⟨convention "čl. 11 st. 2", foundersList.scope⟩ :: foundConvention.exceptions } foundersList s :=
  fun h => h.1.2 _ (List.mem_cons_self _ _) h.2.1.1

/-- Three founders in the list suffice, and others may join them: then the bar needs a group with fewer than three. -/
def foundersListThree : Norm Case Conduct := { foundersList with scope := fun s => ¬ InList s ∧ s.othersInList < 3 }

theorem conflict_if_three_suffice (h : ¬ necessary.Holds witness) : GenuineConflict foundConvention foundersListThree :=
  ⟨witness, ⟨convention_applies h, Norm.applies_of_no_exceptions rfl ⟨ban_applies.1, by decide⟩, .foundAssociation, rfl, fun hc => hc rfl⟩,
    unsettled_of_order_ne (by simp [foundConvention, convention, foundersListThree, foundersList, associationsLaw]) id id⟩

/-- Were čl. 11 st. 1 only a permission for those it names, it would forbid nothing. -/
theorem no_collision_if_list_open (s : Case) :
    ¬ Collide foundConvention { foundersList with scope := InList, deontic := .permission fun _ c => c = .foundAssociation } s :=
  fun h => h.2.2

/-- After more than a year the bar is gone. -/
theorem no_bar_after_a_year {s : Case} (h : 365 < s.daysInFederation) : ¬ foundersList.applies s :=
  fun ha => ha.1 (Or.inr (Or.inr h))

end BihLaw.Findings.Bih3374CrossCheck
