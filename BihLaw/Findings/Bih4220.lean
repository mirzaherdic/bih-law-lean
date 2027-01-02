import BihLaw.Defeasible

/-!
# BIH-4220: a religious sign by a prisoner's bed: forbidden outside the rooms for worship (RS house rules for prison sentences 58/20 čl. 28 st. 4, 5) vs the freedom to manifest one's religion (European Convention čl. 9)

Formalized in MH-3680. The result rests on one open term: whether the ban is necessary in the case.

**The house rules** (as the prison in Banja Luka reprints them; the gazette page was not read), čl. 28:
* st. 4: 'Затвореници могу да истичу вјерска обиљежја само у просторијама у којима могу да задовољавају своје вјерске потребе.' 'Само' makes it a ban everywhere else.
* st. 5: 'Затвореници, као и службена лица установе, не могу да истичу вјерска обиљежја у заједничким просторијама гдје бораве затвореници нити у службеним просторијама установе.'
* Čl. 29 st. 1, 2: the prison has 'просторије за одржавање вјерских обреда'; 'Просторије за задовољавање вјерских потреба одржавају затвореници-вјерници'. So the rooms of čl. 28 st. 4 are these rooms and not the cell. For prisoners in
  solitary confinement or isolation čl. 28 st. 2 lets religious needs be met where they are; `no_collision_if_cell_counts` is the reading that treats a cell as such a room.

**The Convention** (Bosnian translation of the European Court; 6/99 was not read), čl. 9 st. 1: 'slobodu, sam ili zajedno sa drugima i javno ili privatno, da manifestira svoju vjeru ili uvjerenje, obredom, propovijedanjem i vršenjem vjerskih dužnosti i
rituala'; st. 2: 'samo onim ograničenjima predviđenim zakonom i koja su neophodna u demokratskom društvu u interesu javne sigurnosti, zaštite javnog poretka, zdravlja ili morala ili zaštite prava i sloboda drugih'. Directly applicable and above all other
law: Ustav BiH čl. II st. 2. It binds the prison too (st. 6).

**Necessity.** The Court's Guide on Article 9 (5 March 2026) points both ways. Prisoners keep the freedom (§ 295), and even the strict rules of a high-security prison do not exclude a weighing of the interests (§ 296); a reprimand for prayer at night in an
individual cell was a breach (§ 301, Korostelev v. Russia). But an old decision of the Commission accepted that a prisoner's prayer beads were kept in safe custody for the sake of order (§ 302, X. v. Austria, 1965). The Guide names no case on a sign in
a cell. Only the Guide was read, not the judgments.

**'Predviđenim zakonom'.** The ban stands in a rulebook only; the law (čl. 104) has no rule on religious signs, leaves time, duration, manner and other questions to the house rules (st. 3), and allows no limit 'koje nije predviđeno zakonom' (čl. 3 st. 3).
Whether the Convention's words are met by a published rulebook that rests on a law is left open: the main theorem supposes that they are; `conflict_if_statute_needed` is the other reading, which needs no open term.
-/

namespace BihLaw.Findings.Bih4220

open BihLaw

inductive Room where
  /-- a cell in which the prisoner lives alone -/
  | singleCell
  /-- a dormitory, day room or other room shared by prisoners -/
  | shared
  /-- a room for worship (čl. 29) -/
  | worship
  deriving DecidableEq, Repr

/-- A prisoner with an object of their faith in a room of the prison. -/
structure Case where
  room : Room
  /-- to show the object is for this prisoner a way of manifesting their religion -/
  religious : Bool
  /-- the sign disturbs another prisoner, or could be used as a weapon or to hide things -/
  disturbs : Bool
  deriving Repr

/-- What the prisoner does with the object. -/
inductive Conduct where
  | nothing
  /-- keeps it where nobody sees it -/
  | unseen
  /-- sets it out ('ističe') -/
  | shown
  deriving DecidableEq, Repr

def houseSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о кућном реду за издржавање казне затвора", gazette := "Službeni glasnik Republike Srpske 58/20", article }

def conventionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe / European Court of Human Rights, Bosnian translation)", article }

/-- `Holds`: forbidding the sign in this case is necessary in a democratic society for an aim of čl. 9 st. 2. -/
def necessary : OpenTerm Case :=
  { term := "neophodna u demokratskom društvu", source := conventionSource "čl. 9 st. 2"
    decidedBy := "the prison and the courts, in the end the Constitutional Court of BiH and the European Court of Human Rights"
    why := "the article lists the aims and leaves the weighing of the restriction against them to the court" }

/-- House rules čl. 28 st. 4, 5 (quoted above). Condition: any room but one for worship. Compliant: the sign is not set out. -/
def ban : Norm Case Conduct :=
  { source := houseSource "čl. 28 st. 4, 5"
    scope := fun s => s.room ≠ .worship
    deontic := .duty fun _ c => c ≠ .shown }

/-- Convention čl. 9 (quoted above). Condition: the act manifests the person's religion. Exception: a limit provided by law and necessary. `statute`: 'zakonom' asks for a statute, which this ban lacks.
Priority: Ustav BiH čl. II st. 2, 'Ovi akti imaju prioritet nad svim ostalim zakonima.' -/
def freedomWith (statute : Prop) : Norm Case Conduct :=
  { source := conventionSource "čl. 9 st. 1, 2"
    scope := fun s => s.religious = true
    exceptions := [{ source := conventionSource "čl. 9 st. 2", holds := fun s => ¬ statute ∧ necessary.Holds s }]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .permission fun _ _ => True }

/-- The reading of the main theorem: a published rulebook that rests on a law is enough. -/
def freedom : Norm Case Conduct := freedomWith False

/-- A prisoner alone in a cell, with a small wooden cross on the shelf by the bed; it disturbs nobody. -/
def witness : Case := { room := .singleCell, religious := true, disturbs := false }

theorem genuine_at (statute : Prop) (s : Case) (hr : s.room ≠ .worship) (hm : s.religious = true) (h : ¬ (¬ statute ∧ necessary.Holds s)) :
    GenuineConflictAt (freedomWith statute) ban s :=
  ⟨⟨⟨hm, fun e he => by rw [List.mem_singleton.1 he]; exact h⟩, Norm.applies_of_no_exceptions rfl hr, .shown, trivial, fun hn => hn rfl⟩,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- The witness in words: a prisoner who lives alone in a cell sets a small wooden cross on the shelf by the bed. Nobody is disturbed. The cell is no room for worship, so čl. 28 st. 4 forbids it. Čl. 9 of the Convention leaves the prisoner free to do it, if the
ban is not necessary in a democratic society in this case. The norms are of two legal orders and neither yields. -/
theorem conflict (h : ¬ necessary.Holds witness) : GenuineConflict freedom ban :=
  ⟨witness, genuine_at False witness (by decide) rfl fun hc => h hc.2⟩

/-- The same in a dormitory (čl. 28 st. 5), where the rights of others weigh more: a weaker case. -/
theorem conflict_shared (h : ¬ necessary.Holds { witness with room := .shared }) : GenuineConflict freedom ban :=
  ⟨{ witness with room := .shared }, genuine_at False _ (by decide) rfl fun hc => h hc.2⟩

/-- If the Convention asked for a statute, the ban would be no lawful limit however necessary: no open term is left. -/
theorem conflict_if_statute_needed : GenuineConflict (freedomWith True) ban :=
  ⟨witness, genuine_at True witness (by decide) rfl fun hc => hc.1 trivial⟩

/-- The Convention is the norm to apply; that does not cure the house rules. -/
theorem convention_superior : PrevailsBy .superior freedom ban :=
  ⟨Or.inr (Or.inr fun h => Rank.noConfusion h), fun h => h⟩

/-! ## Controls -/

/-- If the ban is necessary in the case, nothing collides. -/
theorem no_collision_if_necessary (s : Case) (h : necessary.Holds s) : ¬ Collide freedom ban s :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, fun f => f, h⟩

/-- The reading not taken: a clear general rule is enough by itself, whatever the case. -/
theorem no_collision_if_line_suffices (s : Case) :
    ¬ Collide { freedom with exceptions := [{ source := conventionSource "čl. 9 st. 2", holds := fun _ => True }] } ban s :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, trivial⟩

/-- Nor in a room for worship. -/
theorem no_collision_in_worship_room (s : Case) (h : s.room = .worship) : ¬ Collide freedom ban s :=
  fun hc => hc.2.1.1 h

/-- The ban, if a cell in which a prisoner prays is a room 'у којима могу да задовољавају своје вјерске потребе'. -/
def banIfCellCounts : Norm Case Conduct := { ban with scope := fun s => s.room = .shared }

/-- Then the witness collides with nothing, and only shared rooms are left. -/
theorem no_collision_if_cell_counts : ¬ Collide freedom banIfCellCounts witness :=
  fun hc => Room.noConfusion hc.2.1.1

/-- An object kept unseen is not set out: the ban does not reach it. -/
theorem unseen_is_allowed (s : Case) : ¬ ∃ f, ban.deontic = .duty f ∧ ¬ f s .unseen := by
  intro ⟨f, hf, hn⟩
  cases hf
  exact hn Conduct.noConfusion

/-- The ban does not ask whether the sign disturbs anyone. -/
theorem ban_whatever_the_disturbance (s : Case) (d : Bool) : ban.scope s ↔ ban.scope { s with disturbs := d } := Iff.rfl

end BihLaw.Findings.Bih4220
