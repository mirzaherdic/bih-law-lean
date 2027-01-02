import BihLaw.Defeasible

/-!
# BIH-4395: a cantonal regulation that departs from the administrative procedure act, Tuzlanski kanton

Cantonal law ("B"): Закон о допунским правима бранилаца и чланова њихових породица, 8/26 (third consolidated text). Federal law ("ZUP"): Zakon o upravnom
postupku, 2/98, 48/99, 61/22.

* B čl. 55: 'У поступку за остваривање права према овом закону примјењују се одредбе Закона о управном поступку, уколико овим законом или прописом донесеним
  на основу овог закона није другачије одређено.'
* B čl. 46: 'Влада Кантона ће посебним прописом утврдити услове, ограничења, критерије, висину накнаде и начин остваривања права из члана 44. овог закона.'
* ZUP čl. 2: 'Pojedina pitanja postupka za određenu upravnu oblast mogu se samo izuzetno, posebnim federalnim zakonom, urediti drukčije nego što su uređena
  ovim zakonom …'. Čl. 1 st. 2: the cantons' bodies 'mogu donositi dopunska pravila upravnog postupka, koja moraju biti sukladna ovom zakonu'. Čl. 3: a special
  procedure is laid down by a federal law.

**Čl. 55 as a permission: an inference, and the main doubt.** In form it says when ZUP applies. But it leaves ZUP out wherever a regulation under B 'другачије' provides,
so it counts on regulations that differ from ZUP and gives their rules effect. Read so, the Government may lay down a different rule. On the reading **not** taken the
clause only names where further rules are found and lets them fill what ZUP leaves open, as ZUP čl. 1 st. 2 does; nothing then collides (`apart_if_only_supplements`).
'Другачије' speaks for the first reading, the duty to keep to the federal law for the second. No words decide.

**Only the power.** No regulation under B is in `corpus/`; the theorem is on what the Government may lay down, not on a rule it has made.

**Priority.** Two legal orders. ZUP čl. 2 denies the power in words, which names the norm to apply and does not settle the pair; it gives way to no cantonal act.
-/

namespace BihLaw.Findings.Bih4395

open BihLaw

/-- The act in which a procedural rule is laid down. -/
inductive Instrument where
  /-- a special federal law -/
  | federalLaw
  /-- the cantonal law itself -/
  | cantonalLaw
  /-- a cantonal regulation made under that law -/
  | regulation
  deriving Repr, DecidableEq

/-- One question of the procedure for the rights under B, to be regulated. -/
structure Question where
  instrument : Instrument
  /-- ZUP itself regulates the question. -/
  regulatedByZup : Bool
  deriving Repr

/-- The rule laid down on it. -/
structure Rule where
  /-- It differs from what ZUP lays down. -/
  departs : Bool
  deriving Repr

/-- B čl. 55 with čl. 46 (quoted above). Condition: the question is regulated in a regulation made under B (the law's own rules are not claimed here).
Allowed: a rule that keeps to ZUP or one that differs. -/
def regulationMayDepart : Norm Question Rule :=
  { source :=
      { jurisdiction := .canton "Tuzlanski", rank := .law,
        act := "Закон о допунским правима бранилаца и чланова њихових породица",
        gazette := "Službene novine Tuzlanskog kantona 8/26 – treći prečišćeni tekst", article := "čl. 55" }
    scope := fun q => q.instrument = .regulation
    deontic := .permission fun _ _ => True }

/-- ZUP čl. 2 with čl. 1 st. 2 and čl. 3 (quoted above). Conditions: a question ZUP regulates, in an act that is not a special federal law. Compliant: no
different rule. -/
def onlyFederalLaw : Norm Question Rule :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
        gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := "čl. 2" }
    scope := fun q => q.regulatedByZup = true ∧ q.instrument ≠ .federalLaw
    deontic := .duty fun _ r => r.departs = false }

def witness : Question := { instrument := .regulation, regulatedByZup := true }

/-- The witness in words: the Government, in its regulation on the subsistence allowance (B čl. 46), lays down that the service decides without hearing the party on
facts the party disputes, which ZUP čl. 8 allows only where a law does. B čl. 55 lets that rule take the place of ZUP; ZUP čl. 2 leaves such a rule to a special federal law. -/
theorem conflict : GenuineConflict regulationMayDepart onlyFederalLaw :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Instrument.noConfusion h⟩,
      ⟨{ departs := true }, trivial, fun h => Bool.noConfusion h⟩⟩,
    unsettled_of_order_ne (by simp [regulationMayDepart, onlyFederalLaw]) (fun h => h) (fun h => h)⟩

/-- B čl. 55 under the reading **not** taken: regulations may only add to ZUP, not differ from it. -/
def regulationMaySupplement : Norm Question Rule :=
  { regulationMayDepart with deontic := .permission fun _ r => r.departs = false }

/-- On that reading nothing collides. -/
theorem apart_if_only_supplements (q : Question) : ¬ Collide regulationMaySupplement onlyFederalLaw q := by
  intro ⟨_, _, hc⟩
  have hc : ∃ r : Rule, r.departs = false ∧ ¬ r.departs = false := hc
  obtain ⟨_, h, hn⟩ := hc
  exact hn h

/-- Control: a question ZUP does not regulate. -/
theorem apart_if_zup_silent (q : Question) (h : q.regulatedByZup = false) : ¬ Collide regulationMayDepart onlyFederalLaw q := by
  intro ⟨_, hb, _⟩
  have hb : q.regulatedByZup = true := hb.1.1
  exact Bool.noConfusion (h.symm.trans hb)

end BihLaw.Findings.Bih4395
