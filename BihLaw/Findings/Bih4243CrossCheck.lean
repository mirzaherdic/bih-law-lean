import BihLaw.Defeasible

/-!
# BIH-4243, cross-check (MH-3945)

Second formalization, made from the claim and the two acts alone (`docs/method/cross-check.md`).

House rules of the prison in Zenica, čl. 45 st. 2: the prisoner bears the costs of a dental prosthesis and of the
treatment and repair of teeth. FBiH law on the execution of criminal sanctions, čl. 45 st. 2: the institution bears
the costs of treatment, unless it is established that the prisoner injured himself on purpose.
-/

namespace BihLaw.Findings.Bih4243CrossCheck

/-- The three services of čl. 45 st. 2 of the house rules: 'izrade zubne proteze, liječenja i popravke zuba'. -/
inductive Service where
  | treatment
  | repair
  | prosthesis
  deriving DecidableEq

/-- A dental service given to an adult serving a prison sentence in the prison in Zenica. (Juvenile prison there has
its own law first, house rules čl. 194, 195, and is left out of the situation type for both norms.) -/
structure DentalCase where
  service : Service
  /-- The service is medical help the illness calls for, not one wished for looks ('iz estetskih razloga', house rules
  čl. 45 st. 3). -/
  medicallyNeeded : Bool
  /-- 'ako se utvrdi da se osuđeni namjerno ozlijedio'. -/
  injuredOnPurpose : Bool
  /-- The cost in fening. -/
  cost : Nat

/-- How much of the cost, in fening, the prisoner is made to pay; the prison pays the rest. -/
abbrev PrisonerPays := Nat

def houseSource : Source where
  jurisdiction := .fbih
  rank := .bylaw
  act := "Pravilnik o kućnom redu Kazneno-popravnog zavoda zatvorenog tipa Zenica"
  gazette := "not in the gazette: website of the prison in Zenica, broj 01-02-5103/17 of 7. 12. 2017"
  article := "čl. 45 st. 2"

def lawSource : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24"
  article := "čl. 45 st. 2"

/-- House rules čl. 45 st. 2: 'Troškove izrade zubne proteze, liječenja i popravke zuba snosi osuđena osoba.' The
paragraph has no condition besides the three services. St. 3 and 4 (teeth already ill on arrival, new teeth for looks:
on request, paid as the instruction of čl. 44 st. 4 says) add a procedure and do not limit st. 2; the reading that they
do is `no_collision_if_only_wished`.

Čl. 2 st. 1 ('vrši se u skladu sa Zakonom o izvršenju krivičnih sankcija') says what binds every bylaw and is not read as
giving way; `settled_if_conformity_yields` shows what would follow. -/
def house : Norm DentalCase PrisonerPays where
  source := houseSource
  scope := fun s => s.service = .treatment ∨ s.service = .repair ∨ s.service = .prosthesis
  deontic := .duty fun s c => c = s.cost

/-- The last words of čl. 45 st. 2 of the law: 'osim ako se utvrdi da se osuđeni namjerno ozlijedio'. -/
def onPurpose : Exception DentalCase where
  source := lawSource
  holds := fun s => s.injuredOnPurpose = true

/-- Law čl. 45: 'Osuđenim osobama osigurava se ljekarska pomoć i bolničko liječenje. Troškove liječenja snosi ustanova,
osim ako se utvrdi da se osuđeni namjerno ozlijedio.'

'Liječenje' is not limited to some organ or kind of doctor. That it takes in teeth is also how the house rules speak:
'zubne zaštite' is part of the health care of their čl. 43 st. 1, and čl. 45 st. 2 itself says 'liječenja … zuba'. A
repair the illness calls for is read as treatment. The prosthesis is left out (an aid, not clearly treatment), and so is
a service wished for looks. Čl. 47 (an examination by a specialist at the prisoner's own cost) is about an examination
the prison's doctor did not order, not about treatment. -/
def law : Norm DentalCase PrisonerPays where
  source := lawSource
  scope := fun s => (s.service = .treatment ∨ s.service = .repair) ∧ s.medicallyNeeded = true
  exceptions := [onPurpose]
  deontic := .duty fun _ c => c = 0

/-- An inflamed tooth treated because of the pain, at a cost of 80 KM. -/
def witness : DentalCase where
  service := .treatment
  medicallyNeeded := true
  injuredOnPurpose := false
  cost := 8000

theorem house_applies (s : DentalCase) : house.applies s := by
  refine Norm.applies_of_no_exceptions rfl ?_
  show s.service = .treatment ∨ s.service = .repair ∨ s.service = .prosthesis
  cases s.service <;> simp

theorem law_applies {s : DentalCase} (hs : s.service = .treatment ∨ s.service = .repair)
    (hn : s.medicallyNeeded = true) (hi : s.injuredOnPurpose = false) : law.applies s := by
  refine ⟨⟨hs, hn⟩, ?_⟩
  intro e he
  have h : e = onPurpose := by simpa [law] using he
  subst h
  simp [onPurpose, hi]

theorem unsettled : ¬ Settled house law ∧ ¬ Settled law house :=
  unsettled_of_rank_ne (by decide) id id

/-- Every needed treatment or repair with a cost, save after an injury on purpose, collides. -/
theorem conflict_at {s : DentalCase} (hs : s.service = .treatment ∨ s.service = .repair)
    (hn : s.medicallyNeeded = true) (hi : s.injuredOnPurpose = false) (hc : 0 < s.cost) :
    GenuineConflictAt house law s := by
  refine ⟨⟨house_applies s, law_applies hs hn hi, ?_⟩, unsettled⟩
  intro c ⟨h1, h2⟩
  have h3 : s.cost = 0 := Eq.trans (Eq.symm h1) h2
  exact Nat.ne_of_gt hc h3

/-- A prisoner in Zenica has an inflamed tooth treated; he did not injure himself. The house rules make him pay the
80 KM, the law makes the prison pay them. No division of the cost honours both. -/
theorem conflict : GenuineConflict house law :=
  ⟨witness, conflict_at (Or.inl rfl) rfl rfl (by decide)⟩

/-- The law is the norm to apply there. -/
theorem law_prevails : Prevails law house witness := by
  refine ⟨law_applies (Or.inl rfl) rfl rfl, house_applies _,
    ⟨.superior, Or.inl ⟨rfl, by decide⟩, id⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.2.1 (by simp [SameRank, house, law, houseSource, lawSource])
  | posterior => exact absurd h.2.1 (by simp [SameRank, house, law, houseSource, lawSource])
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact absurd h (by decide)
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

/-- Control: after an injury on purpose the law lets the cost fall on the prisoner too, and nothing collides. -/
theorem no_collision_on_purpose {s : DentalCase} (h : s.injuredOnPurpose = true) : ¬ Collide house law s :=
  not_collide_of_defeated_right ⟨onPurpose, by simp [law], h⟩

/-- The reading not taken: st. 2 speaks only of services wished for looks. Its words do not say so. -/
def houseOnlyWished : Norm DentalCase PrisonerPays :=
  { house with scope := fun s => s.medicallyNeeded = false }

theorem no_collision_if_only_wished (s : DentalCase) : ¬ Collide houseOnlyWished law s := by
  intro ⟨h1, h2, _⟩
  have h1 : s.medicallyNeeded = false := h1.1
  have h2 : s.medicallyNeeded = true := h2.1.2
  rw [h1] at h2
  cases h2

/-- The reading not taken: čl. 2 st. 1 of the house rules makes each of their rules give way to the law. -/
def houseYielding : Norm DentalCase PrisonerPays :=
  { house with yields := fun src => src.act = lawSource.act }

theorem settled_if_conformity_yields : Settled law houseYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.2.1 (by simp [SameRank, house, houseYielding, law, houseSource, lawSource])
  | posterior => exact absurd h.2.1 (by simp [SameRank, house, houseYielding, law, houseSource, lawSource])
  | superior => exact h.2 rfl
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih4243CrossCheck
