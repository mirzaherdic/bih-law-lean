import BihLaw.Defeasible

/-!
# BIH-3288, cross-check (MH-3934)

Second formalization, written without reading `BihLaw.Findings.Bih3288` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the whole of `corpus/fbih/zakon-o-zdravstvenoj-zastiti/` čl. 160 to 178 and
`corpus/fbih/pravilnik-o-uvjetima-za-obavljanje-privatne-prakse-grupne-privatne-prakse/` čl. 1 to 17 and 55 to 69.

* Rulebook čl. 63 st. 1: changes "u vezi ispunjavanja uvjeta na osnovu kojih je izdato rješenje" that arise during the practice are
  reported. St. 2: "U slučaju iz stava (1) ovog člana privatnoj praksi … koji više ne ispunjavaju uvjete utvrđene ovim pravilnikom,
  kantonalni ministar donosi rješenje kojim se utvrđuje prestanak rada privatne prakse …, po sili zakona." No time to put it right.
* Law čl. 174: the right ends by notice, by force of law, or by a ruling. Čl. 175 st. 1 lists seven cases of the second, none of
  them a practice below the conditions of a bylaw. Čl. 176 st. 1: the minister ends the approval "ako se utvrđeni nedostaci … ne otklone u
  roku određenom rješenjem"; st. 2: the minister "može donijeti rješenje o prestanku odobrenja … ako: 1) ne ispunjava uslove …
  utvrđene ovim zakonom i propisima donijetim na osnovu ovog zakona".

Čl. 62 st. 2 of the rulebook says that a practice may end "saglasno čl. 174, 175. i 176. Zakona". Read into čl. 63 st. 2, it would keep
that paragraph to the cases of čl. 175: `no_conflict_if_only_art175`. It is not read so here: čl. 63 st. 2 writes its own condition, the
rulebook's conditions of space, equipment and staff, and the cases of čl. 175 are others.
-/

namespace BihLaw.Findings.Bih3288CrossCheck

open BihLaw

/-- A private practice before the cantonal minister. -/
structure Practice where
  /-- it has the approval -/
  approved : Bool
  /-- a change in the conditions of the ruling arose while it worked (čl. 63 st. 1) -/
  changed : Bool
  /-- it meets the conditions of the rulebook, a regulation issued under the law -/
  meetsRulebook : Bool
  /-- one of the seven cases of čl. 175 st. 1 of the law is there -/
  art175 : Bool
  /-- a ruling set a time to remedy the defects, and it has passed without that (čl. 176 st. 1) -/
  timePassed : Bool

/-- What the minister does. -/
inductive Act where
  /-- leaves the approval in force, with or without a time for the remedy -/
  | leaveInForce
  /-- ends the approval by a ruling of čl. 176 -/
  | endApproval
  /-- rules that the practice has ceased by force of law -/
  | declareCeased
  deriving DecidableEq

def lawSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article := article }

/-- čl. 176 st. 2 tač. 1: the minister may end the approval of a practice that does not meet the conditions, and so may leave it. Two
other rules take cases out: čl. 176 st. 1 (the time has passed: the minister ends it) and čl. 175 (it has ceased by force of law). -/
def mayEnd : Norm Practice Act :=
  { source := lawSource "čl. 176 st. 2 tač. 1", enacted := 20100810,
    scope := fun p => p.approved = true ∧ p.meetsRulebook = false,
    exceptions := [{ source := lawSource "čl. 176 st. 1", holds := fun p => p.timePassed = true },
                   { source := lawSource "čl. 175 st. 1", holds := fun p => p.art175 = true }],
    deontic := .permission fun _ a => a = .leaveInForce ∨ a = .endApproval }

/-- čl. 63 st. 2: the minister rules that the practice has ceased by force of law. -/
def mustDeclare : Norm Practice Act :=
  { source := { jurisdiction := .fbih, rank := .bylaw,
                act := "Pravilnik o uvjetima za obavljanje privatne prakse, grupne privatne prakse, kao i uvjetima za obavljanje privatne prakse na osnovu posebnog ugovora sa zdravstvenom ustanovom",
                gazette := "Službene novine Federacije BiH 104/13, 16/14, 66/15, 1/26", article := "čl. 63 st. 2" },
    enacted := 20140107,
    scope := fun p => p.approved = true ∧ p.changed = true ∧ p.meetsRulebook = false,
    deontic := .duty fun _ a => a = .declareCeased }

/-- A surgery that lacks a piece of the equipment the rulebook lists; no case of čl. 175 and no time has been set. -/
def witness : Practice := ⟨true, true, false, false, false⟩

theorem mayEnd_applies : mayEnd.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he h
  simp only [mayEnd, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> cases h

theorem collide : Collide mayEnd mustDeclare witness :=
  ⟨mayEnd_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, .leaveInForce, Or.inl rfl, fun h => by cases h⟩

/-- A surgery falls below the rulebook's conditions while it works. The law lets the minister leave the approval in force, for example to
give time for the remedy; the rulebook has the minister rule at once that the practice has ceased. -/
theorem conflict : GenuineConflict mayEnd mustDeclare :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails mayEnd mustDeclare witness :=
  (superior_beats_posterior (a := mayEnd) (b := mustDeclare) rfl (by decide) (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-! ## Controls -/

/-- The duty if any ruling that ends the practice meets it, whatever its words on the force of law. -/
def mustEndSomehow : Norm Practice Act :=
  { mustDeclare with deontic := .duty fun _ a => a = .declareCeased ∨ a = .endApproval }

/-- The conflict does not rest on the words 'po sili zakona'. -/
theorem conflict_without_force_of_law : GenuineConflict mayEnd mustEndSomehow :=
  ⟨witness, ⟨mayEnd_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, .leaveInForce, Or.inl rfl,
    fun h => by cases h with | inl h => cases h | inr h => cases h⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The duty if čl. 62 st. 2 of the rulebook kept čl. 63 st. 2 to the cases of čl. 175 of the law. -/
def mustDeclareArt175 : Norm Practice Act :=
  { mustDeclare with scope := fun p => mustDeclare.scope p ∧ p.art175 = true }

theorem no_conflict_if_only_art175 : ¬ GenuineConflict mayEnd mustDeclareArt175 := by
  intro ⟨p, hc, _⟩
  exact hc.1.2 { source := lawSource "čl. 175 st. 1", holds := fun p => p.art175 = true }
    (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)) hc.2.1.1.2

end BihLaw.Findings.Bih3288CrossCheck
