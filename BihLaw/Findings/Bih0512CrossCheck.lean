import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0512, cross-check (MH-616)

Second formalization, written without reading `BihLaw.Findings.Bih0512` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**The texts.**

* Zakon o postupku prinudne naplate indirektnih poreza (ZPPN; Službeni glasnik BiH 89/05, 62/11, the
  Parliamentary Assembly's unofficial consolidated text), čl. 22 (Sankcije i pregled upravnih radnji) st. 2:
  "Protiv naloga za prinudnu naplatu, pisane izjave o zapljeni i odluke o prodaji ne može se uložiti žalba. Protiv
  navedenih upravnih radnji mogu se uložiti prigovori u posebnim slučajevima i okolnostima propisanim u članu 9.
  stav (1), članu 11. stav (3) i članu 14. stav (5) ovog zakona." St. 3: the objection is lodged within 10 days
  "od dana prijema … odluke o prodaji". St. 6: "Izuzetno od stava (2) ovog člana, na rješenja o odbijanju uloženih
  prigovora može se uložiti žalba." Čl. 16 st. 1: the sale of seized property is by auction, tender or direct
  sale under bylaws; st. 2: "Odluka o prodaji može se osporavati samo ako …". Čl. 2 st. 2: the procedure is
  regulated by this law and by "pravilnicima koji se donose u svrhu razrade ovog zakona"; čl. 23 st. 3: the UIO
  issues regulations for carrying it out.
* Pravilnik o provođenju postupka prinudne naplate indirektnih poreza (Službeni glasnik BiH 35/20, never
  amended), čl. 6 st. 2: "Na odluke šefa organizacione jedinice za prinudnu naplatu dozvoljena je žalba osim na
  odluku o zahtjevu za potraživanje prava treće strane propisanu odredbom člana 40. stav (1) ovog Pravilnika."
  Čl. 2 tač. b: "organizacione jedinice za prinudnu naplatu" are the Odsjek in the central office and the groups
  in the regional centres. Čl. 69 st. 1: "Šef organizacione jedinice za prinudnu naplatu izdaje nalog za prodaju
  zaplijenjene imovine …"; st. 4: the order is served on the debtor; st. 6: the sale starts at least 10 days after
  its service. Čl. 5: the procedure follows the ZPIO, the ZPPN, this rulebook and other bylaws.

**Readings.**

1. *The sale order is the law's "odluka o prodaji".* The rulebook's "nalog za prodaju" (čl. 69) is the act by
   which the UIO decides to sell seized property, served on the debtor; the law's "odluka o prodaji" (čl. 16 st. 2,
   čl. 22 st. 2 and 3) is that act. The rulebook has no other act deciding the sale of seized property by auction
   or direct sale (the Director's decision on a public tender, čl. 75 st. 2, is the Director's, not the head's,
   and is not used). The 10-day objection period running from receipt of the decision on sale (ZPPN čl. 22 st. 3)
   matches the 10 days between service of the order and the sale (Pravilnik čl. 69 st. 6).
2. *The sale order is a decision of the head.* Čl. 6 st. 2's "odluke šefa organizacione jedinice za prinudnu
   naplatu" covers every decision the head issues, the sale order of čl. 69 st. 1 included; its only exception is
   the decision on a third-party claim (čl. 40 st. 1), kept apart as an `Exception`.
3. *Permission against prohibition.* "dozvoljena je žalba" allows the debtor to appeal (and requires the appeal
   to be admitted and decided); "ne može se uložiti žalba" rules an appeal out. The conduct is whether an appeal
   against the decision is lodged and admitted. ZPPN čl. 22 st. 6 opens an appeal only against a decision
   rejecting an objection, a different act; it does not reach the sale decision itself and is modelled as a
   separate kind of decision.

**Priority.** A state law and a state bylaw; neither yields (Pravilnik čl. 5 and ZPPN čl. 2 st. 2 list the
sources of the procedure but say nothing on which prevails). Different ranks: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0512CrossCheck

open BihLaw

/-- The kind of act in the enforced-collection procedure. -/
inductive Act where
  /-- the head's order to sell seized property (Pravilnik čl. 69 st. 1), the law's "odluka o prodaji" -/
  | saleOrder
  /-- the head's decision on a third party's claim (Pravilnik čl. 40 st. 1) -/
  | thirdPartyClaim
  /-- a decision rejecting an objection (ZPPN čl. 22 st. 5 and 6) -/
  | objectionRejected
  /-- any other decision of the head -/
  | otherDecision
  deriving Repr, DecidableEq

/-- An act in the enforced collection of indirect taxes against which the debtor wishes to appeal. -/
structure Situation where
  /-- enforced collection of indirect taxes by the UIO (ZPPN čl. 1; Pravilnik čl. 1, čl. 6 st. 1) -/
  enforcedCollection : Bool
  /-- the act was issued by the head of an organisational unit for enforced collection (Pravilnik čl. 2 tač. b) -/
  byHeadOfUnit : Bool
  act : Act
  deriving Repr, DecidableEq

/-- Whether an appeal against the act is lodged and admitted. -/
structure Conduct where
  appeal : Bool
  deriving Repr, DecidableEq

def zppn (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o postupku prinudne naplate indirektnih poreza",
    gazette := "Službeni glasnik BiH 89/05, 62/11", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o provođenju postupka prinudne naplate indirektnih poreza",
    gazette := "Službeni glasnik BiH 35/20", article }

/-- Pravilnik čl. 6 st. 2: "Na odluke šefa organizacione jedinice za prinudnu naplatu dozvoljena je žalba osim na
odluku o zahtjevu za potraživanje prava treće strane propisanu odredbom člana 40. stav (1) ovog Pravilnika."

Conditions encoded: enforced collection of indirect taxes; a decision of the head of an organisational unit for
enforced collection (reading 2: the sale order of čl. 69 st. 1 is one). Permission: the appeal. Exception (the
'osim' clause of the same paragraph): the decision on a third party's claim. No clause on priority. -/
def bylawAppeal : Norm Situation Conduct :=
  { source := pravilnik "čl. 6 st. 2; čl. 69 st. 1",
    scope := fun s => s.enforcedCollection = true ∧ s.byHeadOfUnit = true,
    exceptions := [{ source := pravilnik "čl. 6 st. 2 ('osim na odluku o zahtjevu za potraživanje prava treće strane')",
                     holds := fun s => s.act = .thirdPartyClaim }],
    deontic := .permission fun _ c => c.appeal = true }

/-- ZPPN čl. 22 st. 2: "Protiv naloga za prinudnu naplatu, pisane izjave o zapljeni i odluke o prodaji ne može se
uložiti žalba."

Conditions encoded: enforced collection of indirect taxes; the act is the decision on sale (reading 1: the head's
sale order). Duty: no appeal. The exception of st. 6 concerns decisions rejecting an objection, which are not
decisions on sale, so it never holds here and is not written. No clause on priority. -/
def lawNoAppeal : Norm Situation Conduct :=
  { source := zppn "čl. 22 st. 2",
    scope := fun s => s.enforcedCollection = true ∧ s.act = .saleOrder,
    deontic := .duty fun _ c => c.appeal = false }

/-- The head of the enforcement group of a regional centre issues an order to sell seized property. -/
def witness : Situation :=
  { enforcedCollection := true, byHeadOfUnit := true, act := .saleOrder }

theorem bylaw_applies : bylawAppeal.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [bylawAppeal, List.mem_singleton] at he
  subst he
  intro h
  exact Act.noConfusion h

theorem law_applies : lawNoAppeal.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

/-- The appeal the rulebook allows is the appeal the law rules out. -/
theorem clash : Deontic.Clash bylawAppeal.deontic lawNoAppeal.deontic witness :=
  ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩

theorem unsettled : ¬ Settled bylawAppeal lawNoAppeal ∧ ¬ Settled lawNoAppeal bylawAppeal :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: the head of an organisational unit for enforced collection issues an order to sell seized
property (Pravilnik čl. 69 st. 1). The rulebook allows an appeal against every decision of the head but the one on
a third party's claim (čl. 6 st. 2); the law rules out an appeal against the decision on sale (čl. 22 st. 2). A
law and its bylaw, neither yielding: genuine. -/
theorem conflict : GenuineConflict bylawAppeal lawNoAppeal :=
  ⟨witness, ⟨bylaw_applies, law_applies, clash⟩, unsettled⟩

/-! ## Controls -/

/-- The decision on a third party's claim is excepted from the rulebook's appeal: no collision there. -/
theorem no_collision_third_party :
    ∀ s : Situation, s.act = .thirdPartyClaim → ¬ Collide bylawAppeal lawNoAppeal s := by
  intro s hs ⟨hb, _, _⟩
  exact hb.2 _ (List.mem_singleton.2 rfl) hs

/-- A decision rejecting an objection is not a decision on sale: the law's prohibition does not reach it (st. 6
even allows the appeal). -/
theorem no_collision_objection :
    ¬ Collide bylawAppeal lawNoAppeal { witness with act := .objectionRejected } := by
  intro ⟨_, hl, _⟩
  exact Act.noConfusion hl.1.2

end BihLaw.Findings.Bih0512CrossCheck
