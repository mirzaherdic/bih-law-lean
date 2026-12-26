import BihLaw.Defeasible

/-!
# BIH-2999, cross-check (MH-2373)

The vote on an act of the Assembly of Kanton Sarajevo that concerns a vital interest: a majority also in the club of
the Others (Ustav Kantona Sarajevo čl. 21a st. 2, 21b st. 1 and 2), or only in each constituent people's club
(Ustav Federacije BiH čl. V.7a tač. 2, V.7b st. 1 and 2).

Written from the articles in `corpus/` and the claim only.
-/

namespace BihLaw.Findings.Bih2999CrossCheck

/-- Ustav Kantona Sarajevo, the 1996 text with its amendments to 31/17 applied. -/
def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .constitution
    act := "Ustav Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 1/96, 2/96 (ispravka), 3/96 (ispravka), 16/97, 14/00, 4/01, 28/04, 6/13, 31/17"
    article := article }

/-- Ustav Federacije BiH, Amendments I–CIX; 79/22 (Amendment CXXVI) changes only the reference in čl. V.7b st. 3. -/
def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution
    act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article := article }

/-- Čl. V.4: 'Ustavi kantona moraju biti u skladu sa ovim ustavom.' The federal constitution has priority over
the constitution of a canton. -/
def overCantonConstitution (src : Source) : Prop :=
  src.jurisdiction = .canton "Sarajevo" ∧ src.rank = .constitution

inductive Group where
  | bosniaks
  | croats
  | serbs
  | others
  deriving DecidableEq

/-- 'konstitutivni narod': Bosniaks, Croats and Serbs, not the Others. -/
def Group.constituent : Group → Bool
  | .others => false
  | _ => true

/-- An act put to the vote in a cantonal assembly. -/
structure Vote where
  kantonSarajevo : Bool
  /-- 'zakon'; otherwise another 'propis ili akt'. -/
  isLaw : Bool
  /-- The general majority for adopting it is reached (canton čl. 21 st. 2). -/
  generalMajority : Bool
  /-- The chair or deputy of the group claims that it is on the list of vital interests. -/
  claims : Group → Bool
  /-- Two thirds of the group's club decided that it concerns a vital interest. -/
  declared : Group → Bool
  /-- The group has a club in the assembly. -/
  represented : Group → Bool
  /-- The majority of the group's club voted for it. -/
  clubMajority : Group → Bool

inductive Outcome where
  | adopted
  | notAdopted
  /-- 'pitanje se prosljeđuje Ustavnom sudu Federacije'. -/
  | sentToConstitutionalCourt
  deriving DecidableEq

/-- More than one of the claims of the groups `p` admits. -/
def twoClaims (p : Group → Prop) (v : Vote) : Prop :=
  ∃ g h, g ≠ h ∧ p g ∧ p h ∧ v.claims g = true ∧ v.claims h = true

/-- What follows from the vote when the clubs of the groups `p` must each give a majority: with every majority the
act is adopted, by the ordinary majority; without one, an act a club declared goes to the Constitutional Court
(čl. 21b st. 2, V.7b st. 2), and a law two chairs claimed is not adopted. -/
def follows (p : Group → Prop) (clubRoute : Vote → Prop) (v : Vote) (o : Outcome) : Prop :=
  ((∀ g, p g → v.represented g = true → v.clubMajority g = true) → o = .adopted) ∧
  ((∃ g, p g ∧ v.represented g = true ∧ v.clubMajority g = false) →
    (clubRoute v → o = .sentToConstitutionalCourt) ∧ (¬ clubRoute v → o = .notAdopted))

/-- The canton's declaration by the clubs, 'dvotrećinska većina jednog od klubova konstitutivnih naroda i kluba
Ostalih' (čl. 21b st. 1), in the narrower reading of 'i': one constituent people's club and the club of the Others. The
wider reading (either) holds wherever this one does. -/
def cantonClubRoute (v : Vote) : Prop :=
  (∃ g : Group, g.constituent = true ∧ v.declared g = true) ∧ v.declared .others = true

/-- 'dvotrećinska većina jednog od klubova konstitutivnih naroda' (čl. V.7b st. 1). -/
def federalClubRoute (v : Vote) : Prop :=
  ∃ g : Group, g.constituent = true ∧ v.declared g = true

/-- Čl. 21a st. 2: 'Ako više od jednog predsjedavajućeg ili zamjenika predsjedavajućeg Skupštine tvrde da neki zakon
spada u listu … za usvajanje takvog zakona potrebna je većina glasova unutar svakog od klubova konstitutivnih naroda i
kluba Ostalih zastupljenih u Skupštini'; čl. 21b st. 1: after the clubs' declaration of a 'zakon, propis ili akt' the
same majorities; st. 2: 'Ako se većina iz prethodnog stava ne može postići, pitanje se proslijeđuje Ustavnom sudu'. -/
def cantonRule : Norm Vote Outcome :=
  { source := cantonSource "čl. 21a st. 2; čl. 21b st. 1 i 2"
    scope := fun v => v.kantonSarajevo = true ∧ v.generalMajority = true ∧
      (cantonClubRoute v ∨ (v.isLaw = true ∧ twoClaims (fun _ => True) v))
    deontic := .duty (follows (fun _ => True) cantonClubRoute) }

/-- Čl. V.7a tač. 2: 'za usvajanje takvog zakona potrebna je: – većina glasova unutar svakog od klubova konstitutivnih
naroda zastupljenih u datoj skupštini kantona'; čl. V.7b st. 1: 'potrebna je većina glasova unutar svakog kluba
konstitutivnih naroda zastupljenih u zakonodavnom organu kantona'; st. 2: only 'Ako se većina iz stava 1. ovog člana
ne može postići' does the matter go to the Constitutional Court. So with these majorities the act is adopted. The
clubs are those of čl. V.7 st. 2 (V.7a tač. 1): of the constituent peoples only. -/
def federalRule : Norm Vote Outcome :=
  { source := federalSource "čl. V.7a tač. 1 i 2; čl. V.7b st. 1 i 2"
    scope := fun v => v.generalMajority = true ∧
      (federalClubRoute v ∨ (v.isLaw = true ∧ twoClaims (fun g => g.constituent = true) v))
    outranks := overCantonConstitution
    deontic := .duty (follows (fun g => g.constituent = true) federalClubRoute) }

/-- The Bosniak club and the club of the Others each declared the act, by two thirds, a matter of vital interest; the
three constituent peoples' clubs then voted for it, the club of the Others did not. -/
def witness : Vote :=
  { kantonSarajevo := true, isLaw := true, generalMajority := true
    claims := fun g => decide (g = .bosniaks)
    declared := fun g => decide (g = .bosniaks ∨ g = .others)
    represented := fun _ => true
    clubMajority := fun g => g.constituent }

theorem unsettled : ¬ Settled cantonRule federalRule ∧ ¬ Settled federalRule cantonRule :=
  unsettled_of_order_ne (by simp [cantonRule, federalRule, cantonSource, federalSource]) id id

/-- Wherever both govern, the clubs of the constituent peoples are for the act and the club of the Others is not, the
two constitutions cannot both be followed. -/
theorem collide_of {v : Vote} (ha : cantonRule.scope v) (hb : federalRule.scope v)
    (hpeoples : ∀ g : Group, g.constituent = true → v.represented g = true → v.clubMajority g = true)
    (hr : v.represented .others = true) (hm : v.clubMajority .others = false) :
    Collide cantonRule federalRule v := by
  refine ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hb, ?_⟩
  intro o ⟨h1, h2⟩
  have hadopted : o = .adopted := h2.1 hpeoples
  have hnot := h1.2 ⟨.others, trivial, hr, hm⟩
  by_cases hc : cantonClubRoute v
  · have := hnot.1 hc; rw [hadopted] at this; cases this
  · have := hnot.2 hc; rw [hadopted] at this; cases this

/-- Witness: as described at `witness`. The canton's constitution sends the act to the Constitutional Court, because the
majority in the club of the Others is missing; under the federal one it is adopted. The declaration meets both readings
of 'i kluba Ostalih'. -/
theorem conflict : GenuineConflict cantonRule federalRule := by
  refine ⟨witness, collide_of ?_ ?_ ?_ rfl rfl, unsettled⟩
  · exact ⟨rfl, rfl, Or.inl ⟨⟨.bosniaks, rfl, by decide⟩, by decide⟩⟩
  · exact ⟨rfl, Or.inl ⟨.bosniaks, rfl, by decide⟩⟩
  · intro g hg _; exact hg

/-- The same on the other route: a law the Bosniak and the Croat member of the chair claim (čl. 21a st. 2, V.7a tač. 2). -/
theorem conflict_two_claims : GenuineConflict cantonRule federalRule := by
  refine ⟨{ witness with
      claims := fun g => decide (g = .bosniaks ∨ g = .croats), declared := fun _ => false },
    collide_of ?_ ?_ ?_ rfl rfl, unsettled⟩
  · exact ⟨rfl, rfl, Or.inr ⟨rfl, .bosniaks, .croats, by decide, trivial, trivial, by decide, by decide⟩⟩
  · exact ⟨rfl, Or.inr ⟨rfl, .bosniaks, .croats, by decide, rfl, rfl, by decide, by decide⟩⟩
  · intro g hg _; exact hg

/-- Control, the reading not taken: if the federal majorities are only a minimum to which a canton may add, an outcome
that meets both exists in the witness. -/
theorem no_collision_if_minimum :
    ∃ o, follows (fun _ => True) cantonClubRoute witness o ∧
      ((∃ g : Group, g.constituent = true ∧ witness.represented g = true ∧ witness.clubMajority g = false) →
        o ≠ .adopted) := by
  refine ⟨.sentToConstitutionalCourt, ⟨?_, ?_⟩, ?_⟩
  · intro h; have := h .others trivial rfl; cases this
  · intro _
    exact ⟨fun _ => rfl, fun h => absurd ⟨⟨.bosniaks, rfl, by decide⟩, by decide⟩ h⟩
  · intro _ h; cases h

end BihLaw.Findings.Bih2999CrossCheck
