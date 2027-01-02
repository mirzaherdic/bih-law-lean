import BihLaw.Defeasible

/-!
# BIH-4246, cross-check (MH-3945)

Second formalization, made from the claim and the three acts alone (`docs/method/cross-check.md`).

House rules of the prison in Zenica, čl. 145 st. 2: prisoners who took part in a riot bear the damage jointly, if the
individual responsibility cannot be established, whatever their fault. FBiH law on the execution of criminal sanctions,
čl. 77 st. 1: the head of the institution may have collected the damage a prisoner caused on purpose or by gross
negligence. Law on obligations, čl. 154: who causes damage owes it unless he proves that he was not at fault; without
fault one answers in the cases a law lays down.
-/

namespace BihLaw.Findings.Bih4246CrossCheck

inductive Fault where
  | none
  | slightNegligence
  | grossNegligence
  | intent
  deriving DecidableEq

/-- Damage to the property of the prison in Zenica (house rules čl. 144) during a sentence, looked at for one adult
prisoner. -/
structure Damage where
  /-- 'koje su učestvovale u pobuni'. -/
  tookPartInRiot : Bool
  /-- 'pojedinačna osobna odgovornost' for the damage can be established: it is known who did it. -/
  authorsKnown : Bool
  /-- It is established that this prisoner caused the damage. -/
  causedByHim : Bool
  /-- It remains open whether this prisoner is the one of several connected persons who caused it (law on obligations
  čl. 206 st. 4). -/
  authorshipOpen : Bool
  /-- His fault for the damage, as established (law on obligations čl. 158; čl. 154 st. 1 lets him prove `none`). -/
  fault : Fault
  /-- The amount in KM. -/
  amount : Nat
  /-- 'osuđena osoba … pristaje da je plati'. -/
  agreesToPay : Bool

/-- What the prison does towards this prisoner. -/
structure Handling where
  /-- He is held to owe the damage (jointly with others). -/
  heldLiable : Bool
  /-- The director's decision has it collected from his pay and money. -/
  collectedByDecision : Bool
  deriving DecidableEq

def houseSource : Source where
  jurisdiction := .fbih
  rank := .bylaw
  act := "Pravilnik o kućnom redu Kazneno-popravnog zavoda zatvorenog tipa Zenica"
  gazette := "not in the gazette: website of the prison in Zenica, broj 01-02-5103/17 of 7. 12. 2017"
  article := "čl. 145 st. 2"

def sanctionsSource : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24"
  article := "čl. 77 st. 1"

def obligationsSource (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o obligacionim odnosima"
  gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11"
  article := article

/-- House rules čl. 145 st. 2: 'Osuđene osobe koje su učestvovale u pobuni dužne su da nastalu štetu snose solidarno, ako
se ne može utvrditi pojedinačna osobna odgovornost osuđene osobe, bez obzira na krivicu.' -/
def houseScope (s : Damage) : Prop :=
  s.tookPartInRiot = true ∧ s.authorsKnown = false ∧ 0 < s.amount

/-- The duty is carried out as the same chapter says, čl. 149 st. 1: 'Ako visina štete ne prelazi iznos od 300,00 KM i ako
osuđena osoba ne pristaje da je izmiri, direktor Zavoda donosi rješenje o naplati', then taken from his deposit (čl. 153
st. 2); above that amount the prison sues (čl. 149 st. 2). -/
def house : Norm Damage Handling where
  source := houseSource
  scope := houseScope
  deontic := .duty fun s c => c.heldLiable = true ∧
    (s.amount ≤ 300 → s.agreesToPay = false → c.collectedByDecision = true)

/-- Law on the execution of sanctions čl. 77 st. 1: 'Rukovodilac ustanove može donijeti rješenje da se od naknade za rad
osuđene osobe, kao i novca … naplati šteta koju je osuđena osoba namjerno ili grubom nepažnjom prouzrokovala za vrijeme
izdržavanja kazne zatvora …'; st. 4 sends damage above 300 KM, when the prisoner does not agree, to the court.

Read as the limit of the power: an authority takes a prisoner's money only where a law lets it (čl. 2: rights are limited
'u skladu sa zakonom'), and st. 1 lets it for these two degrees of fault and for damage this prisoner caused. That is an
inference; `no_collision_if_only_power` gives the other reading. -/
def sanctions : Norm Damage Handling where
  source := sanctionsSource
  scope := fun s => 0 < s.amount
  deontic := .duty fun s c => c.collectedByDecision = true →
    s.causedByHim = true ∧ (s.fault = .intent ∨ s.fault = .grossNegligence) ∧ (s.amount ≤ 300 ∨ s.agreesToPay = true)

/-- Law on obligations čl. 206 st. 4: 'Kad je nesumnjivo da je štetu prouzrokovalo neko od dva ili više određenih lica koja
su na neki način međusobno povezana, a ne može se utvrditi koje je od njih štetu prouzrokovalo, ta lica odgovaraju
solidarno.' Granted in full as a case of joint liability without proof who did it. -/
def openAuthorship : Exception Damage where
  source := obligationsSource "čl. 206 st. 4"
  holds := fun s => s.authorshipOpen = true

/-- Law on obligations čl. 154 st. 1: 'Ko drugome prouzrokuje štetu dužan je naknaditi je, ukoliko ne dokaže da je šteta
nastala bez njegove krivice'; st. 3: 'Za štetu bez obzira na krivicu odgovara se i u drugim slučajevima predviđenim
zakonom.' The house rules are no 'zakon', and no law in the corpus lays down such a liability for taking part in a riot.
St. 2 (dangerous things and activities) is not in play. -/
def obligations : Norm Damage Handling where
  source := obligationsSource "čl. 154 st. 1, 3"
  scope := fun s => 0 < s.amount
  exceptions := [openAuthorship]
  deontic := .duty fun s c => c.heldLiable = true → s.causedByHim = true ∧ s.fault ≠ .none

/-- A prisoner joins a riot in the yard. Meanwhile unknown prisoners break a door worth 200 KM in another building. He shows
that he was in the yard all the time and had no part in the damage. He does not agree to pay. -/
def witness : Damage where
  tookPartInRiot := true
  authorsKnown := false
  causedByHim := false
  authorshipOpen := false
  fault := .none
  amount := 200
  agreesToPay := false

theorem house_applies {s : Damage} (h : houseScope s) : house.applies s :=
  Norm.applies_of_no_exceptions rfl h

theorem unsettled_sanctions : ¬ Settled house sanctions ∧ ¬ Settled sanctions house :=
  unsettled_of_rank_ne (by decide) id id

/-- Any damage up to 300 KM charged under čl. 145 st. 2 to one who does not agree and who is not shown to have caused it
on purpose or by gross negligence. -/
theorem conflict_at {s : Damage} (h : houseScope s) (ha : s.amount ≤ 300) (hp : s.agreesToPay = false)
    (hf : ¬ (s.causedByHim = true ∧ (s.fault = .intent ∨ s.fault = .grossNegligence))) :
    GenuineConflictAt house sanctions s := by
  refine ⟨⟨house_applies h, Norm.applies_of_no_exceptions rfl h.2.2, ?_⟩, unsettled_sanctions⟩
  intro c ⟨h1, h2⟩
  have h3 := h2 (h1.2 ha hp)
  exact hf ⟨h3.1, h3.2.1⟩

/-- The prisoner of `witness` took part in the riot, and who broke the door cannot be established, so the house rules make
him bear the 200 KM whatever his fault and the director collects them. The law lets the director collect only damage the
prisoner himself caused on purpose or by gross negligence. -/
theorem conflict : GenuineConflict house sanctions :=
  ⟨witness, conflict_at ⟨rfl, rfl, by decide⟩ (by decide) rfl (by simp [witness])⟩

/-- The same where it stays open whether he himself did it: čl. 206 st. 4 of the law on obligations may make him liable
then, but čl. 77 st. 1 asks for damage he caused, on purpose or by gross negligence. -/
theorem conflict_authorship_open : GenuineConflictAt house sanctions { witness with authorshipOpen := true } :=
  conflict_at ⟨rfl, rfl, by decide⟩ (by decide) rfl (by simp [witness])

/-- Against the law on obligations, whatever the way of collecting: he owes nothing, since he did not cause the damage and
was not at fault, and no law says otherwise. -/
theorem conflict_obligations : GenuineConflict house obligations := by
  refine ⟨witness, ⟨house_applies ⟨rfl, rfl, by decide⟩, ⟨by show 0 < 200; decide, ?_⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) id id⟩
  · intro e he
    have h : e = openAuthorship := by simpa [obligations] using he
    subst h
    simp [openAuthorship, witness]
  · intro c ⟨h1, h2⟩
    exact absurd (h2 h1.1).1 (by decide)

/-- Control: where čl. 206 st. 4 applies, the law on obligations does not stand against the joint liability. -/
theorem no_collision_obligations_if_open {s : Damage} (h : s.authorshipOpen = true) :
    ¬ Collide house obligations s :=
  not_collide_of_defeated_right ⟨openAuthorship, by simp [obligations], h⟩

/-- The reading not taken: čl. 77 st. 1 only gives a power for the worse degrees of fault and says nothing on others. As a
permission it does not reach the damage of `witness`. -/
def sanctionsPower : Norm Damage Handling :=
  { sanctions with
    scope := fun s => 0 < s.amount ∧ s.causedByHim = true ∧ (s.fault = .intent ∨ s.fault = .grossNegligence)
    deontic := .permission fun _ c => c.collectedByDecision = true }

theorem no_collision_if_only_power : ¬ Collide house sanctionsPower witness := by
  intro ⟨_, h, _⟩
  exact absurd h.1.2.1 (by decide)

/-- The reading not taken: čl. 145 st. 2 says only who owes, and nothing is collected by decision (a lawsuit alone). Then
čl. 77 st. 1 is kept; `conflict_obligations` does not use the collection and stays. -/
def houseOnlyOwed : Norm Damage Handling :=
  { house with deontic := .duty fun _ c => c.heldLiable = true }

theorem no_collision_if_only_owed (s : Damage) : ¬ Collide houseOnlyOwed sanctions s := by
  intro ⟨_, _, h⟩
  exact h ⟨true, false⟩ ⟨rfl, fun h => by cases h⟩

/-- The reading not taken: čl. 2 st. 1 of the house rules ('u skladu sa Zakonom') makes čl. 145 st. 2 give way. -/
def houseYielding : Norm Damage Handling :=
  { house with yields := fun src => src.act = sanctionsSource.act }

theorem settled_if_conformity_yields : Settled sanctions houseYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.2.1 (by simp [SameRank, house, houseYielding, sanctions, houseSource, sanctionsSource])
  | posterior => exact absurd h.2.1 (by simp [SameRank, house, houseYielding, sanctions, houseSource, sanctionsSource])
  | superior => exact h.2 rfl
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih4246CrossCheck
