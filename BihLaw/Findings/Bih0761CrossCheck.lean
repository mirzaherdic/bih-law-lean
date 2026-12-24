import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0761, cross-check (MH-1130)

Second formalization, written without reading `BihLaw.Findings.Bih0761` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in
`corpus/canton-srednjobosanski/zakon-o-policijskim-sluzbenicima-kantona-sredisnja-bosna/`. The cross-check modules of the
parallel provisions of other cantons (BIH-0687, BIH-0712) were read first; the readings below follow them where the
text is the same.

**The law.** Zakon o policijskim službenicima Kantona Središnja Bosna:

* čl. 31 st. 2: "Tijekom obavljanja policijskih zadataka na morskim ili kopnenim plovnim putovima, policijski službenik
  ima pravo uporabiti vatreno oružje ako se plovilo za kojim se obavlja potjera ne zaustavi nakon što mu je upućen
  vidljiv ili čujan signal da se zaustavi, i to s razdaljine s koje je nedvojbeno moguće primiti i razumjeti takav
  signal."
* čl. 28 st. 2: "Vatreno i specijalno oružje ne može se koristiti samo iz razloga spriječavanja bijega osobe, osim ako
  je to jedini način obrane od izravnoga napada ili opasnosti."

**Readings.**

* The reason for using the weapon ("samo iz razloga …") is a fact of the situation: what is at stake in it. The
  conditions then cross: a vessel may have to be stopped for another reason, and a person may flee on land.
* If the reason is instead part of the conduct, čl. 28 st. 2 addresses every use of a firearm, čl. 31 st. 2 is strictly
  narrower and *lex specialis* settles the pair (`settled_if_reason_is_conduct`). Against that reading: čl. 31 st. 2 has
  no words of exception, while čl. 28 st. 2 and čl. 31 st. 1 write theirs out ("osim ako"), and čl. 27 st. 2, which
  lists firearms among the means for "sprečavanje bijega", does so only "ako nije drugačije određeno ovim zakonom".
* Shooting at a vessel so that it stops prevents the escape of the persons aboard; čl. 28 st. 2 does not require that
  the shot be aimed at a person.
* A vessel is not a 'vozilo u pokretu' of čl. 31 st. 1: the heading ("prema vozilima i plovilima") and the two
  paragraphs name them apart. St. 1 is not engaged.
* Čl. 29 st. 2 lets an officer use a firearm "ako nema drugog načina" to protect from imminent danger to life or to
  prevent a crime that seriously threatens life or integrity. In the witness neither is at stake, so it does not permit
  the shot; it does not say that a firearm may be used only then.
* Čl. 8, 27 st. 1 and 3, 29 st. 1 and 3 (proportionality, necessity, other means first, a warning) and čl. 30 (danger to
  others, minors) limit every use of a firearm. The witness is a case in which other means failed, a warning was given,
  and no bystander or minor is concerned. They do not lift the prohibition of čl. 28 st. 2.
-/

namespace BihLaw.Findings.Bih0761CrossCheck

open BihLaw

/-- Why the weapon would be used. -/
inductive Razlog where
  /-- "samo iz razloga spriječavanja bijega osobe" -/
  | samoBijeg
  /-- another reason, alone or beside the escape -/
  | drugi
  deriving Repr, DecidableEq

/-- The facts čl. 31 st. 2 asks about. -/
structure Potjera where
  /-- "Tijekom obavljanja policijskih zadataka na morskim ili kopnenim plovnim putovima" -/
  zadatakNaPlovnomPutu : Bool
  /-- "plovilo za kojim se obavlja potjera" -/
  plovilo : Bool
  /-- "upućen vidljiv ili čujan signal da se zaustavi" -/
  signal : Bool
  /-- "s razdaljine s koje je nedvojbeno moguće primiti i razumjeti takav signal" -/
  signalRazumljiv : Bool
  /-- "ne zaustavi" se after it -/
  neZaustavljaSe : Bool
  deriving Repr, DecidableEq

structure Situation where
  /-- a police officer of the canton (čl. 2 st. 1, 2) -/
  policijskiSluzbenik : Bool
  potjera : Potjera
  razlog : Razlog
  /-- "jedini način obrane od izravnoga napada ili opasnosti" -/
  jedinaObrana : Bool
  deriving Repr, DecidableEq

inductive Conduct where
  | uporabiti
  | neUporabiti
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o policijskim službenicima Kantona Središnja Bosna",
    gazette := "Službene novine Kantona Središnja Bosna 12/06, 1/08, 12/09, 9/18, 7/24", article }

/-- All conditions of čl. 31 st. 2: an officer, and each fact of `Potjera`. -/
def UvjetiPlovila (s : Situation) : Prop :=
  s.policijskiSluzbenik = true ∧ s.potjera = ⟨true, true, true, true, true⟩

/-- Čl. 31 st. 2: "policijski službenik ima pravo uporabiti vatreno oružje ako se plovilo za kojim se obavlja potjera ne
zaustavi nakon što mu je upućen vidljiv ili čujan signal da se zaustavi, i to s razdaljine s koje je nedvojbeno moguće
primiti i razumjeti takav signal". -/
def pravo : Norm Situation Conduct :=
  { source := src "čl. 31 st. 2", scope := UvjetiPlovila,
    deontic := .permission fun _ c => c = .uporabiti }

/-- Čl. 28 st. 2: "osim ako je to jedini način obrane od izravnoga napada ili opasnosti". -/
def obrana : Exception Situation :=
  { source := src "čl. 28 st. 2", holds := fun s => s.jedinaObrana = true }

/-- Čl. 28 st. 2: "Vatreno … oružje ne može se koristiti samo iz razloga spriječavanja bijega osobe". -/
def zabrana : Norm Situation Conduct :=
  { source := src "čl. 28 st. 2",
    scope := fun s => s.policijskiSluzbenik = true ∧ s.razlog = .samoBijeg,
    exceptions := [obrana],
    deontic := .duty fun _ c => c ≠ .uporabiti }

/-- A pursued vessel on a river goes on after a clear signal to stop. The only reason to shoot is that those aboard would
escape; nobody is attacked or in danger. -/
def bijegPlovilom : Situation := ⟨true, ⟨true, true, true, true, true⟩, .samoBijeg, false⟩

/-- The same pursuit, but the vessel must be stopped for another reason (it is heading for bathers). -/
def drugiRazlog : Situation := ⟨true, ⟨true, true, true, true, true⟩, .drugi, false⟩

/-- A person flees on foot, on land. -/
def bijegPjesice : Situation := ⟨true, ⟨false, false, false, false, false⟩, .samoBijeg, false⟩

/-- In `bijegPlovilom` čl. 31 st. 2 gives the right to use the firearm and čl. 28 st. 2 forbids it. The conditions cross
(`drugiRazlog`, `bijegPjesice`), and neither paragraph says which prevails. -/
theorem conflict : GenuineConflict pravo zabrana := by
  refine ⟨bijegPlovilom, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩
  · refine ⟨⟨rfl, rfl⟩, ?_⟩
    intro e he
    cases he with
    | head => exact (by decide : ¬ (false = true))
    | tail _ h => cases h
  · exact ⟨.uporabiti, rfl, fun h => h rfl⟩
  · refine unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := drugiRazlog) ⟨rfl, rfl⟩ ?_)
      (not_moreSpecific_of (t := bijegPjesice) ⟨rfl, rfl⟩ ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    · exact fun h => (by decide : ¬ (drugiRazlog.razlog = .samoBijeg)) h.2
    · exact fun h => (by decide : ¬ (bijegPjesice.potjera = ⟨true, true, true, true, true⟩)) h.2

/-- Where the firearm is the only defence, the exception lifts the prohibition. -/
theorem no_conflict_in_defence {s : Situation} (h : s.jedinaObrana = true) :
    ¬ GenuineConflictAt pravo zabrana s :=
  not_genuine_of_defeated (Or.inr ⟨obrana, List.Mem.head _, h⟩)

/-! ## The reading not taken: the reason belongs to the conduct -/

/-- `none`: the weapon is not used; `some r`: it is used for the reason `r`. -/
abbrev Uporaba := Option Razlog

/-- Čl. 31 st. 2 as a right to use the weapon whatever the reason. -/
def pravo' : Norm Situation Uporaba :=
  { source := src "čl. 31 st. 2", scope := UvjetiPlovila, deontic := .permission fun _ c => c ≠ none }

/-- Čl. 28 st. 2 as a prohibition addressed to every officer at all times. -/
def zabrana' : Norm Situation Uporaba :=
  { source := src "čl. 28 st. 2", scope := fun s => s.policijskiSluzbenik = true,
    exceptions := [obrana], deontic := .duty fun _ c => c ≠ some .samoBijeg }

/-- On that reading čl. 31 st. 2 is strictly narrower and *lex specialis* settles the pair. -/
theorem settled_if_reason_is_conduct : Settled pravo' zabrana' :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, bijegPjesice, rfl,
      fun h => (by decide : ¬ (bijegPjesice.potjera = ⟨true, true, true, true, true⟩)) h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih0761CrossCheck
