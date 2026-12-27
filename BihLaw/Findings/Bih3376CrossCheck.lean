import BihLaw.Defeasible

/-!
# BIH-3376, blind cross-check (MH-2493)

Written from the claim and the corpus text, before the first formalization was opened.

* Zakon o udruženjima i fondacijama čl. 44 st. 1: 'Udruženju odnosno fondaciji zabranit će se rad: … 3) ako nakon prekršajnog kažnjavanja u povratu (član 50.) nastavi da djeluje.'
  St. 2: the prosecutor starts the proceedings. Čl. 45 st. 1: the court bans by judgment; čl. 42: the association is then struck off. 'Zabranit će se' is an order.
* 'Član 50.' is a slip for čl. 51: čl. 50 has no misdemeanour. Čl. 51 st. 1 tač. 3 fines an association that does not report a change of registered data within 30 days (čl. 33).
* 'U povratu' is not defined. It is read as at least two fines that still count. FBiH Zakon o prekršajima (63/14, 19/25) čl. 100 strikes a fine from the record after two years without a
  new misdemeanour; that such a fine no longer counts is an inference in the association's favour.
* 'Nastavi da djeluje': by its words any further work is enough. Next to tač. 2 (goes on with activities outside its aims) it can also mean going on with the breach. The narrower reading is
  taken, so the association is late once more; `conflict_if_any_work` is the wider one.
* Ustav BiH čl. II st. 6 binds 'svi sudovi' to the rights of the Convention, and Ustav FBiH čl. VII.3 makes the Covenant part of the Federation's law; so the court has two duties.
* A ban ends the association; it is the hardest limit of the freedom there is. That the members may found another one is read as no answer: an inference.
* Convention čl. 11 st. 1: 'Svako ima pravo na slobodu mirnog okupljanja i udruživanja s drugima'. St. 2: no limit 'izuzev na način propisan zakonom i koji je neohodan u
  demokratskom društvu' for a listed aim. Covenant čl. 22 st. 1 and 2 say the same of 'Svako lice'.
* Priority: Ustav BiH čl. II st. 2 puts the Convention above all other laws, Ustav FBiH čl. VII.3 every treaty in force above the Federation's legislation. That names the norm to
  apply and settles nothing: the law is of another legal order.
* That the rule is fixed does not prove that it is unnecessary: a legislator may draw a clear line. So the theorem has the open term as a hypothesis.
-/

namespace BihLaw.Findings.Bih3376CrossCheck

open BihLaw

/-- The court rules on the prosecutor's motion to ban an association entered in a register of the Federation. -/
structure Case where
  /-- fines under čl. 51 that still count -/
  fines : Nat
  /-- once more did not report a change within 30 days, after the last fine -/
  lateAgain : Bool
  /-- still works after the last fine -/
  works : Bool
  /-- its aims or work are directed at destroying the rights of others (Convention čl. 17, Covenant čl. 5 st. 1) -/
  againstRights : Bool
  /-- an association of foreigners for political activity -/
  politicalOfForeigners : Bool
  /-- under the jurisdiction of BiH and on its territory (Convention čl. 1, Covenant čl. 2 st. 1) -/
  underJurisdiction : Bool
  soldierOrPolice : Bool
  stateAdministration : Bool
  /-- a derogation declared in a public emergency covers the case -/
  derogation : Bool

inductive Conduct where
  | ban
  /-- refuses the ban; a new fine under čl. 51 stays possible -/
  | noBan
  deriving DecidableEq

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
    decidedBy := "the court that rules on the ban (čl. 45 st. 1); the Constitutional Court of BiH; the European Court of Human Rights"
    why := "Whether a ban for late reports serves a listed aim and is proportionate to it is weighed on the facts; the text gives no measure." }

/-- Covenant čl. 22 st. 2: only limits 'predviđenih zakonom a koja su potrebna u demokratskom društvu' for one of the listed aims. -/
def needed : OpenTerm Case :=
  { term := "potrebna u demokratskom društvu", source := covenant "čl. 22 st. 2"
    decidedBy := "the court that rules on the ban (čl. 45 st. 1); the Constitutional Court of BiH; the European Court of Human Rights"
    why := "Whether a ban for late reports serves a listed aim and is proportionate to it is weighed on the facts; the text gives no measure." }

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
def politicalAliens : Exception Case := { source := convention "čl. 16", holds := fun s => s.politicalOfForeigners = true }

/-- Convention čl. 17 and Covenant čl. 5 st. 1: no right to work at destroying the rights of others. -/
def abuse (src : Source) : Exception Case := { source := src, holds := fun s => s.againstRights = true }

/-- Convention čl. 11 st. 1: the association may not be banned unless st. 2 allows it; the court is bound by Ustav BiH čl. II st. 6. Čl. 1: it is owed to all 'pod svojom jurisdikcijom'. -/
def noBanConvention : Norm Case Conduct where
  source := convention "čl. 11 st. 1"
  scope s := s.underJurisdiction = true
  exceptions := [⟨convention "čl. 11 st. 2", necessary.Holds⟩, servants (convention "čl. 11 st. 2") true, emergency (convention "čl. 15 st. 1"), politicalAliens, abuse (convention "čl. 17")]
  outranks := overLaws
  deontic := .duty fun _ c => c = .noBan

/-- Covenant čl. 22 st. 1: the association may not be banned unless st. 2 allows it. Čl. 2 st. 1: to all 'na njihovoj teritoriji' and under their jurisdiction. -/
def noBanCovenant : Norm Case Conduct where
  source := covenant "čl. 22 st. 1"
  scope s := s.underJurisdiction = true
  exceptions := [⟨covenant "čl. 22 st. 2", needed.Holds⟩, servants (covenant "čl. 22 st. 2") false, emergency (covenant "čl. 4 st. 1"), abuse (covenant "čl. 5 st. 1")]
  outranks := overFederationLaws
  deontic := .duty fun _ c => c = .noBan

/-- Associations law čl. 44 st. 1 tač. 3 with čl. 51 st. 1 tač. 3: after a repeated fine, and late once more while it works on, the association is banned. -/
def mustBan : Norm Case Conduct where
  source := associationsLaw "čl. 44 st. 1 tač. 3"
  enacted := 20020928
  scope s := 2 ≤ s.fines ∧ s.works = true ∧ s.lateAgain = true
  deontic := .duty fun _ c => c = .ban

/-- A choir fined twice for reporting a new board late, and late a third time; otherwise all its work is lawful. -/
def witness : Case := ⟨2, true, true, false, false, true, false, false, false⟩

theorem ban_applies : mustBan.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl⟩

theorem convention_applies (h : ¬ necessary.Holds witness) : noBanConvention.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [noBanConvention, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | he
  · exact h
  · rcases he with rfl | rfl | rfl | rfl <;> simp [servants, emergency, politicalAliens, witness, abuse]

theorem covenant_applies (h : ¬ needed.Holds witness) : noBanCovenant.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [noBanCovenant, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | he
  · exact h
  · rcases he with rfl | rfl | rfl <;> simp [servants, emergency, witness, abuse]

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

/-- The witness is a choir that was fined twice for telling the register of its new board too late and is late a third time. Nothing else is wrong with its work. The law orders
the court to ban it; the treaties forbid a ban that is not necessary in a democratic society. Hypothesis: it is not necessary in this case. -/
theorem conflict (h : ¬ necessary.Holds witness) : GenuineConflict noBanConvention mustBan :=
  ⟨witness, ⟨convention_applies h, ban_applies, fun c hc => by have h₁ : c = .noBan := hc.1; have h₂ : c = .ban := hc.2; rw [h₁] at h₂; cases h₂⟩,
    unsettled_of_order_ne (by simp [noBanConvention, convention, mustBan, associationsLaw]) id id⟩

/-- The same against the Covenant. -/
theorem conflict_covenant (h : ¬ needed.Holds witness) : GenuineConflict noBanCovenant mustBan :=
  ⟨witness, ⟨covenant_applies h, ban_applies, fun c hc => by have h₁ : c = .noBan := hc.1; have h₂ : c = .ban := hc.2; rw [h₁] at h₂; cases h₂⟩,
    unsettled_of_order_ne (by simp [noBanCovenant, covenant, mustBan, associationsLaw]) id id⟩

theorem prevails (h : ¬ necessary.Holds witness) : Prevails noBanConvention mustBan witness := by
  refine ⟨convention_applies h, ban_applies, ⟨.superior, Or.inr (Or.inr (by simp [noBanConvention, overLaws, mustBan, associationsLaw])), id⟩, ?_⟩
  exact fun β hp => no_priority_of_law (by simp [noBanConvention, convention, mustBan, associationsLaw]) id id rfl hp

theorem covenant_prevails (h : ¬ needed.Holds witness) : Prevails noBanCovenant mustBan witness := by
  refine ⟨covenant_applies h, ban_applies, ⟨.superior, Or.inr (Or.inr (by simp [noBanCovenant, overFederationLaws, mustBan, associationsLaw])), id⟩, ?_⟩
  exact fun β hp => no_priority_of_law (by simp [noBanCovenant, covenant, mustBan, associationsLaw]) id id rfl hp

/-! ## Controls: the other readings -/

/-- Where the limit is necessary, the freedom gives way and nothing collides. -/
theorem no_collision_if_necessary {s : Case} (h : necessary.Holds s) : ¬ Collide noBanConvention mustBan s :=
  not_collide_of_defeated_left ⟨⟨convention "čl. 11 st. 2", necessary.Holds⟩, by simp [noBanConvention], h⟩

theorem no_collision_if_needed {s : Case} (h : needed.Holds s) : ¬ Collide noBanCovenant mustBan s :=
  not_collide_of_defeated_left ⟨⟨covenant "čl. 22 st. 2", needed.Holds⟩, by simp [noBanCovenant], h⟩

/-- Were a clear line drawn by a law enough by itself, whatever its effect in the single case, nothing would collide anywhere. -/
theorem no_collision_if_fixed_line_enough (s : Case) :
    ¬ Collide { noBanConvention with exceptions := ⟨convention "čl. 11 st. 2", mustBan.scope⟩ :: noBanConvention.exceptions } mustBan s :=
  fun h => h.1.2 _ (List.mem_cons_self _ _) h.2.1.1

/-- Tač. 3 by its words: after the repeated fine any further work is enough. -/
def mustBanAnyWork : Norm Case Conduct := { mustBan with scope := fun s => 2 ≤ s.fines ∧ s.works = true }

theorem conflict_if_any_work (h : ¬ necessary.Holds witness) : GenuineConflict noBanConvention mustBanAnyWork :=
  ⟨witness, ⟨convention_applies h, Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩,
    fun c hc => by have h₁ : c = .noBan := hc.1; have h₂ : c = .ban := hc.2; rw [h₁] at h₂; cases h₂⟩,
    unsettled_of_order_ne (by simp [noBanConvention, convention, mustBanAnyWork, mustBan, associationsLaw]) id id⟩

end BihLaw.Findings.Bih3376CrossCheck
