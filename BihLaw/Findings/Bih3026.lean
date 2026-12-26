import BihLaw.Defeasible

/-!
# BIH-3026: international agreements of Srednjobosanski kanton without the consent of the FBiH Parliament: allowed where that Parliament's law waives it (Constitution of the canton čl. 54 st. 1 tač. d) vs its prior consent is always needed (FBiH Constitution čl. V.2 st. 3)

Formalized in MH-2102.

* Ustav Srednjobosanskog kantona čl. 54 st. 1 tač. d: the premier signs 'sporazuma s državama i međunarodnim organizacijama koji stupaju na snagu u Kantonu
  samo ako ih odobri Skupština Kantona, uz prethodnu saglasnost Parlamenta Federacije Bosne i Hercegovine i Parlamentarne skupštine Bosne i Hercegovine, osim
  ako su Skupština Kantona, Parlament Federacije Bosne i Hercegovine, odnosno Parlamentarna skupština Bosne i Hercegovine svojim zakonom predvidjeli da za tu
  vrstu međunarodnih sporazuma nije potrebna takva saglasnost'.
* Ustav Federacije BiH čl. V.2 st. 3: 'Svaki kanton može zaključivati međunarodne sporazume uz prethodnu saglasnost Parlamenta Federacije i Parlamentarne
  skupštine Bosne i Hercegovine, osim sporazuma one vrste za koje po zakonu Parlamentarne skupštine Bosne i Hercegovine njena saglasnost nije potrebna.'
* Ustav Srednjobosanskog kantona čl. 18 tač. n says the same as čl. V.2 st. 3.

**Is a waiver by law a consent in advance?** Read here: no (`conflict`). Čl. V.2 st. 3 knows both things and keeps them apart. An agreement has the
Parliament's 'prethodna saglasnost', or it is of a kind for which 'saglasnost nije potrebna', and the second is laid down for the State's consent only
('njena'). If a law that waives consent were itself consent, that exception would add nothing: the Parliamentary Assembly could reach the same result under
the rule. This is an inference from the words. On the other reading nothing collides (`no_collision_if_waiver_is_consent`).

Modelling choices.
* Situation: an agreement of the canton with a state or an international organisation, and which bodies have by law waived their consent for its kind.
  Conduct: the approvals with which it is concluded and takes effect.
* 'Svojim zakonom … takva saglasnost' is read as each body waiving its own consent. If one could waive another's, the permission would only be wider.
* **Inside the canton's Constitution** čl. 54 st. 1 tač. d covers a part of the agreements of čl. 18 tač. n and prevails as the special rule
  (`settled_within_canton`), so čl. 18 does not remove the permission.
* Čl. V.4 of the federal Constitution (cantonal constitutions must agree with it) says which norm to apply; it does not remove the collision.
-/

namespace BihLaw.Findings.Bih3026

open BihLaw

/-- An agreement of the canton with a state or an international organisation. Each field: that body's law says that for this kind its consent is not needed. -/
structure Agreement where
  assemblyWaives : Bool
  federalParliamentWaives : Bool
  stateAssemblyWaives : Bool
  deriving Repr, DecidableEq

/-- The approvals with which the agreement is concluded and takes effect. -/
structure Approvals where
  cantonAssembly : Bool
  federalParliament : Bool
  stateAssembly : Bool
  deriving Repr, DecidableEq

def cantonConstitution (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .constitution, act := "Ustav Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 1/97, 5/97, 6/97, 2/98, 7/98 – ispravka, 8/98, 10/2000, 8/03, 2/04, 14/04",
    article := article }

def federalSource : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article := "čl. V.2 st. 3" }

/-- Čl. 54 st. 1 tač. d, its 'osim ako' for the Parliament of the Federation (quoted above). Condition encoded: that Parliament has waived its consent by its own
law. Allowed: the agreement takes effect with the approval of the canton's Assembly and the State's consent, each unless waived. -/
def cantonAllows : Norm Agreement Approvals :=
  { source := cantonConstitution "čl. 54 st. 1 tač. d"
    scope := fun a => a.federalParliamentWaives = true
    deontic := .permission fun a c =>
      (a.assemblyWaives = true ∨ c.cantonAssembly = true) ∧ (a.stateAssemblyWaives = true ∨ c.stateAssembly = true) }

/-- Čl. V.2 st. 3 (quoted above). Every agreement of a canton: the federal Parliament's prior consent, and the State's unless a law of the State waives it. -/
def federalRequires : Norm Agreement Approvals :=
  { source := federalSource
    scope := fun _ => True
    deontic := .duty fun a c => c.federalParliament = true ∧ (a.stateAssemblyWaives = true ∨ c.stateAssembly = true) }

/-- Čl. 18 tač. n of the canton's Constitution: the same rule. -/
def cantonCompetence : Norm Agreement Approvals :=
  { federalRequires with source := cantonConstitution "čl. 18 tač. n" }

/-- An agreement of a kind for which only the federal Parliament has waived its consent. -/
def witness : Agreement := { assemblyWaives := false, federalParliamentWaives := true, stateAssemblyWaives := false }

/-- An agreement for which nobody has waived anything. -/
def ordinary : Agreement := { assemblyWaives := false, federalParliamentWaives := false, stateAssemblyWaives := false }

/-- Approved by the canton's Assembly and the Parliamentary Assembly of BiH only. -/
def withoutFederal : Approvals := { cantonAssembly := true, federalParliament := false, stateAssembly := true }

/-- A law of the Federation says that for agreements on cultural cooperation the consent of its Parliament is not needed. The canton concludes one with the
approval of its Assembly and the State's consent. Čl. 54 lets it take effect; čl. V.2 st. 3 asks for the federal Parliament's consent, which was not given. -/
theorem conflict : GenuineConflict cantonAllows federalRequires :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    ⟨withoutFederal, ⟨Or.inr rfl, Or.inr rfl⟩, fun h => Bool.noConfusion h.1⟩⟩,
   unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Inside the canton's Constitution čl. 54 st. 1 tač. d is the special rule. -/
theorem settled_within_canton : Settled cantonAllows cantonCompetence :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ordinary, trivial, fun h => Bool.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. V.2 st. 3 on the reading not taken: a law by which the federal Parliament waives its consent counts as that consent, given in advance. -/
def federalWaiverIsConsent : Norm Agreement Approvals :=
  { federalRequires with
    deontic := .duty fun a c =>
      (a.federalParliamentWaives = true ∨ c.federalParliament = true) ∧ (a.stateAssemblyWaives = true ∨ c.stateAssembly = true) }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_waiver_is_consent (a : Agreement) : ¬ Collide cantonAllows federalWaiverIsConsent a :=
  fun hc => hc.2.2.elim fun _ h => h.2 ⟨Or.inl hc.1.1, h.1.2⟩

end BihLaw.Findings.Bih3026
