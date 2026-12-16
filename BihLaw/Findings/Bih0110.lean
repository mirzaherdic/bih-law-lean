import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0110 (rejected): staging of exposures to the governments: low-risk exposures to the Council of Ministers and the entity and Brčko governments go to credit risk stage 1 (Odluka o upravljanju kreditnim rizikom FBiH čl. 19 st. 1 tač. a, st. 2 tač. b) vs any exposure more than 90 days past due in a material amount goes to stage 3 (čl. 21 st. 1 tač. a)

Odluka o upravljanju kreditnim rizikom i utvrđivanju očekivanih kreditnih gubitaka of the Agencija za
bankarstvo FBiH (Službene novine Federacije BiH 100/25, applied from 30. 6. 2026, čl. 37). Examined in
MH-330.

The decision: 'Banka je obavezna da svaku izloženost koju vrednuje po amortizovanom trošku i po fer
vrijednosti kroz ostalu sveobuhvatnu dobit rasporedi u jednu od slјedećih kategorija: a) nivo kreditnog
rizika 1 …, b) nivo kreditnog rizika 2 …, c) nivo kreditnog rizika 3' (čl. 18 st. 1); 'Banka u nivo
kreditnog rizika 1 raspoređuje slјedeće izloženosti: a) izloženosti sa niskim kreditnim rizikom iz stava
(2) ovog člana' (čl. 19 st. 1), among them 'b) izloženosti prema Vijeću ministara Bosne i Hercegovine, Vladi
Federacije Bosne i Hercegovine, Vladi Republike Srpske i Vladi Brčko Distrikta Bosne i Hercegovine' (st. 2);
'Banka u nivo kreditnog rizika 3, tj. u status neizmirenja obaveza raspoređuje izloženosti kada je ispunjen
jedan ili oba od slјedećih uslova: a) dužnik kasni sa otplatom dospjelih obaveza prema banci duže od 90 dana
u materijalno značajnom iznosu' (čl. 21 st. 1), 'Izuzetno od stava (1) tačke a) ovog člana mogu biti
izuzeti slučajevi kašnjenja nastali zbog tehničke greške' (st. 2). And: 'Ovom odlukom propisuju se minimalni
zahtjevi, a banka može primijeniti strožije zahtjeve' (čl. 1 st. 2).

Why rejected. Read alone, čl. 19 st. 1 tač. a and čl. 21 st. 1 tač. a collide for a government exposure
more than 90 days past due (`literal_collides`, `literal_genuine`: the candidate's reading). But the
decision sets minimum requirements and lets the bank apply stricter ones (čl. 1 st. 2), and stage 3 is the
stricter classification (čl. 18 st. 1: stage 1 is 'nizak nivo kreditnog rizika', stage 3 exposures in
default; čl. 18 st. 6 lets the Agency order a 'viši nivo kreditnog rizika' whatever the criteria). Stage 1
is the floor for a low-risk exposure, not a bar on a higher stage, so classifying the exposure in stage 3
honours čl. 19 and čl. 21 together, in every situation (`compatible`). The decision itself expects such
exposures to leave stage 1: čl. 19 st. 3 frees the bank from the indicators of significant increase of
čl. 20 st. 3 only 'Ukoliko ne postoji kašnjenje u materijalno značajnom iznosu dužem od 60 dana', and
čl. 20 st. 2 makes a delay over 30 days a stage-2 criterion 'osim u slučajevima iz člana 19. stav (3)'.

Modelling choices.
* Situation: an exposure valued at amortised cost or at fair value through other comprehensive income
  (čl. 18 st. 1), whether it is to one of the four governments of čl. 19 st. 2 tač. b, the days its debtor
  is past due in a material amount (čl. 2 tač. n, o), and whether the delay is a technical error (čl. 21
  st. 2, an `Exception` of the stage-3 rule).
* Conduct: the one stage the exposure is classified in, 1 to 3 (čl. 18 st. 1: 'u jednu od').
-/

namespace BihLaw.Findings.Bih0110

/-- An exposure of a bank in FBiH at a monthly classification (čl. 18 st. 3). -/
structure Case where
  /-- Valued at amortised cost or at fair value through other comprehensive income (čl. 18 st. 1). -/
  amortisedOrFvoci : Bool
  /-- An exposure to the Council of Ministers of BiH or the FBiH, RS or Brčko District Government. -/
  governmentExposure : Bool
  /-- Days the debtor is past due in a material amount. -/
  daysPastDue : Nat
  /-- The delay is due to a technical error (čl. 21 st. 2). -/
  technicalError : Bool
  deriving Repr

/-- Conduct: the credit risk stage the exposure is classified in (1, 2 or 3). -/
abbrev Stage := Nat

def odlukaSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Odluka o upravljanju kreditnim rizikom i utvrđivanju očekivanih kreditnih gubitaka",
    gazette := "Službene novine Federacije BiH 100/25", article }

/-- The conditions of čl. 19 st. 1 tač. a with st. 2 tač. b and čl. 18 st. 1. -/
def lowRiskGovernment (s : Case) : Prop := s.amortisedOrFvoci = true ∧ s.governmentExposure = true

/-- Čl. 19 st. 1 tač. a, st. 2 tač. b, read alone: "Banka u nivo kreditnog rizika 1 raspoređuje …
izloženosti sa niskim kreditnim rizikom iz stava (2) ovog člana", among them "izloženosti prema Vijeću
ministara Bosne i Hercegovine, Vladi Federacije Bosne i Hercegovine, Vladi Republike Srpske i Vladi Brčko
Distrikta Bosne i Hercegovine".

Conditions encoded: an exposure of čl. 18 st. 1 to one of the four governments. Compliant: stage 1 only
(the candidate's reading). -/
def stageOneLiteral : Norm Case Stage :=
  { source := odlukaSource "čl. 19 st. 1 tač. a, st. 2 tač. b"
    scope := lowRiskGovernment
    deontic := .duty fun _ c => c = 1 }

/-- Čl. 19 st. 1 tač. a, st. 2 tač. b, read with čl. 1 st. 2: "Ovom odlukom propisuju se minimalni
zahtjevi, a banka može primijeniti strožije zahtjeve."

Conditions encoded: the same. Compliant: stage 1 or a stricter (higher) stage. -/
def stageOneMinimum : Norm Case Stage :=
  { source := odlukaSource "čl. 19 st. 1 tač. a, st. 2 tač. b, čl. 1 st. 2"
    scope := lowRiskGovernment
    deontic := .duty fun _ c => 1 ≤ c ∧ c ≤ 3 }

/-- Čl. 21 st. 1 tač. a: "Banka u nivo kreditnog rizika 3, tj. u status neizmirenja obaveza raspoređuje
izloženosti kada je ispunjen jedan ili oba od slјedećih uslova: a) dužnik kasni sa otplatom dospjelih
obaveza prema banci duže od 90 dana u materijalno značajnom iznosu"; exception, st. 2: "Izuzetno od stava
(1) tačke a) ovog člana mogu biti izuzeti slučajevi kašnjenja nastali zbog tehničke greške".

Conditions encoded: an exposure of čl. 18 st. 1, more than 90 days past due in a material amount; not
a technical error. Compliant: stage 3. -/
def stageThree : Norm Case Stage :=
  { source := odlukaSource "čl. 21 st. 1 tač. a"
    scope := fun s => s.amortisedOrFvoci = true ∧ 90 < s.daysPastDue
    exceptions := [{ source := odlukaSource "čl. 21 st. 2", holds := fun s => s.technicalError = true }]
    deontic := .duty fun _ c => c = 3 }

/-- A loan to the FBiH Government, 100 days past due in a material amount, not by a technical error. -/
def witness : Case :=
  { amortisedOrFvoci := true, governmentExposure := true, daysPastDue := 100, technicalError := false }

theorem stageThree_applies : stageThree.applies witness :=
  ⟨⟨rfl, by decide⟩, by
    intro e he
    simp only [stageThree, List.mem_singleton] at he
    subst he
    exact fun h => nomatch h⟩

/-- The candidate's reading: stage 1 only for the government exposure, stage 3 for the default. -/
theorem literal_collides : Collide stageOneLiteral stageThree witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, stageThree_applies,
    fun c h => by
      have h1 : c = 1 := h.1
      have h3 : c = 3 := h.2
      exact absurd (h1.symm.trans h3) (by decide)⟩

/-- On the candidate's reading the collision would be genuine: one act, the conditions cross (a current
government loan is only under čl. 19, a defaulted company loan only under čl. 21), no clause on
priority. -/
theorem literal_genuine : GenuineConflict stageOneLiteral stageThree :=
  ⟨witness, literal_collides,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of
        (t := { amortisedOrFvoci := true, governmentExposure := true, daysPastDue := 0, technicalError := false })
        ⟨rfl, rfl⟩ (fun h => absurd h.2 (by decide)))
      (not_moreSpecific_of
        (t := { amortisedOrFvoci := true, governmentExposure := false, daysPastDue := 100, technicalError := false })
        ⟨rfl, by decide⟩ (fun h => nomatch h.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Why rejected: read with čl. 1 st. 2 (minimum requirements; the bank may apply stricter ones), čl. 19
st. 1 tač. a sets stage 1 as the floor for a low-risk government exposure, and classifying the exposure in
stage 3 honours it and čl. 21 st. 1 tač. a together. In no situation do the two collide. -/
theorem compatible (s : Case) : ¬ Collide stageOneMinimum stageThree s :=
  fun ⟨_, _, h⟩ => h 3 ⟨⟨by decide, by decide⟩, rfl⟩

end BihLaw.Findings.Bih0110
