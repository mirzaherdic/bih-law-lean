import BihLaw.Findings.Bih3022

/-!
# BIH-3264: prosecution of a minister of Kanton 10 for an act in office: no criminal prosecution at all (Ustav Hercegbosanske županije čl. 43) vs the prosecutor must prosecute, and members of cantonal governments have immunity from civil liability only (FBiH Zakon o krivičnom postupku čl. 18; Zakon o imunitetu čl. 3 st. 2, 5)

Formalized in MH-2264, the pair of BIH-3022 (Srednjobosanski kanton) in another canton. The federal norm, the situation, the open term and the three
readings (`Reading`) are those of `BihLaw.Findings.Bih3022`, whose header quotes ZKP čl. 18, 223 and 231 st. 3 and the law on immunity čl. 3, 5 and 8.

Ustav Hercegbosanske županije čl. 43 (3/96; touched by no amendment): 'Župan, predsjednik i zamjenici predsjednika i ministri ne mogu biti krivično gonjeni,
niti odgovorni u građanskom postupku za bilo koju radnju učinjenu u vršenju svojih ovlasti.'

Modelling choices.
* Čl. 43 has the conditions of Ustav SBK čl. 57: one of the offices it names, an act done in office ('u vršenju svojih ovlasti', there 'svoje
  funkcije'). Like čl. 57 it knows no approval, so ZKP čl. 223 has nothing to take hold of.
* **Offices.** 'Predsjednik' and 'zamjenici predsjednika' are those of the Government (čl. 37 st. 1). The witness is a minister, whom the law on
  immunity čl. 3 st. 2 covers as a member of a cantonal government. The župan is not named there; the finding is to be read for the Government.
* **Civil liability** is left out: čl. 3 st. 2 excludes it too.
* **Priority.** Two legal orders (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih3264

open BihLaw.Findings.Bih3022 (Case Conduct Reading evidence Shielded shieldAsCircumstance mustProsecute deletion witness federal_applies)

def constitution (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .constitution,
    act := "Ustav Hercegbosanske županije",
    gazette := "Narodne novine Hercegbosanske županije 3/96 (pročišćen tekst; first published in 1/96), 9/00, 9/04, 10/05; Službene novine Federacije BiH 24/98 (presuda Ustavnog suda FBiH U-11/97)",
    article }

/-- Čl. 43 (quoted above). Conditions encoded: one of the offices named, an act done in office. -/
def noProsecution (r : Reading) : Norm Case Conduct :=
  { source := constitution "čl. 43"
    scope := Shielded
    exceptions := [deletion r]
    deontic := .duty fun _ c => c = .refrain }

theorem cantonal_applies : (noProsecution .federalLawKeepsItsRule).applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [noProsecution, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  intro hc
  exact absurd (show Reading.federalLawKeepsItsRule = .deleted from hc) (by decide)

/-- A minister of the canton knowingly signed an unlawful decision that gave public money to a relative's firm, an act in office: čl. 43 forbids the
prosecution. There is evidence of an offence, neither limitation nor amnesty applies, and the law on immunity protects a minister from civil
liability only: ZKP čl. 18 orders it. No conduct honours both. Rests on the reading `federalLawKeepsItsRule`. -/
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

/-- If čl. 43 is a circumstance that excludes prosecution under ZKP čl. 231 st. 3, the federal law stops wherever čl. 43 does. -/
theorem no_conflict_if_excluding_circumstance :
    ¬ GenuineConflict (mustProsecute .excludingCircumstance) (noProsecution .excludingCircumstance) := by
  rintro ⟨s, ⟨ha, hb, _⟩, _⟩
  exact ha.2 (shieldAsCircumstance .excludingCircumstance) (by simp [mustProsecute]) ⟨rfl, hb.1⟩

/-- If čl. 8 of the law on immunity deleted čl. 43 itself, nothing is left to collide. -/
theorem no_conflict_if_deleted : ¬ GenuineConflict (mustProsecute .deleted) (noProsecution .deleted) := by
  rintro ⟨s, ⟨_, hb, _⟩, _⟩
  exact hb.2 (deletion .deleted) (by simp [noProsecution]) rfl

/-- If 'zakonom' in ZKP čl. 18 took in a canton's constitution, the duty would yield to čl. 43 and the pair would be settled. -/
theorem settled_if_constitution_is_law :
    Settled (noProsecution .federalLawKeepsItsRule)
      { mustProsecute .federalLawKeepsItsRule with yields := fun src => src.rank = .law ∨ src.rank = .constitution } := by
  refine ⟨⟨.express, rfl, Or.inl (Or.inr rfl)⟩, ?_⟩
  have order : Jurisdiction.fbih ≠ .canton "10" := by decide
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

end BihLaw.Findings.Bih3264
