import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0801: lease of part of a health institution to another institution the Županija founded: 'bez javnog natječaja' (ŽZH Zakon o zdravstvenoj zaštiti čl. 114 st. 2) vs after a public announcement collecting offers (FBiH Zakon o zdravstvenoj zaštiti čl. 136 st. 1)

Canton: Zakon o zdravstvenoj zaštiti (Narodne novine Županije Zapadnohercegovačke 3/13, 21/17, 23/20, 19/22; čl. 112 to 114 are the text of 3/13). Federation: Zakon o zdravstvenoj zaštiti (Službene novine Federacije BiH
46/10, 75/13; čl. 134 to 136 are the text of 46/10). Formalized in MH-3122.

The same lease. 'Najam' and 'zakup' are two words for one contract here: cantonal čl. 112 st. 1 and federal čl. 134 st. 1 are the same sentence, and the cantonal penal clause says 'daje u zakup jedinice zakupa' for čl. 112 to 114 (čl. 194 st. 1
tač. j). 'Javni natječaj' and 'javni oglas' both mean the director's call for offers (cantonal čl. 114 st. 1 has 'javnog natječaja kojeg raspisuje ravnatelj … a kojim se oglašava prikupljanje ponuda').

Whom the federal rule covers. Čl. 134 st. 1 speaks of any lease of a part of the capacities and čl. 136 st. 1 of every 'jedinica zakupa', without an exception for a lessee of the same founder; nor has the federal rulebook on
leases (28/12 čl. 5) one. The main objection is čl. 135: the unit must meet the conditions of the rulebook 'kojim se regulišu uslovi za obavljanje privatne prakse', a sign that the chapter thinks of private
practitioners as lessees. It describes the unit and not the lessee, and the chapter also lets space that is not for health care. An inference: if the chapter reached only private lessees nothing would collide
(`no_collision_if_private_lessees_only`).

Modelling choices.
* A lease by an institution of primary care or a cantonal institute: the opinion is the cantonal minister's under both laws (cantonal čl. 112 st. 3, 114 st. 2; federal čl. 134 st. 3). For a hospital the federal law asks for the federal
  minister's opinion: another difference, not claimed.
* Cantonal čl. 114 st. 2 is a permission to lease without a call, the narrower claim. Read as an order not to call, no lease would honour both: `no_lease_honours_both_if_order`.
* Two legal orders and no clause: nothing settles the pair. No constitutional priority is encoded, as in BIH-0458.
-/

namespace BihLaw.Findings.Bih0801

inductive Lessee where
  /-- A health institution the Županija founded (cantonal čl. 114 st. 2). -/
  | cantonalInstitution
  /-- A private health institution or a holder of a private practice (cantonal čl. 114 st. 1). -/
  | privateProvider
  | other
  deriving DecidableEq, Repr

/-- A health institution of primary care, or a cantonal institute, in the Županija Zapadnohercegovačka that wants to lease part of its premises and equipment. -/
structure Lease where
  lessee : Lessee
  /-- The lease does not disturb the registered activity (cantonal čl. 112 st. 1, federal čl. 134 st. 1). -/
  activityUndisturbed : Bool
  /-- The board has determined the surplus for the year with the cantonal minister's positive opinion (cantonal čl. 112 st. 2-3, federal čl. 134 st. 2-3). -/
  surplusDecision : Bool
  deriving Repr

structure Conduct where
  leased : Bool
  /-- The director first called publicly for offers. -/
  publicCall : Bool
  deriving DecidableEq, Repr

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Zapadnohercegovačke 3/13, 21/17, 23/20, 19/22", article }

def federalSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- Cantonal čl. 114 st. 2: 'Davanje u najam dijela zdravstvenih ustanova drugim zdravstvenim ustanovama čiji je osnivač Županija obavlja se, nakon pribavljenog pozitivnog mišljenja Ministra, odlukom upravnoga vijeća zdravstvene ustanove
iz članka 112. stavka (2) i (3) ovoga Zakona, bez javnog natječaja.' -/
def cantonalPermission : Norm Lease Conduct :=
  { source := cantonSrc "čl. 114 st. 2"
    enacted := 20130216
    scope := fun l => l.lessee = .cantonalInstitution ∧ l.activityUndisturbed = true ∧ l.surplusDecision = true
    deontic := .permission fun _ c => c.leased = true ∧ c.publicCall = false }

/-- Federal čl. 136 st. 1: 'Nakon pribavljenog mišljenja nadležnog ministra zdravstva i odluke upravnog odbora … direktor zdravstvene ustanove raspisuje javni oglas kojim oglašava prikupljanje ponuda za davanje u zakup jedinica zakupa …'.
Conditions: a unit to be leased (čl. 134 st. 1), the board's decision made. Compliant: no lease without the call. -/
def federalCall : Norm Lease Conduct :=
  { source := federalSrc "čl. 136 st. 1"
    enacted := 20100810
    scope := fun l => l.activityUndisturbed = true ∧ l.surplusDecision = true
    deontic := .duty fun _ c => c.leased = true → c.publicCall = true }

def witness : Lease := { lessee := .cantonalInstitution, activityUndisturbed := true, surplusDecision := true }

/-- The witness in words: in 2027 a dom zdravlja the Županija founded, whose board has determined its surplus space with the Minister's positive opinion, leases a surgery with its equipment to the Županija's institute of public health by decision
of the board and without a public call. Cantonal čl. 114 st. 2 allows that; federal čl. 136 st. 1 has the director first call for offers. -/
theorem conflict : GenuineConflict cantonalPermission federalCall :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨true, false⟩, ⟨rfl, rfl⟩,
      fun h => Bool.noConfusion (h rfl)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Read as an order, čl. 114 st. 2 would not change the result: a lease that is made cannot both lack the call and follow it. -/
theorem no_lease_honours_both_if_order (c : Conduct) (h : c.leased = true) :
    ¬ ((c.leased = true → c.publicCall = false) ∧ (c.leased = true → c.publicCall = true)) :=
  fun ⟨h1, h2⟩ => Bool.noConfusion ((h1 h).symm.trans (h2 h))

/-- Control: a lease to a private provider needs the call under both laws (cantonal čl. 114 st. 1) and is outside čl. 114 st. 2. -/
theorem no_collision_private (l : Lease) (h : l.lessee = .privateProvider) : ¬ Collide cantonalPermission federalCall l := by
  intro ⟨⟨⟨hc, _⟩, _⟩, _⟩
  exact Lessee.noConfusion (h.symm.trans hc)

/-- The federal rule if its chapter reached only private lessees. -/
def federalCallPrivate : Norm Lease Conduct :=
  { federalCall with scope := fun l => l.lessee = .privateProvider ∧ l.activityUndisturbed = true ∧ l.surplusDecision = true }

/-- The reading not taken. -/
theorem no_collision_if_private_lessees_only (l : Lease) : ¬ Collide cantonalPermission federalCallPrivate l := by
  intro ⟨⟨⟨hc, _⟩, _⟩, ⟨⟨hp, _⟩, _⟩, _⟩
  exact Lessee.noConfusion (hp.symm.trans hc)

end BihLaw.Findings.Bih0801
