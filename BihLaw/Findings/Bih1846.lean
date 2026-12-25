import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1846: conciliation council for a dispute from a collective agreement for the Federation, one party an employer seated in a canton (FBiH Zakon o mirnom rješavanju radnih sporova čl. 8 st. 2 vs st. 3)

Formalized in MH-1350. Zakon o mirnom rješavanju radnih sporova: Službene novine Federacije BiH 49/21, in force 1. 7. 2021 (čl. 34).

* čl. 8 st. 2: 'Mirovno vijeće formirano za teritoriju Federacije nadležno je za: kolektivne radne sporove koji proizlaze iz kolektivnih ugovora
  zaključenih za teritoriju Federacije ili područje dvaju ili više kantona, te za individualne i kolektivne radne sporove u kojima je jedna od
  strana federalni organ uprave, federalna upravna organizacija, javna ustanova, javno preduzeće, privredno društvo i drugo pravno lice čiji je
  osnivač Federacija.'
* čl. 8 st. 3: 'Mirovno vijeće formirano za područje kantona nadležno je za: kolektivne radne sporove koji proizlaze iz kolektivnih ugovora
  zaključenih za područje jednog kantona, te za individualne i kolektivne radne sporove u kojima je jedna od strana poslodavac čije je sjedište na
  području tog kantona.'
* čl. 6 st. 3, 7 st. 3: 'Mirenje iz stava (1) ovog člana provodi mirovno vijeće.' One conciliation, one council.
* čl. 2 tač. f: a collective dispute is one 'u vezi sa zaključivanjem, primjenom, izmjenom ili dopunom, odnosno otkazivanjem kolektivnog ugovora …';
  tač. b: its parties are 'učesnici u kolektivnom pregovaranju i drugi subjekti kolektivnih prava'.

**Reading.** 'Nadležno je za' gives the disputes named to the council named. Each paragraph lists two groups joined by 'te za'; either is enough.
Read so, a dispute that meets a group of each paragraph is given to two councils, and one council conducts the conciliation. The other
reading, that both councils are competent and the parties choose, takes away the collision (`no_collision_if_shared`); the act has no rule for
that choice: its čl. 3 st. 2 lets the parties choose the conciliators, not the council.

**Priority.** One act, one date. Neither paragraph is narrower (`not_narrower_2`, `not_narrower_3`), and no words order them. If the groups were
compared one by one, the founder group of st. 2 would be the special rule against the seat group of st. 3 for employers seated in a canton
(`founder_group_special`); the agreement group would not be (`agreement_group_not_special`). So the witness has no federal founder.
-/

namespace BihLaw.Findings.Bih1846

/-- The territory of the collective agreement a collective dispute arises from. -/
inductive Agreement where
  /-- The dispute arises from no collective agreement (every individual dispute, some collective ones). -/
  | none
  /-- 'zaključenih za teritoriju Federacije ili područje dvaju ili više kantona'. -/
  | federationOrSeveralCantons
  /-- 'zaključenih za područje jednog kantona'. -/
  | oneCanton (canton : Nat)
  deriving Repr, DecidableEq

/-- A labour dispute in which conciliation is conducted. -/
structure Dispute where
  agreement : Agreement
  /-- A party is a federal body, or an institution, enterprise, company or other legal person founded by the Federation. -/
  federalParty : Bool
  /-- The canton in which the employer who is a party has its seat; `none` where no single employer is a party (two associations). -/
  employerSeat : Option Nat
  deriving Repr

/-- The council that conducts the conciliation. -/
inductive Council where
  | federation
  | canton (canton : Nat)
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o mirnom rješavanju radnih sporova",
    gazette := "Službene novine Federacije BiH 49/21", article }

/-- The dispute falls to the council of canton `k` by one of the groups of čl. 8 st. 3. -/
def CantonNamed (d : Dispute) (k : Nat) : Prop := d.agreement = .oneCanton k ∨ d.employerSeat = some k

/-- Čl. 8 st. 2 (quoted above). Conditions: an agreement for the Federation or several cantons, or a federal party.
Compliant: the council for the Federation. -/
def federalCouncil : Norm Dispute Council :=
  { source := src "čl. 8 st. 2"
    enacted := 20210701
    scope := fun d => d.agreement = .federationOrSeveralCantons ∨ d.federalParty = true
    deontic := .duty fun _ c => c = .federation }

/-- Čl. 8 st. 3 (quoted above). Conditions: an agreement for one canton, or an employer seated in a canton is a party.
Compliant: the council of a canton so named. -/
def cantonalCouncil : Norm Dispute Council :=
  { source := src "čl. 8 st. 3"
    enacted := 20210701
    scope := fun d => ∃ k, CantonNamed d k
    deontic := .duty fun d c => ∃ k, CantonNamed d k ∧ c = .canton k }

/-- A union and a private company seated in canton 3 dispute the application of a branch agreement for the Federation. -/
def witness : Dispute := { agreement := .federationOrSeveralCantons, federalParty := false, employerSeat := some 3 }

/-- A dispute of two associations over an agreement for the Federation: only st. 2. -/
def associations : Dispute := { agreement := .federationOrSeveralCantons, federalParty := false, employerSeat := none }

/-- A worker's dispute with a private company seated in canton 3: only st. 3. -/
def ordinary : Dispute := { agreement := .none, federalParty := false, employerSeat := some 3 }

theorem not_narrower_2 : ¬ MoreSpecific federalCouncil cantonalCouncil :=
  not_moreSpecific_of (t := associations) (Or.inl rfl) (fun ⟨_, h⟩ => h.elim Agreement.noConfusion Option.noConfusion)

theorem not_narrower_3 : ¬ MoreSpecific cantonalCouncil federalCouncil :=
  not_moreSpecific_of (t := ordinary) ⟨3, Or.inr rfl⟩ (fun h => h.elim Agreement.noConfusion Bool.noConfusion)

/-- The witness in words: a trade union and a private company seated in Tuzla dispute the application of a branch collective agreement concluded for
the Federation. The dispute arises from such an agreement (st. 2, first group), and a party is an employer seated in Tuzlanski kanton
(st. 3, second group). Each paragraph gives the one conciliation to its own council. -/
theorem conflict : GenuineConflict federalCouncil cantonalCouncil := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl ⟨3, Or.inr rfl⟩, ?_⟩,
    unsettled_within_act_of_incomparable rfl not_narrower_2 not_narrower_3 (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)⟩
  intro c ⟨h, _, _, hk⟩
  rw [h] at hk
  exact Council.noConfusion hk

/-! ## Controls -/

/-- 'Nadležno je' read as a power that leaves the other council's in place. -/
def federalMay : Norm Dispute Council := { federalCouncil with deontic := .permission fun _ c => c = .federation }
def cantonalMay : Norm Dispute Council := { cantonalCouncil with deontic := .permission fun d c => ∃ k, CantonNamed d k ∧ c = .canton k }

/-- On the reading not taken (both competent, the parties choose) nothing collides. -/
theorem no_collision_if_shared (d : Dispute) : ¬ Collide federalMay cantonalMay d := fun h => h.2.2

/-- St. 2, the founder group alone, for employers seated in a canton. -/
def founderGroup : Norm Dispute Council := { federalCouncil with scope := fun d => d.federalParty = true ∧ ∃ k, d.employerSeat = some k }
/-- St. 2, the agreement group alone. -/
def agreementGroup : Norm Dispute Council := { federalCouncil with scope := fun d => d.agreement = .federationOrSeveralCantons }
/-- St. 3, the seat group alone. -/
def seatGroup : Norm Dispute Council := { cantonalCouncil with scope := fun d => ∃ k, d.employerSeat = some k }

/-- Compared group by group, the founder group is the special rule against the seat group. -/
theorem founder_group_special : Settled founderGroup seatGroup :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, ordinary, ⟨3, rfl⟩, fun h => Bool.noConfusion h.1⟩ (fun _ => id) (fun _ => id) (fun _ => id)

/-- The agreement group and the seat group cross, so the witness stays unsettled also when compared group by group. -/
theorem agreement_group_not_special : GenuineConflict agreementGroup seatGroup := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨3, rfl⟩, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := associations) rfl (fun ⟨_, h⟩ => Option.noConfusion h))
      (not_moreSpecific_of (t := ordinary) ⟨3, rfl⟩ (fun h => Agreement.noConfusion h))
      (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)⟩
  intro c ⟨h, _, _, hk⟩
  rw [h] at hk
  exact Council.noConfusion hk

end BihLaw.Findings.Bih1846
