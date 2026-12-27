import BihLaw.Defeasible

/-!
# BIH-3375, blind cross-check (MH-2493)

Written from the claim and the corpus text, before the first formalization was opened.

* Zakon o udruženjima i fondacijama čl. 16 st. 1: 'Član udruženja može biti državljanin Bosne i Hercegovine, strano lice koje ima stalni ili privremeni boravak u Bosni i
  Hercegovini, ili pravno lice koje dobrovoljno pristupi udruženju na način propisan statutom.'
* State Zakon o strancima (88/15, 34/21, 63/23) čl. 47 st. 1 has four kinds of stay: 'a) vizni, b) bezvizni, c) privremeni, i d) stalni boravak'. The associations law uses two of these
  words, so a foreigner here on a visa or without needing one has no residence in its sense. The law of 2002 is older; the reading is an inference.
* The list is read as closed; `no_collision_if_list_open` is the other reading. The natural persons are considered here; a foreign legal person is not shut out by the words.
* St. 2 lets minors take part as members with no word on residence: an exception. St. 3 (honorary members) is another position than membership.
* The association wants the person; nobody has a right against an association to be admitted.
* A foreigner who lives abroad may be outside the jurisdiction of BiH. The witness is in the country, so this need not be decided.
* Convention čl. 11 st. 1: 'Svako ima pravo na slobodu mirnog okupljanja i udruživanja s drugima'. St. 2: no limit 'izuzev na način propisan zakonom i koji je neohodan u
  demokratskom društvu' for a listed aim. Covenant čl. 22 st. 1 and 2 say the same of 'Svako lice'.
* Priority: Ustav BiH čl. II st. 2 puts the Convention above all other laws, Ustav FBiH čl. VII.3 every treaty in force above the Federation's legislation. That names the norm to
  apply and settles nothing: the law is of another legal order.
* That the rule is fixed does not prove that it is unnecessary: a legislator may draw a clear line. So the theorem has the open term as a hypothesis.
-/

namespace BihLaw.Findings.Bih3375CrossCheck

open BihLaw

/-- The stay of a foreigner in BiH (Zakon o strancima čl. 47), or none. -/
inductive Stay where
  | permanent | temporary | visa | visaFree | none
  deriving DecidableEq

/-- A natural person wants to join an association of the Federation, which is ready to admit them under its statute. -/
structure Case where
  /-- 'državljanin Bosne i Hercegovine' -/
  citizen : Bool
  stay : Stay
  minor : Bool
  /-- membership means political activity -/
  political : Bool
  /-- under the jurisdiction of BiH and on its territory (Convention čl. 1, Covenant čl. 2 st. 1) -/
  underJurisdiction : Bool
  soldierOrPolice : Bool
  stateAdministration : Bool
  /-- a derogation declared in a public emergency covers the case -/
  derogation : Bool

inductive Conduct where
  | join
  /-- honorary membership (čl. 16 st. 3), or nothing -/
  | other
  deriving DecidableEq

/-- Čl. 16 st. 1: a citizen, or a foreigner with 'stalni ili privremeni boravak u Bosni i Hercegovini'. -/
def InList (s : Case) : Prop := s.citizen = true ∨ s.stay = .permanent ∨ s.stay = .temporary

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
    decidedBy := "the court that reviews the act against the association or the member; the Constitutional Court of BiH; the European Court of Human Rights"
    why := "Whether the bar on members without residence serves a listed aim and is proportionate to it is weighed on the facts; the text gives no measure." }

/-- Covenant čl. 22 st. 2: only limits 'predviđenih zakonom a koja su potrebna u demokratskom društvu' for one of the listed aims. -/
def needed : OpenTerm Case :=
  { term := "potrebna u demokratskom društvu", source := covenant "čl. 22 st. 2"
    decidedBy := "the court that reviews the act against the association or the member; the Constitutional Court of BiH; the European Court of Human Rights"
    why := "Whether the bar on members without residence serves a listed aim and is proportionate to it is weighed on the facts; the text gives no measure." }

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

/-- Convention čl. 11 st. 1: 'Svako ima pravo na slobodu … udruživanja s drugima'; joining an association is a use of it. Čl. 1: it is owed to all 'pod svojom jurisdikcijom'. -/
def joinConvention : Norm Case Conduct where
  source := convention "čl. 11 st. 1"
  scope s := s.underJurisdiction = true
  exceptions := [⟨convention "čl. 11 st. 2", necessary.Holds⟩, servants (convention "čl. 11 st. 2") true, emergency (convention "čl. 15 st. 1"), politicalAliens]
  outranks := overLaws
  deontic := .permission fun _ c => c = .join

/-- Covenant čl. 22 st. 1: 'Svako lice ima pravo da se slobodno udruži sa drugim licima'. Čl. 2 st. 1: to all 'na njihovoj teritoriji' and under their jurisdiction. -/
def joinCovenant : Norm Case Conduct where
  source := covenant "čl. 22 st. 1"
  scope s := s.underJurisdiction = true
  exceptions := [⟨covenant "čl. 22 st. 2", needed.Holds⟩, servants (covenant "čl. 22 st. 2") false, emergency (covenant "čl. 4 st. 1")]
  outranks := overFederationLaws
  deontic := .permission fun _ c => c = .join

/-- Associations law čl. 16 st. 2: 'Maloljetna lica mogu sudjelovati kao članovi u radu udruženja na način propisan statutom.' -/
def minors : Exception Case := { source := associationsLaw "čl. 16 st. 2", holds := fun s => s.minor = true }

/-- Associations law čl. 16 st. 1: a natural person outside the list may not be a member. -/
def membersList : Norm Case Conduct where
  source := associationsLaw "čl. 16 st. 1"
  enacted := 20020928
  scope s := ¬ InList s
  exceptions := [minors]
  deontic := .duty fun _ c => c ≠ .join

/-- An adult foreigner in Sarajevo for two months without needing a visa ('bezvizni boravak'), who wants to join a mountaineering club. -/
def witness : Case := ⟨false, .visaFree, false, false, true, false, false, false⟩

theorem ban_applies : membersList.applies witness := by
  refine ⟨by simp [membersList, InList, witness], ?_⟩
  intro e he
  simp only [membersList, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  simp [minors, witness]

theorem convention_applies (h : ¬ necessary.Holds witness) : joinConvention.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [joinConvention, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | he
  · exact h
  · rcases he with rfl | rfl | rfl <;> simp [servants, emergency, politicalAliens, witness]

theorem covenant_applies (h : ¬ needed.Holds witness) : joinCovenant.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [joinCovenant, List.mem_cons, List.not_mem_nil, or_false] at he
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

/-- The witness is lawfully in the country without a visa, has neither a temporary nor a permanent residence, and wants to join a mountaineering club that would take them. Both
treaties give everyone here that freedom; the law keeps membership to citizens and residents. Hypothesis: the bar is not necessary in this case. -/
theorem conflict (h : ¬ necessary.Holds witness) : GenuineConflict joinConvention membersList :=
  ⟨witness, ⟨convention_applies h, ban_applies, .join, rfl, fun hc => hc rfl⟩,
    unsettled_of_order_ne (by simp [joinConvention, convention, membersList, associationsLaw]) id id⟩

/-- The same against the Covenant. -/
theorem conflict_covenant (h : ¬ needed.Holds witness) : GenuineConflict joinCovenant membersList :=
  ⟨witness, ⟨covenant_applies h, ban_applies, .join, rfl, fun hc => hc rfl⟩,
    unsettled_of_order_ne (by simp [joinCovenant, covenant, membersList, associationsLaw]) id id⟩

theorem prevails (h : ¬ necessary.Holds witness) : Prevails joinConvention membersList witness := by
  refine ⟨convention_applies h, ban_applies, ⟨.superior, Or.inr (Or.inr (by simp [joinConvention, overLaws, membersList, associationsLaw])), id⟩, ?_⟩
  exact fun β hp => no_priority_of_law (by simp [joinConvention, convention, membersList, associationsLaw]) id id rfl hp

theorem covenant_prevails (h : ¬ needed.Holds witness) : Prevails joinCovenant membersList witness := by
  refine ⟨covenant_applies h, ban_applies, ⟨.superior, Or.inr (Or.inr (by simp [joinCovenant, overFederationLaws, membersList, associationsLaw])), id⟩, ?_⟩
  exact fun β hp => no_priority_of_law (by simp [joinCovenant, covenant, membersList, associationsLaw]) id id rfl hp

/-! ## Controls: the other readings -/

/-- Where the limit is necessary, the freedom gives way and nothing collides. -/
theorem no_collision_if_necessary {s : Case} (h : necessary.Holds s) : ¬ Collide joinConvention membersList s :=
  not_collide_of_defeated_left ⟨⟨convention "čl. 11 st. 2", necessary.Holds⟩, by simp [joinConvention], h⟩

theorem no_collision_if_needed {s : Case} (h : needed.Holds s) : ¬ Collide joinCovenant membersList s :=
  not_collide_of_defeated_left ⟨⟨covenant "čl. 22 st. 2", needed.Holds⟩, by simp [joinCovenant], h⟩

/-- Were a clear line drawn by a law enough by itself, whatever its effect in the single case, nothing would collide anywhere. -/
theorem no_collision_if_fixed_line_enough (s : Case) :
    ¬ Collide { joinConvention with exceptions := ⟨convention "čl. 11 st. 2", membersList.scope⟩ :: joinConvention.exceptions } membersList s :=
  fun h => h.1.2 _ (List.mem_cons_self _ _) h.2.1.1

/-- Were čl. 16 st. 1 only a permission for those it names, it would forbid nothing. -/
theorem no_collision_if_list_open (s : Case) :
    ¬ Collide joinConvention { membersList with scope := InList, deontic := .permission fun _ c => c = .join } s :=
  fun h => h.2.2

/-- 'Boravak' read as any lawful stay of čl. 47 of the law on foreigners. -/
def membersListAnyStay : Norm Case Conduct :=
  { membersList with scope := fun s => s.citizen = false ∧ s.stay = .none }

/-- Then the visitor may be a member, and only a foreigner with no lawful stay is shut out. -/
theorem witness_free_if_any_stay : ¬ membersListAnyStay.applies witness := fun h => absurd h.1.2 (by decide)

end BihLaw.Findings.Bih3375CrossCheck
