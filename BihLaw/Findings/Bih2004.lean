import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2004: external debt of the Federation allocated to a public enterprise or extra-budgetary user of a canton, city or municipality: the Ministry prepares a sub-agreement passing the obligations to it (FBiH Zakon o dugu čl. 25 st. 8) vs it cannot be a direct debtor to the Federation (external debt rulebook čl. 5 st. 4)

Formalized in MH-1776.

Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 45/25):
* čl. 25 st. 8: 'U slučaju indirektnog duga, odnosno kada je finansijska obaveza na osnovu vanjskog duga Federacije alocirana na kanton, općinu,
  grad, vanbudžetskog korisnika ili javno preduzeće, Federalno ministarstvo finansija pripremit će prijedlog podugovora kojim prenosi prava i
  obaveze na kanton, općinu, grad, vanbudžetskog korisnika ili javno preduzeće.'
* čl. 2 tač. 18: indirect debt is debt of the Federation 'nastao u ime i za račun dužnika i koji dužnik servisira prema Federaciji'. Whoever the
  sub-agreement binds is therefore a debtor to the Federation.
* čl. 2 tač. 43: an extra-budgetary user is one in which 'Federacija, kanton, grad ili općina' has decisive influence; tač. 19 defines a public
  enterprise without regard to its founder. Čl. 32 st. 3 applies the measures for late payment of indirect debt to both. No article limits
  čl. 25 st. 8 to federal ones.

Pravilnik o sadržaju zahtjeva i postupku stvaranja vanjskog duga (98/25) čl. 5 st. 4: 'Vanbudžetski korisnici, javna preduzeća i drugi subjekti čiji
su osnivači kantoni, gradovi i općine ne mogu biti direktni dužnici prema Federaciji, niti mogu samostalno pokretati inicijative za stvaranje
vanjskog duga Federacije.'

**The reading of čl. 5 st. 4** (`Reading`). `.noDebtor`: such a body may not be the Federation's debtor, whoever allocated the debt. `.newRequests`:
the rule only steers new requests, so that no debt is allocated to such a body; it says nothing of one already allocated. The first follows
the words, which forbid being a debtor and add the ban on requests as a second rule ('niti mogu'). On the second nothing collides
(`no_conflict_newRequests`).

**Can the debt be so allocated?** The law assumes it: the Parliament decides on the borrowing (čl. 25 st. 7), which a rulebook does not bind; st. 9
sends amendments of existing loan agreements through st. 1 to 8; and čl. 92 st. 2 keeps earlier final allocations to a public enterprise valid.

**Priority**: a law against the rulebook issued under it. The law prevails, which does not settle the pair.
-/

namespace BihLaw.Findings.Bih2004

inductive Bearer where
  | cantonCityMunicipality
  | extraBudgetaryUser
  | publicEnterprise
  deriving Repr, DecidableEq

inductive Founder where
  | federation
  | cantonCityMunicipality
  deriving Repr, DecidableEq

/-- An obligation from the Federation's external debt. -/
structure Obligation where
  bearer : Bearer
  /-- The founder of the user or enterprise. -/
  founder : Founder
  /-- The obligation is already allocated to the bearer; otherwise it is only requested. -/
  allocated : Bool
  deriving Repr

/-- What the Ministry prepares. -/
inductive SubAgreement where
  | withBearer
  /-- With the canton, city or municipality that founded the bearer. -/
  | withFounder
  | none
  deriving Repr, DecidableEq

inductive Reading where
  | noDebtor
  | newRequests
  deriving Repr, DecidableEq

def lawSrc : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/25", article := "čl. 25 st. 8" }

def ruleSrc : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o sadržaju zahtjeva i postupku stvaranja vanjskog duga",
    gazette := "Službene novine Federacije BiH 98/25", article := "čl. 5 st. 4" }

/-- Čl. 25 st. 8 (quoted above). Condition encoded: the obligation is allocated to the bearer, of any of the kinds named. Compliant: a
sub-agreement that passes the rights and obligations to that bearer. -/
def passOn : Norm Obligation SubAgreement :=
  { source := lawSrc
    enacted := 20250626
    scope := fun o => o.allocated = true
    deontic := .duty fun _ c => c = .withBearer }

/-- Čl. 5 st. 4 of the rulebook, first limb (quoted above). Conditions encoded: the bearer is an extra-budgetary user or public enterprise founded by
a canton, city or municipality; on `.newRequests` the debt is not allocated yet. Compliant: the bearer is not made the Federation's debtor. -/
def notDebtor (r : Reading) : Norm Obligation SubAgreement :=
  { source := ruleSrc
    enacted := 20251225
    scope := fun o => o.bearer ≠ .cantonCityMunicipality ∧ o.founder = .cantonCityMunicipality ∧ (r = .newRequests → o.allocated = false)
    deontic := .duty fun _ c => c ≠ .withBearer }

/-- The obligation from a loan of the Federation is allocated to a water company founded by a canton. -/
def witness : Obligation := { bearer := .publicEnterprise, founder := .cantonCityMunicipality, allocated := true }

/-- The law has the Ministry prepare the sub-agreement with the water company; the rulebook does not let the company be the debtor. -/
theorem conflict : GenuineConflict passOn (notDebtor .noDebtor) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, fun h => Reading.noConfusion h⟩, fun _ h => h.2 h.1⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the other reading the rulebook says nothing of an allocated debt. -/
theorem no_conflict_newRequests : ¬ GenuineConflict passOn (notDebtor .newRequests) :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => Bool.noConfusion ((show _ = true from ha.1).symm.trans (hb.1.2.2 rfl))

/-- Control: for a federal enterprise, or a debt allocated to the canton itself, nothing collides. -/
theorem no_collision_otherwise (r : Reading) (o : Obligation)
    (h : o.founder = .federation ∨ o.bearer = .cantonCityMunicipality) : ¬ Collide passOn (notDebtor r) o := by
  intro ⟨_, hb, _⟩
  rcases h with h | h
  · exact Founder.noConfusion (h.symm.trans hb.1.2.1)
  · exact hb.1.1 h

end BihLaw.Findings.Bih2004
