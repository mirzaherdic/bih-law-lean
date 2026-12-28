import BihLaw.Defeasible

/-!
# BIH-2616, cross-check (MH-2745): probation prolonged by the days of a justified absence, against six months at most

Written from the articles, before the first module was opened.

* Kolektivni ugovor za zaposlene u institucijama BiH (14/25) čl. 11 st. 6: 'Zaposlenom koji bude opravdano odsutan za vrijeme probnog rada, osim u slučaju
  korištenja godišnjeg odmora, plaćenog odsustva, odsustva u dane državnih praznika i druge dane u koje institucija ne radi, probni rad se produžava za onoliko
  dana koliko je zaposleni bio opravdano odsutan.' It covers everyone employed in an institution financed from the budget (čl. 3, 4).
* Zakon o radu u institucijama BiH čl. 18: '1. Prilikom zaključivanja ugovora o radu može se ugovoriti probni rad. 2. Probni rad iz stava 1. ovog člana ne može
  trajati duže od šest mjeseci.' There is no exception for absence. The law covers employees of the institutions who are not civil servants (čl. 1 st. 2), and
  civil servants only where it is not contrary to their own law (čl. 1 st. 3), which gives them twelve months of probation (Zakon o državnoj službi čl. 29 st. 1).

**Rank.** An agreement regulates rights 'u skladu sa zakonom i drugim propisima' (law čl. 91 st. 1): it stands below the law.

**The agreement's own clause.** 'Odredbe Ugovora primjenjuju se na sva pitanja iz radnih odnosa koja nisu uređena posebnim propisima' (čl. 5 st. 1). It is read
here as speaking of the laws on single groups (civil servants, police), not of the general labour law of the institutions, which the agreement calls 'propisi o
radnim odnosima' (čl. 1). An inference; `settled_if_labour_law_is_special` is the other reading.

**Sick leave** is a justified absence and none of the four left out: 'plaćeno odsustvo' is the leave of čl. 21 of the agreement, and čl. 20 st. 5 names
'privremena nesposobnost za rad' beside it.
-/

namespace BihLaw.Findings.Bih2616CrossCheck

/-- Someone employed in an institution of BiH whose probation is not ended early by a dismissal (law čl. 18 st. 3). -/
structure Case where
  /-- The employer is an institution financed from the budget of the institutions of BiH (agreement čl. 3 st. 2, čl. 4). -/
  budgetInstitution : Bool
  /-- Employed under an 'ugovor o radu' (law čl. 2, čl. 18 st. 1). -/
  employmentContract : Bool
  /-- A civil servant, whose own law sets another length (law čl. 1 st. 3). -/
  civilServant : Bool
  /-- 'može se ugovoriti probni rad'. -/
  probationAgreed : Bool
  /-- The agreed length, in calendar days. -/
  agreedDays : Nat
  /-- Calendar days in the six months that begin on the first day of the probation. -/
  sixMonths : Nat
  /-- Days of justified absence during the probation. -/
  justifiedAbsence : Nat
  /-- Those of them that were annual leave, paid leave, a public holiday or a day on which the institution does not work. -/
  leftOut : Nat

/-- The days of absence that prolong the probation. -/
def Case.counted (s : Case) : Nat := s.justifiedAbsence - s.leftOut

def agreementSource : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Kolektivni ugovor za zaposlene u institucijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 14/25", article := "čl. 11 st. 6" }

def lawSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o radu u institucijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23", article := "čl. 18 st. 2" }

/-- Čl. 11 st. 6. Conditions: employed in a budget institution; on agreed probation; justifiably absent on days that are none of the four kinds left out.
Content: the whole probation (in days) is the agreed one and the counted days. -/
def prolongation : Norm Case Nat :=
  { source := agreementSource
    scope := fun s => s.budgetInstitution = true ∧ s.probationAgreed = true ∧ 0 < s.counted
    deontic := .duty fun s c => c = s.agreedDays + s.counted }

/-- Čl. 18 st. 2. Conditions: an employment contract with an agreed probation. Exception: civil servants (čl. 1 st. 3). Content: six months at most. -/
def ceiling : Norm Case Nat :=
  { source := lawSource
    scope := fun s => s.employmentContract = true ∧ s.probationAgreed = true
    exceptions := [{ source := { lawSource with article := "čl. 1 st. 3" }, holds := fun s => s.civilServant = true }]
    deontic := .duty fun s c => c ≤ s.sixMonths }

/-- A clerk of a ministry, employed under a contract with six months of probation from 1 April to 30 September (183 days), is on sick leave for 15 days. -/
def witness : Case := ⟨true, true, false, true, 183, 183, 15, 0⟩

theorem ceiling_applies {s : Case} (h1 : s.employmentContract = true) (h2 : s.probationAgreed = true) (h3 : s.civilServant = false) :
    ceiling.applies s := by
  refine ⟨⟨h1, h2⟩, ?_⟩
  intro e hm
  cases hm with
  | head => exact fun h => absurd (h3.symm.trans h) (by decide)
  | tail _ h => cases h

theorem unsettled : ¬ Settled prolongation ceiling ∧ ¬ Settled ceiling prolongation :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The two collide for every such employee whose agreed probation and counted days together pass six months. -/
theorem genuineAt_of_longer {s : Case} (hb : s.budgetInstitution = true) (hk : s.employmentContract = true) (hc : s.civilServant = false)
    (hp : s.probationAgreed = true) (hd : 0 < s.counted) (hl : s.sixMonths < s.agreedDays + s.counted) :
    GenuineConflictAt prolongation ceiling s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨hb, hp, hd⟩, ceiling_applies hk hp hc,
    fun c h => by
      have h1 : c = s.agreedDays + s.counted := h.1
      have h2 : c ≤ s.sixMonths := h.2
      omega⟩, unsettled⟩

/-- **BIH-2616.** The clerk's probation must last 198 days under the agreement and may not last more than 183 under the law. -/
theorem conflict : GenuineConflict prolongation ceiling :=
  ⟨witness, genuineAt_of_longer rfl rfl rfl rfl (by decide) (by decide)⟩

/-- The law, as the higher act, is the one to apply to the clerk. -/
theorem law_prevails : Prevails ceiling prolongation witness :=
  (superior_beats_posterior (a := ceiling) (b := prolongation) rfl (by decide) (fun h => h) (fun h => h) (ceiling_applies rfl rfl rfl)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩)).2

/-- Control: a shorter agreed probation leaves room for the days of absence. -/
theorem no_collision_if_within (s : Case) (h : s.agreedDays + s.counted ≤ s.sixMonths) : ¬ Collide prolongation ceiling s :=
  fun hc => hc.2.2 _ ⟨rfl, h⟩

/-- Control: civil servants are outside: the law on the civil service sets their probation. -/
theorem no_collision_if_civil_servant (s : Case) (h : s.civilServant = true) : ¬ Collide prolongation ceiling s :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, h⟩

/-- Reading not taken: 'posebni propisi' in čl. 5 st. 1 takes in the labour law of the institutions, so the agreement gives way to it. -/
def prolongationYielding : Norm Case Nat :=
  { prolongation with yields := fun src => src.act = lawSource.act }

/-- Control: on that reading the agreement itself settles the pair for the law. -/
theorem settled_if_labour_law_is_special : Settled ceiling prolongationYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd (show Rank.bylaw = Rank.law from hp.2.1) (by decide)
  | posterior => exact absurd (show Rank.bylaw = Rank.law from hp.2.1) (by decide)
  | superior => exact hp.2 rfl
  | express => exact hp.elim (fun h => h) (fun h => h.1)

/-- Reading not taken: the six months limit only what the contract may agree, not how long the probation lasts. Čl. 18 st. 2 says 'trajati', not 'ugovoriti'. -/
theorem no_collision_if_only_agreed_length (s : Case) (h : s.agreedDays ≤ s.sixMonths) :
    ¬ Collide prolongation { ceiling with deontic := .duty fun s _ => s.agreedDays ≤ s.sixMonths } s :=
  fun hc => hc.2.2 _ ⟨rfl, h⟩

/-- Reading not taken: days of absence do not count towards the six months. No article says so, and čl. 17 keeps the contract running through sick leave. -/
theorem no_collision_if_absence_not_counted (s : Case) (h : s.agreedDays ≤ s.sixMonths) :
    ¬ Collide prolongation { ceiling with deontic := .duty fun s c => c - s.counted ≤ s.sixMonths } s :=
  fun hc => hc.2.2 (s.agreedDays + s.counted) ⟨rfl, by
    show s.agreedDays + s.counted - s.counted ≤ s.sixMonths
    omega⟩

end BihLaw.Findings.Bih2616CrossCheck
