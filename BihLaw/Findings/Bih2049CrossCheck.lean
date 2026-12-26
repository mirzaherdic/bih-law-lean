import BihLaw.Defeasible

/-!
# BIH-2049, cross-check (MH-1815)

Compensation of the police officers of Unsko-sanski kanton for work at night, on weekends and on holidays. The cantonal police
law leaves its amount and manner of payment to the minister's bylaw, the federal pay law to the cantonal government.

Written from the claim and the corpus only, before the first module was opened.
-/

namespace BihLaw.Findings.Bih2049CrossCheck

/-- Who lays down an amount or a manner of payment. -/
inductive Body where
  | minister
  | government
  deriving DecidableEq

/-- The conduct: whose act lays down the amount, and whose the manner of payment. -/
structure Regulation where
  amountBy : Body
  mannerBy : Body

/-- Work done by one police officer, for which a compensation is due. -/
structure Work where
  /-- Officer of the Uprava policije of the Ministry of Interior of Unsko-sanski kanton, with police powers (čl. 2 st. 1, 2). -/
  localOfficer : Bool
  /-- Police officer in some cantonal ministry of interior (federal law čl. 34, 31 st. 1). -/
  cantonalMinistryOfficer : Bool
  /-- Between 22 and 7 o'clock. -/
  night : Bool
  /-- On a Saturday or Sunday. -/
  weekend : Bool
  /-- On a public holiday. -/
  holiday : Bool
  /-- On another free day. -/
  otherFreeDay : Bool
  /-- By an extraordinary schedule, in a split shift, in shifts, at particular locations, or another way of work
  ordered under st. 3. -/
  otherSpecialConditions : Bool
  /-- The day is not a working day of this officer. -/
  nonWorkingDay : Bool
  /-- Beyond full working time. -/
  overtime : Bool
  /-- The compensation is given in money, not in free hours. -/
  inMoney : Bool

/-- The special conditions of čl. 99 st. 2 and 3: 'rad po vanrednom rasporedu, rad u dvokratnoj smjeni, rad u smjenama, rad subotom, nedjeljom,
blagdanima i ostalim slobodnim danima, rad noću i rad na pojedinim lokacijama',
and other ways of work ordered under st. 3. -/
def Special (s : Work) : Prop :=
  s.night = true ∨ s.weekend = true ∨ s.holiday = true ∨ s.otherFreeDay = true ∨ s.otherSpecialConditions = true

/-- The source of the cantonal norm. -/
def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski"
    rank := .law
    act := "Zakon o policijskim službenicima Unsko-sanskog kantona"
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst"
    article := article }

/-- Čl. 90: for overtime the law itself fixes the increase ('Osnovna plaća policijskog službenika koji radi prekovremeno uvećat će
se za: a) 40% … b) 30% …'), so nothing is left to the minister there. -/
def overtimeFixedByLaw : Exception Work :=
  { source := cantonalSource "čl. 90", holds := fun s => s.overtime = true }

/-- Čl. 99 st. 5: 'Za poslove iz stava (2) i (3) ovog člana policijski službenici imaju pravo na naknadu u novcu ili slobodnim
satima. Na prijedlog direktora Uprave policije ministar će podzakonskim aktom utvrditi način isplate i iznos ovih naknada.' So
also čl. 133 st. 1 tač. n (the minister's bylaws). Čl. 95 gives the Government only the compensations of the section 'Ostale
naknade' (čl. 89 to 94), in which čl. 99 does not stand. In force from 13. 9. 2006 (14/06 čl. 140). -/
def cantonal : Norm Work Regulation :=
  { source := cantonalSource "čl. 99 st. 5, st. 2"
    enacted := 20060913
    scope := fun s => s.localOfficer = true ∧ Special s
    exceptions := [overtimeFixedByLaw]
    deontic := .duty fun _ c => c.amountBy = .minister ∧ c.mannerBy = .minister }

/-- FBiH pay law čl. 34: 'Dodaci na plaću i naknade utvrđene ovim zakonom odnose se i na policijske službenike u kantonalnim
ministarstvima, čiju visinu i način ostvarivanja utvrđuje vlada kantona.' Among those compensations is that of čl. 16 st. 1:
'U slučaju prekovremenog rada, rada u neradne dane, noćnog rada i rada u dane državnih praznika, policijski službenik ima pravo
na naknadu osnovne plaće …'. Conditions: a police officer in a cantonal ministry; one of the four kinds of work; a
compensation in money (of the basic salary). In force from 30. 7. 2010 (čl. 41). -/
def federal : Norm Work Regulation :=
  { source :=
      { jurisdiction := .fbih
        rank := .law
        act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine"
        gazette := "Službene novine Federacije BiH 45/10"
        article := "čl. 34, čl. 16 st. 1" }
    enacted := 20100730
    scope := fun s => s.cantonalMinistryOfficer = true ∧ s.inMoney = true ∧
      (s.overtime = true ∨ s.nonWorkingDay = true ∨ s.night = true ∨ s.holiday = true)
    deontic := .duty fun _ c => c.amountBy = .government ∧ c.mannerBy = .government }

/-- Regular (not overtime) work at night, compensated in money. -/
def nightWork : Work :=
  { localOfficer := true, cantonalMinistryOfficer := true, night := true, weekend := false, holiday := false,
    otherFreeDay := false, otherSpecialConditions := false, nonWorkingDay := false, overtime := false, inMoney := true }

/-- Work on a Saturday that is no working day of the officer. -/
def weekendWork : Work := { nightWork with night := false, weekend := true, nonWorkingDay := true }

/-- Work on a public holiday. -/
def holidayWork : Work := { nightWork with night := false, holiday := true }

theorem unsettled : ¬ Settled cantonal federal ∧ ¬ Settled federal cantonal :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Wherever both norms govern, they collide: one body lays the compensation down. -/
theorem collide {s : Work} (ha : cantonal.applies s) (hb : federal.applies s) : Collide cantonal federal s := by
  refine ⟨ha, hb, ?_⟩
  intro c ⟨h₁, h₂⟩
  have h : Body.minister = Body.government := h₁.1.symm.trans h₂.1
  cases h

/-- **The conflict.** An officer of the Unsko-sanski police works a regular shift at night and is compensated in money. It is work
'noću' (čl. 99 st. 2), so the minister's bylaw lays down amount and manner of payment; it is 'noćni rad' of an officer of a
cantonal ministry (federal čl. 16 st. 1, 34), so the cantonal government does. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨nightWork, collide ⟨⟨rfl, Or.inl rfl⟩, by simp [cantonal, overtimeFixedByLaw, nightWork]⟩
    (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr (Or.inr (Or.inl rfl))⟩), unsettled⟩

/-- The same for work on a Saturday that is no working day of the officer. -/
theorem conflict_weekend : GenuineConflictAt cantonal federal weekendWork :=
  ⟨collide ⟨⟨rfl, Or.inr (Or.inl rfl)⟩, by simp [cantonal, overtimeFixedByLaw, weekendWork, nightWork]⟩
    (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr (Or.inl rfl)⟩), unsettled⟩

/-- The same for work on a public holiday. -/
theorem conflict_holiday : GenuineConflictAt cantonal federal holidayWork :=
  ⟨collide ⟨⟨rfl, Or.inr (Or.inr (Or.inl rfl))⟩, by simp [cantonal, overtimeFixedByLaw, holidayWork, nightWork]⟩
    (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr (Or.inr (Or.inr rfl))⟩), unsettled⟩

end BihLaw.Findings.Bih2049CrossCheck
