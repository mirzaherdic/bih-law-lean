import BihLaw.Defeasible

/-!
# BIH-2615, cross-check (MH-2754)

Second formalization, written without reading `BihLaw.Findings.Bih2615` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2754 and the texts in `corpus/state/`.

**The texts.**
* Pay law čl. 36 st. 1: "U slučaju prekovremenog rada, … zaposleni u institucijama Bosne i Hercegovine ima pravo na naknadu osnovne
  plaće, srazmjerno vremenu trajanja tog rada, uvećanom za procenat kako slijedi: a) prekovremeni rad 25%". St. 3 speaks of its
  "Obračun i isplata": it is money.
* Labour law čl. 50 st. 4 tač. l: "Zaposlenik ima pravo na naknadu za: … l) prekovremeni rad, …".
* Collective agreement čl. 28 st. 1: "U pravilu se za prekovremeni rad zaposlenom omogućavaju slobodni sati, tj. preraspodjela radnog
  vremena, na način da za svaki efektivni sat prekovremenog rada zaposlenom pripada 1,25 slobodnih sati." St. 2: "Izuzetno, ukoliko
  priroda posla na radnom mjestu zaposlenog češće zahtijeva obimniji prekovremeni rad, te se u razumnom roku ne mogu stvoriti uslovi za
  korištenje slobodnih sati …, zaposlenom će se isplatiti novčana naknada za prekovremeni rad." St. 5: the reasonable time is three months.

**Conduct.** What the employer gives for the overtime: free time and money.

**Readings, each with its control below.**
* Money is paid 'izuzetno', so outside st. 2 the agreement gives free hours *instead of* money. St. 3 of čl. 28 repeats the law's
  percentages; it is read as the rate for the money of st. 2, since otherwise st. 1 and 2 would decide nothing (`no_collision_if_both`).
* The law's 'naknada osnovne plaće' is not paid in free hours (`no_collision_if_time_counts`). Labour law čl. 22 st. 3 (redistributed
  hours are not overtime) is about a schedule introduced beforehand; the agreement speaks of hours that were overtime.
* Agreement čl. 5 st. 1: "Odredbe Ugovora primjenjuju se na sva pitanja iz radnih odnosa koja nisu uređena posebnim propisima." Read as
  a clause that gives way to the pay law it settles the pair (`settled_if_yields`), but then čl. 28 st. 1 applies to nobody
  whom čl. 36 covers (`clause_would_empty`).
-/

namespace BihLaw.Findings.Bih2615CrossCheck

open BihLaw

/-- Who works in the institution. -/
inductive Staff where
  /-- employed by an employment contract (labour law čl. 2 tač. b) -/
  | contract
  /-- a civil servant (labour law čl. 1 st. 3) -/
  | civilServant
  | policeOfficer
  /-- a professional soldier (pay law čl. 36 st. 4) -/
  | soldier
  /-- judges, prosecutors and the judicial staff whose pay another law regulates (pay law čl. 1) -/
  | judicial
  deriving DecidableEq, Repr

structure Situation where
  /-- the employer is an institution of BiH financed from the budget (pay law čl. 2 tač. a; agreement čl. 3 st. 2) -/
  institution : Bool
  staff : Staff
  /-- full hours worked beyond full working time, as overtime (labour law čl. 21), not under a redistribution (čl. 22 st. 3) -/
  overtimeHours : Nat
  /-- the agreement is applied: from its signature on 26 February 2025 (čl. 57, 51 st. 2) -/
  agreementApplied : Bool
  /-- 'priroda posla na radnom mjestu zaposlenog češće zahtijeva obimniji prekovremeni rad' (čl. 28 st. 2) -/
  postNeedsMuchOvertime : Bool
  /-- the free hours can be used within three months (čl. 28 st. 2, 5) -/
  freeHoursUsable : Bool
  deriving DecidableEq, Repr

structure Conduct where
  /-- free time given, in quarters of an hour -/
  freeQuarters : Nat
  /-- money paid for the overtime, in percent of the basic salary for the same time -/
  payPercent : Nat
  deriving DecidableEq, Repr

def payLawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26"
    article := article }

def labourLawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o radu u institucijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23"
    article := article }

/-- Rank `bylaw`: labour law čl. 91 st. 1, an agreement regulates rights 'u skladu sa zakonom i drugim propisima'. -/
def agreementSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Kolektivni ugovor za zaposlene u institucijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 14/25"
    article := article }

/-- Pay law čl. 36 st. 1 tač. a: the basic salary for the time of the overtime, increased by 25%. St. 4 takes professional soldiers
out; čl. 1 the judicial staff. -/
def payLaw : Norm Situation Conduct where
  source := payLawSource "čl. 36 st. 1"
  scope s := s.institution = true ∧ s.staff ≠ .judicial ∧ 0 < s.overtimeHours
  exceptions := [⟨payLawSource "čl. 36 st. 4", fun s => s.staff = .soldier⟩]
  deontic := .duty fun _ c => 125 ≤ c.payPercent

/-- Labour law čl. 50 st. 4 tač. l: compensation for overtime; its amount is laid down elsewhere (st. 6), so only that some is paid. -/
def labourLaw : Norm Situation Conduct where
  source := labourLawSource "čl. 50 st. 4 tač. l"
  scope s := s.institution = true ∧ (s.staff = .contract ∨ s.staff = .civilServant) ∧ 0 < s.overtimeHours
  deontic := .duty fun _ c => 0 < c.payPercent

/-- Agreement čl. 28 st. 1: 1,25 free hours (five quarters) for each hour of overtime, and no money, which st. 2 pays only 'izuzetno'.
It covers all employees of the institutions (čl. 3 st. 1). -/
def agreement : Norm Situation Conduct where
  source := agreementSource "čl. 28 st. 1"
  scope s := s.institution = true ∧ s.agreementApplied = true ∧ 0 < s.overtimeHours
  exceptions := [⟨agreementSource "čl. 28 st. 2",
    fun s => s.postNeedsMuchOvertime = true ∧ s.freeHoursUsable = false⟩]
  deontic := .duty fun s c => c.freeQuarters = 5 * s.overtimeHours ∧ c.payPercent = 0

/-- A civil servant of a ministry works four hours of overtime once, and can take the free hours within three months. -/
def witness : Situation := ⟨true, .civilServant, 4, true, false, true⟩

theorem agreement_applies : agreement.applies witness := by
  refine ⟨⟨rfl, rfl, by decide⟩, ?_⟩
  intro e he
  simp only [agreement, List.mem_singleton] at he
  subst he
  intro h
  exact absurd h.1 (by decide)

theorem payLaw_applies : payLaw.applies witness := by
  refine ⟨⟨rfl, by decide, by decide⟩, ?_⟩
  intro e he
  simp only [payLaw, List.mem_singleton] at he
  subst he
  intro h
  exact absurd h (by decide)

/-- The witness: the law gives the civil servant 125% of the basic salary for the four hours; the agreement gives five free hours and no
money. An act below the law is not reconciled with it by speciality or date. -/
theorem conflict : GenuineConflict payLaw agreement := by
  refine ⟨witness, ⟨payLaw_applies, agreement_applies, ?_⟩, unsettled_of_rank_ne (by decide) id id⟩
  intro c h
  have h₁ : 125 ≤ c.payPercent := h.1
  have h₂ : c.payPercent = 0 := h.2.2
  omega

/-- The labour law's right to compensation collides in the same situation. -/
theorem conflict_labour : GenuineConflict labourLaw agreement := by
  refine ⟨witness, ⟨⟨⟨rfl, Or.inr rfl, by decide⟩, ?_⟩, agreement_applies, ?_⟩, unsettled_of_rank_ne (by decide) id id⟩
  · intro e he; cases he
  · intro c h
    have h₁ : 0 < c.payPercent := h.1
    have h₂ : c.payPercent = 0 := h.2.2
    omega

/-- The law is the norm to apply (*lex superior*). -/
theorem law_prevails : Prevails payLaw agreement witness :=
  (superior_beats_posterior (a := payLaw) (b := agreement) rfl (by decide) id id payLaw_applies agreement_applies).2

/-! ## Controls -/

/-- In the case of čl. 28 st. 2 the agreement pays money too, and nothing collides. -/
theorem no_collision_in_exception (s : Situation) (h₁ : s.postNeedsMuchOvertime = true) (h₂ : s.freeHoursUsable = false) :
    ¬ Collide payLaw agreement s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h₁, h₂⟩

/-- Reading not taken: st. 1 promises free hours without saying that no money is paid. -/
def agreementBoth : Norm Situation Conduct :=
  { agreement with deontic := .duty fun s c => c.freeQuarters = 5 * s.overtimeHours }

theorem no_collision_if_both (s : Situation) : ¬ Collide payLaw agreementBoth s :=
  fun h => h.2.2 ⟨5 * s.overtimeHours, 125⟩ ⟨Nat.le_refl 125, rfl⟩

/-- Reading not taken: the law's compensation may be given in free time of the same measure. -/
def payLawInTime : Norm Situation Conduct :=
  { payLaw with deontic := .duty fun s c => 125 ≤ c.payPercent ∨ 5 * s.overtimeHours ≤ c.freeQuarters }

theorem no_collision_if_time_counts (s : Situation) : ¬ Collide payLawInTime agreement s :=
  fun h => h.2.2 ⟨5 * s.overtimeHours, 0⟩ ⟨Or.inr (Nat.le_refl _), rfl, rfl⟩

/-- Agreement čl. 5 st. 1 read as giving way to the pay law, a 'poseban propis' on the matter. -/
def agreementYielding : Norm Situation Conduct :=
  { agreement with yields := fun src => src.act = (payLawSource "").act }

/-- With that reading the pair is settled for the law. -/
theorem settled_if_yields : Settled payLaw agreementYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd (show Rank.bylaw = Rank.law from hp.2.1) (by decide)
  | posterior => exact absurd (show Rank.bylaw = Rank.law from hp.2.1) (by decide)
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact absurd h.2.1 (by decide)
    · exact h

/-- The same clause as an exception: čl. 28 st. 1 is not applied where the pay law regulates the overtime. -/
def agreementResidual : Norm Situation Conduct :=
  { agreement with exceptions := ⟨agreementSource "čl. 5 st. 1", payLaw.applies⟩ :: agreement.exceptions }

/-- It would then apply to nobody whom čl. 36 of the pay law covers. -/
theorem clause_would_empty (s : Situation) (h : payLaw.applies s) : ¬ agreementResidual.applies s :=
  Norm.not_applies_of_defeated ⟨_, List.mem_cons_self .., h⟩

end BihLaw.Findings.Bih2615CrossCheck
