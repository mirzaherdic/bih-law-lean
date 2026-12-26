import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3022: prosecution of a minister of Srednjobosanski kanton for an act in office: no criminal prosecution at all (Ustav SBK čl. 57) vs the prosecutor must prosecute, and members of cantonal governments have immunity from civil liability only (FBiH Zakon o krivičnom postupku čl. 18; Zakon o imunitetu čl. 3 st. 2, 5)

Formalized in MH-2101, together with what MH-1718 decided for BIH-2287 (Hercegovačko-neretvanski kanton).

Ustav Srednjobosanskog kantona čl. 57 (text of 1996, touched by no amendment): 'Predsjednik Kantona i zamjenik predsjednika Kantona, predsjednik i
zamjenik predsjednika Vlade i ministri ne mogu biti krivično gonjeni niti odgovorni u građanskom postupku za bilo koju radnju učinjenu u vršenju svoje
funkcije.'

FBiH Zakon o krivičnom postupku (ZKP):
* čl. 18: 'Tužilac je dužan poduzeti krivično gonjenje ako postoje dokazi da je učinjeno krivično djelo, osim ako zakonom nije drugačije propisano.'
* čl. 223: the prosecutor waits where a law or a general act based on the Constitution prescribes 'prethodno odobrenje nadležnog državnog organa'.
* čl. 231 st. 3: no investigation after limitation, amnesty or pardon, 'ili ako postoje druge okolnosti koje isključuju krivično gonjenje'.

Zakon o imunitetu Federacije BiH (19/03):
* čl. 3 st. 1: members of the legislatures are not criminally or civilly liable for acts within their duties. St. 2: '… članovi kantonalnih vlada, neće biti
  građanski odgovorni za bilo koji postupak izvršen u okviru njihovih dužnosti u … izvršnim organima kantona.'
* čl. 5: 'Osim ako nije drugačije predviđeno ovim zakonom, krivični i parnični postupak protiv osoba navedenih u članu 3. ovog zakona vodi se prema
  važećem Zakonu o krivičnom i Zakonu o parničnom postupku.'
* čl. 8: 'Na dan stupanja na snagu ovog zakona, stavljaju se van snage prethodne proceduralne zabrane krivičnog gonjenja ili pokretanja parničnog postupka
  protiv onih osoba koje su inače imale pravo na imunitet.'

**What differs from BIH-2287.** There the Assembly's approval lifts the bar, and ZKP čl. 223 gives effect to approvals prescribed elsewhere, so that
finding rests on čl. 8 having ended the approval. Čl. 57 knows no approval: čl. 223 has nothing to take hold of and is not modelled. What is left (`Reading`):
* `federalLawKeepsItsRule` (main theorem). For the federal prosecutor a minister may be prosecuted. The law on immunity says who has which immunity: for
  members of cantonal governments civil liability only, and 'krivični … postupak protiv osoba navedenih u članu 3.' runs under the ZKP. Whether its čl. 8
  reached čl. 57 or not, čl. 57 still stands in the canton's own order, which a law of the Federation cannot delete, and forbids (as in BIH-1861).
* `excludingCircumstance`. Čl. 57 is itself one of the 'druge okolnosti koje isključuju krivično gonjenje' of ZKP čl. 231 st. 3: the federal law gives way
  itself (`no_conflict_if_excluding_circumstance`). Not taken: the general words do not bring back a criminal immunity that the law made for this very
  subject withholds, and its čl. 5 sends to the ZKP for these persons on the footing that they are prosecuted. The text does not exclude it.
* `deleted`. Čl. 8 ended čl. 57 altogether: nothing is left to collide (`no_conflict_if_deleted`).

Modelling choices.
* **'osim ako zakonom nije drugačije propisano'** (čl. 18) yields to laws. A canton's constitution is no 'zakon'; if it counted as one, the pair would be
  settled for čl. 57 (`settled_if_constitution_is_law`).
* **Offices.** The president and deputy president of the canton and the deputy head of the Government no longer exist; the witness is a minister.
* **Civil liability** is left out: čl. 3 st. 2 excludes it too, so both texts can be honoured.
* **Priority.** Two legal orders (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih3022

/-- An offence with which the prosecutor of the canton deals under the law of the Federation. -/
structure Case where
  /-- The suspect held one of the offices of čl. 57, all of the executive: 'ministri', 'predsjednik … Vlade'. -/
  executiveOffice : Bool
  /-- 'radnja učinjena u vršenju svoje funkcije'. -/
  inOffice : Bool
  /-- Limitation, amnesty, pardon (ZKP čl. 231 st. 3). -/
  otherBar : Bool
  deriving Repr, DecidableEq

inductive Conduct where
  /-- The prosecutor undertakes the prosecution: opens an investigation, indicts. -/
  | prosecute
  | refrain
  deriving Repr, DecidableEq

/-- How the federal laws meet čl. 57 (see the header). -/
inductive Reading where
  | federalLawKeepsItsRule
  | excludingCircumstance
  | deleted
  deriving Repr, DecidableEq

def procedureSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20",
    article }

def immunitySource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o imunitetu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 19/03",
    article }

/-- Whether there is evidence of an offence is for the prosecutor to judge. -/
def evidence : OpenTerm Case :=
  { term := "postoje dokazi da je učinjeno krivično djelo", source := procedureSource "čl. 18",
    decidedBy := "the prosecutor, then the court that confirms or rejects the indictment",
    why := "whether the facts and evidence gathered show an offence is weighed in each case" }

/-- The case čl. 57 describes: one of its offices, an act in office. -/
def Shielded (s : Case) : Prop := s.executiveOffice = true ∧ s.inOffice = true

/-- ZKP čl. 231 st. 3: limitation, amnesty, pardon. -/
def statutoryBar : Exception Case :=
  { source := procedureSource "čl. 231 st. 3", holds := fun s => s.otherBar = true }

/-- ZKP čl. 231 st. 3, 'druge okolnosti koje isključuju krivično gonjenje', on the reading that čl. 57 is one. -/
def shieldAsCircumstance (r : Reading) : Exception Case :=
  { source := procedureSource "čl. 231 st. 3", holds := fun s => r = .excludingCircumstance ∧ Shielded s }

/-- ZKP čl. 18 (quoted above), which čl. 5 of the law on immunity applies to members of cantonal governments. Condition encoded: evidence of an offence. It
yields to laws ('osim ako zakonom nije drugačije propisano'). -/
def mustProsecute (r : Reading) : Norm Case Conduct :=
  { source := procedureSource "čl. 18"
    scope := fun s => evidence.Holds s
    exceptions := [statutoryBar, shieldAsCircumstance r]
    yields := fun src => src.rank = .law
    deontic := .duty fun _ c => c = .prosecute }

/-- Čl. 8 of the law on immunity, read as deleting čl. 57 itself. -/
def deletion (r : Reading) : Exception Case :=
  { source := immunitySource "čl. 8", holds := fun _ => r = .deleted }

/-- Ustav SBK čl. 57 (quoted above). Conditions encoded: one of the offices named, an act done in office. -/
def noProsecution (r : Reading) : Norm Case Conduct :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .constitution,
        act := "Ustav Srednjobosanskog kantona",
        gazette := "Službene novine Srednjobosanskog kantona 1/97, 5/97, 6/97, 2/98, 7/98 – ispravka, 8/98, 10/2000, 8/03, 2/04, 14/04",
        article := "čl. 57" }
    scope := Shielded
    exceptions := [deletion r]
    deontic := .duty fun _ c => c = .refrain }

/-- A minister of the canton knowingly signed an unlawful decision of the ministry that gave public money to a relative's firm. The prosecutor has the
evidence; neither limitation nor amnesty applies. -/
def witness : Case := { executiveOffice := true, inOffice := true, otherBar := false }

theorem federal_applies (h : Determined [evidence] witness) : (mustProsecute .federalLawKeepsItsRule).applies witness := by
  refine ⟨h _ (List.mem_singleton.2 rfl), ?_⟩
  intro e he
  simp only [mustProsecute, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · intro hc; exact absurd (show witness.otherBar = true from hc) (by decide)
  · intro hc; exact absurd hc.1 (by decide)

theorem cantonal_applies : (noProsecution .federalLawKeepsItsRule).applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [noProsecution, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  intro hc
  exact absurd (show Reading.federalLawKeepsItsRule = .deleted from hc) (by decide)

/-- The minister of `witness` acted in office: Ustav SBK čl. 57 forbids the prosecution. There is evidence of an offence, and the law on immunity protects a
minister from civil liability only: ZKP čl. 18 orders it. No conduct honours both. Rests on the reading `federalLawKeepsItsRule`. -/
theorem conflict (h : Determined [evidence] witness) :
    GenuineConflict (mustProsecute .federalLawKeepsItsRule) (noProsecution .federalLawKeepsItsRule) := by
  refine ⟨witness, ⟨federal_applies h, cantonal_applies, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => absurd (show Rank.constitution = Rank.law from h) (by decide)) (fun h => h)⟩
  intro c hc
  have h1 : c = Conduct.prosecute := hc.1
  have h2 : c = Conduct.refrain := hc.2
  rw [h1] at h2
  exact absurd h2 (by decide)

/-! ## Controls -/

/-- If čl. 57 is a circumstance that excludes prosecution under ZKP čl. 231 st. 3, the federal law stops wherever čl. 57 does. -/
theorem no_conflict_if_excluding_circumstance :
    ¬ GenuineConflict (mustProsecute .excludingCircumstance) (noProsecution .excludingCircumstance) := by
  rintro ⟨s, ⟨ha, hb, _⟩, _⟩
  exact ha.2 (shieldAsCircumstance .excludingCircumstance) (by simp [mustProsecute]) ⟨rfl, hb.1⟩

/-- If čl. 8 of the law on immunity deleted čl. 57 itself, nothing is left to collide. -/
theorem no_conflict_if_deleted : ¬ GenuineConflict (mustProsecute .deleted) (noProsecution .deleted) := by
  rintro ⟨s, ⟨_, hb, _⟩, _⟩
  exact hb.2 (deletion .deleted) (by simp [noProsecution]) rfl

/-- If 'zakonom' in ZKP čl. 18 took in a canton's constitution, the duty would yield to čl. 57 and the pair would be settled. -/
theorem settled_if_constitution_is_law :
    Settled (noProsecution .federalLawKeepsItsRule)
      { mustProsecute .federalLawKeepsItsRule with yields := fun src => src.rank = .law ∨ src.rank = .constitution } := by
  refine ⟨⟨.express, rfl, Or.inl (Or.inr rfl)⟩, ?_⟩
  have order : Jurisdiction.fbih ≠ .canton "Srednjobosanski" := by decide
  intro β hβ
  cases β with
  | specialis => exact order hβ.1
  | posterior => exact order hβ.1
  | superior =>
    rcases hβ.1 with h | h | h
    · exact order h.1
    · exact absurd h.1 (by decide)
    · exact (h : False)
  | express =>
    rcases hβ with h | h
    · exact h
    · exact order h.2.1

/-- Outside the office nothing collides. -/
theorem no_collision_private (r : Reading) (s : Case) (h : s.inOffice = false) : ¬ Collide (mustProsecute r) (noProsecution r) s := by
  intro hc
  have := hc.2.1.1.2
  rw [h] at this
  cases this

end BihLaw.Findings.Bih3022
