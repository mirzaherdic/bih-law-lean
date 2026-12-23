import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0681: consent to the appointment of the director of a municipal health institution when the municipal head gives none within 30 days: given by the municipal or city council (TK Zakon o zdravstvenoj zaštiti čl. 62 st. 4) vs the board appoints only with the municipal head's prior consent (FBiH Zakon o zdravstvenoj zaštiti čl. 66 st. 5)

Formalized in MH-739. Закон о здравственој заштити Тузланског кантона (Službene novine Tuzlanskog kantona 12/25, 2/26;
12/25 with 2/26 applied in `corpus/`, which does not touch čl. 62; in force 21 August 2025, čl. 223). Zakon o
zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13; 75/13 replaces only čl. 53).

Why both texts govern the case. The federal law governs health care in the whole Federation (čl. 1) and its čl. 66 st. 5
the director of an institution 'čiji je osnivač opština'. The cantonal law governs health care in the canton (čl. 1) and
its čl. 62 st. 4 the director of an institution founded by a unit of local self-government (JLS). Its first sentence
repeats the federal rule; the second, printed unnumbered after it, hands the consent to the council.

What the cantonal sentence permits. St. 2 gives the appointment to the board, st. 4 asks for the consent; when the head
'не достави сагласност' within 30 days of the request, 'сагласност даје општинско/градско вијеће'. With the council's
consent the board may then appoint without the head's: a permission. A head who refuses within the 30 days also has not
delivered a consent, so the words cover silence and refusal alike.

The reading of 'uz prethodnu saglasnost opštinskog načelnika' (`Reading`).
* `condition` (taken): without the head's consent the board may not appoint. That is what a prior consent is, and the
  federal law is not silent on what follows when no director can be appointed: čl. 67 st. 1 has the board name an acting
  director after 60 days from the end of the competition, for at most six months (st. 2). It gives no one else the
  consent.
* `silenceGap`: the federal provision does not regulate a head who does not answer. Then nothing collides while he is
  silent (`no_collision_gap_silent`), but the collision stands where he **refuses** and the council consents in his place
  (`conflict_gapReading`): that case the federal law regulates on any reading.

Why no reconciling rule decides. Two legal orders (`unsettled_of_order_ne`); neither article defers to the other's law
(federal čl. 66 st. 1 'u skladu sa zakonom' is about the public notice). No priority clause of the Constitution is
encoded, as in BIH-0460 and BIH-0462.

Modelling choices.
* Conduct: whether the board appoints the selected candidate (`true`).
* `selectedLawfully` stands for the conditions both laws set alike (public notice, čl. 62 st. 1 / 66 st. 1;
  qualifications, st. 5 / 6 and st. 7 / 9). It is a condition of the cantonal permission only: the federal prohibition of
  appointing without the head's consent holds for any candidate.
* The federal text says 'opština'; a city is left out of the model. The witness is a municipality.
-/

namespace BihLaw.Findings.Bih0681

open BihLaw

/-- Who founded the health institution (cantonal čl. 62 st. 3–4, federal čl. 66 st. 3–5). -/
inductive Founder where
  | cantonAndFederation
  | canton
  | municipality
  deriving DecidableEq, Repr

/-- What the municipal head did with the board's request for consent, up to the board's decision; the 30 days of cantonal
čl. 62 st. 4 have run. -/
inductive HeadAnswer where
  | consented
  | refused
  | silent
  deriving DecidableEq, Repr

/-- The board of a health institution in Tuzlanski kanton is about to appoint a director. -/
structure Case where
  founder : Founder
  /-- The candidate was chosen on a public notice and meets the conditions of both laws. -/
  selectedLawfully : Bool
  headAnswer : HeadAnswer
  /-- The municipal council gave its consent after the 30 days. -/
  councilConsented : Bool
  deriving Repr

/-- Two readings of federal 'uz prethodnu saglasnost opštinskog načelnika'. -/
inductive Reading where
  /-- No appointment without the head's consent. -/
  | condition
  /-- The provision does not regulate a head who does not answer. -/
  | silenceGap
  deriving DecidableEq, Repr

/-- Cantonal law čl. 62 st. 4: "Директора здравствене установе чији је оснивач ЈЛС именује управни одбор здравствене
установе, уз претходну сагласност градоначелника/начелника. Уколико начелник/градоначелник не достави сагласност управном
одбору у року од 30 дана од дана тражења сагласности, сагласност даје општинско/градско вијеће."

Conditions encoded: founded by a municipality; a lawfully selected candidate; the head has not given consent within the
30 days; the council has. Allowed: the board appoints. -/
def cantonal : Norm Case Bool :=
  { source :=
      { jurisdiction := .canton "Tuzlanski", rank := .law,
        act := "Закон о здравственој заштити Тузланског кантона",
        gazette := "Službene novine Tuzlanskog kantona 12/25, 2/26", article := "čl. 62 st. 4" }
    scope := fun s => s.founder = .municipality ∧ s.selectedLawfully = true ∧ s.headAnswer ≠ .consented ∧
      s.councilConsented = true
    deontic := .permission fun _ c => c = true }

/-- Federal law čl. 66 st. 5: "Direktora zdravstvene ustanove čiji je osnivač opština, imenuje upravni odbor zdravstvene
ustanove, uz prethodnu saglasnost opštinskog načelnika."

Conditions encoded: founded by a municipality; on the reading `silenceGap` also that the head has answered. Compliant: the
board appoints only if the head has consented. -/
def federal (r : Reading) : Norm Case Bool :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
        gazette := "Službene novine Federacije BiH 46/10, 75/13", article := "čl. 66 st. 5" }
    scope := fun s => s.founder = .municipality ∧ (r = .silenceGap → s.headAnswer ≠ .silent)
    deontic := .duty fun s c => c = true → s.headAnswer = .consented }

/-- Witness: a municipal dom zdravlja; the head has not answered, the council has consented. -/
def witness : Case :=
  { founder := .municipality, selectedLawfully := true, headAnswer := .silent, councilConsented := true }

/-- The same with a head who refused. -/
def refusalWitness : Case := { witness with headAnswer := .refused }

/-- Wherever both govern they clash: the appointment the canton allows lacks the head's consent. -/
theorem collide_of (r : Reading) (s : Case) (hc : cantonal.scope s) (hf : (federal r).scope s) :
    Collide cantonal (federal r) s :=
  ⟨Norm.applies_of_no_exceptions rfl hc, Norm.applies_of_no_exceptions rfl hf,
    true, rfl, fun h => hc.2.2.1 (h rfl)⟩

/-- The witness in words: the board of a dom zdravlja founded by a municipality of Tuzlanski kanton selects a director
after a public notice and asks the municipal head for consent; the head does not answer within 30 days, and the municipal
council gives the consent. Under cantonal čl. 62 st. 4 the board may appoint the director; under federal čl. 66 st. 5 it
may not, as the head has not consented. The norms are of two legal orders and neither yields. -/
theorem conflict : GenuineConflict cantonal (federal .condition) :=
  ⟨witness, collide_of _ _ ⟨rfl, rfl, HeadAnswer.noConfusion, rfl⟩ ⟨rfl, fun h => Reading.noConfusion h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Even if the federal law leaves the head's silence unregulated, the norms collide where he refuses and the council
consents in his place. -/
theorem conflict_gapReading : GenuineConflict cantonal (federal .silenceGap) :=
  ⟨refusalWitness, collide_of _ _ ⟨rfl, rfl, HeadAnswer.noConfusion, rfl⟩ ⟨rfl, fun _ => HeadAnswer.noConfusion⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On that reading nothing collides while the head is silent. -/
theorem no_collision_gap_silent (s : Case) (h : s.headAnswer = .silent) :
    ¬ Collide cantonal (federal .silenceGap) s :=
  fun ⟨_, ⟨⟨_, hf⟩, _⟩, _⟩ => hf rfl h

/-- Control: with the head's consent the cantonal fallback does not govern and nothing collides. -/
theorem no_collision_consented (r : Reading) (s : Case) (h : s.headAnswer = .consented) :
    ¬ Collide cantonal (federal r) s :=
  fun ⟨⟨⟨_, _, hn, _⟩, _⟩, _⟩ => hn h

end BihLaw.Findings.Bih0681
