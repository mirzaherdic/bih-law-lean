import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0712, cross-check (MH-1118)

Second formalization, written without reading `BihLaw.Findings.Bih0712` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in
`corpus/canton-zenicko-dobojski/zakon-o-policijskim-sluzbenicima-zenicko-dobojskog-kantona/` (consolidated text 4/14
with 2/18, 1/25 and 16/25 applied; none of the amendments touched čl. 8 or 27 to 31).

**The law.** Zakon o policijskim službenicima Zeničko-dobojskog kantona:

* čl. 31 st. 2: "U toku izvršavanja policijskih zadataka na morskim ili kopnenim plovnim putevima, policijski službenik
  ima pravo upotrijebiti vatreno oružje ako se plovilo za kojim se vrši potjera ne zaustavi nakon što mu je upućen
  vidljiv ili čujan signal da se zaustavi i to sa razdaljine sa koje je nedvojbeno moguće primiti i razumjeti takav
  signal."
* čl. 28 st. 2: "Vatreno i specijalno oružje ne može se koristiti samo iz razloga da bi se spriječio bijeg osobe, osim
  ukoliko je to jedini način odbrane od izravnog napada ili opasnosti."

**Readings.**

* The reason for which the weapon would be used is a fact of the situation, a condition of the prohibition ("samo iz
  razloga …"). Then the conditions cross: a pursued vessel may have to be stopped for another reason (it is steered at
  bathers), and a person may flee on foot. Neither is narrower.
* The other reading is `settled_if_reason_is_conduct`: with the reason put into the conduct, the prohibition governs
  every use of a firearm, čl. 31 st. 2 is strictly narrower, and *lex specialis* settles the pair. Which one is right
  is a legal question: against it stands that čl. 31 st. 2 has no words of exception ('izuzetno', 'bez obzira na član
  28.'), while čl. 31 st. 1 and čl. 28 st. 2 write their exceptions out; and that čl. 29 st. 1 keeps the
  proportionality of čl. 8 for firearms.
* Shooting at the vessel to stop it is using the weapon to prevent the escape of the persons on it; čl. 28 st. 2 does
  not ask that the shot be aimed at the person.
* Čl. 8 st. 1, 27 st. 1, 29 st. 1 and 2 are general limits on force, met or not by the same shot. In the witness
  nothing but the escape is at stake, so čl. 29 st. 2 (protection from imminent danger, prevention of a crime that
  threatens life) does not permit the shot either. That supports the prohibition and does not remove the permission's
  own words. Čl. 30 (danger to others, minors) is not engaged: nobody else is endangered and nobody aboard is a minor.
-/

namespace BihLaw.Findings.Bih0712CrossCheck

open BihLaw

/-- An officer deciding whether to use a firearm. -/
structure Situation where
  /-- a police officer of the canton (čl. 2 st. 1, 2) -/
  policijskiSluzbenik : Bool
  /-- "u toku izvršavanja policijskih zadataka na morskim ili kopnenim plovnim putevima" -/
  zadatakNaPlovnomPutu : Bool
  /-- "plovilo za kojim se vrši potjera" -/
  potjeraZaPlovilom : Bool
  /-- "upućen vidljiv ili čujan signal da se zaustavi" -/
  signalUpucen : Bool
  /-- "sa razdaljine sa koje je nedvojbeno moguće primiti i razumjeti takav signal" -/
  signalRazumljiv : Bool
  /-- "ne zaustavi" se -/
  neZaustavljaSe : Bool
  /-- the only reason for using the weapon would be "da bi se spriječio bijeg osobe" -/
  samoSprecavanjeBijega : Bool
  /-- "jedini način odbrane od izravnog napada ili opasnosti" -/
  jediniNacinOdbrane : Bool
  deriving Repr, DecidableEq

/-- What the officer does. -/
inductive Conduct where
  | upotrijebiVatrenoOruzje
  | neUpotrijebi
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o policijskim službenicima Zeničko-dobojskog kantona",
    gazette := "Službene novine Zeničko-dobojskog kantona 4/14 – prečišćeni tekst, 2/18, 1/25, 16/25", article }

/-- The conditions of čl. 31 st. 2, each as quoted at the fields. -/
def UvjetiPlovilo (s : Situation) : Prop :=
  s.policijskiSluzbenik = true ∧ s.zadatakNaPlovnomPutu = true ∧ s.potjeraZaPlovilom = true ∧
    s.signalUpucen = true ∧ s.signalRazumljiv = true ∧ s.neZaustavljaSe = true

/-- Čl. 31 st. 2: "policijski službenik ima pravo upotrijebiti vatreno oružje ako se plovilo za kojim se vrši potjera
ne zaustavi …". -/
def plovilo : Norm Situation Conduct :=
  { source := src "čl. 31 st. 2",
    scope := UvjetiPlovilo,
    deontic := .permission fun _ c => c = .upotrijebiVatrenoOruzje }

/-- Čl. 28 st. 2, the exception: "osim ukoliko je to jedini način odbrane od izravnog napada ili opasnosti". -/
def odbrana : Exception Situation :=
  { source := src "čl. 28 st. 2", holds := fun s => s.jediniNacinOdbrane = true }

/-- Čl. 28 st. 2: "Vatreno … oružje ne može se koristiti samo iz razloga da bi se spriječio bijeg osobe". -/
def bijeg : Norm Situation Conduct :=
  { source := src "čl. 28 st. 2",
    scope := fun s => s.policijskiSluzbenik = true ∧ s.samoSprecavanjeBijega = true,
    exceptions := [odbrana],
    deontic := .duty fun _ c => c ≠ .upotrijebiVatrenoOruzje }

/-- A pursued vessel on a river does not stop after a clear signal; the only reason to shoot is that the persons on it
would escape; nobody is attacked or in danger. -/
def bijegPlovilom : Situation := ⟨true, true, true, true, true, true, true, false⟩

/-- The same pursuit where the vessel has to be stopped for another reason than the escape. -/
def drugiRazlog : Situation := ⟨true, true, true, true, true, true, false, false⟩

/-- A person flees on foot. -/
def bijegPjeske : Situation := ⟨true, false, false, false, false, false, true, false⟩

/-- In `bijegPlovilom` čl. 31 st. 2 gives the right to use the firearm and čl. 28 st. 2 forbids it. The conditions
cross (`drugiRazlog`, `bijegPjeske`) and neither paragraph has a clause on priority. -/
theorem conflict : GenuineConflict plovilo bijeg := by
  refine ⟨bijegPlovilom, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩
  · refine ⟨⟨rfl, rfl⟩, ?_⟩
    intro e he
    cases he with
    | head => exact (by decide : ¬ (false = true))
    | tail _ h => cases h
  · exact ⟨.upotrijebiVatrenoOruzje, rfl, fun h => h rfl⟩
  · refine unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := drugiRazlog) ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩ ?_)
      (not_moreSpecific_of (t := bijegPjeske) ⟨rfl, rfl⟩ ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    · intro h
      exact Bool.noConfusion h.2
    · intro h
      exact Bool.noConfusion h.2.1

/-- Where the firearm is the only defence from a direct attack or danger, the exception removes the prohibition and
nothing collides. -/
theorem no_conflict_in_defence {s : Situation} (h : s.jediniNacinOdbrane = true) :
    ¬ GenuineConflictAt plovilo bijeg s :=
  not_genuine_of_defeated (Or.inr ⟨odbrana, List.Mem.head _, h⟩)

/-! ## The other reading: the reason belongs to the conduct -/

/-- A use of the firearm with its reason, or none. -/
inductive Upotreba where
  | nema
  | radiBijega
  | izDrugogRazloga
  deriving Repr, DecidableEq

/-- Čl. 31 st. 2, read as permitting a use for any reason, that of preventing the escape included. -/
def plovilo' : Norm Situation Upotreba :=
  { source := src "čl. 31 st. 2", scope := UvjetiPlovilo, deontic := .permission fun _ c => c ≠ .nema }

/-- Čl. 28 st. 2, read as a prohibition for every officer at all times: no use for that reason alone. -/
def bijeg' : Norm Situation Upotreba :=
  { source := src "čl. 28 st. 2",
    scope := fun s => s.policijskiSluzbenik = true,
    exceptions := [odbrana],
    deontic := .duty fun _ c => c ≠ .radiBijega }

/-- On that reading čl. 31 st. 2 is strictly narrower and prevails as *lex specialis*: no genuine conflict. -/
theorem settled_if_reason_is_conduct : Settled plovilo' bijeg' := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.1, bijegPjeske, rfl, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  intro h
  exact Bool.noConfusion h.2.1

end BihLaw.Findings.Bih0712CrossCheck
