import BihLaw.Findings.Bih4107

/-!
# BIH-4108: the first governing board of a new public higher education institution in Kanton Sarajevo: the founder's members are appointed by the Government (Zakon o visokom obrazovanju čl. 58 st. 2, 3, 4) vs the founding commission advertises and elects the members of the board (founding rulebook 46/23 čl. 12 st. 3 tač. e)

Formalized in MH-3650.

* Law čl. 58 st. 2, 3: the board of a public university has 11 members, 'četiri imenuje osnivač', that of a public college seven, 'tri imenuje osnivač'; the senate appoints the others.
* Law čl. 58 st. 4: 'Članove upravnog odbora koji su predstavnici osnivača za javne visokoškolske ustanove imenuje Vlada, nakon provedenog javnog konkursa u skladu s odlukom …'
* Rulebook čl. 12 st. 3: 'Komisija matičara obavlja slijedeće poslove: … e) objavljuje konkurs i vrši izbor članova upravnog odbora visokoškolske ustanove'.

**The reading taken.** 'Vrši izbor' is the act that gives the seat. Item c) of the same list uses the words for the academic staff, whose election the law calls 'izbor' and ends with it (čl. 61 st. 1 tač. o),
and item e) names no further step. Only the founder's seats are claimed: the senate, which appoints the others, does not exist yet.

**The readings not taken**, each a control. No words of either act decide between them and the one taken:
* 'izbor' is the choice in the competition, after which the Government appoints (`no_collision_if_choice_only`); čl. 58 st. 5 of the law calls 'izbor' what ends in an appointment by the senate;
* čl. 58 speaks only of an institution already at work (`no_collision_if_only_at_work`);
* item e) means only the seats that are not the founder's (`no_collision_if_other_seats`).

That the Government appoints the commission (rulebook čl. 12 st. 1) does not make the commission the Government: the law names the body.
-/

namespace BihLaw.Findings.Bih4108

open BihLaw

/-- Who may act on a seat of the board. -/
inductive Body where
  | government
  | foundingCommission
  | senate
  deriving DecidableEq

inductive Kind where
  | university
  | college
  deriving DecidableEq

/-- The founder's seats: four of 11 (čl. 58 st. 2), three of seven (st. 3). -/
def Kind.founderSeats : Kind → Nat
  | .university => 4
  | .college => 3

def Kind.seats : Kind → Nat
  | .university => 11
  | .college => 7

/-- A higher education institution whose governing board is filled. -/
structure Institution where
  kind : Kind
  /-- 'Javna visokoškolska ustanova': the canton is the founder. -/
  isPublic : Bool
  /-- It is being founded: the Assembly has consented and the founding commission works (rulebook čl. 11 st. 5, 12). -/
  beingFounded : Bool
  /-- The founding began after the law 36/22 entered into force, so the rulebook governs it (rulebook čl. 30; law čl. 174). -/
  underRulebook : Bool

/-- How the board is filled. Seats are numbered from 0, the founder's first. -/
structure Filling where
  /-- A public competition was held. -/
  competition : Bool
  /-- Who chooses among the candidates for a seat. -/
  chooses : Nat → Body
  /-- Whose act gives the seat to its holder. -/
  gives : Nat → Body

/-- Law čl. 58 st. 2, 3, 4, quoted above. Condition: a public institution. Compliant: after a public competition the Government gives each of the founder's seats. -/
def governmentAppoints : Norm Institution Filling :=
  { source := Bih4107.lawSource "čl. 58 st. 4"
    enacted := 20220916
    scope := fun s => s.isPublic = true
    deontic := .duty fun s c => c.competition = true ∧ ∀ i, i < s.kind.founderSeats → c.gives i = .government }

/-- Rulebook čl. 12 st. 3 tač. e, quoted above. Conditions: an institution being founded, in a procedure the rulebook governs; public or private. Compliant: after a
competition the founding commission chooses for every seat, and its choice gives the seat. -/
def commissionElects : Norm Institution Filling :=
  { source := Bih4107.rulebookSource "čl. 12 st. 3 tač. e"
    enacted := 20231103
    scope := fun s => s.beingFounded = true ∧ s.underRulebook = true
    deontic := .duty fun s c => c.competition = true ∧ ∀ i, i < s.kind.seats → c.chooses i = .foundingCommission ∧ c.gives i = .foundingCommission }

theorem founderSeat_exists (k : Kind) : 0 < k.founderSeats ∧ 0 < k.seats := by cases k <;> decide

/-- Every public institution founded under the rulebook, university or college, falls under both. -/
theorem collide_of_public {s : Institution} (hp : s.isPublic = true) (hf : s.beingFounded = true) (hr : s.underRulebook = true) :
    Collide governmentAppoints commissionElects s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hp, Norm.applies_of_no_exceptions rfl ⟨hf, hr⟩, ?_⟩
  rintro c ⟨⟨_, h1⟩, _, h2⟩
  have a := h1 0 (founderSeat_exists s.kind).1
  have b := (h2 0 (founderSeat_exists s.kind).2).2
  rw [a] at b
  exact Body.noConfusion b

/-- The canton founds a public college in 2024. -/
def college : Institution := { kind := .college, isPublic := true, beingFounded := true, underRulebook := true }

/-- **Witness**: the canton founds a public college in 2024. Three of the seven seats are the founder's, and the law has the Government give them; by the rulebook the founding commission's
election gives all seven. -/
theorem conflict : GenuineConflict governmentAppoints commissionElects :=
  ⟨college, collide_of_public rfl rfl rfl, unsettled_of_rank_ne (fun h => Rank.noConfusion h) id id⟩

/-- The law is the higher norm and the one to apply; that does not remove the collision. -/
theorem law_superior : PrevailsBy .superior governmentAppoints commissionElects :=
  ⟨Or.inl ⟨rfl, by decide⟩, id⟩

/-! ## Controls -/

/-- A private founder fills its board as the rulebook says: čl. 58 st. 4 does not reach it. -/
theorem no_collision_private {s : Institution} (h : s.isPublic = false) : ¬ Collide governmentAppoints commissionElects s := by
  intro hc
  have h' : s.isPublic = true := hc.1.1
  rw [h] at h'
  exact Bool.noConfusion h'

/-- 'Vrši izbor' read as the choice in the competition only. -/
def commissionChooses : Norm Institution Filling :=
  { commissionElects with
    deontic := .duty fun s c => c.competition = true ∧ ∀ i, i < s.kind.seats → c.chooses i = .foundingCommission }

/-- The commission chooses and the Government appoints whom it chose: both are honoured. -/
theorem no_collision_if_choice_only (s : Institution) : ¬ Collide governmentAppoints commissionChooses s :=
  fun h => h.2.2 { competition := true, chooses := fun _ => .foundingCommission, gives := fun _ => .government }
    ⟨⟨rfl, fun _ _ => rfl⟩, rfl, fun _ _ => rfl⟩

/-- Čl. 58 read as a rule for institutions already at work. -/
def onlyAtWork : Norm Institution Filling :=
  { governmentAppoints with scope := fun s => s.isPublic = true ∧ s.beingFounded = false }

theorem no_collision_if_only_at_work (s : Institution) : ¬ Collide onlyAtWork commissionElects s := by
  intro h
  have h1 : s.beingFounded = false := h.1.1.2
  have h2 : s.beingFounded = true := h.2.1.1.1
  rw [h1] at h2
  exact Bool.noConfusion h2

/-- Item e) read as leaving out the founder's seats. -/
def otherSeats : Norm Institution Filling :=
  { commissionElects with
    deontic := .duty fun s c => c.competition = true ∧ ∀ i, s.kind.founderSeats ≤ i → i < s.kind.seats →
      c.chooses i = .foundingCommission ∧ c.gives i = .foundingCommission }

theorem no_collision_if_other_seats (s : Institution) : ¬ Collide governmentAppoints otherSeats s := by
  intro h
  refine h.2.2 { competition := true, chooses := fun _ => .foundingCommission,
                 gives := fun i => if i < s.kind.founderSeats then .government else .foundingCommission } ⟨⟨rfl, ?_⟩, rfl, ?_⟩
  · intro i hi
    exact if_pos hi
  · intro i hi _
    exact ⟨rfl, if_neg (Nat.not_lt.2 hi)⟩

end BihLaw.Findings.Bih4108
