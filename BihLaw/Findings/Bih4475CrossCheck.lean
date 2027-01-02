import BihLaw.Defeasible

/-!
# BIH-4475, cross-check (MH-3973)

Second formalization, made from the claim and the articles alone. A mother without employment who
lives in Zapadnohercegovački kanton, where neither she nor the child's father has lived for a year
when the child is born, asks for the monthly support.
-/

namespace BihLaw.Findings.Bih4475CrossCheck

/-- A mother who applies. Residence is counted in months before the birth; `none` = no residence
in the canton. -/
structure Mother where
  /-- 'državljanin Bosne i Hercegovine' -/
  citizen : Bool
  /-- 'prebivalište na teritoriji Federacije' -/
  residentInFederation : Bool
  /-- in employment -/
  employed : Bool
  /-- registered as unemployed, in regular schooling, or not kept as employed by the tax office -/
  recordShowsUnemployed : Bool
  /-- 'samohrana majka' -/
  loneMother : Bool
  motherMonths : Option Nat
  fatherMonths : Option Nat
  /-- her fixed-term contract ran out during the leave (čl. 25 st. 3); added after the comparison -/
  fixedTermRanOut : Bool

/-- Residence in the canton for at least a year before the birth. -/
def AYear : Option Nat → Prop
  | some n => 12 ≤ n
  | none => False

def cantonLaw : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o zaštiti obitelji s djecom"
    gazette := "Narodne novine Županije Zapadnohercegovačke 22/22, 14/23, 2/25"
    article := "čl. 30 st. 4" }

def familyLaw : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 52/22, 58/24"
    article := "čl. 17 st. 1, čl. 18, čl. 9 st. 1, čl. 10 st. 2" }

/-- The Federation's law: 'Pravo na novčanu pomoć nezaposlenoj porodilji … ostvaruje porodilja koja
nije u radnom odnosu' (čl. 17 st. 1), 'ukoliko je prijavljen na evidenciji nadležne službe za
zapošljavanje ili se nalazi na redovnom školovanju, odnosno ukoliko se na evidenciji Porezne uprave
ne vodi kao zaposleno lice' (čl. 18), for a citizen 'koje ima prebivalište na teritoriji Federacije'
(čl. 9 st. 1). 'Prava … ostvaruju se pod uslovima, na način i po postupku utvrđenim ovim zakonom'
(čl. 10 st. 2): no other condition. Conduct: whether she is given the support. -/
def federalRight : Norm Mother Bool :=
  { source := familyLaw
    scope := fun s => s.citizen = true ∧ s.residentInFederation = true ∧ s.employed = false ∧
      s.recordShowsUnemployed = true
    deontic := .permission fun _ given => given = true }

/-- Čl. 30 st. 5: 'Iznimno od stavka (4) …, za samohrane majke nije potreban dokaz o prebivalištu oca
djeteta.' It lifts the father's residence, not her own. -/
def loneMotherExc : Exception Mother :=
  { source := { cantonLaw with article := "čl. 30 st. 5" }
    holds := fun s => s.loneMother = true ∧ AYear s.motherMonths }

/-- Čl. 30 st. 6: 'Iznimno od stavka (4) …, prebivalište žene-majke u Županiji može biti i kraće od
godinu dana ukoliko otac djeteta ima prebivalište u Županiji najmanje godinu dana'. -/
def fatherExc : Exception Mother :=
  { source := { cantonLaw with article := "čl. 30 st. 6" }
    holds := fun s => s.motherMonths ≠ none ∧ AYear s.fatherMonths }

/-- Čl. 25 st. 3: a mother whose fixed-term contract ran out 'može ostvariti pravo na potporu ženi-majci koja
nije u radnom odnosu za ostatak trajanja porodiljnog dopusta'. Taken over from the first module after the
comparison. -/
def fixedTermExc : Exception Mother :=
  { source := { cantonLaw with article := "čl. 25 st. 3" }
    holds := fun s => s.fixedTermRanOut = true }

/-- Čl. 30 st. 4: 'Novčanu potporu … može ostvariti žena-majka ako ona i otac djeteta imaju
prebivalište u Županiji najmanje godinu dana prije rođenja djeteta.' A mother without employment
(st. 1), citizen and resident of the canton (čl. 4 st. 1), who does not meet it is refused. -/
def residenceBar : Norm Mother Bool :=
  { source := cantonLaw
    scope := fun s => s.citizen = true ∧ s.employed = false ∧ s.motherMonths ≠ none ∧
      ¬ (AYear s.motherMonths ∧ AYear s.fatherMonths)
    exceptions := [loneMotherExc, fatherExc, fixedTermExc]
    deontic := .duty fun _ given => given = false }

/-- A couple who moved from Mostar to Grude seven months before the birth; she is registered as
unemployed. -/
def witness : Mother :=
  { citizen := true, residentInFederation := true, employed := false
    recordShowsUnemployed := true, loneMother := false
    motherMonths := some 7, fatherMonths := some 7, fixedTermRanOut := false }

theorem bar_applies : residenceBar.applies witness := by
  refine ⟨⟨rfl, rfl, by simp [witness], fun h => absurd h.1 (by simp [AYear, witness])⟩, ?_⟩
  intro e he
  simp only [residenceBar, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · intro h; exact absurd h.1 (by simp [witness])
  · intro h; exact absurd h.2 (by simp [AYear, witness])
  · intro h; exact absurd h (by simp [fixedTermExc, witness])

/-- The witness meets every condition of the Federation's law and lives in the canton, but neither
parent for a year, and no exception helps: what the one allows the other forbids. -/
theorem conflict : GenuineConflict federalRight residenceBar := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, bar_applies,
    ⟨true, rfl, by simp⟩⟩, ?_⟩
  exact unsettled_of_order_ne (by simp [federalRight, residenceBar, familyLaw, cantonLaw]) id id

/-- Where the father has lived there for a year, the canton's bar gives way (st. 6). -/
theorem none_if_father_a_year (s : Mother) (hm : s.motherMonths ≠ none)
    (hf : AYear s.fatherMonths) : ¬ GenuineConflictAt federalRight residenceBar s :=
  not_genuine_of_defeated (Or.inr ⟨fatherExc, by simp [residenceBar], hm, hf⟩)

/-! ## Controls: readings not taken -/

/-- What is given if the canton's support were a further right beside the federal one (čl. 10
st. 3, 'druga dodatna prava'). -/
structure TwoBenefits where
  federal : Bool
  cantonal : Bool

/-- Then she could have the one and be refused the other. Not taken: the canton's support has the
same beneficiary, the same twelve months, the same 60 days, the same centre and at least the same
amount (čl. 30, 31: 55 % of the lowest net wage), and its law gives no other for the federal one. -/
theorem compatible_if_separate :
    ∃ c : TwoBenefits, c.federal = true ∧ c.cantonal = false := ⟨⟨true, false⟩, rfl, rfl⟩

/-- If čl. 22 st. 2 ('u skladu s ovim zakonom i kantonalnim propisima') let the canton add
conditions, its rule would prevail. Not taken: the words say who decides and how. -/
theorem settled_if_canton_may_add :
    Settled residenceBar { federalRight with yields := fun src => src.act = cantonLaw.act } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by simp [SameOrder, federalRight, residenceBar, familyLaw, cantonLaw])
  | posterior => exact absurd hp.1 (by simp [SameOrder, federalRight, residenceBar, familyLaw, cantonLaw])
  | express => exact hp.elim id fun h => h.1
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by simp [SameOrder, federalRight, residenceBar, familyLaw, cantonLaw])
    · exact absurd h (by simp [federalRight, familyLaw])
    · exact h

end BihLaw.Findings.Bih4475CrossCheck
