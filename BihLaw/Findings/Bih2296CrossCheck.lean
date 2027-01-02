import BihLaw.Defeasible

/-!
# BIH-2296, cross-check (MH-2879)

Second formalization, written from the claim and the article in `corpus/` before the first module was opened
(`docs/method/cross-check.md`). Act: Zakon o izboru, prestanku mandata, opozivu i zamjeni načelnika općina u Federaciji
Bosne i Hercegovine (Službene novine Federacije BiH 19/08), čl. 12 (and 1, 4, 5, 6).

## Readings

* *'Do' and 'od' take in the number they name.* For 'do' the article itself speaks: after 'od 15 do 25 godina' comes
  'preko 25 godina', so exactly 25 years are in the class 'do 25', else in none. 'Od pet' begins at five.
  `no_collision_if_from_is_exclusive` is the control for 'od' as 'over'.
* *Length of service* is counted in years, months and days, so 'exactly five years' is five full years and no month or day.
  Read in completed years only, the shared case would be wider, not gone.
* *Each class fixes the pay*: so many months at full pay and then so many at 50%, twelve in all. The payer, a public
  body, owes that and no more. Were the amounts only minimums, paying the higher one would meet both
  (`no_collision_if_minimum`).
-/

namespace BihLaw.Findings.Bih2296CrossCheck

def clan12 (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o izboru, prestanku mandata, opozivu i zamjeni načelnika općina u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 19/08", article }

/-- A person who has been a municipal mayor. -/
structure BivsiNacelnik where
  prestalaDuznost : Bool
  /-- Has begun to receive pay on another basis. -/
  placaPoDrugomOsnovu : Bool
  /-- Meets the conditions for a pension. -/
  uvjetiZaPenziju : Bool
  /-- Length of service: full years, and the days beyond them. -/
  godina : Nat
  dana : Nat

/-- What is paid: months at the full former pay, then months at 50% of it. -/
structure Isplata where
  mjeseciPuna : Nat
  mjeseciPola : Nat
  deriving DecidableEq

/-- "Nakon prestanka dužnosti načelnika, a do početka ostvarivanja plaće po drugom osnovu ili do ispunjavanja uvjeta za
penziju, načelnici imaju pravo na:" -/
def imaPravo (s : BivsiNacelnik) : Prop :=
  s.prestalaDuznost = true ∧ s.placaPoDrugomOsnovu = false ∧ s.uvjetiZaPenziju = false

/-- 'Do n godina', n included. -/
def doGodina (s : BivsiNacelnik) (n : Nat) : Prop := s.godina < n ∨ (s.godina = n ∧ s.dana = 0)

/-- 'Od n godina', n included. -/
def odGodina (s : BivsiNacelnik) (n : Nat) : Prop := n ≤ s.godina

def razred (stavka : String) (uRazredu : BivsiNacelnik → Prop) (puna pola : Nat) : Norm BivsiNacelnik Isplata :=
  { source := clan12 stavka, enacted := 20080417,
    scope := fun s => imaPravo s ∧ uRazredu s,
    deontic := .duty fun _ c => c = ⟨puna, pola⟩ }

/-- "sa radnim stažom do pet godina, tri mjeseca na naknadu plaće koju su ostvarivali dok su bili na javnoj dužnosti, a
sljedećih devet mjeseci 50% od te plaće;" -/
def doPet := razred "čl. 12 st. 1 (1)" (fun s => doGodina s 5) 3 9

/-- "sa radnim stažom od pet do 15 godina, šest mjeseci naknadu plaće koju su ostvarivali dok su bili na javnoj dužnosti, a
sljedećih šest mjeseci 50% od te plaće;" -/
def petDoPetnaest := razred "čl. 12 st. 1 (2)" (fun s => odGodina s 5 ∧ doGodina s 15) 6 6

/-- "sa radnim stažom od 15 do 25 godina, devet mjeseci naknadu plaće koju su ostvarivali dok su bili na javnoj dužnosti, a
sljedeća tri mjeseca 50% od te plaće;" -/
def petnaestDoDvadesetPet := razred "čl. 12 st. 1 (3)" (fun s => odGodina s 15 ∧ doGodina s 25) 9 3

/-- A former mayor, with no other pay and no pension in sight, with that length of service to the day. -/
def bivsi (godina : Nat) : BivsiNacelnik :=
  { prestalaDuznost := true, placaPoDrugomOsnovu := false, uvjetiZaPenziju := false, godina, dana := 0 }

theorem nije_uzi {st st' : String} {p q : BivsiNacelnik → Prop} {a b a' b' : Nat} (g : Nat)
    (hp : p (bivsi g)) (hq : ¬ q (bivsi g)) : ¬ MoreSpecific (razred st p a b) (razred st' q a' b') :=
  not_moreSpecific_of (t := bivsi g) ⟨⟨rfl, rfl, rfl⟩, hp⟩ (fun h => hq h.2)

/-- Exactly five years of service: the first class gives three months of full pay, the second six. Each class also has
cases of its own (three years; ten years), so neither is the special one. -/
theorem conflict : GenuineConflict doPet petDoPetnaest := by
  refine ⟨bivsi 5, ⟨⟨⟨⟨rfl, rfl, rfl⟩, Or.inr ⟨rfl, rfl⟩⟩, by simp [doPet, razred]⟩,
    ⟨⟨⟨rfl, rfl, rfl⟩, Nat.le_refl 5, Or.inl (by decide)⟩, by simp [petDoPetnaest, razred]⟩, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (nije_uzi 3 (Or.inl (by decide)) (by simp [odGodina, bivsi]))
      (nije_uzi 10 ⟨by simp [odGodina, bivsi], Or.inl (by decide)⟩ (by simp [doGodina, bivsi]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  rintro c ⟨h₁, h₂⟩
  cases h₁.symm.trans h₂

/-- Exactly 15 years of service: six months of full pay in the second class, nine in the third. -/
theorem conflict_petnaest : GenuineConflict petDoPetnaest petnaestDoDvadesetPet := by
  refine ⟨bivsi 15, ⟨⟨⟨⟨rfl, rfl, rfl⟩, by simp [odGodina, bivsi], Or.inr ⟨rfl, rfl⟩⟩, by simp [petDoPetnaest, razred]⟩,
    ⟨⟨⟨rfl, rfl, rfl⟩, Nat.le_refl 15, Or.inl (by decide)⟩, by simp [petnaestDoDvadesetPet, razred]⟩, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (nije_uzi 10 ⟨by simp [odGodina, bivsi], Or.inl (by decide)⟩ (by simp [odGodina, bivsi]))
      (nije_uzi 20 ⟨by simp [odGodina, bivsi], Or.inl (by decide)⟩ (by simp [doGodina, bivsi]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  rintro c ⟨h₁, h₂⟩
  cases h₁.symm.trans h₂

/-- The second class with 'od pet' read as 'over five'. -/
def prekoPetDoPetnaest := razred "čl. 12 st. 1 (2)" (fun s => ¬ doGodina s 5 ∧ doGodina s 15) 6 6

/-- Control: on that reading the classes do not meet. -/
theorem no_collision_if_from_is_exclusive (s : BivsiNacelnik) : ¬ Collide doPet prekoPetDoPetnaest s := by
  intro ⟨⟨⟨_, h₁⟩, _⟩, ⟨⟨_, h₂, _⟩, _⟩, _⟩
  exact h₂ h₁

/-- A class read as a minimum: as many months of pay, and as many of them in full, or more. -/
def najmanje (n : Norm BivsiNacelnik Isplata) (puna : Nat) : Norm BivsiNacelnik Isplata :=
  { n with deontic := .duty fun _ c => puna ≤ c.mjeseciPuna ∧ 12 ≤ c.mjeseciPuna + c.mjeseciPola }

/-- Control: two minimums are met together by the higher one. -/
theorem no_collision_if_minimum (s : BivsiNacelnik) : ¬ Collide (najmanje doPet 3) (najmanje petDoPetnaest 6) s := by
  intro ⟨_, _, hc⟩
  exact hc ⟨6, 6⟩ ⟨⟨by decide, by decide⟩, by decide, by decide⟩

end BihLaw.Findings.Bih2296CrossCheck
