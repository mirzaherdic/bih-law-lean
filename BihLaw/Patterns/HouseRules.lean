import BihLaw.Defeasible

/-!
# BihLaw.Patterns.HouseRules: house rules of a prison against the law they are issued under (MH-3682)

FBiH Zakon o izvršenju krivičnih sankcija čl. 100 st. 1: 'Pravilnikom o kućnom redu ustanove bliže se uređuje organizacija i način života
osuđenih osoba na izdržavanju kazne zatvora u ustanovama, a naročito: … dopisivanje, … način korištenja neprekidnog odmora; …
ograničenja na prijem pošiljki, posjeta i korištenje pogodnosti; …'. St. 2: the head of the prison adopts them with the federal minister's consent.

Every finding of this shape is a collision of a bylaw with its law. What differs is the collision, which its module proves. Shared here: the
collision is genuine (`genuine`), the law is the norm to apply (`law_prevails`), and the reading not taken, that the law leaves the question to
the house rules, would settle it for them (`settled_if_left`).
-/

namespace BihLaw.Patterns.HouseRules

open BihLaw

/-- The law on the execution of criminal sanctions of the Federation. -/
def executionLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24", article }

/-- The house rules of the prison in Sarajevo. -/
def sarajevo (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o kućnom redu Kazneno popravnog zavoda poluotvorenog tipa Sarajevo"
    gazette := "not in the gazette: website of the prison in Sarajevo, broj 01-02-275-3/24 of 4. 10. 2024", article }

/-- The house rules of the prison in Zenica (MH-3685). -/
def zenica (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o kućnom redu Kazneno-popravnog zavoda zatvorenog tipa Zenica"
    gazette := "not in the gazette: website of the prison in Zenica, broj 01-02-5103/17 of 7. 12. 2017", article }

variable {S C : Type} {law rules : Norm S C} {s : S}

/-- A bylaw that collides with a law is in genuine conflict with it, where neither gives way in words. -/
theorem genuine (h : Collide law rules s) (hl : law.source.rank = .law) (hr : rules.source.rank = .bylaw)
    (hyl : ¬ law.yields rules.source) (hyr : ¬ rules.yields law.source) : GenuineConflict law rules :=
  ⟨s, h, unsettled_of_rank_ne (by rw [hl, hr]; decide) hyl hyr⟩

/-- The law is the norm to apply. -/
theorem law_prevails (h : Collide law rules s) (ho : SameOrder law rules)
    (hl : law.source.rank = .law) (hr : rules.source.rank = .bylaw)
    (hyl : ¬ law.yields rules.source) (hout : ¬ rules.outranks law.source) : Prevails law rules s :=
  (superior_beats_posterior ho (by rw [hl, hr]; decide) hyl hout h.1 h.2.1).2

/-- The law read as leaving the question to the house rules titled `act`. -/
def leftTo (act : String) (law : Norm S C) : Norm S C :=
  { law with yields := fun src => src.act = act }

/-- On that reading the house rules prevail and nothing is left to report. -/
theorem settled_if_left_to {act : String} (hl : law.source.rank = .law) (hr : rules.source.rank = .bylaw)
    (ha : rules.source.act = act) (hyr : ¬ rules.yields law.source) :
    Settled rules (leftTo act law) := by
  have hne : (leftTo act law).source.rank ≠ rules.source.rank := by
    show law.source.rank ≠ rules.source.rank
    rw [hl, hr]; decide
  refine ⟨⟨.express, rfl, Or.inl ha⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hne hp.2.1
  | posterior => exact hne hp.2.1
  | superior => exact hp.2 ha
  | express =>
    cases hp with
    | inl h => exact hyr h
    | inr h => exact hne h.2.2

theorem not_genuine_if_left_to {act : String} (hl : law.source.rank = .law) (hr : rules.source.rank = .bylaw)
    (ha : rules.source.act = act) (hyr : ¬ rules.yields law.source) :
    ¬ GenuineConflict (leftTo act law) rules :=
  fun ⟨_, h⟩ => h.2.2 (settled_if_left_to hl hr ha hyr)

/-- The same for the prison in Sarajevo. -/
def leftToHouseRules (law : Norm S C) : Norm S C := leftTo (sarajevo "").act law

theorem settled_if_left (hl : law.source.rank = .law) (hr : rules.source.rank = .bylaw)
    (ha : rules.source.act = (sarajevo "").act) (hyr : ¬ rules.yields law.source) :
    Settled rules (leftToHouseRules law) :=
  settled_if_left_to hl hr ha hyr

theorem not_genuine_if_left (hl : law.source.rank = .law) (hr : rules.source.rank = .bylaw)
    (ha : rules.source.act = (sarajevo "").act) (hyr : ¬ rules.yields law.source) :
    ¬ GenuineConflict (leftToHouseRules law) rules :=
  not_genuine_if_left_to hl hr ha hyr

end BihLaw.Patterns.HouseRules
