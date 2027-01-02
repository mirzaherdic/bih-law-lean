import BihLaw.Patterns.Numeric

/-!
# BIH-4219 (rejected): a second stay in the month: the house rules name no number, and the law's 'jednom mjesečno' stays in force (RS house rules for prison sentences 58/20 čl. 21 st. 1, 3; RS law on the execution of sanctions čl. 98 st. 1)

Decided in MH-3680. Texts: the house rules as the prison in Banja Luka reprints them (the gazette page was not read); the law is 63/18 with 55/23 and 29/26 applied in this project.

* House rules čl. 21 st. 1: 'Затворенику, зависно од класификационо-стимулативне групе у коју је распоређен, директор установе може да дозволи боравак са члановима породице у посебним просторијама …'; st. 3: 'Посјета из става 1. овог члана може се
  одобрити у трајању до пет часова дневно …'.
* Law čl. 98 st. 1: 'Na prijedlog službe tretmana, u zavisnosti od klasifikaciono-stimulativne grupe zatvorenika, direktor Ustanove može zatvorenicima jednom mjesečno, u trajanju do pet sati, odobriti boravak u posebnoj prostoriji za intimne posjete …
  ili boravak sa članovima porodice …'.

Why nothing collides. Čl. 21 says how long a stay may last and nothing on how many there may be. It does not stand alone: čl. 60 tač. 8 of the house rules lists this stay among the benefits used inside the prison, and čl. 55 st. 1 speaks of the benefits
'које затвореник може да користи у складу са Законом'. So the act itself sends the director to the law for what it leaves open, here the number. It is written as an `Exception` of the permission. An inference: čl. 19 st. 4 does write 'једном мјесечно'
for the intimate visit, which could suggest that the silence of čl. 21 is meant. That reading is the control `conflict_if_silence_allows`. Even then the case of the title (first an intimate visit, then the family) collides only if 'ili' in čl. 98 gives one
visit of either kind a month; if each kind has its own month, only a second family stay does (`no_collision_if_each_kind_monthly`).

Prisoners serving life (čl. 98 st. 4) have their own rule in the law and are left out of the situation type.
-/

namespace BihLaw.Findings.Bih4219

open BihLaw BihLaw.Patterns

/-- A prisoner not serving life asks the director for a stay with the family in the room for children. -/
structure Request where
  /-- The prisoner's classification group admits such a stay (both texts: 'zavisno od klasifikaciono-stimulativne grupe'). -/
  groupAdmits : Bool
  /-- The treatment service has proposed it (law čl. 98 st. 1). -/
  proposed : Bool
  /-- Intimate visits already approved in this month. -/
  intimate : Nat
  /-- Stays with the family already approved in this month. -/
  family : Nat
  deriving Repr

/-- What the director does: refuses (`none`) or approves a stay of so many hours. -/
abbrev Decision := Option Nat

def houseSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о кућном реду за издржавање казне затвора", gazette := "Službeni glasnik Republike Srpske 58/20", article }

def lawSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske", gazette := "Službeni glasnik Republike Srpske 63/18, 55/23, 29/26", article }

/-- Law čl. 98 st. 1, read as the limit of the director's power: on a proposal, for a group that admits it, up to five hours, and only if no visit of either kind was approved this month. -/
def limit : Norm Request Decision :=
  { source := lawSource "čl. 98 st. 1"
    scope := fun _ => True
    deontic := .duty fun r d => ∀ h, d = some h → r.groupAdmits = true ∧ r.proposed = true ∧ r.intimate + r.family = 0 ∧ h ≤ 5 }

/-- The same with the month counted for each kind of visit apart. -/
def limitEachKind : Norm Request Decision :=
  { limit with deontic := .duty fun r d => ∀ h, d = some h → r.groupAdmits = true ∧ r.proposed = true ∧ r.family = 0 ∧ h ≤ 5 }

/-- House rules čl. 21 st. 1, 3 taken alone: for a group that admits it, a stay of up to five hours. The proposal is a step before the decision on which čl. 21 is silent; it is a condition here, so that only the number is in question. -/
def stayAlone : Norm Request Decision :=
  { source := houseSource "čl. 21 st. 1, 3"
    scope := fun r => r.groupAdmits = true ∧ r.proposed = true
    deontic := .permission fun _ d => ∃ h, d = some h ∧ h ≤ 5 }

/-- House rules čl. 55 st. 1 with čl. 60 tač. 8: the stay is a benefit used 'у складу са Законом', so not once the law's visit of the month is used up. -/
def accordingToLaw : Exception Request :=
  { source := houseSource "čl. 55 st. 1, čl. 60 tač. 8", holds := fun r => 0 < r.intimate + r.family }

/-- Čl. 21 read with the rest of the house rules. -/
def stay : Norm Request Decision := { stayAlone with exceptions := [accordingToLaw] }

theorem no_collision (r : Request) : ¬ Collide stay limit r := by
  intro ⟨ha, _, d, ⟨h, hd, hh⟩, hn⟩
  have hz : ¬ 0 < r.intimate + r.family := ha.2 _ (List.mem_singleton.2 rfl)
  refine hn fun k hk => ⟨ha.1.1, ha.1.2, Nat.eq_zero_of_not_pos hz, ?_⟩
  have : h = k := Option.some.inj (hd.symm.trans hk)
  exact this ▸ hh

/-- The finding fails: every stay the house rules allow is within the law's limit. -/
theorem not_genuine : ¬ GenuineConflict stay limit := not_genuine_of_no_collide no_collision

/-- An intimate visit was approved on the 5th; on the 20th the prisoner asks for a stay with the children. -/
def witness : Request := { groupAdmits := true, proposed := true, intimate := 1, family := 0 }

/-- Čl. 21 keeps its field: the first visit of the month. -/
theorem still_governs : stay.applies { witness with intimate := 0 } :=
  ⟨⟨rfl, rfl⟩, fun e he => by rw [List.mem_singleton.1 he]; exact (by decide : ¬ 0 < 0 + 0)⟩

/-! ## Controls: the readings not taken -/

theorem unsettled (b : Norm Request Decision) (hr : b.source.rank = .law) (hy : ∀ src, ¬ b.yields src) : ¬ Settled stayAlone b ∧ ¬ Settled b stayAlone :=
  unsettled_of_rank_ne (by rw [hr]; exact Rank.noConfusion) (fun h => h) (hy _)

/-- If the silence of čl. 21 allowed any number of stays, it would collide with the law. -/
theorem conflict_if_silence_allows : GenuineConflict stayAlone limit :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial, some 5, ⟨5, rfl, Nat.le_refl _⟩,
    fun h => Nat.noConfusion (h 5 rfl).2.2.1⟩, unsettled _ rfl fun _ h => h⟩

/-- Even so, if 'ili' gives each kind of visit its own month, the case of the title collides with nothing. -/
theorem no_collision_if_each_kind_monthly (r : Request) (h : r.family = 0) : ¬ Collide stayAlone limitEachKind r := by
  intro ⟨ha, _, d, ⟨k, hd, hk⟩, hn⟩
  exact hn fun m hm => ⟨ha.1.1, ha.1.2, h, Option.some.inj (hd.symm.trans hm) ▸ hk⟩

/-- A second family stay in the month would still collide then. -/
theorem conflict_if_silence_allows_each_kind : GenuineConflict stayAlone limitEachKind :=
  ⟨{ witness with family := 1 }, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial, some 5, ⟨5, rfl, Nat.le_refl _⟩,
    fun h => Nat.noConfusion (h 5 rfl).2.2.1⟩, unsettled _ rfl fun _ h => h⟩

end BihLaw.Findings.Bih4219
