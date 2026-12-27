import BihLaw.Defeasible

/-!
# BIH-3906: no tax number within seven days: the court dismisses the application (FBiH Zakon o registraciji čl. 74 st. 6) vs it may not turn away an orderly application and proceeds with it of its own motion (state Okvirni zakon čl. 4 st. 1 tač. c)

Formalized in MH-2600.

**The FBiH registration law** ("ZR", čl. 74 as replaced by 85/21):
* st. 1: the court sends 'prijavu za upis osnivanja subjekta upisa i upis dijela subjekta upisa' to the tax authority at once. St. 3: that authority must send the number within one working day, or tell the court why it does not.
* st. 5: without the number in time 'sud neće donijeti rješenje o registraciji'.
* st. 6: 'U slučaju da se porezni identifikacioni broj ne dostavi u roku od sedam dana od dana podnošenja prijave sudu, sud će odbaciti prijavu.' No exception for a failure of the tax authority.

**The state framework law** ("OZ"):
* čl. 4 st. 1 tač. c: 'nadležni registarski sud ne može odbiti uredno podnesenu i dokumentiranu prijavu podnosioca prijave, i po prijemu prijave, po istoj postupa po službenoj dužnosti'.
* čl. 17 st. 3: the notice of the application goes to the tax authority 'radi pribavljanja poreskog identifikacionog broja': getting the number is no task of the applicant, so an application can be orderly without it.
* čl. 20 st. 2: where there are defects the court lets the applicant remove them. The law knows no dismissal of an orderly application.
* čl. 18 st. 3: the decision contains the tax number. So the court cannot register without it; it can keep the application open and press the authority (`Step.keepOpen`), which honours čl. 4.

**'Odbiti' and 'odbaciti'.** ZR uses both ('odbija zahtjev ili odbacuje prijava', čl. 59 st. 5): the first refuses the request, the second dismisses the application unexamined. OZ forbids to 'odbiti … prijavu', the application, and has a second half: the
court 'postupa' on it of its own motion. A dismissal ends the proceedings, so it breaks the second half whatever the first verb means. If čl. 4 only barred a refusal on the merits, nothing would collide (`no_collision_if_only_refusal_barred`).

**Priority.** Two legal orders. OZ čl. 4 st. 1 tač. b and čl. 17 st. 1 leave the procedure to the entities' laws, but within the principles of čl. 4, with which they had to be aligned (čl. 22 st. 3): no clause by which OZ gives way. ZR čl. 1 calls itself
'u skladu sa Okvirnim zakonom' and repeats the principle (čl. 4 st. 1 tač. 3); neither is a clause of precedence.
-/

namespace BihLaw.Findings.Bih3906

open BihLaw

/-- An application at the competent registration court in the Federation. -/
structure Application where
  /-- a business subject in the sense of OZ čl. 3 tač. f -/
  businessSubject : Bool
  /-- for entry of the founding of a subject or of its part (ZR čl. 74 st. 1) -/
  foundingOrPart : Bool
  /-- properly filled in and filed -/
  orderly : Bool
  /-- with all the documents the applicant must attach -/
  documented : Bool
  /-- days from filing to the arrival of the tax number, if it arrived -/
  numberArrived : Option Nat
  /-- days since filing -/
  daysSinceFiling : Nat
  deriving Repr

/-- The court's next step. -/
inductive Step where
  | register
  /-- goes on: asks the tax authority again, waits for the number -/
  | keepOpen
  /-- 'odbiti' -/
  | refuse
  /-- 'odbaciti' -/
  | dismiss
  deriving DecidableEq, Repr

/-- The number came within seven days of filing. -/
def InTime (s : Application) : Prop := ∃ d, s.numberArrived = some d ∧ d ≤ 7

/-- ZR čl. 74 st. 6, second sentence (quoted above). Conditions: an application for a founding or a part, seven days have passed since filing, no number in them. Compliant: dismissal. -/
def dismissal : Norm Application Step :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o registraciji poslovnih subjekata u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 27/05, 68/05, 43/09, 63/14, 32/19 (presuda Ustavnog suda FBiH), 85/21", article := "čl. 74 st. 6" }
    scope := fun s => s.foundingOrPart = true ∧ 7 < s.daysSinceFiling ∧ ¬ InTime s
    deontic := .duty fun _ c => c = .dismiss }

/-- OZ čl. 4 st. 1 tač. c (quoted above). Conditions: a business subject, the application orderly and documented. Compliant: no refusal, and the court proceeds with the application. -/
def officiality : Norm Application Step :=
  { source := { jurisdiction := .state, rank := .law, act := "Okvirni zakon o registraciji poslovnih subjekata u Bosni i Hercegovini",
                gazette := "Službeni glasnik BiH 42/04", article := "čl. 4 st. 1 tač. c" }
    scope := fun s => s.businessSubject = true ∧ s.orderly = true ∧ s.documented = true
    deontic := .duty fun _ c => c ≠ .refuse ∧ (c = .register ∨ c = .keepOpen) }

/-- A complete application to found a company, eight days after filing; the tax authority has sent nothing. -/
def witness : Application := ⟨true, true, true, true, none, 8⟩

theorem not_in_time {s : Application} (h : s.numberArrived = none) : ¬ InTime s :=
  fun ⟨_, hd, _⟩ => Option.noConfusion (h.symm.trans hd)

/-- Witness in words: the founders filed a complete application; the tax authority's system is down and it sends neither the number nor a reason. On the eighth day ZR čl. 74 st. 6 has the court dismiss the application; OZ čl. 4 has it go on with it. -/
theorem conflict : GenuineConflict dismissal officiality :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, not_in_time rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      fun c ⟨h₁, h₂⟩ => by
        have h₁ : c = .dismiss := h₁
        subst h₁
        exact h₂.2.elim (fun h => Step.noConfusion h) (fun h => Step.noConfusion h)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- The number came in time: čl. 74 st. 6 does not apply. -/
theorem no_collision_if_number_in_time (s : Application) (h : InTime s) : ¬ Collide dismissal officiality s :=
  fun hc => hc.1.1.2.2 h

/-- A defective application is not protected by OZ čl. 4. -/
theorem no_collision_if_defective (s : Application) (h : s.orderly = false) : ¬ Collide dismissal officiality s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2.1)

/-- The narrow reading of OZ čl. 4: only a refusal on the merits is barred. -/
def onlyRefusalBarred : Norm Application Step := { officiality with deontic := .duty fun _ c => c ≠ .refuse }

theorem no_collision_if_only_refusal_barred (s : Application) : ¬ Collide dismissal onlyRefusalBarred s :=
  fun h => h.2.2 .dismiss ⟨rfl, fun h => Step.noConfusion h⟩

/-- The other narrow reading: an application is orderly only once the number has come in time. -/
def orderlyNeedsNumber : Norm Application Step :=
  { officiality with scope := fun s => s.businessSubject = true ∧ s.orderly = true ∧ s.documented = true ∧ InTime s }

theorem no_collision_if_orderly_needs_number (s : Application) : ¬ Collide dismissal orderlyNeedsNumber s :=
  fun h => h.1.1.2.2 h.2.1.1.2.2.2

end BihLaw.Findings.Bih3906
