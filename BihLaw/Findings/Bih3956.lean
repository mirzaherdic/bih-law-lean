import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3956: an alteration of a building that improves its common parts: only on the agreement of all unit owners (Brčko Zakon o vlasništvu i drugim stvarnim pravima čl. 100 st. 1) vs decided by the owners of a majority of the shares who bear the cost (čl. 107 st. 2)

Službeni glasnik Brčko distrikta BiH 8/24 (prečišćeni tekst; 11/01, 8/03, 40/04, 19/07, 26/21, 44/22), the official consolidated text. Formalized in MH-2776.
The conflict is proved on the two provisions read side by side. Čl. 107 st. 2 may also be the special rule for improvements, which settles the pair; no clause decides, so the finding stays a candidate.

**The law**
* čl. 100 st. 1: 'Popravke na dijelovima zgrade koji služe zgradi kao cjelini, kao i prepravke na zgradi, mogu se vršiti samo na osnovu sporazuma svih etažnih vlasnika.' St. 3: without agreement the court decides, on the proposal of an owner.
* čl. 107 st. 1: 'Za donošenje odluke o preduzimanju poboljšanja zajedničkih dijelova i uređaja nekretnine potreban je pristanak svih suvlasnika nekretnine, osim za one poslove koji se smatraju vanrednim poslovima.'
* čl. 107 st. 2: 'Izuzetno, od odredbe stava 1 ovog člana, pristanak svih suvlasnika nije potereban ako suvlasnici koji zajedno imaju većinu suvlasničkih dijelova odluče da se izvrši poboljšanje, i da će oni sami snositi troškove ili se ti troškovi mogu
  pokriti iz rezerve, ne ugrožavajući time mogućnost da se iz rezerve podmire potrebe redovnog održavanja, pod uslovom da ta poboljšanja neće ići suviše na štetu nadglasanih suvlasnika.'
* čl. 92 st. 5: the common parts are 'temelji, glavni zidovi, tavan, stepenice, hodnici, liftovi, električna, kanalizaciona, vodovodna i telefonska mreža i sl.'
* čl. 99 st. 1: 'prepravke' are 'pregradnja, dogradnja, nadziđivanje i rekonstrukcija'.

**Modelling choices**
* Unit ownership exists on every share, so 'svi etažni vlasnici' (čl. 100) and 'svi suvlasnici' (čl. 107) are the same persons, and all agree exactly when every share is in favour. This restricts the situation type, for both norms alike.
* No clause orders the two. Čl. 107 st. 2 names only st. 1 of its own article. Čl. 91 st. 4 and čl. 105 st. 1 put the chapter's rules before the general rules on co-ownership; both provisions are in the chapter. One consolidated act, so no *posterior*.
* Not encoded: the clause of čl. 107 st. 1 on 'vanredni poslovi'. If it also limits st. 2, a lift not needed for maintenance (čl. 60 st. 1) is outside čl. 107; the cross-check (MH-2781, `Bih3956CrossCheck`)
  proves the conflict on that reading too, on a work needed for maintenance.
* That a new lift is a 'poboljšanje' is taken as a fact of the case. Whether it goes 'suviše na štetu' of the outvoted is an open term.
-/

namespace BihLaw.Findings.Bih3956

/-- Work on a property where every co-ownership share carries unit ownership. -/
structure Work where
  /-- a repair ('popravka') -/
  repair : Bool
  /-- on a part of the building that serves the building as a whole -/
  servesWhole : Bool
  /-- an alteration of the building ('prepravka na zgradi'; čl. 99 st. 1: conversion, addition, building on top, reconstruction) -/
  altersBuilding : Bool
  /-- an alteration an owner may make on the own unit alone (čl. 99) -/
  ownUnitOnly : Bool
  /-- an improvement of common parts or devices of the property ('poboljšanje zajedničkih dijelova i uređaja nekretnine') -/
  improvesCommon : Bool
  /-- all shares -/
  shares : Nat
  /-- shares of the owners who decided for the work -/
  inFavour : Nat
  /-- the decision is in writing (čl. 105 st. 4) -/
  written : Bool
  /-- those owners decided to bear the costs alone -/
  decidersPay : Bool
  /-- the reserve can cover the costs without endangering regular maintenance -/
  reserveSuffices : Bool
  /-- a court decided that the work be done (čl. 100 st. 3) -/
  courtDecided : Bool
  /-- urgent measures against threatening damage (čl. 111 st. 2) -/
  urgent : Bool
  deriving Repr

/-- What the owners in favour do. -/
inductive Act where
  | carryOut
  | refrain
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o vlasništvu i drugim stvarnim pravima",
    gazette := "Službeni glasnik Brčko distrikta BiH 8/24 (prečišćeni tekst; 11/01, 8/03, 40/04, 19/07, 26/21, 44/22)",
    article }

/-- The proviso of čl. 107 st. 2, 'pod uslovom da ta poboljšanja neće ići suviše na štetu nadglasanih suvlasnika'. -/
def notTooHarmful : OpenTerm Work :=
  { term := "neće ići suviše na štetu nadglasanih suvlasnika"
    source := src "čl. 107 st. 2"
    decidedBy := "the court, when an outvoted co-owner challenges the decision"
    why := "the law gives no measure of how much harm is too much" }

/-- Čl. 100 st. 3: 'Ako do sporazuma ne dođe, sud će … odlučiti … da li će se izvršiti određene popravke odnosno prepravke'. -/
def courtException : Exception Work := { source := src "čl. 100 st. 3", holds := fun w => w.courtDecided = true }

/-- Čl. 111 st. 2: 'Kad prijeti opasnost od štete, svaki je suvlasnik ovlašten da preduzme hitne mjere bez pristanka ostalih suvlasnika.' -/
def urgentException : Exception Work := { source := src "čl. 111 st. 2", holds := fun w => w.urgent = true }

/-- Čl. 99 st. 1: an owner may alter the own unit at own cost if neither another's unit nor the common parts are touched. -/
def ownUnitException : Exception Work := { source := src "čl. 99 st. 1", holds := fun w => w.ownUnitOnly = true }

/-- The cases čl. 100 st. 1 names: a repair on a part that serves the building as a whole, or any alteration of the building. -/
def OnBuilding (w : Work) : Prop := (w.repair = true ∧ w.servesWhole = true) ∨ w.altersBuilding = true

/-- The conditions of čl. 107 st. 2. -/
def MajorityDecided (w : Work) : Prop :=
  w.improvesCommon = true ∧ w.shares < 2 * w.inFavour ∧ w.written = true ∧
    (w.decidersPay = true ∨ w.reserveSuffices = true) ∧ notTooHarmful.Holds w

/-- Čl. 100 st. 1 (quoted above). Conditions: `OnBuilding`; exceptions: a court decision, urgent measures, alterations of the own unit. Compliant: the work is carried out only if all owners agreed. -/
def unanimity : Norm Work Act :=
  { source := src "čl. 100 st. 1"
    scope := OnBuilding
    exceptions := [courtException, urgentException, ownUnitException]
    deontic := .duty fun w a => a = .carryOut → w.shares ≤ w.inFavour }

/-- Čl. 107 st. 2 (quoted above), with the written form of čl. 105 st. 4. Conditions: an improvement of common parts or devices; decided by owners who hold more than half of the shares; in writing; they pay alone, or the reserve can pay without endangering regular
maintenance; not too much to the detriment of the outvoted (open term). It allows the improvement to be carried out. -/
def majority : Norm Work Act :=
  { source := src "čl. 107 st. 2"
    scope := MajorityDecided
    deontic := .permission fun _ _ => True }

/-- A lift is added to the common staircase of a building of ten flats with equal shares; the owners of six decide so in writing and pay alone. -/
def witness : Work :=
  { repair := false, servesWhole := true, altersBuilding := true, ownUnitOnly := false, improvesCommon := true, shares := 10, inFavour := 6,
    written := true, decidersPay := true, reserveSuffices := false, courtDecided := false, urgent := false }

/-- The same six owners replace the garden equipment in the common yard with better equipment: an improvement that is no work on the building. -/
def yard : Work := { witness with servesWhole := false, altersBuilding := false }

/-- An alteration of the building that only four of ten want. -/
def minorityWish : Work := { witness with inFavour := 4 }

theorem unanimity_applies : unanimity.applies witness := by
  refine ⟨Or.inr rfl, ?_⟩
  intro e he
  simp only [unanimity, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with rfl | rfl | rfl <;> simp [courtException, urgentException, ownUnitException, witness]

theorem majority_scope (w : Work) (hw : w = witness ∨ w = yard) (h : Determined [notTooHarmful] w) : majority.scope w := by
  have ht : notTooHarmful.Holds w := h _ (List.mem_singleton.2 rfl)
  rcases hw with rfl | rfl <;> exact ⟨rfl, by decide, rfl, Or.inl rfl, ht⟩

theorem collide (h : Determined [notTooHarmful] witness) : Collide unanimity majority witness := by
  refine ⟨unanimity_applies, Norm.applies_of_no_exceptions rfl (majority_scope _ (.inl rfl) h), .carryOut, trivial, ?_⟩
  intro hc
  exact absurd (hc rfl) (by decide)

theorem not_majority_minorityWish : ¬ MajorityDecided minorityWish := fun h => absurd h.2.1 (by decide)

/-- The witness in words: a building of ten flats, unit ownership on every share. The owners of six decide in writing to add a lift to the staircase and to pay for it alone; the other four refuse. No court has decided and no damage threatens. The lift improves a common
part, so čl. 107 st. 2 lets the six build it without the consent of all; it also alters the building, so čl. 100 st. 1 forbids it without the agreement of all.
The conditions cross: `minorityWish` falls under čl. 100 st. 1 only, `yard` under čl. 107 st. 2 only.
Hypotheses: the lift, and in the comparison case the yard equipment, do not harm the outvoted too much. -/
theorem conflict (h : Determined [notTooHarmful] witness) (hy : Determined [notTooHarmful] yard) : GenuineConflict unanimity majority :=
  ⟨witness, collide h,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := minorityWish) (Or.inr rfl) not_majority_minorityWish)
      (not_moreSpecific_of (t := yard) (majority_scope _ (.inr rfl) hy) (by simp [unanimity, OnBuilding, yard, witness]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- They collide only where some owner is outvoted. -/
theorem outvoted_of_collide (w : Work) (h : Collide unanimity majority w) : w.inFavour < w.shares := by
  obtain ⟨_, _, a, _, hn⟩ := h
  exact Nat.lt_of_not_le fun hle => hn fun _ => hle

/-! ## Controls: the readings that remove the conflict -/

/-- Reading A: čl. 107 st. 2 is the exception from every requirement that all consent to an improvement, also from that of čl. 100 st. 1, though it names only st. 1 of its own article. -/
def improvementException : Exception Work := { source := src "čl. 107 st. 2", holds := MajorityDecided }

def unanimityUnlessImprovement : Norm Work Act :=
  { unanimity with exceptions := improvementException :: unanimity.exceptions }

theorem no_conflict_if_exception_reaches_art_100 : ¬ GenuineConflict unanimityUnlessImprovement majority := by
  intro ⟨w, hg⟩
  exact not_genuine_of_defeated (.inl ⟨improvementException, List.mem_cons_self .., hg.1.2.1.1⟩) hg

/-- Reading A by comparison: čl. 107 st. 2 taken only for the works čl. 100 st. 1 is about. -/
def majorityOnBuilding : Norm Work Act :=
  { majority with scope := fun w => OnBuilding w ∧ MajorityDecided w }

/-- So compared, čl. 107 st. 2 is strictly narrower and prevails as the special rule. -/
theorem settled_if_only_building_works_compared : Settled majorityOnBuilding unanimity :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, minorityWish, Or.inr rfl, fun h => not_majority_minorityWish h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Reading B: 'popravke' and 'prepravke' of čl. 100 st. 1 are works that do not improve the common parts, which čl. 107 regulates alone. -/
def unanimityWithoutImprovements : Norm Work Act :=
  { unanimity with scope := fun w => OnBuilding w ∧ w.improvesCommon = false }

theorem no_conflict_if_alterations_exclude_improvements : ¬ GenuineConflict unanimityWithoutImprovements majority := by
  intro ⟨w, hg⟩
  have h1 : w.improvesCommon = false := hg.1.1.1.2
  have h2 : w.improvesCommon = true := hg.1.2.1.1.1
  rw [h1] at h2
  cases h2

end BihLaw.Findings.Bih3956
