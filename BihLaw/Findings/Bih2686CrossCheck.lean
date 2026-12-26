import BihLaw.Findings.Bih2685CrossCheck

/-!
# BIH-2686, cross-check (MH-2340)

Second, independent formalization, written from the claim and the articles in `corpus/` only.

A civil servant in Kanton 10 is prosecuted for an offence committed in office that is punishable by at most five years of prison.
The criminal procedure law of the Federation (ZKP) čl. 19, the situation and the conduct are those of `Bih2685CrossCheck`.
-/

namespace BihLaw.Findings.Bih2686CrossCheck

open BihLaw.Findings.Bih2685CrossCheck (Case Conduct zkp19 sourceZKP suspendedAtOnce clash zkp19_applies)

/-- Zakon o državnim službenicima i namještenicima (Kanton 10) čl. 75 st. 1 tač. a: "Ako se pokrene kazneni postupak rukovoditelj
tijela državne službe dužan je državnog službenika odmah suspendirati u slučajevima ako se: a) protiv državnog službenika pokrene
kazneni postupak za kazneno djelo počinjeno u obavljanju službene dužnosti; i/ili b) državni službenik nalazi u pritvoru."

Unlike the law of Županija Zapadnohercegovačka it does not refer to the article on proceedings about the facts of a disciplinary case
(čl. 74), so that is no condition. The servant is one of čl. 1 st. 3; čl. 1 st. 2 and čl. 112 give way to a special law on the status of
servants in local self-government and other bodies (`specialStatute`). Čl. 2 and 62 send to other laws only for questions this law does not
regulate, so the norm does not yield to the criminal procedure law. (Čl. 98 applies the rule to 'namještenici' too; the claim is
about civil servants.) -/
def hbz75 (n : Nat) : Norm Case Conduct where
  source :=
    { jurisdiction := .canton "10", rank := .law
      act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Hercegbosanskoj županiji"
      gazette := "Narodne novine Hercegbosanske županije 1/14, 5/16, 1/22, 10/22"
      article := "čl. 75 st. 1 tač. a" }
  enacted := 20140121
  scope s := s.civilServant = true ∧ s.specialStatute = false ∧ s.openedOn.isSome = true ∧ s.inOffice = true
  deontic := .duty (suspendedAtOnce n)

/-- The servant of `Bih2685CrossCheck.witness`, here without disciplinary proceedings, which this law does not ask for. -/
def witness : Case := { Bih2685CrossCheck.witness with sameFactsAsDisciplinary := false }

/-- **The conflict**, for every length of 'odmah'. An indictment for negligent disclosure of an official secret (KZ FBiH čl. 388 st. 4:
a fine or prison up to three years) is confirmed and there is no judgment. The head must suspend the servant now (čl. 75 st. 1 tač. a); that consequence
of the proceedings may begin only with a convicting judgment (ZKP čl. 19, second sentence). The norms belong to two legal orders and
neither gives way in its words, so nothing settles them. -/
theorem conflict (n : Nat) : GenuineConflict (hbz75 n) zkp19 := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, rfl, rfl⟩, by intro e he; cases he⟩, zkp19_applies rfl rfl rfl rfl, ?_⟩, ?_⟩
  · exact clash (o := 0) rfl (by decide) (by intro e he; cases he)
  · exact unsettled_of_order_ne (by simp [hbz75, zkp19, sourceZKP]) (by simp [hbz75]) (by simp [zkp19])

end BihLaw.Findings.Bih2686CrossCheck
