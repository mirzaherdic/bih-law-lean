import BihLaw.Findings.Bih2125

/-!
# BIH-2131 (rejected): the first-instance body for the permanent allowance in Kanton Sarajevo

* FZ (the federal law, `Bih2125.federal`) čl. 22 st. 2: 'Pravo na pomoć iz stava 1. ovog člana ostvaruje se kod nadležnog organa općine na čijem području lice i
  porodica imaju prebivalište.' Čl. 3 st. 1: 'Djelatnost socijalne zaštite … obavljaju ustanove socijalne zaštite ili općinska služba za upravu.' Čl. 48 st. 5: the
  'centar za socijalni rad' is such an institution; čl. 49 st. 1: its founding and work 'uređuje se propisom kantona'.
* KZ (the law of Kanton Sarajevo, `Bih2125.cantonal`) čl. 4 st. 1: 'Poslove iz oblasti socijalne zaštite u prvom stepenu obavlja Javna ustanova "Kantonalni centar
  za socijalni rad" … putem službi socijalne zaštite'. Čl. 79 st. 2: 'Centar vrši neposrednu socijalnu zaštitu putem službi koje se osnivaju za područje općina
  udruženih u Kanton ili službi u sjedištu Centra.' Čl. 81: it decides at first instance on requests within its competence.

**The reading taken.** FZ čl. 22 st. 2 says where the right is claimed: with the body competent for the municipality of residence. It does not say that this body must
be one of the municipality. Grounds:

* FZ čl. 3 st. 1 lets the institutions carry out social protection in place of the municipal service, and čl. 48 and 49 leave the centres to the canton; a centre
  founded by the canton could not do that work if čl. 22 kept the allowance for a municipal service;
* FZ čl. 42 st. 1 has a centre decide on another right of the same chapter, also by the place of residence;
* the federal law 60/23 čl. 12 st. 6 uses nearly the same words for both: 'centar za socijalni rad ili nadležna općinska služba za upravu (u daljnjem tekstu: nadležni
  općinski organ)', and 13/25 čl. 27 st. 1 has both decide 'prema mjestu prebivališta'.

This is an inference from the law's own articles; no clause says it. Read word for word, a cantonal institution is no body of the municipality and the two would collide
(`conflict_if_body_of_municipality`).
-/

namespace BihLaw.Findings.Bih2131

open BihLaw
open BihLaw.Findings.Bih2125 (federal cantonal)

/-- A person who claims the permanent allowance. -/
structure Claim where
  /-- The municipality of residence, by number. -/
  residence : Nat
  /-- That municipality is in Kanton Sarajevo. -/
  inCanton : Bool
  /-- Barred from the rights of the federal law (FZ čl. 7 st. 1, 2, 4). -/
  barredByArt7 : Bool

inductive Body where
  /-- A service of a municipality's administration. -/
  | municipalService
  /-- The Centre of Kanton Sarajevo through its service. -/
  | cantonalCentre
  deriving DecidableEq, Repr

/-- Who decides on the claim at first instance, and for which municipality that body or service is competent. -/
structure Handling where
  body : Body
  area : Nat

/-- What 'nadležni organ općine' in FZ čl. 22 st. 2 means. -/
inductive Words where
  /-- The body competent for the municipality: its service or a centre for social work (FZ čl. 3 st. 1). -/
  | competentForMunicipality
  /-- Only a body of the municipality itself. -/
  | bodyOfMunicipality

/-- FZ čl. 22 st. 2 (quoted above). It governs every claim to the allowance. Exception: FZ čl. 7. Compliant: a body competent for the municipality of residence
decides, of the kind `w` allows. -/
def atResidence (w : Words) : Norm Claim Handling :=
  { source := federal "čl. 22 st. 2"
    scope := fun _ => True
    exceptions := [{ source := federal "čl. 7 st. 1, 2, 4", holds := fun s => s.barredByArt7 = true }]
    deontic := .duty fun s a => a.area = s.residence ∧ match w with
      | .competentForMunicipality => True
      | .bodyOfMunicipality => a.body = .municipalService }

/-- KZ čl. 4 st. 1 with čl. 81 (quoted above). Condition encoded: residence in the canton. Compliant: the Centre decides, through a service. -/
def centreDecides : Norm Claim Handling :=
  { source := cantonal "čl. 4 st. 1"
    scope := fun s => s.inCanton = true
    deontic := .duty fun _ a => a.body = .cantonalCentre }

/-- The Centre's service for the municipality of residence decides: both are honoured, in every situation. -/
theorem compatible (s : Claim) : ¬ Collide (atResidence .competentForMunicipality) centreDecides s :=
  fun ⟨_, _, hc⟩ => hc ⟨.cantonalCentre, s.residence⟩ ⟨⟨rfl, trivial⟩, rfl⟩

theorem not_genuine : ¬ GenuineConflict (atResidence .competentForMunicipality) centreDecides :=
  fun ⟨s, hc, _⟩ => compatible s hc

/-- Control, the reading not taken: if only a body of the municipality itself were meant, the two laws would collide for every resident of the canton. -/
theorem conflict_if_body_of_municipality : GenuineConflict (atResidence .bodyOfMunicipality) centreDecides := by
  refine ⟨⟨1, true, false⟩, ⟨⟨trivial, ?_⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  · intro e h
    cases List.mem_singleton.1 h
    simp
  · intro a ⟨h1, h2⟩
    cases h1.2.symm.trans h2

end BihLaw.Findings.Bih2131
