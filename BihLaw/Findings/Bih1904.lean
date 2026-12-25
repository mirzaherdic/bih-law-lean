import BihLaw.Defeasible

/-!
# BIH-1904: number of a citizen living abroad who has none: assigned by the authority of the last residence (state number law čl. 47 st. 1) vs of the place of entry in the register of births (rulebook 39/02 čl. 2 st. 5)

Formalized in MH-1393. State Zakon o jedinstvenom matičnom broju ("law", Službeni glasnik BiH 32/01 to 84/15); rulebook 39/02 with 2/09, read in the
Agency's copies, not on gazette pages.

* Law čl. 47 st. 1: 'U roku od šest mjeseci od dana stupanja na snagu ovog zakona, državljanin BiH koji živi u inostranstvu a kojem nije dodijeljen JMB prema
  ranijim propisima, zahtjev za dodjelu JMB podnosi najbližem DKP-u … Ministarstvo civilnih poslova BiH – MCP dokumentaciju dalje prosljeđuje nadležnom organu
  u mjestu posljednjeg prebivališta lica, a ako takvog mjesta nema, nadležnom organu u mjestu u BiH sa kojim lice može uspostaviti efektivnu vezu.' St. 2: that
  authority 'je dužan da izda JMB'.
* Rulebook čl. 2 st. 5 (repeated in čl. 5 st. 5): 'Državljaninu BiH koji nema prebivalište na području BiH, a nije mu određen JMB po dosadašnjim propisima, JMB
  će odrediti nadležni organ po mjestu upisa u matičnu knjigu rođenih u BiH.'
* The authorities are the cantonal ministries of the interior, the ministry of Republika Srpska and the Brčko authority (law čl. 3 st. 1). A citizen gets one
  number (čl. 16 st. 1), so one of them assigns it.

**The two describe the same persons**: without a number under the earlier rules, living abroad.

**Two readings of the law, and why the conflict does not depend on them.**

* The six months ended on 28. 9. 2002, before the rulebook (24. 12. 2002). Read as a duty to apply in time (a fine in čl. 53 tač. a), the limit leaves the rule on the
  authority in force for those who come late. That is the reading taken in `conflict`. (The cross-check has a case that
  does not need it: an application filed in time and still pending when the rulebook came into force, `Bih1904CrossCheck.conflict_in_time`.) If čl. 47 is spent instead, the general rules return: for a citizen
  born abroad čl. 10 st. 1, 'Državljaninu BiH rođenom u inostranstvu JMB dodjeljuje nadležni organ u mjestu posljednjeg prebivališta u BiH roditelja' (no age
  limit). The witness was born abroad, and the rulebook collides with that rule too (`conflict_if_transitional_rule_spent`).
* Čl. 8: 'JMB za građane rođene u Bosni i Hercegovini dodjeljuje nadležni organ po mjestu rođenja u kojem je upisan u matičnu knjigu rođenih u BiH.' For a person
  born and registered in BiH it says what the rulebook says (`no_collision_with_art8`). The witness is not such a person. For those who are, čl. 47 is read as the
  special rule: čl. 46 to 50 name an authority for every group the law found without a number, wherever born, and none is that of the register.
  `conflict_born_in_bih` rests on this.

**Exceptions.** Law čl. 48: for a refugee from BiH the Ministry assigns the number; čl. 49, 50 and 11 have their own authority for displaced persons, returnees and
naturalised citizens, and the rulebook's čl. 2 st. 1 and čl. 21 for the first and last of these (added in the cross-check, MH-1734). Rulebook čl. 2 st. 3: 'Za djecu državljana BiH rođenim u inozemstvu' the
authority of the parents' last residence. 'Djeca' is read as minors: st. 4 has the application made for the 'dijete'. If it meant sons and daughters of any
age, st. 3 would take the witness out of st. 5, and only the persons born in BiH would be left.

**Priority.** A bylaw against its law: *lex superior* names the law and does not settle. Neither text yields.
-/

namespace BihLaw.Findings.Bih1904

open BihLaw

/-- A 'nadležni organ' (law čl. 3 st. 1). -/
inductive Authority where
  | canton (number : Nat)
  | republikaSrpska
  | brcko
  deriving DecidableEq, Repr

/-- Groups with an authority of their own (added in the cross-check, MH-1734). -/
inductive Group where
  | none
  /-- a refugee from BiH (law čl. 2 st. 2 tač. c, čl. 48) -/
  | refugee
  /-- a displaced person (čl. 49; rulebook čl. 2 st. 1) -/
  | displaced
  /-- a returnee, also one still returning (čl. 2 st. 2 tač. f, čl. 50) -/
  | returnee
  /-- born outside BiH, citizen by naturalisation, adoption or treaty (čl. 11; rulebook čl. 21) -/
  | naturalised
  deriving DecidableEq, Repr

/-- A citizen of BiH without a number. Places are given by the authority competent for them. -/
structure Citizen where
  livesAbroad : Bool
  /-- has a registered residence in BiH -/
  residentInBih : Bool
  /-- had been assigned a number under the rules before the law -/
  numberedBefore : Bool
  /-- born before the law entered into force (28. 3. 2002) -/
  bornBeforeLaw : Bool
  group : Group
  minor : Bool
  bornAbroad : Bool
  /-- where the birth is entered in a register in BiH -/
  registered : Option Authority
  /-- the person's own last residence in BiH -/
  lastResidence : Option Authority
  /-- the parents' last residences in BiH -/
  parentsLast : List Authority
  /-- places with which an effective link can be established -/
  links : List Authority
  deriving Repr

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o jedinstvenom matičnom broju",
    gazette := "Službeni glasnik BiH 32/01, 63/08, 103/11, 87/13, 84/15", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o obrascima, načinu određivanja, izdavanja, poništavanja i zamjene jedinstvenog matičnog broja, evidencijama i načinu upisivanja jedinstvenog matičnog broja u matične knjige",
    gazette := "Službeni glasnik BiH 39/02, 2/09", article }

/-- The law's own rules for refugees, displaced persons, returnees and naturalised citizens. -/
def ownRules : List (Exception Citizen) :=
  [{ source := law "čl. 48 st. 1", holds := fun p => p.group = .refugee },
   { source := law "čl. 49 st. 1", holds := fun p => p.group = .displaced },
   { source := law "čl. 50 st. 1", holds := fun p => p.group = .returnee },
   { source := law "čl. 11", holds := fun p => p.group = .naturalised }]

theorem no_own_rule {p : Citizen} (h : p.group = .none) : ∀ e ∈ ownRules, ¬ e.holds p := by
  intro e he
  simp only [ownRules, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl <;> simp [h]

/-- Law čl. 47 st. 1 and 2 (quoted above). Conditions: a citizen living abroad, born before the law, no number under the earlier rules. Exceptions: `ownRules`. Compliant: the
authority of the last residence assigns the number; without one, that of a place with an effective link. -/
def lastResidenceAssigns : Norm Citizen Authority :=
  { source := law "čl. 47 st. 1"
    enacted := 20020328
    scope := fun p => p.livesAbroad = true ∧ p.bornBeforeLaw = true ∧ p.numberedBefore = false
    exceptions := ownRules
    deontic := .duty fun p a => match p.lastResidence with
      | some r => a = r
      | none => a ∈ p.links }

/-- Law čl. 10 st. 1. Condition: a citizen born abroad. Exceptions: `ownRules`. Compliant: the authority of a last residence of the parents (one or the other if they differ); if neither ever
had one, that of a place with which a parent has an effective link. -/
def parentsResidenceAssigns : Norm Citizen Authority :=
  { source := law "čl. 10 st. 1"
    enacted := 20020328
    scope := fun p => p.bornAbroad = true
    exceptions := ownRules
    deontic := .duty fun p a => a ∈ p.parentsLast ∨ (p.parentsLast = [] ∧ a ∈ p.links) }

/-- Rulebook čl. 2 st. 5 (quoted above). Conditions: a citizen without a residence in BiH, no number under the earlier rules, the birth entered in a register in BiH.
Born before the law, as in čl. 47. Exceptions: čl. 2 st. 3 (children born abroad), čl. 2 st. 1 (displaced persons), čl. 21 (naturalised citizens). -/
def registerPlaceAssigns : Norm Citizen Authority :=
  { source := rulebook "čl. 2 st. 5"
    enacted := 20021224
    scope := fun p => p.residentInBih = false ∧ p.bornBeforeLaw = true ∧ p.numberedBefore = false ∧ p.registered.isSome = true
    exceptions := [{ source := rulebook "čl. 2 st. 3", holds := fun p => p.minor = true ∧ p.bornAbroad = true },
      { source := rulebook "čl. 2 st. 1", holds := fun p => p.group = .displaced },
      { source := rulebook "čl. 21 st. 1", holds := fun p => p.group = .naturalised }]
    deontic := .duty fun p a => p.registered = some a }

/-- Born in Germany, entered in the register in Tuzla (canton 3), where the parents then lived; the family moved to Sarajevo (canton 9) and later emigrated. -/
def witness : Citizen :=
  { livesAbroad := true, residentInBih := false, numberedBefore := false, bornBeforeLaw := true, group := .none, minor := false, bornAbroad := true
    registered := some (.canton 3), lastResidence := some (.canton 9), parentsLast := [.canton 9], links := [.canton 9] }

theorem rulebook_applies : registerPlaceAssigns.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [registerPlaceAssigns, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl <;> simp [witness]

theorem collide : Collide lastResidenceAssigns registerPlaceAssigns witness := by
  refine ⟨⟨⟨rfl, rfl, rfl⟩, no_own_rule rfl⟩, rulebook_applies, ?_⟩
  · intro a ⟨h1, h2⟩
    have h1' : a = .canton 9 := h1
    have h2' : some (Authority.canton 3) = some a := h2
    subst h1'
    exact absurd h2' (by decide)

theorem ranks_differ (x y : String) : (law x).rank ≠ (rulebook y).rank := by simp [law, rulebook]

/-- The witness in words: a man was born in Germany to citizens then living in Tuzla, where his birth was entered. The family moved to Sarajevo and emigrated before
he had a number. As an adult without a residence in BiH he applies for one at the consulate. The law sends the papers to the authority of his last residence, in
Sarajevo, which must assign the number; the rulebook has the authority in Tuzla assign it. -/
theorem conflict : GenuineConflict lastResidenceAssigns registerPlaceAssigns :=
  ⟨witness, collide, unsettled_of_rank_ne (ranks_differ _ _) (fun h => h) (fun h => h)⟩

/-! ## Controls and other readings -/

/-- If čl. 47 no longer governs late applications, čl. 10 st. 1 does, and the same witness shows the same clash. -/
theorem conflict_if_transitional_rule_spent : GenuineConflict parentsResidenceAssigns registerPlaceAssigns := by
  refine ⟨witness, ⟨⟨rfl, no_own_rule rfl⟩, rulebook_applies, ?_⟩,
    unsettled_of_rank_ne (ranks_differ _ _) (fun h => h) (fun h => h)⟩
  intro a ⟨h1, h2⟩
  have h2' : some (Authority.canton 3) = some a := h2
  injection h2' with h2'
  subst h2'
  simp [witness] at h1

/-- The case the candidate described: born and entered in Tuzla, last residence in Sarajevo. It rests on čl. 47 going before čl. 8. -/
theorem conflict_born_in_bih :
    ∃ p : Citizen, p.bornAbroad = false ∧ GenuineConflictAt lastResidenceAssigns registerPlaceAssigns p := by
  refine ⟨{ witness with bornAbroad := false }, rfl, ⟨⟨⟨rfl, rfl, rfl⟩, no_own_rule rfl⟩, ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩, collide.2.2⟩,
    unsettled_of_rank_ne (ranks_differ _ _) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [registerPlaceAssigns, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl <;> simp [witness]

/-- Law čl. 8: born in BiH and entered there. -/
def birthplaceAssigns : Norm Citizen Authority :=
  { source := law "čl. 8"
    enacted := 20020328
    scope := fun p => p.bornAbroad = false ∧ p.registered.isSome = true
    deontic := .duty fun p a => p.registered = some a }

theorem no_collision_with_art8 (p : Citizen) : ¬ Collide birthplaceAssigns registerPlaceAssigns p := by
  intro ⟨h1, _, h⟩
  obtain ⟨a, ha⟩ := Option.isSome_iff_exists.1 h1.1.2
  exact h a ⟨ha, ha⟩

/-- One authority for both places, as anywhere within Republika Srpska: nothing collides. -/
theorem no_collision_same_authority (p : Citizen) (h : p.registered = p.lastResidence) :
    ¬ Collide lastResidenceAssigns registerPlaceAssigns p := by
  intro ⟨_, h2, hc⟩
  obtain ⟨a, ha⟩ := Option.isSome_iff_exists.1 h2.1.2.2.2
  refine hc a ⟨?_, ha⟩
  show (match p.lastResidence with | some r => a = r | none => a ∈ p.links)
  rw [← h, ha]

end BihLaw.Findings.Bih1904
