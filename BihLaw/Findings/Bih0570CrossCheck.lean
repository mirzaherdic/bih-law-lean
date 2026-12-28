import BihLaw.Defeasible

/-!
# BIH-0570, blind cross-check (MH-2733)

Independent second formalization, from the claim and the corpus text only. The FBiH profit tax law makes the business unit of a
non-resident that is itself a resident of the Federation a taxpayer (čl. 3 st. 3) and puts every revenue of a taxpayer into the base
(čl. 7 st. 3). The rulebook on its application taxes the unit managed in the Federation 'samo' for the profit of its business there
(čl. 6 st. 2).

The rulebook does not speak with one voice: its čl. 45 st. 1 taxes all revenue of a non-resident that has a unit in the Federation,
'uključujući i prihode te poslovne jedinice ostvarene izvan teritorija Federacije'. No clause orders the two articles, and čl. 45 read as
an exception would leave nothing of the word 'samo' in čl. 6 st. 2; that reading is a control below.
-/

namespace BihLaw.Findings.Bih0570CrossCheck

/-- Zakon o porezu na dobit, at the article given. -/
def zakon (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o porezu na dobit"
    gazette := "Službene novine Federacije BiH 15/16, 15/20"
    article }

/-- Pravilnik o primjeni Zakona o porezu na dobit, at the article given; issued under čl. 60 st. 1 of the law, which leaves it the
determination of the base and other questions 'od značaja za primjenu ovog zakona'. -/
def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o primjeni Zakona o porezu na dobit"
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26"
    article }

/-- One place of business of one legal person in one tax period. Amounts are revenue and capital gains in KM. -/
structure Situation where
  /-- the seat of the legal person is outside Bosnia and Herzegovina (čl. 5 st. 2) -/
  companySeatAbroad : Bool
  /-- the legal person's place of effective management and supervision is outside Bosnia and Herzegovina (čl. 5 st. 2) -/
  companyManagedAbroad : Bool
  /-- it does business in the Federation through a place, site or service of čl. 6 st. 1 to 4 or 6 -/
  placeInFederation : Bool
  /-- the place serves only storage, purchase or other auxiliary work (čl. 6 st. 5) -/
  auxiliaryOnly : Bool
  /-- it acts only through an independent agent (čl. 6 st. 7) -/
  independentAgentOnly : Bool
  /-- the unit's seat is entered in the court register in the Federation (čl. 5 st. 1 tač. 1) -/
  unitRegistered : Bool
  /-- 'mjesto stvarne uprave i nadzor poslovanja' of the unit is in the Federation (čl. 5 st. 1 tač. 2; rulebook čl. 6 st. 2) -/
  unitManagedInFederation : Bool
  /-- a double taxation treaty keeps the revenue from outside the Federation from being taxed there (čl. 35 st. 1) -/
  treatyBars : Bool
  /-- the unit's revenue from its business in the Federation, without the items the law leaves out -/
  inside : Nat
  /-- the unit's own revenue from its business outside the Federation, all items -/
  outside : Nat
  /-- the part of `outside` the law itself leaves out of the base (čl. 7 st. 3; e.g. dividends from taxed profit, čl. 21) -/
  outsideExcluded : Nat

/-- What the unit's tax balance includes, by where the revenue was made. -/
structure Base where
  inside : Nat
  outside : Nat

/-- Čl. 5 st. 2: 'pravno lice čije je sjedište van granica Bosne i Hercegovine i/ili čije se mjesto stvarne uprave i nadzora poslovanja
nalazi van granica Bosne i Hercegovine'. -/
def Situation.nonResident (s : Situation) : Prop := s.companySeatAbroad = true ∨ s.companyManagedAbroad = true

/-- A business unit of a non-resident: a 'stalno mjesto poslovanja' (čl. 6 st. 1 to 4, 6), without the cases of st. 5 and 7. -/
def Situation.unit (s : Situation) : Prop :=
  s.nonResident ∧ s.placeInFederation = true ∧ s.auxiliaryOnly = false ∧ s.independentAgentOnly = false

/-- Čl. 5 st. 1, 'jedan od sljedećih uvjeta': the seat in the register or the management in the Federation. The article speaks of a legal
person; čl. 3 st. 3 applies the word resident to the unit. -/
def Situation.resident (s : Situation) : Prop := s.unitRegistered = true ∨ s.unitManagedInFederation = true

/-- Čl. 3 st. 3: 'Obveznik poreza na dobit je i poslovna jedinica nerezidentnog pravnog lica koja posluje putem stalnog mjesta poslovanja na
teritoriji Federacije i koja je rezident Federacije.' Čl. 7 st. 3: 'Svaki prihod i kapitalna dobit koju ostvari porezni obveznik uključuje se
u poreznu osnovicu osim stavki koje se, u skladu sa ovim zakonom, ne uključuju.' The limit 'za dobit koju ostvari poslovanjem u
Federaciji' stands only in čl. 3 st. 2, for the branch from RS or Brčko. Čl. 35 st. 1: treaties 'imaju prioritet'. -/
def everyRevenue : Norm Situation Base where
  source := zakon "čl. 3 st. 3, čl. 7 st. 3, čl. 5 st. 1 i 2, čl. 6"
  scope s := s.unit ∧ s.resident
  exceptions := [{ source := zakon "čl. 35 st. 1", holds := fun s => s.treatyBars = true }]
  deontic := .duty fun s c => c.inside = s.inside ∧ c.outside = s.outside - s.outsideExcluded

/-- Rulebook čl. 6 st. 2: 'Poslovna jedinica nerezidenta prema članu 6. Zakona je porezni obveznik, ukoliko se mjesto stvarne uprave i nadzora
poslovanja nalazi na teritoriju Federacije, samo za dobit koju je ona ostvarila poslovanjem na teritoriju Federacije.' The unit may
leave the rest out. -/
def onlyFederation : Norm Situation Base where
  source := pravilnik "čl. 6 st. 2"
  scope s := s.unit ∧ s.unitManagedInFederation = true
  deontic := .permission fun s c => c.inside = s.inside ∧ c.outside = 0

/-- A company with its seat abroad runs a branch in Sarajevo, managed from there. In the year the branch earns 500,000 KM in the Federation
and 100,000 KM with a job its people do outside it; no treaty and no article of the law takes that sum out. -/
def witness : Situation :=
  { companySeatAbroad := true, companyManagedAbroad := true, placeInFederation := true, auxiliaryOnly := false
    independentAgentOnly := false, unitRegistered := true, unitManagedInFederation := true, treatyBars := false
    inside := 500000, outside := 100000, outsideExcluded := 0 }

/-- A rulebook against its law, neither giving way by its own words. -/
theorem unsettled : ¬ Settled onlyFederation everyRevenue ∧ ¬ Settled everyRevenue onlyFederation :=
  unsettled_of_rank_ne (by simp [onlyFederation, everyRevenue, pravilnik, zakon]) (fun h => h) (fun h => h)

/-- Every unit under the rulebook's article is a resident under the law, so wherever it has includable revenue from outside the Federation
and no treaty bars the tax, the two collide. -/
theorem genuine_at (s : Situation) (hu : s.unit) (hm : s.unitManagedInFederation = true) (ht : s.treatyBars = false)
    (ho : s.outsideExcluded < s.outside) : GenuineConflictAt onlyFederation everyRevenue s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨hu, hm⟩, ⟨⟨hu, Or.inr hm⟩, ?_⟩, ⟨s.inside, 0⟩, ⟨rfl, rfl⟩, ?_⟩, unsettled⟩
  · intro e he
    simp only [everyRevenue, List.mem_singleton] at he
    subst he
    simp [ht]
  · intro h
    have h2 : 0 = s.outside - s.outsideExcluded := h.2
    omega

/-- The branch in Sarajevo: the rulebook lets it declare 500,000 KM, the law asks for 600,000 KM. -/
theorem conflict : GenuineConflict onlyFederation everyRevenue :=
  ⟨witness, genuine_at witness (by simp [Situation.unit, Situation.nonResident, witness]) rfl rfl (by simp [witness])⟩

/-- The law's norm is the one to apply. -/
theorem law_prevails : Prevails everyRevenue onlyFederation witness := by
  have h := (genuine_at witness (by simp [Situation.unit, Situation.nonResident, witness]) rfl rfl (by simp [witness])).1
  refine ⟨h.2.1, h.1, ⟨.superior, Or.inl ⟨rfl, by decide⟩, fun h => h⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (by simp [SameRank, onlyFederation, everyRevenue, pravilnik, zakon])
  | posterior => exact absurd hp.2.1 (by simp [SameRank, onlyFederation, everyRevenue, pravilnik, zakon])
  | express => exact hp.elim (fun h => h) (fun h => h.1)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact absurd h.1 (by simp [onlyFederation, pravilnik])
    · exact h

/-- Control: without includable revenue from outside the Federation the two say the same. -/
theorem no_collision_if_all_inside (s : Situation) (h : s.outside ≤ s.outsideExcluded) :
    ¬ Collide onlyFederation everyRevenue s := by
  intro ⟨_, _, c, hc, hn⟩
  exact hn ⟨hc.1, by have := hc.2; omega⟩

/-- Control: where a treaty bars the tax (čl. 35 st. 1), nothing collides. -/
theorem no_collision_if_treaty (s : Situation) (h : s.treatyBars = true) : ¬ Collide onlyFederation everyRevenue s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

/-- Čl. 6 st. 2 with čl. 45 st. 1 of the rulebook read as an exception for revenue from outside the Federation. -/
def onlyFederationWith45 : Norm Situation Base :=
  { onlyFederation with
    exceptions := [{ source := pravilnik "čl. 45 st. 1", holds := fun s => s.unit ∧ 0 < s.outside }] }

/-- Control: on that reading the rulebook agrees with the law and nothing collides. -/
theorem no_collision_if_45_prevails (s : Situation) : ¬ Collide onlyFederationWith45 everyRevenue s := by
  intro ⟨ha, _, c, hc, hn⟩
  have h0 : ¬ 0 < s.outside := fun h => ha.2 _ (List.mem_singleton.2 rfl) ⟨ha.1.1, h⟩
  exact hn ⟨hc.1, by have := hc.2; omega⟩

/-- Why it is not taken: čl. 6 st. 2 would then govern only units that earn nothing outside the Federation, for which 'samo' limits
nothing. -/
theorem samo_empty_if_45_prevails (s : Situation) (h : onlyFederationWith45.applies s) : s.outside = 0 :=
  Nat.eq_zero_of_not_pos fun h0 => h.2 _ (List.mem_singleton.2 rfl) ⟨h.1.1, h0⟩

end BihLaw.Findings.Bih0570CrossCheck
