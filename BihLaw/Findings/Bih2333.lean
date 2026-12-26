import BihLaw.Defeasible

/-!
# BIH-2333: a child born in Republika Srpska with one parent a citizen of the Federation and the other a foreigner: citizenship of the Federation only on that parent's request (FBiH Zakon o državljanstvu čl. 5 st. 2) vs by descent without one (Zakon o državljanstvu BiH čl. 28 st. 1)

Formalized in MH-1759. "SL": Zakon o državljanstvu Bosne i Hercegovine (official consolidated text, Službeni glasnik BiH 22/16). "CL": Zakon o
državljanstvu Federacije Bosne i Hercegovine (Službene novine Federacije BiH 34/16).

* SL čl. 6 tač. b: a child 'čiji je jedan roditelj bio državljanin Bosne i Hercegovine u vrijeme rođenja djeteta i dijete je rođeno na teritoriji
  Bosne i Hercegovine' acquires the citizenship of BiH by descent.
* SL čl. 28 st. 1: 'Dijete koje državljanstvo BiH stiče porijeklom … stiče državljanstvo entiteta roditelja … koji posjeduje državljanstvo BiH.'
  Čl. 25: persons who are citizens under čl. 6 'već imaju državljanstvo jednog od entiteta'.
* CL čl. 5 st. 2: 'Ako je dijete rođeno u Republici Srpskoj, a u vrijeme rođenja djeteta jedan od roditelja je bio državljanin Federacije dok drugi
  roditelj nije bio državljanin Bosne i Hercegovine, dijete stiče državljanstvo Federacije na zahtjev roditelja koji ima državljanstvo Federacije.'

**Is the request a condition?** Čl. 5 st. 1 gives the citizenship in its cases 'ako' the facts are there, and st. 1 tač. b does so for the same
parents where the birth was in the Federation; only st. 2 adds 'na zahtjev roditelja'. The other
reading: every entry under čl. 5 to 7 is made on an application (čl. 30 st. 1, čl. 46 st. 1 tač. a), the rulebook 85/16 čl. 9 st. 3 speaks of a 'zahtjev za sticanje' also for
children of two citizens born in Republika Srpska (čl. 5 st. 1 tač. a, which asks for none), and the citizenship counts from birth (čl. 29 st. 1); so the
request might be only the way to the register. Then nothing collides: `no_collision_if_request_is_procedure`. It leaves st. 2 with nothing of its own to
say, since a birth in Republika Srpska would then be treated as a birth in the Federation.

**Priority.** Different legal orders, and no clause by which a rule of CL gives way (see BIH-2330).
-/

namespace BihLaw.Findings.Bih2333

inductive Place where
  | federation
  | republikaSrpska
  | brcko
  | abroad
  deriving DecidableEq, Repr

inductive Citizenship where
  | federation
  | republikaSrpska
  /-- Not a citizen of BiH. -/
  | foreign
  deriving DecidableEq, Repr

/-- A child born after the Constitution of BiH entered into force, with the citizenship of each parent on the day of birth. -/
structure Child where
  bornIn : Place
  parent : Citizenship
  otherParent : Citizenship
  /-- The parent who is a citizen of the Federation has asked for its citizenship for the child. -/
  requested : Bool
  deriving Repr

/-- `true`: the child has the citizenship of the Federation and is treated and entered so. -/
abbrev HasFederation := Bool

/-- SL čl. 28 st. 1 with čl. 6 tač. b (quoted above). Conditions: born in BiH; one parent a citizen of BiH and of the Federation, the other a foreigner, so
that the first is the only one 'koji posjeduje državljanstvo BiH'. Compliant: the child has the citizenship of the Federation. -/
def stateNorm : Norm Child HasFederation :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)",
        article := "čl. 28 st. 1, čl. 6 tač. b" }
    scope := fun s => s.bornIn ≠ .abroad ∧ s.parent = .federation ∧ s.otherParent = .foreign
    deontic := .duty fun _ c => c = true }

/-- CL čl. 5 st. 2 (quoted above), with `condition` what the citizenship depends on. Conditions: born in Republika Srpska; one parent a citizen of the
Federation, the other not a citizen of BiH. Compliant: the child has the citizenship exactly when the condition is met. -/
def fbihRule (condition : Child → Prop) : Norm Child HasFederation :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 34/16", article := "čl. 5 st. 2" }
    scope := fun s => s.bornIn = .republikaSrpska ∧ s.parent = .federation ∧ s.otherParent = .foreign
    deontic := .duty fun s c => c = true ↔ condition s }

/-- The reading taken: the request is a condition. -/
def fbihNorm : Norm Child HasFederation := fbihRule fun s => s.requested = true

def witness : Child := { bornIn := .republikaSrpska, parent := .federation, otherParent := .foreign, requested := false }

/-- The witness in words: a child is born in Doboj; the mother is a citizen of the Federation, the father of Serbia, and the mother files no request.
By the state law the child is a citizen of the Federation from birth; by the FBiH law it is not. -/
theorem conflict : GenuineConflict stateNorm fbihNorm :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨fun h => Place.noConfusion h, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      fun _ h => Bool.noConfusion (h.2.1 h.1)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- Control: once the parent has asked, both laws give the same. -/
theorem no_collision_if_requested (s : Child) (h : s.requested = true) : ¬ Collide stateNorm fbihNorm s :=
  fun hc => hc.2.2 true ⟨rfl, fun _ => h, fun _ => rfl⟩

/-- Control, the reading not taken: if the request is only the way to the register, nothing collides. -/
theorem no_collision_if_request_is_procedure (s : Child) : ¬ Collide stateNorm (fbihRule fun _ => True) s :=
  fun hc => hc.2.2 true ⟨rfl, fun _ => trivial, fun _ => rfl⟩

end BihLaw.Findings.Bih2333
