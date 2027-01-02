import BihLaw.Defeasible

/-!
# BIH-4197: who decides what becomes of objects seized for a misdemeanour: the court (RS misdemeanour law čl. 61 st. 3) or the Government (RS rulebook 91/20 čl. 121 st. 1, 116 st. 3, 4)

Formalized in MH-3675.

* **Misdemeanour law** čl. 61 st. 3: 'Sud koji donosi rješenje o prekršaju … odrediće, u skladu sa posebnim propisima, da li će se oduzeti predmeti uništiti, prodati ili predati odgovarajućem ovlašćenom organu.' Čl. 200 st. 4: the
  ruling itself says 'kako će se postupiti sa oduzetim predmetima'.
* **Rulebook** čl. 121 st. 1: seized objects of a misdemeanour 'који су повјерени Агенцији на управљање на основу правоснажних судских одлука' are dealt with like permanently confiscated property. Čl. 116 st. 3, 4: the Agency
  prepares a decision on disposal ('продаја или располагање у јавном интересу или у социјалне сврхе') and, once the Government's decision is in force, carries that decision out.

**Readings**, each with a control for the other side:
* `Coverage`: does the confiscation law (65/18) čl. 65 st. 1, 66 st. 1 ('По одлуци Владе, трајно одузета покретна имовина се продаје или се на други начин са њом располаже') also cover objects of a misdemeanour? *No*: 'одузимање' in that
  law is that of property derived from a criminal offence (čl. 4 st. 1 tač. 8). *Yes*: its čl. 8 st. 1 tač. 5 gives the Agency these objects too, čl. 8 st. 2 and 49 call what the Agency manages 'одузета имовина' without distinction, and čl. 49 st. 3
  ends its task with the disposal 'прописаног овим законом'. If yes, that law is one of the 'posebni propisi' of čl. 61 st. 3 and the rulebook only repeats it (`no_conflict_if_covered`). No words decide.
* A court that orders the object handed to the Agency has made its choice and leaves the rest open: nothing collides (`no_collision_if_handed_to_agency`).
-/

namespace BihLaw.Findings.Bih4197

/-- Who gets an object that is handed over. -/
inductive Receiver where
  | agency
  /-- another authority, institution or person -/
  | other
  deriving Repr, DecidableEq

/-- What is done with the object. -/
inductive Fate where
  | destroyed
  | sold
  | handedTo (r : Receiver)
  deriving Repr, DecidableEq

/-- A movable object (not a vehicle, art or precious metal: rulebook čl. 113 to 115) seized for a misdemeanour. -/
structure Seized where
  /-- A court ruling on the misdemeanour seized it and is final. -/
  finalRuling : Bool
  /-- It is entrusted to the Agency on the basis of that ruling. -/
  entrusted : Bool
  /-- What the court ordered (čl. 61 st. 3, 200 st. 4). -/
  court : Fate
  /-- What the Government decided, once its decision is in force. -/
  government : Option Fate

inductive Coverage where
  | criminalPropertyOnly
  | allTheAgencyManages
  deriving Repr, DecidableEq

/-- Law 65/18 čl. 65 st. 1, 66 st. 1 as a 'poseban propis' of čl. 61 st. 3, if it covers these objects. -/
def specialRegulation (v : Coverage) : Exception Seized :=
  { source :=
      { jurisdiction := .rs, rank := .law, act := "Zakon o oduzimanju imovine koja je proistekla izvršenjem krivičnog djela",
        gazette := "Službeni glasnik Republike Srpske 65/18", article := "čl. 65 st. 1, čl. 66 st. 1" }
    holds := fun s => v = .allTheAgencyManages ∧ s.entrusted = true }

/-- Misdemeanour law čl. 61 st. 3 with čl. 200 st. 4 (quoted above).

Conditions encoded: seized by a court's final ruling (a misdemeanour order is left out: the rulebook speaks only of court decisions). Complying: what the court ordered is done; an order to hand the object to the Agency leaves open what
follows. Exception: special regulations. -/
def asCourtOrders (v : Coverage) : Norm Seized Fate :=
  { source :=
      { jurisdiction := .rs, rank := .law, act := "Zakon o prekršajima Republike Srpske",
        gazette := "Službeni glasnik Republike Srpske 63/14, 110/16, 100/17, 90/23", article := "čl. 61 st. 3" }
    scope := fun s => s.finalRuling = true
    exceptions := [specialRegulation v]
    deontic := .duty fun s c => s.court = .handedTo .agency ∨ c = s.court }

/-- Rulebook čl. 121 st. 1 with čl. 116 st. 3, 4 (quoted above; destruction: čl. 120).

Conditions encoded: seized by a final court ruling; entrusted to the Agency on its basis; the Government's decision is in force. Complying: that decision is carried out. -/
def asGovernmentDecides : Norm Seized Fate :=
  { source :=
      { jurisdiction := .rs, rank := .bylaw, act := "Pravilnik o načinu obavljanja poslova upravljanja oduzetom imovinom",
        gazette := "Službeni glasnik Republike Srpske 91/20", article := "čl. 121 st. 1, čl. 116 st. 3, 4" }
    scope := fun s => s.finalRuling = true ∧ s.entrusted = true ∧ s.government.isSome = true
    deontic := .duty fun s c => s.government = some c }

/-- Tools seized for trading without a permit: the court orders their sale and entrusts them to the Agency; the Government gives them to a school. -/
def witness : Seized :=
  { finalRuling := true, entrusted := true, court := .sold, government := some (.handedTo .other) }

/-- A court finally seizes tools for a misdemeanour, orders in the ruling that they be sold, and the Agency gets them to manage. The law has the court's order carried out. The rulebook has the Agency carry out the Government's decision, which gives the
tools to a school. One set of tools cannot be both. The rulebook ranks below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict (asCourtOrders .criminalPropertyOnly) asGovernmentDecides := by
  refine ⟨witness, ⟨⟨rfl, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ?_⟩, unsettled_of_rank_ne (by decide) id id⟩
  · intro e he hh
    rw [List.mem_singleton.mp he] at hh
    exact Coverage.noConfusion hh.1
  · intro c ⟨h, hg⟩
    cases h with
    | inl h => exact Fate.noConfusion h
    | inr h => subst h; exact Fate.noConfusion (Option.some.inj hg)

/-- The law is the norm to apply. -/
theorem law_prevails : PrevailsBy .superior (asCourtOrders .criminalPropertyOnly) asGovernmentDecides :=
  ⟨.inl ⟨rfl, by decide⟩, id⟩

/-- Control: if the confiscation law covers all the Agency manages, the court must leave these objects to the Government, and nothing collides. -/
theorem no_conflict_if_covered : ¬ GenuineConflict (asCourtOrders .allTheAgencyManages) asGovernmentDecides := by
  intro ⟨s, hg⟩
  exact not_genuine_of_defeated (.inl ⟨specialRegulation .allTheAgencyManages, List.mem_singleton.mpr rfl, rfl, hg.1.2.1.1.2.1⟩) hg

/-- Control: a court that hands the object to the Agency leaves room for the Government's decision. -/
theorem no_collision_if_handed_to_agency (v : Coverage) (s : Seized) (h : s.court = .handedTo .agency) :
    ¬ Collide (asCourtOrders v) asGovernmentDecides s := by
  intro ⟨_, hb, hc⟩
  obtain ⟨g, hg⟩ := Option.isSome_iff_exists.mp hb.1.2.2
  exact hc g ⟨.inl h, hg⟩

/-- Control: where the Government decides as the court did, both are met. -/
theorem no_collision_if_same (v : Coverage) (s : Seized) (h : s.government = some s.court) :
    ¬ Collide (asCourtOrders v) asGovernmentDecides s :=
  fun hc => hc.2.2 s.court ⟨.inr rfl, h⟩

end BihLaw.Findings.Bih4197
