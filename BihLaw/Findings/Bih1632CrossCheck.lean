import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-1632, cross-check (MH-1207)

Second formalization, written without reading `BihLaw.Findings.Bih1632` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1207, the texts in `corpus/` and the amending law in Službene novine
Zeničko-dobojskog kantona 4/22 (item 90, read on zdk.ba, fileId 7635).

**The texts** (Zakon o plaćama i naknadama policijskih službenika Zeničko-dobojskog kantona, 13/17, 4/22, 4/24, 16/25):

* čl. 33: "Novčanom kaznom u iznosu od 500,00 KM do 2.000,00 KM bit će kažnjen za prekršaj policijski komesar ako: … e) ako
  ne donese pravilnik o plaćama i naknadama (član 30.)." 4/22 čl. 3 put 'policijski komesar' in the place of 'ministar'.
* čl. 30: "Vlada Kantona će na prijedlog Ministarstva donijeti uredbu o uslovima, kriterijima i načinu ostvarivanja naknada
  i drugih materijalnih prava utvrđenih ovim zakonom u roku od 60 dana od dana stupanja na snagu ovog zakona." No law
  amended it.
* Zakon o unutrašnjim poslovima of the canton: čl. 20 st. 1 the minister heads the Ministry, st. 2 tač. c he "predlaže
  donošenje propisa iz nadležnosti Ministarstva"; čl. 22 st. 1 tač. d the commissioner adopts regulations only where
  "ovlašten zakonom".
* FBiH Zakon o prekršajima (63/14, 19/25): čl. 2 st. 2 "Odgovornost za prekršaj pretpostavlja izvršenu ili propuštenu
  protivpravnu skrivljenu radnju …"; čl. 2 st. 4 an offence may be an omission; čl. 13 it is committed when the offender
  "radio ili bio dužan raditi".

**Readings.**

* The item is read with its citation: "(član 30.)" names the duty breached, as the other items of čl. 33 name theirs. An
  omission is an offence only if unlawful (čl. 2 st. 2), so only of an act the offender had to do (čl. 13).
* Item e does not itself make the duty: it names the article that holds it. Read without the citation and without the
  unlawfulness, the item would fine every commissioner at every moment, for a rulebook no law lets him adopt; that reading has cases
  (`literal_reading_live`) and is not taken.
* 'Pravilnik' (čl. 33) for 'uredba' (čl. 30) is read in the rule's favour as the same act; were they different, čl. 30 would
  ask for no 'pravilnik' of anybody.
* No other provision read asks the commissioner to adopt an act on pay: čl. 10 st. 3 and 4 leave the supplements to the
  minister on his proposal, čl. 8 the base to the Government and the union, and Zakon o policijskim službenicima čl. 95 and 127
  st. 4 the bylaw on pay to the Government (there the commissioner gives the minister a proposal; he adopts nothing).
-/

namespace BihLaw.Findings.Bih1632CrossCheck

open BihLaw

/-- Who may be asked for something about the act of čl. 30. -/
inductive Organ where
  | vladaKantona
  /-- the minister, who acts for the Ministry (Zakon o unutrašnjim poslovima čl. 20 st. 1 and st. 2 tač. c) -/
  | ministar
  | policijskiKomesar
  deriving Repr, DecidableEq

/-- What may be done about the act on compensations. -/
inductive Radnja where
  | donijeti
  | predloziti
  deriving Repr, DecidableEq

/-- What čl. 30 asks, and of whom: the Government adopts, the Ministry proposes. -/
def cl30 : Organ → Radnja → Prop
  | .vladaKantona, .donijeti => True
  | .ministar, .predloziti => True
  | _, _ => False

/-- An omission: somebody did not do something about the act of čl. 30. -/
structure Situation where
  lice : Organ
  propusteno : Radnja
  deriving Repr, DecidableEq

/-- The offence: the person `lice` named in čl. 33 omits `radnja`, which `obaveza` had asked of that person. The consequence is
the fine in KM. -/
def prekrsaj (lice : Organ) (radnja : Radnja) (obaveza : Organ → Radnja → Prop) : Norm Situation Nat where
  source :=
    { jurisdiction := .canton "Zeničko-dobojski", rank := .law
      act := "Zakon o plaćama i naknadama policijskih službenika Zeničko-dobojskog kantona"
      gazette := "Službene novine Zeničko-dobojskog kantona 13/17, 4/22, 4/24, 16/25", article := "čl. 33 tač. e" }
  enacted := 20220205
  scope s := s.lice = lice ∧ s.propusteno = radnja ∧ obaveza s.lice s.propusteno
  deontic := .duty fun _ kazna => 500 ≤ kazna ∧ kazna ≤ 2000

/-- Čl. 33 tač. e as in force: the commissioner; does not adopt; the duty of čl. 30. -/
def rule : Norm Situation Nat := prekrsaj .policijskiKomesar .donijeti cl30

/-- Čl. 30 asks nothing of the commissioner. -/
theorem cl30_ne_trazi (r : Radnja) : ¬ cl30 .policijskiKomesar r := by
  cases r <;> exact id

/-- No omission of the commissioner breaches čl. 30: the Government adopts the act and the Ministry proposes it. -/
theorem defect : DeadRule rule := by
  intro s ⟨h1, _, h3⟩
  rw [h1] at h3
  exact cl30_ne_trazi _ h3

/-- The original item (13/17), which named the minister, had no case either: he proposes the act and does not adopt it. -/
theorem original_dead : DeadRule (prekrsaj .ministar .donijeti cl30) := by
  intro s ⟨h1, h2, h3⟩
  rw [h1, h2] at h3
  exact h3

/-- Control: čl. 30 can be breached, by the Government that does not adopt the act. -/
theorem vlada_live : ¬ DeadRule (prekrsaj .vladaKantona .donijeti cl30) :=
  not_deadRule_of_scope (s := (⟨.vladaKantona, .donijeti⟩ : Situation)) ⟨rfl, rfl, trivial⟩

/-- Control: the minister who does not propose the act would be a case. -/
theorem repaired_live : ¬ DeadRule (prekrsaj .ministar .predloziti cl30) :=
  not_deadRule_of_scope (s := (⟨.ministar, .predloziti⟩ : Situation)) ⟨rfl, rfl, trivial⟩

/-- The reading not taken: with no duty behind the omission, the item has a case. -/
theorem literal_reading_live : ¬ DeadRule (prekrsaj .policijskiKomesar .donijeti fun _ _ => True) :=
  not_deadRule_of_scope (s := (⟨.policijskiKomesar, .donijeti⟩ : Situation)) ⟨rfl, rfl, trivial⟩

end BihLaw.Findings.Bih1632CrossCheck
