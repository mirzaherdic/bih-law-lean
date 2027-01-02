import BihLaw.Defeasible

/-!
# BIH-2607, cross-check (MH-3980): overtime at night, on a Sunday or on a state holiday

State pay law čl. 36 st. 1 against čl. 6 st. 1 of the Council of Ministers' decision 4/09. Written without
opening the first formalization.

The conduct is a `Nat`: the increase of the basic pay that the institution recognises for the hour, in whole per
cent, in money or in time off (decision čl. 2 st. 2: 1,25 free hours for an hour are 25 %).
-/

namespace BihLaw.Findings.Bih2607CrossCheck

open BihLaw

/-- One hour worked in an institution of BiH. Police officers, whose other rights also follow their own law (pay
law čl. 20; Zakon o policijskim službenicima čl. 97 st. 5), are outside this type. -/
structure Hour where
  /-- 'zaposleni u institucijama Bosne i Hercegovine' (pay law čl. 1, 2 tač. d) -/
  employee : Bool
  /-- 'profesionalna vojna lica' -/
  professionalSoldier : Bool
  /-- 'izabrane i imenovane dužnosnike i rukovodioce institucija' (decision čl. 7 st. 2) -/
  officialOrHead : Bool
  /-- longer than full working time, in a case of Zakon o radu u institucijama BiH čl. 21 (pay law čl. 36 st. 2,
  decision čl. 2 st. 1) -/
  overtime : Bool
  /-- the head's ruling on the overtime was issued (decision čl. 2 st. 2, 3) -/
  ruling : Bool
  /-- a religious holiday with a right to paid leave ('neradni dan', decision čl. 3 st. 1) -/
  nonWorkingDay : Bool
  /-- between 22,00 and 6,00 (Zakon o radu u institucijama BiH čl. 22 st. 4) -/
  night : Bool
  /-- 'rad nedjeljom i rad u dane državnih praznika' -/
  sundayOrStateHoliday : Bool

def lawSource : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26"
    article := "čl. 36 st. 1" }

def decisionSource : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Odluka o načinu i postupku ostvarivanja prava na naknadu za prekovremeni rad, rad u neradne dane, noćni rad i rad u dane državnih praznika u institucijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 4/09"
    article := "čl. 6 st. 1" }

/-- Čl. 36 st. 1 gives the increase 'za procenat kako slijedi: a) prekovremeni rad 25% b) rad u neradne dane 25%
c) noćni rad 30% d) rad nedjeljom i rad u dane državnih praznika 35%'. It does not say what holds when two items
meet in one hour. Only what adding them up and taking the highest share is asked here: for each item that is met,
at least that item's own rate. -/
def EachItemHonoured (h : Hour) (i : Nat) : Prop :=
  (h.overtime = true → 25 ≤ i) ∧ (h.nonWorkingDay = true → 25 ≤ i) ∧
    (h.night = true → 30 ≤ i) ∧ (h.sundayOrStateHoliday = true → 35 ≤ i)

/-- Čl. 36 st. 1: 'U slučaju prekovremenog rada, rada u neradne dane, noćnog ili rada u dane državnih praznika
zaposleni u institucijama Bosne i Hercegovine ima pravo na naknadu osnovne plaće, srazmjerno vremenu trajanja tog
rada, uvećanom za procenat kako slijedi …' -/
def lawScope (h : Hour) : Prop :=
  h.employee = true ∧
    (h.overtime = true ∨ h.nonWorkingDay = true ∨ h.night = true ∨ h.sundayOrStateHoliday = true)

def law : Norm Hour Nat :=
  { source := lawSource, scope := lawScope
    /- Čl. 36 st. 4: 'Za profesionalna vojna lica primjenjuje se član 62. stav (3) Zakona o službi u Oružanim
    snagama Bosne i Hercegovine.' -/
    exceptions := [{ source := { lawSource with article := "čl. 36 st. 4" }
                     holds := fun h => h.professionalSoldier = true }]
    deontic := .duty EachItemHonoured }

/-- Decision čl. 6 st. 1: 'Ukoliko zaposleni obavlja poslove duže od radnog vremena (prekovremeni rad) i ostvaruje
pravo na naknadu u skladu sa članom 2. ove Odluke, isključuje se pravo zaposlenom na naknade za noćni rad, rad u
neradne dane, rad nedjeljom i rad u dane državnih praznika.' What remains is the 25 % of čl. 2 alone. -/
def decision : Norm Hour Nat :=
  { source := decisionSource
    scope := fun h => h.employee = true ∧ h.overtime = true ∧ h.ruling = true
    /- Čl. 7: the rights of čl. 2 to 5 do not reach professional soldiers (st. 1), nor elected and appointed
    officials and heads of institutions (st. 2). -/
    exceptions := [{ source := { decisionSource with article := "čl. 7 st. 1" }
                     holds := fun h => h.professionalSoldier = true },
                   { source := { decisionSource with article := "čl. 7 st. 2" }
                     holds := fun h => h.officialOrHead = true }]
    deontic := .duty fun _ i => i = 25 }

theorem unsettled : ¬ Settled law decision ∧ ¬ Settled decision law :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The whole class: recognised overtime of an ordinary employee at night, on a Sunday or on a state holiday. -/
theorem collide_of {h : Hour} (he : h.employee = true) (hs : h.professionalSoldier = false)
    (ho : h.officialOrHead = false) (hov : h.overtime = true) (hr : h.ruling = true)
    (hx : h.night = true ∨ h.sundayOrStateHoliday = true) : Collide law decision h := by
  refine ⟨⟨⟨he, Or.inl hov⟩, ?_⟩, ⟨⟨he, hov, hr⟩, ?_⟩, ?_⟩
  · intro e hm
    simp [law] at hm
    subst hm
    simp [hs]
  · intro e hm
    simp [decision] at hm
    rcases hm with hm | hm <;> subst hm <;> simp [hs, ho]
  · intro i ⟨⟨_, _, hn, hd⟩, hi⟩
    have hi' : i = 25 := hi
    rcases hx with hx | hx
    · have := hn hx; omega
    · have := hd hx; omega

/-- An employee works an hour of ordered overtime between 22 and 23 on a working day. -/
def witness : Hour :=
  { employee := true, professionalSoldier := false, officialOrHead := false, overtime := true, ruling := true
    nonWorkingDay := false, night := true, sundayOrStateHoliday := false }

/-- **Conflict.** The hour is night work, for which čl. 36 st. 1 tač. c gives at least 30 %, and recognised
overtime, for which čl. 6 st. 1 of the decision leaves 25 % and excludes the allowance for night work. -/
theorem conflict : GenuineConflict law decision :=
  ⟨witness, collide_of rfl rfl rfl rfl rfl (Or.inl rfl), unsettled⟩

/-- The same for overtime by day on a Sunday or a state holiday (35 %). -/
theorem conflict_on_sunday :
    GenuineConflictAt law decision { witness with night := false, sundayOrStateHoliday := true } :=
  ⟨collide_of rfl rfl rfl rfl rfl (Or.inr rfl), unsettled⟩

/-! ## Controls -/

/-- Overtime on a religious holiday by day alone: both items are 25 %, and on the minimum asked of the law here
nothing collides. Only adding the rates up would. -/
theorem no_collision_on_nonworking_day {h : Hour} (hn : h.night = false)
    (hd : h.sundayOrStateHoliday = false) : ¬ Collide law decision h := by
  intro hc
  apply hc.2.2 25
  exact ⟨⟨fun _ => Nat.le_refl _, fun _ => Nat.le_refl _, by simp [hn], by simp [hd]⟩, rfl⟩

/-- The other reading of čl. 36 st. 1: when items meet, the rate of any one of them is enough, so that the law
leaves the choice to the decision. Then nothing collides. -/
theorem no_collision_if_one_item_is_enough (h : Hour) :
    ¬ Collide { law with deontic := .duty fun h i =>
        (h.overtime = true ∧ i = 25) ∨ (h.nonWorkingDay = true ∧ i = 25) ∨ (h.night = true ∧ i = 30) ∨
          (h.sundayOrStateHoliday = true ∧ i = 35) } decision h :=
  fun hc => hc.2.2 25 ⟨Or.inl ⟨hc.2.1.1.2.1, rfl⟩, rfl⟩

/-- The other reading of the Council's powers (pay law čl. 36 st. 3, 'Obračun i isplata … vrši se na osnovu
podzakonskog akta'; čl. 30 st. 2; Zakon o radu u institucijama BiH čl. 50 st. 6): if they let the decision exclude an
allowance, the law gives way and the pair is settled. -/
theorem settled_if_council_sets :
    Settled decision { law with yields := fun src => src.act = decisionSource.act } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => cases (h.2.1 : Rank.law = Rank.bylaw)
  | posterior => cases (h.2.1 : Rank.law = Rank.bylaw)
  | express => exact h.elim id (fun h => h.1)
  | superior => exact h.2 rfl

end BihLaw.Findings.Bih2607CrossCheck
