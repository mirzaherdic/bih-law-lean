import BihLaw.Defeasible

/-!
# BIH-4474, cross-check (MH-3973)

Second formalization, made from the claim and the articles alone. A woman employed in
Zapadnohercegovački kanton gives birth to a dead child, or her child dies before her maternity
leave ends. The cantonal law caps the extension of the paid leave at 45 days; the Federation's
labour law makes 45 days the least she has.
-/

namespace BihLaw.Findings.Bih4474CrossCheck

/-- A woman who lost her child, and what the two laws ask about her. -/
structure Loss where
  /-- 'žena-majka u radnom odnosu' -/
  employed : Bool
  /-- her employer is a natural person or a legal person of private law -/
  privateEmployer : Bool
  /-- 'državljanin Bosne i Hercegovine' -/
  citizen : Bool
  /-- 'prebivalište na području Županije' -/
  residentInCanton : Bool
  /-- months of service before the maternity leave began -/
  serviceMonths : Nat
  /-- 'rodi mrtvo dijete' -/
  stillborn : Bool
  /-- 'dijete umre prije isteka porodiljnog dopusta' -/
  diedDuringLeave : Bool
  /-- days from the birth or the death the authorised doctor finds necessary for recovery -/
  daysFound : Nat
  /-- she is a director (Zakon o radu čl. 27 st. 4); added after the comparison -/
  director : Bool

/-- What she is given, both counted in days from the birth or the death of the child. -/
structure Given where
  leave : Nat
  paid : Nat

def cantonLaw : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o zaštiti obitelji s djecom"
    gazette := "Narodne novine Županije Zapadnohercegovačke 22/22, 14/23, 2/25"
    article := "čl. 24" }

def instruction : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw
    act := "Naputak o postupku ostvarivanja prava iz Zakona o zaštiti obitelji s djecom"
    gazette := "Narodne novine Županije Zapadnohercegovačke 24/22, 16/23"
    article := "čl. 14 st. 2" }

def labourLaw : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o radu"
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24"
    article := "čl. 66, čl. 68 st. 1" }

/-- The loss both laws name, in the same words. -/
def lostChild (s : Loss) : Prop := s.stillborn = true ∨ s.diedDuringLeave = true

/-- Čl. 24: 'Ako žena-majka rodi mrtvo dijete ili ako dijete umre prije isteka porodiljnog dopusta,
ima pravo produžiti porodiljni dopust za onoliko vremena koliko je, prema nalazu ovlaštenog
liječnika, potrebno da se oporavi …, a najviše 45 dana od poroda odnosno od smrti djeteta, za koje
vrijeme ostvaruje naknadu sukladno članku 21.' Čl. 21 st. 2: in employment, with at least nine
months of service before the leave. Čl. 4 st. 1: a citizen with residence in the canton (foreigners,
st. 2, are not modelled; leaving them out only narrows the norm). -/
def capAt45 : Norm Loss Given :=
  { source := cantonLaw
    scope := fun s => s.employed = true ∧ s.citizen = true ∧ s.residentInCanton = true ∧
      9 ≤ s.serviceMonths ∧ lostChild s
    deontic := .duty fun s c => c.leave = min s.daysFound 45 ∧ c.paid = c.leave }

/-- Naputak čl. 14 st. 2: 'Ako žena-majka rodi mrtvo dijete ili dijete umre u tijeku ostvarivanja
prava iz članka 1. točka c) … pravo prestaje sukladno nalazu ovlaštenog liječnika, a najviše 45 dana
od dana poroda, odnosno smrti djeteta.' Čl. 1 tač. c: employers that are natural persons or legal
persons of private law. It ends the compensation, so it speaks of the paid days only. -/
def instructionCap : Norm Loss Given :=
  { source := instruction
    scope := fun s => s.employed = true ∧ s.privateEmployer = true ∧ s.citizen = true ∧
      s.residentInCanton = true ∧ 9 ≤ s.serviceMonths ∧ lostChild s
    deontic := .duty fun s c => c.paid = min s.daysFound 45 }

/-- Zakon o radu čl. 27 st. 4: 'Na direktora se ne primjenjuju odredbe Glave IV-VII i XI ovog zakona'; čl. 66
stands in Glava VI. Taken over from the first module after the comparison. -/
def directorExc : Exception Loss :=
  { source := { labourLaw with article := "čl. 27 st. 4" }, holds := fun s => s.director = true }

/-- Zakon o radu čl. 66: 'Ako žena rodi mrtvo dijete ili ako dijete umre prije isteka porođajnog
odsustva, ima pravo da produži porođajno odsustvo za onoliko vremena koliko je, prema nalazu
ovlaštenog ljekara, potrebno …, a najmanje 45 dana od porođaja odnosno od smrti djeteta, za koje
vrijeme joj pripadaju sva prava po osnovu porođajnog odsustva.' One of those rights is the
compensation of čl. 68 st. 1. No clause gives way to a canton's rule here; čl. 1 ('ako drugim
zakonom … nije drugačije određeno') is the control `settled_if_other_law`. -/
def floorAt45 : Norm Loss Given :=
  { source := labourLaw
    scope := fun s => s.employed = true ∧ lostChild s
    exceptions := [directorExc]
    deontic := .duty fun s c => c.leave = max s.daysFound 45 ∧ c.paid = c.leave }

/-- A shop assistant from Široki Brijeg, two years in employment with a private employer; her child
dies in the third month of the leave and the doctor finds that she needs 90 days to recover. -/
def witness : Loss :=
  { employed := true, privateEmployer := true, citizen := true, residentInCanton := true
    serviceMonths := 24, stillborn := false, diedDuringLeave := true, daysFound := 90
    director := false }

theorem floor_applies : floorAt45.applies witness := by
  refine ⟨⟨rfl, Or.inr rfl⟩, ?_⟩
  intro e he
  simp only [floorAt45, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun h => absurd h (by simp [directorExc, witness])

/-- The witness falls under both articles: an employed mother with the service and residence the
canton asks for, whose child died during the leave. The canton gives 45 paid days, the Federation
90. Neither clause orders the two, and they are laws of different legal orders. -/
theorem conflict : GenuineConflict capAt45 floorAt45 := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide, Or.inr rfl⟩
  · exact floor_applies
  · intro c ⟨h, h'⟩
    have h1 : c.leave = 45 := h.1
    have h2 : c.leave = 90 := h'.1
    omega
  · exact unsettled_of_order_ne (by simp [capAt45, floorAt45, cantonLaw, labourLaw]) id id

/-- The same with the instruction that carries the cap out. -/
theorem instruction_conflict : GenuineConflict instructionCap floorAt45 := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, by decide, Or.inr rfl⟩
  · exact floor_applies
  · intro c ⟨h, h'⟩
    have h1 : c.paid = 45 := h
    have h2 : c.leave = 90 := h'.1
    have h3 : c.paid = c.leave := h'.2
    omega
  · exact unsettled_of_order_ne (by simp [instructionCap, floorAt45, instruction, labourLaw]) id id

/-- The two duties meet exactly where the doctor finds 45 days: everywhere else they differ. -/
theorem compatible_iff (s : Loss) :
    (∃ c : Given, (c.leave = min s.daysFound 45 ∧ c.paid = c.leave) ∧
      (c.leave = max s.daysFound 45 ∧ c.paid = c.leave)) ↔ s.daysFound = 45 := by
  constructor
  · intro ⟨c, h, h'⟩
    have h1 := h.1
    have h2 := h'.1
    omega
  · intro h
    exact ⟨⟨45, 45⟩, ⟨by simp [h], rfl⟩, ⟨by simp [h], rfl⟩⟩

/-! ## Controls: readings not taken -/

/-- If a canton's law on families with children were a 'drugi zakon' of čl. 1 that determines the
leave otherwise, the labour law would give way. -/
def floorYielding : Norm Loss Given :=
  { floorAt45 with yields := fun src => src.act = cantonLaw.act }

theorem settled_if_other_law : Settled capAt45 floorYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by simp [SameOrder, capAt45, floorYielding, floorAt45, cantonLaw, labourLaw])
  | posterior => exact absurd hp.1 (by simp [SameOrder, capAt45, floorYielding, floorAt45, cantonLaw, labourLaw])
  | express => exact hp.elim id fun h => h.1
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by simp [SameOrder, capAt45, floorYielding, floorAt45, cantonLaw, labourLaw])
    · exact absurd h (by simp [floorYielding, floorAt45, labourLaw])
    · exact h

/-- If the canton capped only the compensation, and čl. 68 st. 1 ('u skladu sa posebnim zakonom')
left the paid days to the canton, both could be kept: 90 days of leave, 45 of them paid. -/
theorem compatible_if_only_pay (s : Loss) :
    ∃ c : Given, c.paid = min s.daysFound 45 ∧ c.leave = max s.daysFound 45 :=
  ⟨⟨max s.daysFound 45, min s.daysFound 45⟩, rfl, rfl⟩

end BihLaw.Findings.Bih4474CrossCheck
