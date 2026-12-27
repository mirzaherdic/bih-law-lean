import BihLaw.Defeasible

/-!
# BIH-3332, cross-check (MH-2484): two courts, each exclusively competent, for a rent claim that arises from enforcement

Second, independent formalization, written from the claim and the articles in `corpus/` only.

FBiH Zakon o parničnom postupku (ZPP), čl. 42 st. 1: 'u sporovima iz zakupnih ili najamnih odnosa na nekretnini … isključivo je nadležan sud na
čijem se području nalazi nekretnina'; čl. 45: 'Za suđenje u sporovima koji nastaju u toku i u povodu sudskog ili administrativnog izvršnog
postupka … mjesno je isključivo nadležan sud na čijem se području nalazi sud koji provodi izvršni … postupak'.

Conduct (`Nat`): the first-instance court that tries the case. One court tries it, so 'isključivo nadležan' is met only by a court each article names.

The situation is a real one. The Zakon o izvršnom postupku (ZIP) gives enforcement on a money claim of the debtor to the court of the debtor's
residence (čl. 136 st. 1), wherever the premises lie from which the claim comes. The creditor to whom the claim was transferred for collection
may demand it from the debtor's debtor (čl. 151 st. 1), who keeps the defences he had against the debtor (st. 3), and may sue
('Tražilac izvršenja koji je podnio tužbu radi naplate prenesenog potraživanja', čl. 154). If the claim is rent, that lawsuit is from a lease.

No clause orders the two articles. ZPP čl. 1 gives way to a special law, but the ZIP lays down only which court enforces (čl. 4 st. 2), not which
court tries these lawsuits. Čl. 28 st. 1 puts exclusive competence above the general one, not one exclusive competence above another; čl. 52 st. 1
lets the parties agree only where none is exclusive. Čl. 22 names who settles a dispute between courts, not by which rule.
-/

namespace BihLaw.Findings.Bih3332CrossCheck

/-- What the dispute is about, as far as čl. 42 st. 1 asks. -/
inductive Subject where
  /-- ownership and other real rights on immovable property -/
  | realRight
  /-- disturbance of possession of immovable property -/
  | possession
  /-- lease or rent of immovable property -/
  | lease
  /-- a contract on the use of a flat or business premises -/
  | useOfPremises
  /-- anything else -/
  | other
  deriving Repr, DecidableEq

/-- The proceedings of čl. 45. -/
inductive Proceeding where
  | judicialEnforcement
  | administrativeEnforcement
  | bankruptcy
  deriving Repr, DecidableEq

structure Dispute where
  subject : Subject
  /-- The courts in whose areas the immovable property lies (čl. 42 st. 2: there may be several). -/
  propertyCourts : List Nat
  /-- The proceedings the dispute is connected with, if any. -/
  proceeding : Option Proceeding
  /-- 'u toku': the dispute arises while they run. -/
  during : Bool
  /-- 'u povodu': they are what gives rise to it. -/
  onOccasion : Bool
  /-- The court in whose area the court that conducts them is, or in whose area the administrative enforcement is carried out. -/
  proceedingCourt : Nat
  /-- Čl. 19: the defendant objected in time, or the reply to the claim is not yet filed, so that the court can still decline. -/
  reviewable : Bool
  /-- Čl. 49, 50, 51: a higher court has appointed the court for this case. -/
  appointed : Bool
  deriving Repr

def zpp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o parničnom postupku",
    gazette := "Službene novine Federacije BiH 53/03, 73/05, 19/06, 98/15", article }

/-- Čl. 49, 50 and 51: 'odrediti da u tom predmetu postupa drugi stvarno nadležan sud'; 'odrediti koji će stvarno nadležan sud biti mjesno
nadležan'. An exception of both articles alike. -/
def appointment : Exception Dispute :=
  { source := zpp "čl. 49, čl. 50, čl. 51", holds := fun d => d.appointed = true }

/-- ZPP čl. 42 st. 1 with st. 2: 'Za suđenje u sporovima o pravu vlasništva i o drugim stvarnim pravima na nekretninama, u sporovima zbog smetanja
posjeda na nekretnini, te u sporovima iz zakupnih ili najamnih odnosa na nekretnini, ili iz ugovora o korištenju stana ili poslovnih prostorija,
isključivo je nadležan sud na čijem se području nalazi nekretnina.' 'Ako nekretnina leži na području više sudova, nadležan je svaki od tih
sudova.' Čl. 19 is in the scope of both norms: after the reply to the claim a court without competence may keep the case. -/
def propertyVenue : Norm Dispute Nat :=
  { source := zpp "čl. 42 st. 1"
    enacted := 20031105
    scope := fun d => d.reviewable = true ∧ d.subject ≠ .other
    exceptions := [appointment]
    deontic := .duty fun d c => c ∈ d.propertyCourts }

/-- ZPP čl. 45: 'Za suđenje u sporovima koji nastaju u toku i u povodu sudskog ili administrativnog izvršnog postupka, odnosno u toku i u povodu
stečajnog postupka, mjesno je isključivo nadležan sud na čijem se području nalazi sud koji provodi izvršni ili stečajni postupak, odnosno sud na
čijem se području provodi administrativno izvršenje.' 'U toku i u povodu' is read strictly: both are asked for. -/
def enforcementVenue : Norm Dispute Nat :=
  { source := zpp "čl. 45"
    enacted := 20031105
    scope := fun d => d.reviewable = true ∧ d.proceeding ≠ none ∧ d.during = true ∧ d.onOccasion = true
    exceptions := [appointment]
    deontic := .duty fun d c => c = d.proceedingCourt }

/-- A landlord lives in the area of court 1 and lets business premises in the area of court 2. Court 1 enforces a money debt of the landlord on
the rent the tenant owes (ZIP čl. 136 st. 1) and transfers the rent to the creditor for collection. While the enforcement runs, the creditor sues the
tenant for the rent (ZIP čl. 151, 154). The tenant has not yet replied. -/
def witness : Dispute :=
  { subject := .lease, propertyCourts := [2], proceeding := some .judicialEnforcement, during := true, onOccasion := true,
    proceedingCourt := 1, reviewable := true, appointed := false }

/-- A rent claim without any enforcement: only čl. 42. -/
def ordinaryRent : Dispute := { witness with proceeding := none, during := false, onOccasion := false }

/-- A third person's lawsuit about a movable thing taken in enforcement (ZIP čl. 52): only čl. 45. -/
def movableTaken : Dispute := { witness with subject := .other, propertyCourts := [] }

theorem unsettled : ¬ Settled propertyVenue enforcementVenue ∧ ¬ Settled enforcementVenue propertyVenue :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ordinaryRent) ⟨rfl, by decide⟩ (fun h => h.2.1 rfl))
    (not_moreSpecific_of (t := movableTaken) ⟨rfl, by decide, rfl, rfl⟩ (fun h => h.2 rfl))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The two articles collide wherever both apply and the proceedings are conducted in the area of a court other than those of the property. -/
theorem collide_of (d : Dispute) (hr : d.reviewable = true) (hs : d.subject ≠ .other) (hp : d.proceeding ≠ none) (hd : d.during = true)
    (ho : d.onOccasion = true) (ha : d.appointed = false) (hc : d.proceedingCourt ∉ d.propertyCourts) :
    Collide propertyVenue enforcementVenue d := by
  have hx : ∀ e ∈ [appointment], ¬ e.holds d := by
    intro e he hh
    simp only [List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact Bool.noConfusion (ha.symm.trans hh)
  refine ⟨⟨⟨hr, hs⟩, hx⟩, ⟨⟨hr, hp, hd, ho⟩, hx⟩, ?_⟩
  rintro c ⟨h1, h2⟩
  have h2' : c = d.proceedingCourt := h2
  exact hc (h2' ▸ h1)

/-- **The conflict.** The creditor's lawsuit for the transferred rent (`witness`) is a dispute from a lease of immovable property, so only court 2 may
try it (čl. 42 st. 1); it arises during and because of the enforcement that court 1 conducts, so only court 1 may (čl. 45). -/
theorem conflict : GenuineConflict propertyVenue enforcementVenue :=
  ⟨witness, collide_of witness rfl (by decide) (by decide) rfl rfl rfl (by decide), unsettled⟩

/-- Control: where the proceedings are conducted in the area of a court of the property, as in enforcement on the property itself (ZIP čl. 67,
čl. 202), one court meets both articles. -/
theorem no_collision_if_same_court (d : Dispute) (h : d.proceedingCourt ∈ d.propertyCourts) :
    ¬ Collide propertyVenue enforcementVenue d :=
  fun hc => hc.2.2 d.proceedingCourt ⟨h, rfl⟩

/-- Control: once a higher court has appointed the court for the case, neither article decides it. -/
theorem no_collision_if_appointed (d : Dispute) (h : d.appointed = true) : ¬ Collide propertyVenue enforcementVenue d :=
  not_collide_of_defeated_left ⟨appointment, List.mem_cons_self _ _, h⟩

end BihLaw.Findings.Bih3332CrossCheck
