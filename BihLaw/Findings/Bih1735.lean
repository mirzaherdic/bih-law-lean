import BihLaw.Defeasible

/-!
# BIH-1735 (rejected): who assigns the number of a foreigner who had none before the law: the authority of the residence (čl. 46 st. 1) vs the Ministry of Civil Affairs (čl. 31)

State Zakon o jedinstvenom matičnom broju (Službeni glasnik BiH 32/01, 63/08, 103/11, 87/13, 84/15), both provisions of 32/01:

* čl. 46 st. 1: "Državljaninu BiH ili strancu kojem prije stupanja na snagu ovog zakona nije dodijeljen JMB u skladu sa ranijim propisima JMB
  dodijeljuje nadležni organ u mjestu prebivališta." St. 2: "Lica iz prethodnog stava ovog člana, dužna su da se obrate nadležnom organu u roku od
  šest mjeseci od dana stupanja na snagu ovog zakona …".
* čl. 31: "JMB za strane državljane određuje i dodjeljuje Ministarstvo civilnih poslova BiH – MCP."
* 'Nadležni organ' is a cantonal ministry, the ministry of Republika Srpska or the Brčko authority (čl. 3 st. 1), not the state ministry. A foreigner
  is only a person with a status of čl. 30 (čl. 2 st. 2 tač. b).

Formalized in MH-1270.

**Why the finding is rejected.** Čl. 46 stands among the transitional provisions (čl. 37 to 51). Its persons are those the law found without a number:
st. 2 obliges the persons 'iz prethodnog stava' to apply within six months of the entry into force, which only a person already here could do. For a
foreigner it is therefore a strictly narrower rule than čl. 31, which governs every foreigner, also one who gets a status years later. *Lex specialis*
within one act settles the pair (`settled`, `not_genuine`).

'Državljaninu BiH ili strancu' names two kinds of person, compared one by one (docs/method/conflicts.md, MH-1247): only the rule for foreigners meets
čl. 31. The other divisions and readings:
* Compared whole, the conditions cross and nothing would settle the pair (`conflict_if_compared_whole`). Not taken: citizens are not concerned by čl. 31.
* Without the time limit of st. 2, čl. 46 would cover every foreigner still without a number, whenever they came, the same persons as čl. 31, and the
  pair would be genuine (`conflict_if_unlimited`). Not taken: it would leave čl. 31 and 32 no case.
* The rulebook on foreigners' numbers (39/02, 2/09) čl. 5 st. 3 has the authority of the residence only ask the Ministry for the number. If that is
  how čl. 46 is meant, both name the Ministry and nothing collides (`no_collision_if_ministry_decides`).
-/

namespace BihLaw.Findings.Bih1735

open BihLaw

/-- A person without a number. -/
structure Person where
  /-- a foreigner with a status of čl. 30; otherwise a citizen -/
  foreigner : Bool
  /-- was here without a number when the law entered into force -/
  foundByLaw : Bool
  deriving DecidableEq, Repr

/-- Who assigns the number. -/
inductive Assigner where
  | residenceAuthority
  | ministry
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o jedinstvenom matičnom broju",
    gazette := "Službeni glasnik BiH 32/01, 63/08, 103/11, 87/13, 84/15", article }

/-- Čl. 46 st. 1 with st. 2 (quoted above), its rule for foreigners. Conditions: a foreigner whom the law found without a number. Compliant: the
authority of the residence assigns it. -/
def transitional : Norm Person Assigner :=
  { source := src "čl. 46 st. 1"
    scope := fun p => p.foreigner = true ∧ p.foundByLaw = true
    deontic := .duty fun _ a => a = .residenceAuthority }

/-- Čl. 31 (quoted above). Condition: a foreigner. Compliant: the Ministry assigns it. -/
def ministryAssigns : Norm Person Assigner :=
  { source := src "čl. 31"
    scope := fun p => p.foreigner = true
    deontic := .duty fun _ a => a = .ministry }

/-- A foreigner with permanent residence in Zenica since before the law, without a number. -/
def early : Person := { foreigner := true, foundByLaw := true }

theorem different (a : Assigner) : ¬ (a = .residenceAuthority ∧ a = .ministry) :=
  fun ⟨h1, h2⟩ => Assigner.noConfusion (h1.symm.trans h2)

/-- The two rules do ask for different things there. -/
theorem collide : Collide transitional ministryAssigns early :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, different⟩

/-- **The rejection**: the transitional rule is strictly narrower and prevails for the persons the law found without a number. -/
theorem settled : Settled transitional ministryAssigns :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, { early with foundByLaw := false }, rfl, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict transitional ministryAssigns :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-! ## Readings not taken -/

/-- Čl. 46 st. 1 compared whole, citizens and foreigners together. -/
def transitionalWhole : Norm Person Assigner :=
  { transitional with scope := fun p => p.foundByLaw = true }

theorem conflict_if_compared_whole : GenuineConflict transitionalWhole ministryAssigns :=
  ⟨early,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, different⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { foreigner := false, foundByLaw := true }) rfl fun h => Bool.noConfusion h)
      (not_moreSpecific_of (t := { foreigner := true, foundByLaw := false }) rfl fun h => Bool.noConfusion h)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 46 st. 1 without the time limit of st. 2: every foreigner still without a number. -/
def unlimited : Norm Person Assigner :=
  { transitional with scope := fun p => p.foreigner = true }

theorem conflict_if_unlimited : GenuineConflict unlimited ministryAssigns :=
  ⟨early,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, different⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 46 st. 1 as the rulebook applies it: the authority of the residence takes the request, the Ministry assigns. -/
def throughMinistry : Norm Person Assigner :=
  { transitional with deontic := .duty fun _ a => a = .ministry }

theorem no_collision_if_ministry_decides (p : Person) : ¬ Collide throughMinistry ministryAssigns p :=
  fun ⟨_, _, h⟩ => h .ministry ⟨rfl, rfl⟩

end BihLaw.Findings.Bih1735
