import BihLaw.Defeasible

/-!
# BIH-1705: foreign child under 14 crossing the border with an escort, one parent's power of attorney (Zakon o strancima čl. 17 st. 3) vs both parents' consent (Zakon o graničnoj kontroli čl. 45 st. 2)

State Zakon o strancima (Službeni glasnik BiH 88/15, 34/21, 63/23; čl. 17 st. 3 stands as in 88/15) and Zakon o graničnoj kontroli (7/25).
Formalized in MH-1262.

* Aliens law čl. 17 st. 3: "Stranac koji je mlađi od 14 godina i ima ličnu putnu ispravu može prelaziti granicu BiH u pratnji roditelja, zakonskog
  zastupnika ili staratelja, odnosno lica koje je opunomoćeno da ga prati uz potpisanu i ovjerenu punomoć roditelja, zakonskog zastupnika ili staratelja"
* Border control law čl. 45 st. 2: "Za prelazak državne granice maloljetno lice mlađe od 14 godina odnosno poslovno nesposobno lice, kada putuje u
  pratnji drugog lica koje mu nije roditelj ili zakonski zastupnik, mora imati ovjerenu saglasnost oba roditelja, ako zajednički ostvaruju roditeljsko
  pravo, ili zakonskog zastupnika."

**Readings.**
* 'punomoć roditelja, zakonskog zastupnika ili staratelja' is read in the singular, like the two nouns beside it: one parent's power is enough. The
  same act writes 'oba roditelja' where it wants both (čl. 42 st. 4). If 'roditelja' meant both parents, nothing would collide (`no_collision_if_both`).
* A certified power of attorney to escort the child is taken to be that parent's certified consent too, in favour of compatibility: the collision
  rests only on the second parent.
* A parent is not the 'zakonski zastupnik' of čl. 45 st. 2: the provision names the two side by side, and the words on both parents would otherwise
  be empty.

**Priority.** The aliens law is the special one (foreign children with their own travel document), the border control law the later one (2025 against
2015) and covers every child and persons without legal capacity. Neither has a clause on the other; čl. 5 tač. p of the later law cites the aliens
law as in force. An earlier special law against a later general one: unsettled.
-/

namespace BihLaw.Findings.Bih1705

open BihLaw

/-- Who travels with the person. -/
inductive Escort where
  | parent
  | legalRepresentative
  /-- another person, such as an aunt -/
  | other
  deriving DecidableEq, Repr

structure Crossing where
  foreigner : Bool
  under14 : Bool
  withoutLegalCapacity : Bool
  ownTravelDocument : Bool
  escort : Escort
  /-- the parents exercise parental rights jointly -/
  jointParents : Bool
  deriving DecidableEq, Repr

/-- Whose certified signature the escort carries. -/
structure Paper where
  firstParent : Bool
  secondParent : Bool
  legalRepresentative : Bool
  deriving DecidableEq, Repr

/-- Aliens law čl. 17 st. 3, the branch of an authorised escort. Conditions: a foreigner, under 14, with an own travel document, escorted by a person
who is no parent, legal representative or guardian. Allowed: crossing on the certified power of a parent, a legal representative or a guardian. -/
def powerOfAParent : Norm Crossing Paper :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o strancima",
        gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23", article := "čl. 17 st. 3" }
    enacted := 20151125
    scope := fun s => s.foreigner = true ∧ s.under14 = true ∧ s.ownTravelDocument = true ∧ s.escort = .other
    deontic := .permission fun _ p => p.firstParent = true ∨ p.secondParent = true ∨ p.legalRepresentative = true }

/-- What čl. 45 st. 2 asks for: both parents where they exercise parental rights jointly, otherwise the one who does; or the legal representative. -/
def Consent (s : Crossing) (p : Paper) : Prop :=
  (p.firstParent = true ∧ p.secondParent = true) ∨
    (s.jointParents = false ∧ (p.firstParent = true ∨ p.secondParent = true)) ∨ p.legalRepresentative = true

/-- Border control law čl. 45 st. 2. Conditions: under 14 or without legal capacity, escorted by a person who is no parent or legal representative. -/
def consentOfBoth : Norm Crossing Paper :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o graničnoj kontroli",
        gazette := "Službeni glasnik BiH 7/25", article := "čl. 45 st. 2" }
    enacted := 20250222
    scope := fun s => (s.under14 = true ∨ s.withoutLegalCapacity = true) ∧ s.escort = .other
    deontic := .duty Consent }

def niece : Crossing :=
  { foreigner := true, under14 := true, withoutLegalCapacity := false, ownTravelDocument := true, escort := .other, jointParents := true }

/-- The same journey of a child who is a citizen of BiH. -/
def citizen : Crossing := { niece with foreigner := false }

def motherOnly : Paper := { firstParent := true, secondParent := false, legalRepresentative := false }

/-- The aliens law is strictly narrower. -/
theorem more_specific : MoreSpecific powerOfAParent consentOfBoth :=
  ⟨fun _ h => ⟨Or.inl h.2.1, h.2.2.2⟩, citizen, ⟨Or.inl rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩

/-- The border control law is later. -/
theorem later : PrevailsBy .posterior consentOfBoth powerOfAParent :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- The witness in words: a foreign child of 12 with its own passport travels with an aunt, who carries the mother's certified power of attorney; the
parents exercise parental rights jointly. The aliens law lets the child cross; the border control law requires the father's certified consent
too. The special law is the earlier one, so neither rule settles it. -/
theorem conflict : GenuineConflict powerOfAParent consentOfBoth := by
  refine ⟨niece,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩,
      motherOnly, Or.inl rfl, ?_⟩,
    unsettled_specialis_posterior ⟨rfl, rfl, more_specific⟩ later⟩
  intro h
  rcases h with h | h | h
  · exact Bool.noConfusion h.2
  · exact Bool.noConfusion h.1
  · exact Bool.noConfusion h

/-- Control: where one parent exercises parental rights alone, that parent's paper meets both laws. -/
theorem no_collision_single_parent (s : Crossing) (h : s.jointParents = false) : ¬ Collide powerOfAParent consentOfBoth s := by
  intro ⟨_, _, p, hp, hn⟩
  rcases hp with hp | hp | hp
  · exact hn (Or.inr (Or.inl ⟨h, Or.inl hp⟩))
  · exact hn (Or.inr (Or.inl ⟨h, Or.inr hp⟩))
  · exact hn (Or.inr (Or.inr hp))

/-- The reading not taken: 'roditelja' means both parents where they act jointly. -/
def powerOfBoth : Norm Crossing Paper :=
  { powerOfAParent with deontic := .permission Consent }

/-- Then nothing collides. -/
theorem no_collision_if_both (s : Crossing) : ¬ Collide powerOfBoth consentOfBoth s :=
  fun ⟨_, _, _, h, hn⟩ => hn h

end BihLaw.Findings.Bih1705
