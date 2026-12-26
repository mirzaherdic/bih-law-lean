import BihLaw.Defeasible

/-!
# BIH-3115: Naturalisation at 16 after emancipation: open (Zakon o državljanstvu RS čl. 11 st. 1 tač. a) vs only from 18 (Zakon o državljanstvu BiH čl. 9 st. 1 tač. a)

Formalized in MH-2163. "SL": Zakon o državljanstvu Bosne i Hercegovine (official consolidated text, Službeni glasnik BiH 22/16). "RL": Zakon o
državljanstvu Republike Srpske (Službeni glasnik Republike Srpske 59/14). "CL": Zakon o državljanstvu Federacije Bosne i Hercegovine (34/16).

* RL čl. 11 st. 1: 'Strani državljanin koji je podnio zahtjev za sticanje državljanstva Republike Srpske može steći državljanstvo prirođenjem ako
  ispunjava sljedeće uslove: a) da je napunio 18 godina života ili da je navršenjem 16 godina života stekao poslovnu sposobnost emancipacijom, b) da ima
  odobren stalni boravak na teritoriji Republike Srpske najmanje tri godine prije podnošenja zahtjeva, …'.
* SL čl. 9 st. 1: 'Stranac koji je podnio zahtjev za sticanje državljanstva BiH može steći državljanstvo naturalizacijom ako ispunjava slijedeće uslove:
  a) da je napunio 18 godina starosti; …'.
* RS Porodični zakon čl. 35 st. 2: 'Iz opravdanih razloga sud može … dozvoliti zaključenje braka maloljetniku starijem od 16 godina'; čl. 94 st. 3:
  'zaključenjem braka prije punoljetstva uz dozvolu suda, stiče se potpuna poslovna sposobnost'. So the second limb of RL tač. a has cases.

**Grounds of SL without the age.** Čl. 10 (spouse), čl. 11 (child of a parent who acquired citizenship), čl. 12 st. 2 (child of a refugee), čl. 14 (citizenship once
given up) and čl. 15 (special benefit) do not ask for čl. 9 st. 1 tač. a. A person under 18 with such a ground can be granted citizenship under both laws; the
field `groundWithoutAge` keeps them out of the collision. The witness has none: the marriage is recent and to a foreigner.

**'Može steći'** gives no right. RL allows the ministry to grant, SL excludes the grant. A refusal breaks neither law (`refusal_honours_both`).

**The reading not taken**: the age stands for legal capacity, which emancipation gives. Then nothing collides (`no_collision_if_age_means_capacity`). SL
names the age and nothing else, and where it frees someone from it, it says so (čl. 12 st. 2, 14, 15).

**Why a grant by Republika Srpska falls under both laws.** Whoever has the citizenship of Republika Srpska is a citizen of BiH (SL čl. 2 st. 1, RL čl. 2 st. 1), and the
authorities of the entities take the decisions under SL čl. 9 to 14 (SL čl. 31 st. 2). So one decision grants both.

**Priority.** Different legal orders. SL čl. 1 st. 2 asks entity laws to agree with it, and SL čl. 32 st. 2 and RL čl. 33 st. 2 send a decision that does not
agree with SL back to the entity. The first says what RL must be, the others are a remedy; neither says that a rule of RL gives way in a given case, so no
`yields` is set.
-/

namespace BihLaw.Findings.Bih3115

/-- A foreigner who applies in Republika Srpska for citizenship by ordinary naturalisation. -/
structure Applicant where
  /-- Completed years of age. -/
  age : Nat
  /-- Has acquired full legal capacity by emancipation, having completed 16 years. -/
  emancipated : Bool
  /-- Full years of approved permanent residence in Republika Srpska before the application. -/
  yearsInRs : Nat
  /-- One of the grounds of SL čl. 10, 11, 12 st. 2, 14 or 15 is met, for which SL does not ask for the age of 18. -/
  groundWithoutAge : Bool
  /-- The competent authority has found every other condition of RL čl. 11 st. 1 and SL čl. 9 st. 1 met, and no ground of RL čl. 11 st. 2 or SL čl. 9 st. 2
  against the applicant. A finding made in the case, not a reading of those terms. -/
  sharedConditionsFound : Bool
  deriving Repr

/-- The answer to the application. -/
inductive Outcome where
  | granted
  | refused
  deriving DecidableEq, Repr

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)",
    article := article }

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article := article }

/-- RL čl. 11 st. 1 (quoted above). Conditions: tač. a, either limb; tač. b; the others as found. Allowed: the citizenship is granted. -/
def rsNorm : Norm Applicant Outcome :=
  { source := rsSource "čl. 11 st. 1 tač. a"
    scope := fun s => (18 ≤ s.age ∨ (16 ≤ s.age ∧ s.emancipated = true)) ∧ 3 ≤ s.yearsInRs ∧ s.sharedConditionsFound = true
    deontic := .permission fun _ c => c = .granted }

/-- SL čl. 9 st. 1 with čl. 10 to 15, `oldEnough` being the reading of tač. a. It governs every application. Compliant: granted only to one who is old enough or has a
ground that does not ask for it. -/
def stateRule (oldEnough : Applicant → Prop) : Norm Applicant Outcome :=
  { source := stateSource "čl. 9 st. 1 tač. a"
    scope := fun _ => True
    deontic := .duty fun s c => c = .granted → oldEnough s ∨ s.groundWithoutAge = true }

/-- As written: 'da je napunio 18 godina starosti'. -/
def stateNorm : Norm Applicant Outcome := stateRule fun s => 18 ≤ s.age

def witness : Applicant :=
  { age := 17, emancipated := true, yearsInRs := 4, groundWithoutAge := false, sharedConditionsFound := true }

theorem unsettled : ¬ Settled rsNorm stateNorm ∧ ¬ Settled stateNorm rsNorm :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id

/-- Every emancipated applicant of 16 or 17 who meets the other conditions and has no ground free of the age. -/
theorem collide_of (s : Applicant) (h16 : 16 ≤ s.age) (h18 : s.age < 18) (he : s.emancipated = true) (hy : 3 ≤ s.yearsInRs)
    (hg : s.groundWithoutAge = false) (hc : s.sharedConditionsFound = true) : Collide rsNorm stateNorm s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr ⟨h16, he⟩, hy, hc⟩, Norm.applies_of_no_exceptions rfl trivial, .granted, rfl, fun h => ?_⟩
  rcases h rfl with h | h
  · exact absurd h (Nat.not_le_of_lt h18)
  · exact Bool.false_ne_true (hg.symm.trans h)

/-- The witness in words: a Serbian citizen of 17 has had permanent residence in Bijeljina for four years. With the court's leave the applicant has just married
another Serbian citizen and so has full legal capacity; everything else is found met. RL lets the ministry grant citizenship. SL asks for 18 years, and
none of its grounds without that age is there. -/
theorem conflict : GenuineConflict rsNorm stateNorm :=
  ⟨witness, collide_of witness (by decide) (by decide) rfl (by decide) rfl rfl, unsettled⟩

/-! ## Controls -/

/-- A refusal breaks neither law. -/
theorem refusal_honours_both (s : Applicant) : ∀ f, stateNorm.deontic = .duty f → f s .refused := by
  intro f h
  cases h
  exact fun h => Outcome.noConfusion h

/-- From 18 on the two laws agree. -/
theorem no_collision_from_eighteen (s : Applicant) (h : 18 ≤ s.age) : ¬ Collide rsNorm stateNorm s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => Or.inl h

/-- The reading not taken: the age of SL stands for full legal capacity, by age or by emancipation. -/
theorem no_collision_if_age_means_capacity (s : Applicant) :
    ¬ Collide rsNorm (stateRule fun s => 18 ≤ s.age ∨ s.emancipated = true) s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => Or.inl (ha.1.1.imp id And.right)

end BihLaw.Findings.Bih3115
