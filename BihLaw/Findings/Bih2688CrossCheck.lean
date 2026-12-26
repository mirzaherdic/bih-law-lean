import BihLaw.Findings.Bih2685CrossCheck

/-!
# BIH-2688, cross-check (MH-2340)

Second, independent formalization, written from the claim and the articles in `corpus/` only.

A civil servant in Bosansko-podrinjski kanton Goražde is prosecuted for an offence committed in office that is punishable by at most
five years of prison.
The criminal procedure law of the Federation (ZKP) čl. 19, the situation and the conduct are those of `Bih2685CrossCheck`.
-/

namespace BihLaw.Findings.Bih2688CrossCheck

open BihLaw.Findings.Bih2685CrossCheck (Case Conduct zkp19 sourceZKP suspendedAtOnce clash zkp19_applies)

/-- Закон о државној служби (БПК Горажде) čl. 61 st. 1 tač. a: "Ако се против државног службеника покрене кривични поступак, руководилац
органа државне службе дужан је државног службеника одмах суспендовати у случају кад се: а) против државног службеника покрене кривични
поступак за кривично дјело почињено у обављању службене дужности, б) државни службеник налази у притвору."

Items а and б are read as two cases, each enough alone: the paragraph lists cases without 'и' between them, and an offence in office
is no condition of detention nor detention of such an offence. The law does not ask for a disciplinary case about the same facts (čl. 60 is not
referred to). The servant is one of čl. 2; čl. 71 gives way to a special law on other bodies (`specialStatute`). Čl. 48 sends to
other laws 'осим ако овим Законом није другачије утврђено', so the norm does not yield to the criminal procedure law. -/
def bpk61 (n : Nat) : Norm Case Conduct where
  source :=
    { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
      act := "Закон о државној служби у Босанско-подрињском кантону Горажде"
      gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 3/18, 6/20, 5/24"
      article := "čl. 61 st. 1 tač. a" }
  enacted := 20180214
  scope s := s.civilServant = true ∧ s.specialStatute = false ∧ s.openedOn.isSome = true ∧ s.inOffice = true
  deontic := .duty (suspendedAtOnce n)

/-- The servant of `Bih2685CrossCheck.witness`, here without disciplinary proceedings, which this law does not ask for. -/
def witness : Case := { Bih2685CrossCheck.witness with sameFactsAsDisciplinary := false }

/-- **The conflict**, for every length of 'одмах'. An indictment for negligent disclosure of an official secret (KZ FBiH čl. 388 st. 4:
a fine or prison up to three years) is confirmed and there is no judgment. The head must suspend the servant now (čl. 61 st. 1 tač. a); that consequence
of the proceedings may begin only with a convicting judgment (ZKP čl. 19, second sentence). The norms belong to two legal orders and
neither gives way in its words, so nothing settles them. -/
theorem conflict (n : Nat) : GenuineConflict (bpk61 n) zkp19 := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, rfl, rfl⟩, by intro e he; cases he⟩, zkp19_applies rfl rfl rfl rfl, ?_⟩, ?_⟩
  · exact clash (o := 0) rfl (by decide) (by intro e he; cases he)
  · exact unsettled_of_order_ne (by simp [bpk61, zkp19, sourceZKP]) (by simp [bpk61]) (by simp [zkp19])

end BihLaw.Findings.Bih2688CrossCheck
