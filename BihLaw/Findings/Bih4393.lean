import BihLaw.Defeasible

/-!
# BIH-4393: a decision contrary to the social protection law of Tuzlanski kanton: void, or annulled and sent back

Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom, 18/23 (second consolidated text), 7/24.

* čl. 94 st. 1, 2: 'Rješenje o priznatom pravu doneseno suprotno odredbama ovog zakona, ništavo je.' 'Rješenje se oglašava ništavim u skladu sa odredbama
  Zakona o upravnom postupku.'
* čl. 100 st. 1, 2: 'Ministarstvo će, na osnovu ukazane potrebe, vršiti reviziju rješenja o priznatim pravima iz ovog zakona.' 'U vršenju revizije Ministarstvo
  stavlja na prvostepeno rješenje zabilješku da je revizija izvršena i da je rješenje u skladu sa zakonom ili ukida, odnosno poništava i vraća prvostepeno
  rješenje na ponovno odlučivanje, ako rješenje nije u skladu sa zakonom.'

FBiH Zakon o upravnom postupku ("ZUP"), for the words used: a decision is declared void also for an irregularity 'koja je po nekoj izričitoj zakonskoj odredbi predviđena
kao razlog ništavosti' (čl. 264 tač. 5), at any time, by the body that made it or the second-instance body (čl. 265 st. 1, 3), here the Ministry (čl. 91 st. 2). Annulment
and voidness both undo the effects already produced, revocation ('ukidanje') does not (čl. 266 st. 1, 2).

**One fate.** A decision declared void is not sent back as annulled, and one annulled or revoked is no longer there to be declared void. The conduct is the one thing done
with the decision.

**Conditions.** Čl. 94 covers every decision that grants a right contrary to *this law*, whoever made it and in whatever proceeding it comes up. Čl. 100 covers only
first-instance decisions in the review, but every breach of 'zakon', also of ZUP. So the conditions cross and *specialis* orders nothing; one act, so *posterior* does
not either.

**Readings not taken; each removes the conflict, and no words decide between them.**
* Compared for the shared breach alone, čl. 100 is the narrower rule and prevails (`settled_if_compared_by_breach`).
* Čl. 94 st. 2 sends the declaration to a proceeding of its own under ZUP, outside the review (`apart_if_separate_proceedings`). For it: ZUP čl. 265 st. 1 says 'može', and
  čl. 94 then keeps all cases outside the review.
* Annulment with its full effect back in time is enough for čl. 94 (`apart_if_annulment_suffices`).
-/

namespace BihLaw.Findings.Bih4393

open BihLaw

/-- A decision of an authority under the law. -/
structure Decision where
  /-- It grants a right under this law. -/
  grantsRight : Bool
  /-- A centre for social work made it in the first instance. -/
  firstInstance : Bool
  /-- It is contrary to a provision of this law. -/
  contraryToThisLaw : Bool
  /-- It is contrary to another law, such as the one on the procedure. -/
  contraryToOtherLaw : Bool
  /-- The Ministry has it before it in the review of čl. 100. -/
  inReview : Bool
  deriving Repr

/-- What is done with the decision. -/
inductive Fate where
  /-- a note that it is in accordance with the law -/
  | confirmed
  /-- 'poništava i vraća' -/
  | annulledAndReturned
  /-- 'ukida i vraća' -/
  | revokedAndReturned
  /-- 'oglašava se ništavim' -/
  | declaredVoid
  deriving Repr, DecidableEq

def lawSource (art : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom",
    gazette := "Službene novine Tuzlanskog kantona 18/23 – drugi prečišćeni tekst, 7/24", article := art }

/-- Čl. 94 st. 1, 2 (quoted above). Conditions: the decision grants a right and is contrary to this law. Compliant: it is declared void. -/
def voidness : Norm Decision Fate :=
  { source := lawSource "čl. 94"
    scope := fun d => d.grantsRight = true ∧ d.contraryToThisLaw = true
    deontic := .duty fun _ f => f = .declaredVoid }

/-- Čl. 100 st. 1, 2 (quoted above). Conditions: a first-instance decision granting a right, in the review, not in accordance with the law. Compliant: it
is annulled or revoked and sent back. -/
def review : Norm Decision Fate :=
  { source := lawSource "čl. 100 st. 2"
    scope := fun d => d.grantsRight = true ∧ d.firstInstance = true ∧ d.inReview = true ∧
      (d.contraryToThisLaw = true ∨ d.contraryToOtherLaw = true)
    deontic := .duty fun _ f => f = .annulledAndReturned ∨ f = .revokedAndReturned }

def witness : Decision :=
  { grantsRight := true, firstInstance := true, contraryToThisLaw := true, contraryToOtherLaw := false, inReview := true }

/-- A void decision met outside the review, such as one of the second instance. -/
def outsideReview : Decision :=
  { grantsRight := true, firstInstance := false, contraryToThisLaw := true, contraryToOtherLaw := false, inReview := false }

/-- A decision in the review whose only fault is one of procedure. -/
def proceduralBreach : Decision :=
  { grantsRight := true, firstInstance := true, contraryToThisLaw := false, contraryToOtherLaw := true, inReview := true }

/-- The witness in words: a centre grants the permanent allowance to a household above the income limit of čl. 13; the Ministry reviews the decision. Čl. 94 has it
declared void, čl. 100 st. 2 has it annulled or revoked and sent back. Each rule has cases of its own (`outsideReview`, `proceduralBreach`), and no clause orders them. -/
theorem conflict : GenuineConflict voidness review := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, Or.inl rfl⟩, ?_⟩, ?_⟩
  · intro f ⟨h1, h2⟩
    have h1 : f = .declaredVoid := h1
    subst h1
    rcases h2 with h | h <;> cases h
  · refine unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    · exact not_moreSpecific_of (t := outsideReview) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1)
    · exact not_moreSpecific_of (t := proceduralBreach) ⟨rfl, rfl, rfl, Or.inr rfl⟩ (fun h => Bool.noConfusion h.2)

/-- Čl. 100 compared for breaches of this law alone: a reading **not** taken. -/
def reviewOfThisLaw : Norm Decision Fate :=
  { review with scope := fun d => d.grantsRight = true ∧ d.firstInstance = true ∧ d.inReview = true ∧ d.contraryToThisLaw = true }

/-- On that reading the rule on the review is the special one and prevails. -/
theorem settled_if_compared_by_breach : Settled reviewOfThisLaw voidness :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.2.2⟩, outsideReview, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 94 with the declaration left to a proceeding of its own under ZUP: a reading **not** taken. -/
def voidnessOutsideReview : Norm Decision Fate :=
  { voidness with exceptions := [{ source := lawSource "čl. 94 st. 2", holds := fun d => d.inReview = true }] }

/-- On that reading the two never meet. -/
theorem apart_if_separate_proceedings (d : Decision) : ¬ Collide voidnessOutsideReview review d :=
  fun ⟨ha, hb, _⟩ => ha.2 _ (List.mem_singleton.2 rfl) hb.1.2.2.1

/-- Čl. 94 met also by an annulment, which undoes the same effects (ZUP čl. 266 st. 1): a reading **not** taken. -/
def voidnessInEffect : Norm Decision Fate :=
  { voidness with deontic := .duty fun _ f => f = .declaredVoid ∨ f = .annulledAndReturned }

/-- On that reading the Ministry that annuls and sends back honours both. -/
theorem apart_if_annulment_suffices (d : Decision) : ¬ Collide voidnessInEffect review d :=
  fun ⟨_, _, h⟩ => h .annulledAndReturned ⟨Or.inr rfl, Or.inl rfl⟩

end BihLaw.Findings.Bih4393
