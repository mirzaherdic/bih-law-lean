import BihLaw.Defeasible

/-!
# BIH-2856: an animal injured in a road accident, curable but unfit to travel on: to be killed at once (Zakon o veterinarstvu u BiH čl. 23 st. 5) vs euthanasia only in listed cases (Zakon o zaštiti i dobrobiti životinja čl. 14 st. 1)

Formalized in MH-2013. State laws: "ZVS" 34/02, "ZDŽ" 25/09, 9/18.

* ZVS čl. 23 st. 5: 'Povrijeđene životinje, koje nisu sposobne za daljnji prijevoz, potrebno je odmah usmrtiti.' The article is on accidents that happen 'tokom prijevoza životinja' (st. 2); st. 3 has the official veterinarian order
  first aid for the injured animals.
* ZDŽ čl. 14 st. 1: 'Eutanazija životinja može se provesti ako: a) se životinja ne može izliječiti, a ostanak u životu će joj uzrokovati nepotrebne bolove i patnju; b) je životinja dostigla visoku starost i otkazuju joj osnovne životne
  funkcije; c) životinja boluje od neizlječive i/ili zarazne bolesti, posebno one koja može ugroziti ljude; d) je životinja opasna za okolinu; e) je životinja u agoniji.'
* ZDŽ čl. 3: 'Zabranjeno je životinju bez opravdanog razloga ubiti'. Čl. 41 tač. i and čl. 42 st. 1 tač. g fine killing contrary to čl. 14 st. 1.
* ZDŽ čl. 38 tač. d: the official veterinarian may 'narediti usmrćivanje ili klanje životinje ako za to postoje opravdani veterinarsko-zdravstveni razlozi'.

**Readings.**
* Čl. 14 st. 1 lists when an animal may be put down and says nothing of other cases. It is taken as closed: the fines speak of killing contrary to it, and čl. 3 is the rule behind it.
* Killing in another way than by euthanasia is no way out: čl. 15 st. 1 wants a quick death without avoidable suffering by the hand of a veterinarian, and čl. 13 allows other killing only of game and pests. Slaughter for food is another
  matter (čl. 16, 17), so the witness is an animal that is not for slaughter.
* Čl. 38 tač. d is a case of killing outside čl. 14. It is written as an exception, and its reasons are an open term. The theorem supposes that there are none for a curable animal. If there are, nothing collides (`no_collision_if_reasons`).
* The situation is an animal both laws cover: ZVS also counts shellfish and bees (čl. 3 tač. 1, 63), which ZDŽ čl. 1 st. 2, 3 may leave out. This limit is in the situation type, for both norms alike.

**Priority.** One rank; ZVS is earlier (30 November 2002), ZDŽ later (8 April 2009), and neither names the other. Čl. 14 is taken as one rule for the euthanasia of every animal, its cases being what it demands. ZVS čl. 23 st. 5 is then
strictly narrower and the rules point opposite ways. If the ban were a rule only for animals in none of the listed cases, the conditions would cross and ZDŽ would prevail (`settled_if_ban_only_without_ground`). No words decide.
Other controls: nothing collides if 'nisu sposobne za daljnji prijevoz' means only animals past cure (`no_collision_if_past_cure`), nor if the order of another law is a 'opravdan razlog' that goes beyond čl. 14
(`no_collision_if_order_is_reason`).
-/

namespace BihLaw.Findings.Bih2856

open BihLaw

/-- An animal that both laws cover, not meant for slaughter. -/
structure Animal where
  /-- injured in an accident that happened while it was being carried -/
  injuredInAccident : Bool
  fitToTravelOn : Bool
  /-- cannot be cured and would suffer needlessly (tač. a) -/
  incurable : Bool
  /-- old, its vital functions failing (tač. b) -/
  oldAndFailing : Bool
  /-- has an incurable or infectious disease (tač. c) -/
  disease : Bool
  /-- dangerous to its surroundings (tač. d) -/
  dangerous : Bool
  /-- in agony (tač. e) -/
  agony : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  /-- put down at once, by a veterinarian and without avoidable suffering -/
  | killAtOnce
  /-- treated where it is or near by -/
  | treat
  deriving DecidableEq, Repr

def vetSrc : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o veterinarstvu u Bosni i Hercegovini", gazette := "Službeni glasnik BiH 34/02", article := "čl. 23 st. 5" }

def welfareSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti i dobrobiti životinja", gazette := "Službeni glasnik BiH 25/09, 9/18", article }

/-- One of the cases of ZDŽ čl. 14 st. 1. -/
def Animal.Listed (s : Animal) : Prop :=
  s.incurable = true ∨ s.oldAndFailing = true ∨ s.disease = true ∨ s.dangerous = true ∨ s.agony = true

/-- `Holds`: there are justified veterinary or health reasons to kill this animal. -/
def reasons : OpenTerm Animal :=
  { term := "opravdani veterinarsko-zdravstveni razlozi", source := welfareSrc "čl. 38 tač. d"
    decidedBy := "the official veterinarian, under court review"
    why := "the law does not say which reasons are justified" }

/-- ZVS čl. 23 st. 5 (quoted above). Conditions: injured in an accident during carriage; unfit to be carried on. Compliant: it is killed at once. -/
def killInjured : Norm Animal Conduct :=
  { source := vetSrc, enacted := 20021130
    scope := fun s => s.injuredInAccident = true ∧ s.fitToTravelOn = false
    deontic := .duty fun _ c => c = .killAtOnce }

/-- ZDŽ čl. 14 st. 1 with čl. 3 (quoted above). No condition: every animal. Compliant: it is put down only in a listed case. Exception: čl. 38 tač. d. -/
def onlyListed : Norm Animal Conduct :=
  { source := welfareSrc "čl. 14 st. 1", enacted := 20090408
    scope := fun _ => True
    exceptions := [{ source := welfareSrc "čl. 38 tač. d", holds := fun s => reasons.Holds s }]
    deontic := .duty fun s c => c = .killAtOnce → s.Listed }

/-- A riding horse with a leg wound after the lorry overturned: it can be cured in a stable near by and cannot be carried on. -/
def witness : Animal :=
  { injuredInAccident := true, fitToTravelOn := false, incurable := false, oldAndFailing := false, disease := false, dangerous := false, agony := false }

theorem witness_not_listed : ¬ witness.Listed := by
  simp [Animal.Listed, witness]

theorem onlyListed_applies {s : Animal} (h : ¬ reasons.Holds s) : onlyListed.applies s := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [onlyListed, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact h

theorem collide (h : ¬ reasons.Holds witness) : Collide killInjured onlyListed witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, onlyListed_applies h, fun _ hc => witness_not_listed (hc.2 hc.1)⟩

/-- The earlier law is the special one, the later the general one. -/
theorem unsettled : ¬ Settled killInjured onlyListed ∧ ¬ Settled onlyListed killInjured :=
  unsettled_specialis_posterior
    ⟨rfl, rfl, fun _ _ => trivial, { witness with injuredInAccident := false }, trivial, fun h => Bool.noConfusion h.1⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- The witness in words: a lorry with a riding horse overturns. The horse has a wound that can be cured in a stable near by, but it cannot be carried on. ZVS čl. 23 st. 5 has it killed at once; ZDŽ čl. 14 st. 1 lets it be put down only in
five cases, and it is in none. If the official veterinarian finds no justified veterinary or health reason to kill it, no conduct honours both. -/
theorem conflict (h : ¬ reasons.Holds witness) : GenuineConflict killInjured onlyListed :=
  ⟨witness, collide h, unsettled⟩

/-! ## Controls -/

/-- Where the official veterinarian finds such reasons, the list gives way. -/
theorem no_collision_if_reasons (s : Animal) (h : reasons.Holds s) : ¬ Collide killInjured onlyListed s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- In a listed case killing at once honours both. -/
theorem no_collision_if_listed (s : Animal) (h : s.Listed) : ¬ Collide killInjured onlyListed s :=
  fun hc => hc.2.2 .killAtOnce ⟨rfl, fun _ => h⟩

/-- The first reading not taken: čl. 23 st. 5 means only animals past cure. -/
def killPastCure : Norm Animal Conduct :=
  { killInjured with scope := fun s => killInjured.scope s ∧ s.incurable = true }

theorem no_collision_if_past_cure (s : Animal) : ¬ Collide killPastCure onlyListed s :=
  fun hc => hc.2.2 .killAtOnce ⟨rfl, fun _ => Or.inl hc.1.1.2⟩

/-- The second reading not taken: the order of ZVS is itself a justified reason (ZDŽ čl. 3) outside the list. -/
def listWithOrder : Norm Animal Conduct :=
  { onlyListed with exceptions := [{ source := welfareSrc "čl. 3", holds := fun s => killInjured.scope s }] }

theorem no_collision_if_order_is_reason (s : Animal) : ¬ Collide killInjured listWithOrder s :=
  fun hc => hc.2.1.2 _ (List.mem_cons_self _ _) hc.1.1

/-- The third reading not taken: the ban is a rule only for animals in none of the listed cases. -/
def banWithoutGround : Norm Animal Conduct :=
  { onlyListed with
    scope := fun s => ¬ s.Listed
    deontic := .duty fun _ c => c ≠ .killAtOnce }

/-- Then the conditions cross (an injured animal past cure falls under čl. 23 st. 5 alone) and the later ZDŽ prevails. -/
theorem settled_if_ban_only_without_ground : Settled banWithoutGround killInjured := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, fun β p => ?_⟩
  cases β with
  | specialis => exact not_moreSpecific_of (a := killInjured) (b := banWithoutGround) (t := { witness with incurable := true }) ⟨rfl, rfl⟩ (fun h => h (Or.inl rfl)) p.2.2
  | posterior => exact absurd p.2.2.2.2 (by decide)
  | superior =>
    rcases p.1 with ⟨_, p⟩ | ⟨_, p, _⟩ | p
    · exact absurd p (by decide)
    · exact absurd p (by decide)
    · exact p
  | express =>
    rcases p with p | p
    · exact p
    · exact p.1

end BihLaw.Findings.Bih2856
