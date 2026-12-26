import BihLaw.Defeasible

/-!
# BIH-2050, cross-check (MH-1815)

Compensation of the police officers of Srednjobosanski kanton for weekend work. The cantonal police law of 2006 leaves its amount
and manner of payment to the minister's bylaw, the federal pay law to the cantonal government. The cantonal pay law of 2011
ended the police law's provisions on compensations 'ako su drugačije uređena ovim zakonom' (čl. 35 st. 1 tač. a); how far that
reaches is a reading, so both readings are proved: `conflict` and `no_conflict_if_decree_covers_all`.

Written from the claim and the corpus only, before the first module was opened.
-/

namespace BihLaw.Findings.Bih2050CrossCheck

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
  /-- Officer of the Uprava policije of the Ministry of Interior of Srednjobosanski kanton, with police powers (čl. 2 st. 1, 2). -/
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

/-- The special conditions of čl. 99 st. 2 and 3: 'rad po izvanrednom rasporedu, rad u dvokratnoj smjeni, rad u smjenama, rad subotom, nedjeljom,
blagdanima i u ostale slobodne dane te rad noću i rad na pojedinim lokacijama',
and other ways of work ordered under st. 3. -/
def Special (s : Work) : Prop :=
  s.night = true ∨ s.weekend = true ∨ s.holiday = true ∨ s.otherFreeDay = true ∨ s.otherSpecialConditions = true

/-- The source of the cantonal police law's norm. -/
def policeLaw (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski"
    rank := .law
    act := "Zakon o policijskim službenicima Kantona Središnja Bosna"
    gazette := "Službene novine Kantona Središnja Bosna 12/06, 1/08, 12/09, 9/18, 7/24"
    article := article }

/-- The source of the cantonal pay law's exceptions. -/
def payLaw (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski"
    rank := .law
    act := "Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona"
    gazette := "Službene novine Srednjobosanskog kantona 11/11, 5/14, 6/19, 8/26"
    article := article }

/-- Pay law čl. 35 st. 1 tač. a with čl. 17: 'prestaju važiti: a) odredbe Zakona o policijskim službenicima … koje se odnose na
plaće, dodatke na plaću, naknade … ako su drugačije uređena ovim zakonom'. Čl. 17 regulates the compensation of overtime, night
work and work on state holidays, and no other. -/
def regulatedByArticle17 : Exception Work :=
  { source := payLaw "čl. 35 st. 1 tač. a, čl. 17"
    holds := fun s => s.overtime = true ∨ s.night = true ∨ s.holiday = true }

/-- The wide reading of čl. 35 st. 1 tač. a with čl. 31: 'Vlada Kantona je dužna donijeti uredbu o načinu ostvarivanja prava na
naknade i dodatke na plaću te o njihovu iznosu …'. Read of every compensation of a police officer, it regulates otherwise who lays
down the one of čl. 99 st. 5 too, whatever the work. -/
def decreeCoversAll : Exception Work :=
  { source := payLaw "čl. 35 st. 1 tač. a, čl. 31", holds := fun _ => True }

/-- Police law čl. 99 st. 5: 'Za poslove iz stavaka (2) i (3) ovoga članka policijski službenici imaju pravo na naknadu, u novcu ili
slobodnim satima. Na prijedlog policijskoga komesara, ministar će, podzakonskim aktom, utvrditi način isplate i iznos ovih
naknada.' So also čl. 133 st. 1 tač. n. The narrow reading of the pay law: its 'naknade' are those of its čl. 14 to 28 (čl. 13), and
weekend work is not among them. The base law is of 2006 (12/06). -/
def cantonal : Norm Work Regulation :=
  { source := policeLaw "čl. 99 st. 5, st. 2"
    scope := fun s => s.localOfficer = true ∧ Special s
    exceptions := [regulatedByArticle17]
    deontic := .duty fun _ c => c.amountBy = .minister ∧ c.mannerBy = .minister }

/-- The same norm on the wide reading of the pay law. -/
def cantonalWide : Norm Work Regulation :=
  { cantonal with exceptions := [regulatedByArticle17, decreeCoversAll] }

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

/-- Work on a Saturday that is no working day of the officer, by day, no holiday, not beyond full working time. -/
def weekendWork : Work :=
  { localOfficer := true, cantonalMinistryOfficer := true, night := false, weekend := true, holiday := false,
    otherFreeDay := false, otherSpecialConditions := false, nonWorkingDay := true, overtime := false, inMoney := true }

theorem unsettled : ¬ Settled cantonal federal ∧ ¬ Settled federal cantonal :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- **The conflict, on the narrow reading of the pay law.** An officer of the Srednjobosanski police works by day on a Saturday that
is no working day of theirs, within full working time, and is compensated in money. It is work 'subotom' (čl. 99 st. 2), which
čl. 17 of the pay law does not regulate, so the minister's bylaw lays down amount and manner of payment; it is work 'u neradne
dane' of an officer of a cantonal ministry (federal čl. 16 st. 1, 34), so the cantonal government does. -/
theorem conflict : GenuineConflict cantonal federal := by
  refine ⟨weekendWork, ⟨⟨⟨rfl, Or.inr (Or.inl rfl)⟩, by simp [cantonal, regulatedByArticle17, weekendWork]⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr (Or.inl rfl)⟩, ?_⟩, unsettled⟩
  intro c ⟨h₁, h₂⟩
  have h : Body.minister = Body.government := h₁.1.symm.trans h₂.1
  cases h

/-- Night work and holidays are no part of it: there čl. 17 of the pay law took the place of čl. 99 st. 5. -/
theorem no_conflict_night_or_holiday (s : Work) (h : s.night = true ∨ s.holiday = true) :
    ¬ GenuineConflictAt cantonal federal s :=
  not_genuine_of_defeated (Or.inl ⟨regulatedByArticle17, List.mem_cons_self .., Or.inr h⟩)

/-- **On the wide reading nothing collides**: the pay law ended čl. 99 st. 5 for weekend work as well, and the canton's own law
leaves the compensation to the Government, as the federal law wants. -/
theorem no_conflict_if_decree_covers_all : ¬ GenuineConflict cantonalWide federal := by
  intro ⟨s, h⟩
  exact not_genuine_of_defeated
    (Or.inl ⟨decreeCoversAll, List.mem_cons_of_mem _ (List.mem_cons_self ..), trivial⟩) h

end BihLaw.Findings.Bih2050CrossCheck
