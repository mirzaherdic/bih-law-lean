import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1302, cross-check (MH-1280)

Second formalization, written without reading `BihLaw.Findings.Bih1302` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1280 and the texts in `corpus/`.

**The texts** (Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj, 16/08, 7/09, 8/12, 8/13):

* čl. 64 st. 1: criminal proceedings "na temelju istih činjenica koje se razmatraju u stegovnom postupku": "svi pokrenuti stegovni
  postupci protiv tog državnog službenika se suspendiraju".
* čl. 65 st. 1: "Ako se pokrene kazneni postupak sukladno članku 64. … dužan je državnog službenika odmah suspendirati … a) ako je
  protiv njega pokrenut kazneni postupak za kazneno djelo počinjeno u vršenju službene dužnosti, i/ili b) ako se državni
  službenik nalazi u pritvoru." St. 2: the head may suspend for an offence punishable by at least five years.
* čl. 65 st. 3: "U slučaju preventivne suspenzije: a) državni službenik koji je suspendiran ili koji se nalazi u pritvoru ima pravo na
  70% plaće, a ako bude oslobođen odgovornosti ima pravo na razliku do pune plaće za period u kojem je bio suspendiran; b)
  stegovni postupak se suspendira sve dok se ne donese pravomoćna presuda nadležnog suda."
* čl. 65a (8/13) st. 1: suspension "ako je protiv njega pokrenut stegovni postupak zbog povrede službene dužnosti za koju je
  predviđena stegovna kazna prestanka radnog odnosa, ako bi njegovo zadržavanje na poslu moglo štetiti interesima službe"; st. 3:
  "Suspenzija traje do okončanja stegovnog postupka za koje vrijeme državni službenik prima puni iznos plaće."
* Zakon o plaćama i naknadama korisnika Proračuna Županije Zapadnohercegovačke (14/26) čl. 57 st. 1 tač. f, čl. 60: from 1. 6. 2026
  the provisions of this law "koje se odnose na plaće i naknade državnih službenika u županijskim tijelima" cease.

**Readings.**

* The 70% is the amount, not a floor: the difference up to the full salary is owed only "ako bude oslobođen", so paying it in full
  from the start does not follow čl. 65 st. 3.
* Disciplinary proceedings that are suspended are not ended ('okončan'), so a suspension under čl. 65a goes on, with its pay.
* Whether keeping the servant at work could harm the service is for the head to find when issuing the decision (čl. 65a st. 2).
  St. 3 depends on the suspension that decision makes, so the situation records the decision in force, not the finding.
-/

namespace BihLaw.Findings.Bih1302CrossCheck

open BihLaw

/-- A month of a civil servant's pay. -/
structure Mjesec where
  /-- the pay provisions of this law apply: a municipal or city body, or a cantonal body before 1. 6. 2026 (14/26 čl. 57, 60) -/
  placaPoOvomZakonu : Bool
  /-- criminal proceedings run on the facts of the disciplinary proceedings (čl. 64 st. 1), with no judgment yet -/
  kazneniPostupakIsteCinjenice : Bool
  /-- the offence was committed in the performance of official duty (čl. 65 st. 1 tač. a) -/
  djeloUSluzbi : Bool
  /-- the civil servant is in detention (čl. 65 st. 1 tač. b, st. 3 tač. a) -/
  uPritvoru : Bool
  /-- the offence is punishable by at least five years, or the servant was caught committing such (čl. 65 st. 2) -/
  zaprijecenoPetGodina : Bool
  /-- a decision suspending the servant because of the criminal proceedings is in force (čl. 65) -/
  suspendiranCl65 : Bool
  /-- the disciplinary proceedings are for a breach for which termination is foreseen (čl. 65a st. 1, 63 st. 2 tač. d) -/
  stegovniZaPrestanak : Bool
  /-- the disciplinary proceedings are ended -/
  stegovniOkoncan : Bool
  /-- a decision suspending the servant under čl. 65a st. 1 and 2 was issued -/
  suspendiranCl65a : Bool
  deriving Repr, DecidableEq

def izvor (clanak : String) : Source where
  jurisdiction := .canton "Zapadnohercegovački"
  rank := .law
  act := "Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj"
  gazette := "Narodne novine Županije Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13"
  article := clanak

/-- Čl. 65 st. 3 tač. a, with st. 1 and 2: criminal proceedings on the same facts; the servant is suspended on a ground of st. 1 or 2,
or is in detention. The pay, in percent of the salary, is 70. -/
def cl65 : Norm Mjesec Nat where
  source := izvor "čl. 65 st. 3 tač. a"
  enacted := 20081118
  scope m := m.placaPoOvomZakonu = true ∧ m.kazneniPostupakIsteCinjenice = true ∧
    ((m.suspendiranCl65 = true ∧ (m.djeloUSluzbi = true ∨ m.uPritvoru = true ∨ m.zaprijecenoPetGodina = true)) ∨
      m.uPritvoru = true)
  deontic := .duty fun _ postotak => postotak = 70

/-- Čl. 65a st. 3, with st. 1 and 2: suspended because of disciplinary proceedings for a breach that may end the employment, until
they are ended. The pay is the full salary. -/
def cl65a : Norm Mjesec Nat where
  source := izvor "čl. 65a st. 3"
  enacted := 20130507
  scope m := m.placaPoOvomZakonu = true ∧ m.stegovniZaPrestanak = true ∧ m.suspendiranCl65a = true ∧ m.stegovniOkoncan = false
  deontic := .duty fun _ postotak => postotak = 100

/-- Suspended under čl. 65a, then also under čl. 65 st. 1 tač. a; the disciplinary proceedings stand still. -/
def svjedok : Mjesec := ⟨true, true, true, false, false, true, true, false, true⟩

/-- Only criminal suspension. -/
def samoKazneni : Mjesec := ⟨true, true, true, false, false, true, true, false, false⟩

/-- Only disciplinary suspension. -/
def samoStegovni : Mjesec := ⟨true, false, false, false, false, false, true, false, true⟩

/-- A municipal civil servant is suspended in disciplinary proceedings for a serious breach (čl. 65a). Criminal proceedings then start
on the same facts, for an offence in the performance of duty: the head must suspend them (čl. 65 st. 1 tač. a), and the disciplinary
proceedings stand still but are not ended. For the same month čl. 65 gives 70% and čl. 65a the full salary. Each article also covers
suspensions the other does not, so neither is the special one, and both are in one law. -/
theorem conflict : GenuineConflict cl65 cl65a := by
  refine ⟨svjedok, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩, ?_⟩
  · simp [cl65, svjedok]
  · simp [cl65a, svjedok]
  · intro p ⟨h1, h2⟩
    have h1' : p = 70 := h1
    have h2' : p = 100 := h2
    omega
  · refine unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    · exact not_moreSpecific_of (t := samoKazneni) (by simp [cl65, samoKazneni]) (by simp [cl65a, samoKazneni])
    · exact not_moreSpecific_of (t := samoStegovni) (by simp [cl65a, samoStegovni]) (by simp [cl65, samoStegovni])

/-- Once the disciplinary proceedings are ended, čl. 65a gives nothing and there is no collision. -/
theorem no_conflict_after_end (m : Mjesec) (h : m.stegovniOkoncan = true) : ¬ GenuineConflictAt cl65 cl65a m := by
  intro hc
  have := hc.1.2.1.1.2.2.2
  rw [h] at this
  cases this

end BihLaw.Findings.Bih1302CrossCheck
