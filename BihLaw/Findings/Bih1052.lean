import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1052 (rejected): losses of the Zeničko-dobojski kanton health insurance institute from objective circumstances: budget funds 'mogu se koristiti kao pomoć za pokriće gubitaka' (ZDK Zakon o osnivanju javne ustanove Kantonalni zavod za zdravstveno osiguranje čl. 12 st. 2), and the losses 'se pokrivaju iz budžeta kantona … u iznosu koji nedostaje' (FBiH Zakon o zdravstvenom osiguranju čl. 108)

Formalized in MH-917. The cantonal law still governs (`BihLaw.Findings.Bih1050`, on federal čl. 128).

**Does 'mogu se koristiti' leave the canton free not to cover the loss? No.** It opens a source of money for a purpose, under
a condition (`Reading.opensSource`).
* Its subject is the money, not the canton: 'Sredstva budžeta Kantona mogu se koristiti kao pomoć za pokriće gubitaka'. It
  says what budget funds may be spent on, and only 'ukoliko Vlada utvrdi' the objective circumstances. It does not say that
  the Government decides whether, or how much, to cover.
* The act uses the words so elsewhere: the reserve 'mogu biti korištena za komercijalne pozajmice' (čl. 20) names a
  permitted use of a fund.
* The federal law writes both kinds of sentence side by side: other sources, the cantonal budget among them, 'mogu se
  osiguravati' (čl. 13 st. 5), and čl. 108 commands the cover. There the first plainly does not weaken the second.
Covering the whole loss therefore honours both laws in every case (`compatible`). BIH-0152 ('Fond može platiti') and BIH-0971
(the use of the reserve) were decided the same way.

**The other reading**, kept for the reader: as a discretion whether and how far to cover, čl. 12 st. 2 would collide with the
federal duty (`literal_genuine`).

BIH-0970 (Tuzlanski kanton) differs: that law itself orders the cover and limits its amount to the available funds.
-/

namespace BihLaw.Findings.Bih1052

open BihLaw

/-- A loss of the cantonal institute. -/
structure Loss where
  /-- The amount that is missing (KM). -/
  missing : Nat
  /-- The cantonal Government has established that the loss arose from objective circumstances. -/
  objectiveEstablished : Bool
  deriving Repr

/-- What the cantonal budget pays towards the loss (KM). -/
structure Cover where
  paid : Nat
  deriving Repr

/-- What 'mogu se koristiti' says. -/
inductive Reading where
  /-- Budget money may go to this purpose, on the Government's finding only; whether it must is left to other rules. -/
  | opensSource
  /-- The canton is free to cover the loss, a part of it, or nothing. -/
  | discretion
  deriving DecidableEq, Repr

/-- ZDK čl. 12 st. 2: "Sredstva budžeta Kantona mogu se koristiti kao pomoć za pokriće gubitaka, ukoliko Vlada utvrdi da su
nastali iz objektivnih okolnosti." On `.opensSource`: budget money goes to a loss only on the Government's finding. On
`.discretion`: after the finding, any cover up to the loss is allowed, none included. -/
def cantonal (r : Reading) : Norm Loss Cover :=
  { source :=
      { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
        act := "Zakon o osnivanju javne ustanove Kantonalni zavod za zdravstveno osiguranje",
        gazette := "Službene novine Zeničko-dobojskog kantona 11/97, 2/98, 11/98",
        article := "čl. 12 st. 2" }
    enacted := 19970826
    scope := fun s => 0 < s.missing
    deontic := match r with
      | .opensSource => .duty fun s c => 0 < c.paid → s.objectiveEstablished = true
      | .discretion => .permission fun s c => s.objectiveEstablished = true ∧ c.paid ≤ s.missing }

/-- FBiH čl. 108: "Ukoliko vlada kantona utvrdi da su gubici kantonalnog zavoda osiguranja nastali iz objektivnih
okolnosti, gubici se pokrivaju iz budžeta kantona kao pomoć za likvidnost u iznosu koji nedostaje." Conditions: a loss and
the Government's finding. Compliant: the budget covers the missing amount. -/
def federal : Norm Loss Cover :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju",
        gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22",
        article := "čl. 108" }
    enacted := 19980102
    scope := fun s => 0 < s.missing ∧ s.objectiveEstablished = true
    deontic := .duty fun s c => c.paid = s.missing }

/-- The candidate is no conflict: covering the whole loss is a use of budget money that čl. 12 st. 2 opens. -/
theorem compatible : ¬ GenuineConflict (cantonal .opensSource) federal := by
  intro ⟨s, ⟨_, hf, h⟩, _⟩
  exact h ⟨s.missing⟩ ⟨fun _ => hf.1.2, rfl⟩

/-- For the record: read as a discretion, čl. 12 st. 2 would allow leaving a loss of 1 000 000 KM uncovered. -/
theorem literal_genuine : GenuineConflict (cantonal .discretion) federal := by
  refine ⟨⟨1000000, true⟩, ⟨Norm.applies_of_no_exceptions rfl (by decide : 0 < 1000000),
    Norm.applies_of_no_exceptions rfl ⟨(by decide : 0 < 1000000), rfl⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  refine ⟨⟨0⟩, ⟨rfl, Nat.zero_le _⟩, ?_⟩
  intro h
  have h' : (0 : Nat) = 1000000 := h
  omega

end BihLaw.Findings.Bih1052
