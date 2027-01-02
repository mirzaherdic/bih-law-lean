import BihLaw.Defeasible

/-!
# BIH-4402, cross-check (MH-3953)

Second formalization, written without reading `BihLaw.Findings.Bih4402` or the finding's explanation (`docs/method/cross-check.md`).

* KS law on supplementary rights of veterans čl. 31 st. 1: "oslobađaju se obaveze plaćanja naknade za pogodnosti za izgradnju porodične stambene
  zgrade za vlastite potrebe netto građevinske površine do 200 m2 kada prvi put rješavaju svoje stambeno pitanje, pod uvjetom da snose eventualne
  troškove rješavanja imovinsko-pravnih odnosa … i o svom trošku izvrše opremanje građevinskog zemljišta"; čl. 32: "oslobađaju se obaveze plaćanja
  naknade za pogodnosti i naknade za uređenje građevinskog zemljišta za izgradnju poslovnog prostora … do 100 m2". Čl. 4 st. 1: a year in the
  forces and none of the circumstances of čl. 36 of the federal law; st. 2: ten unbroken years of residence. Čl. 6 st. 2: within the budget.
  Čl. 80: not for who has not repaid a loan. Čl. 33 st. 1 and 4: the Ministry and the municipalities bear part of the costs: the rent of a
  dwelling, and of the development 20 % of a price; nothing is said of the rent of business premises.
* FBiH law on building land čl. 63 st. 6: "Niko se ne može osloboditi obaveze plaćanja naknade utvrđene ovim zakonom, osim u slučajevima
  predviđenim čl. 90. i 91." The fees: the rent (čl. 64 st. 1 tač. 2) and the development fee (čl. 70, 71); the latter is not owed by a user who
  develops the land himself (čl. 72 st. 2).
* FBiH law on demobilised veterans čl. 35 to 37 gives "subvencioniranje" of these fees, not freedom from them: no exception of čl. 63 st. 6.
  The federal law on war honours čl. 3 st. 1 tač. 12 (70/05, later than čl. 63) does free the holders: an exception here.
-/

namespace BihLaw.Findings.Bih4402CrossCheck

open BihLaw

inductive Building where
  /-- a family house for own needs; `first`: the first time the housing question is solved; `bears`: the builder bears the property-law costs and
  equips the land (čl. 31 st. 1) -/
  | dwelling (m2 : Nat) (first bears : Bool)
  | business (m2 : Nat)

/-- A person who builds on land for which the fees of the federal law are charged. -/
structure Case where
  /-- demobilised veteran (or other person of čl. 1) who meets čl. 4 st. 1 -/
  veteran : Bool
  yearsResident : Nat
  unpaidLoan : Bool
  budgetAvailable : Bool
  warHonour : Bool
  building : Building
  /-- amounts in KM -/
  rent : Nat
  development : Nat
  /-- develops the whole land himself (federal čl. 72 st. 2) -/
  developsLand : Bool
  /-- allotment in the revision of čl. 90, 91 -/
  revision : Bool

/-- Who pays how much. What neither pays is waived. -/
structure Payment where
  rentByBuilder : Nat
  rentByBudget : Nat
  devByBuilder : Nat
  devByBudget : Nat

def devDue (s : Case) : Nat := if s.developsLand then 0 else s.development

def Covered : Building → Prop
  | .dwelling m first bears => m ≤ 200 ∧ first = true ∧ bears = true
  | .business m => m ≤ 100

/-- čl. 31 st. 1 and 32 of the cantonal law: the builder pays no rent and, for business premises, no development fee. -/
def exemption : Norm Case Payment :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o dopunskim pravima boraca – branitelja Bosne i Hercegovine",
                gazette := "Službene novine Kantona Sarajevo 31/22, 8/24, 13/25", article := "čl. 31 st. 1, čl. 32" },
    enacted := 20220812,
    scope := fun s => s.veteran = true ∧ 10 ≤ s.yearsResident ∧ s.unpaidLoan = false ∧ s.budgetAvailable = true ∧ Covered s.building,
    deontic := .permission fun s p => p.rentByBuilder = 0 ∧ match s.building with
      | .business _ => p.devByBuilder = 0
      | .dwelling _ _ _ => p.devByBuilder + p.devByBudget = devDue s }

/-- čl. 63 st. 6 in the reading most favourable to the canton: the fees must be paid in full, and a public budget may pay for the builder. -/
def noExemption : Norm Case Payment :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 67/05, 94/18 (presuda Ustavnog suda FBiH)", article := "čl. 63 st. 6" },
    enacted := 20030516,
    scope := fun _ => True,
    exceptions := [
      { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine",
                    gazette := "Službene novine Federacije BiH 67/05", article := "čl. 90, 91" },
        holds := fun s => s.revision = true },
      { source := { jurisdiction := .fbih, rank := .law,
                    act := "Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja i članova njihovih porodica",
                    gazette := "Službene novine Federacije BiH 70/05", article := "čl. 3 st. 1 tač. 12" },
        holds := fun s => s.warHonour = true }],
    deontic := .duty fun s p => p.rentByBuilder + p.rentByBudget = s.rent ∧ p.devByBuilder + p.devByBudget = devDue s }

/-- A demobilised veteran, resident for twenty years, without a war honour, builds a shop of 80 m2. -/
def shop : Case := ⟨true, 20, false, true, false, .business 80, 5000, 8000, false, false⟩

/-- The same veteran builds a first house of 150 m2. -/
def house : Case := ⟨true, 20, false, true, false, .dwelling 150 true true, 9000, 8000, true, false⟩

theorem federal_applies (s : Case) (h : s.revision = false) (h' : s.warHonour = false) : noExemption.applies s := by
  refine ⟨trivial, ?_⟩
  intro e he hs
  simp only [noExemption, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact Bool.noConfusion (h.symm.trans hs)
  · exact Bool.noConfusion (h'.symm.trans hs)

theorem collide_shop : Collide exemption noExemption shop := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, rfl, ?_⟩, federal_applies _ rfl rfl, ⟨0, 0, 0, 0⟩, ⟨rfl, rfl⟩, ?_⟩
  · show 80 ≤ 100
    decide
  · intro h
    have h1 : 0 + 0 = 5000 := h.1
    omega

theorem collide_house : Collide exemption noExemption house := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, rfl, ?_⟩, federal_applies _ rfl rfl, ⟨0, 0, 0, 0⟩, ⟨rfl, rfl⟩, ?_⟩
  · show 150 ≤ 200 ∧ true = true ∧ true = true
    decide
  · intro h
    have h1 : 0 + 0 = 9000 := h.1
    omega

/-- The veteran's shop: the cantonal law frees the builder from both fees, the federal law lets nobody be freed. The laws are of two legal orders
and neither gives way to the other. -/
theorem conflict : GenuineConflict exemption noExemption :=
  ⟨shop, collide_shop, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- If "oslobađaju se" only meant that the canton and the municipality pay in full in the builder's place (the reading not taken: čl. 33 gives
them only part of the costs, within the budget, and no rent for business premises). -/
def exemptionPaidByBudget : Norm Case Payment :=
  { exemption with deontic := .permission fun s p => p.rentByBuilder = 0 ∧ p.rentByBudget = s.rent ∧ p.devByBuilder + p.devByBudget = devDue s }

theorem no_conflict_if_paid_by_budget : ¬ GenuineConflict exemptionPaidByBudget noExemption := by
  intro ⟨s, ⟨_, _, p, hp, hn⟩, _⟩
  apply hn
  refine ⟨?_, hp.2.2⟩
  rw [hp.1, hp.2.1, Nat.zero_add]

/-- A holder of a war honour is outside the ban. -/
theorem no_collision_war_honour (s : Case) (h : s.warHonour = true) : ¬ Collide exemption noExemption s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self ..), h⟩

end BihLaw.Findings.Bih4402CrossCheck
