import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0293: who appoints the director of a public secondary school in Republika Srpska: the school board (state Okvirni zakon o osnovnom i srednjem obrazovanju čl. 52 st. 1; for vocational schools also Okvirni zakon o srednjem stručnom obrazovanju i obuci čl. 17 st. 1) vs the RS Government on the minister's proposal (RS Zakon o srednjem obrazovanju i vaspitanju čl. 130 st. 2)

Formalized in MH-512.

Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 18/03), čl. 52 st. 1:
'Direktora javne škole imenuje školski odbor, po proceduri koja se bliže uređuje zakonima entiteta, kantona, Brčko
Distrikta BiH i općim aktima škole.' Text: 18/03 as published (APOSO copy, no amending law).

Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini (Službeni glasnik BiH 63/08), čl. 17 st. 1:
'Direktora javne škole imenuje školski odbor u skladu sa Statutom/pravilima škole i odgovarajućim zakonima koje donose
nadležne obrazovne vlasti koji uključuju i reguliranje mandata direktora.' 'Škole' are the institutions of secondary
vocational education and training: 'srednja škola organizirana kao srednja tehnička i stručna škola, umjetnička škola,
škole posebne namjene i druge vrste škola …' (čl. 2 tač. b). Text: 63/08 as published (APOSO copy, no amending law).

Zakon o srednjem obrazovanju i vaspitanju (Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26),
čl. 130 st. 2: 'Na prijedlog ministra, Vlada imenuje za direktora jednog od kandidata sa spiska iz člana 128. stav 1.
tačka 10) ovog zakona.' čl. 131 st. 1: 'Školski odbor privatne škole imenuje direktora škole.' Text: 41/18 with the
amendments applied by hand; none touches čl. 127–131.

Modelling choices.
* Situation: a secondary school in Republika Srpska whose director is to be appointed; `isPublic` (framework 'javne
  škole'; RS čl. 131 'privatne škole') and `vocational` (a school within 63/08 čl. 2 tač. b, which only the 63/08 norm
  needs).
* Conduct: the organ that issues the act appointing the director (`Appointer`). An appointment is one act of one
  organ: the RS law gives the board of a public school the competition, the review of applications and the list of
  eligible candidates (čl. 128 st. 1 tač. 8–10, čl. 130 st. 1), not the appointment, which it gives to the board only
  in a private school (čl. 131 st. 1).
* RS čl. 130 st. 2 as written covers every school the law governs; čl. 131 st. 1 takes private schools out (an
  `Exception`).
* Reading: 'po proceduri koja se bliže uređuje zakonima entiteta' (18/03) and 'u skladu sa … odgovarajućim zakonima
  … koji uključuju i reguliranje mandata direktora' (63/08) leave the procedure and the term to the entity, not the
  choice of the appointing organ, which both articles name themselves. 18/03 čl. 50 st. 1 is the general clause on
  the competences of organs; čl. 52 st. 1 the specific one for the director of a public school.
* Binding force: 18/03 čl. 1 st. 16 and čl. 59 st. 3, 63/08 čl. 24. Whether the State could bind the entities in
  education at all is a constitutional question this module does not decide; no clause of either act orders the
  norms, so no reconciling priority rule applies (`unsettled_of_order_ne`). The two framework norms name the same
  organ and do not collide with each other.
-/

namespace BihLaw.Findings.Bih0293

/-- A secondary school in Republika Srpska whose director is to be appointed. -/
structure School where
  /-- A public school ('javne škole'), not a private one ('privatne škole', RS čl. 131). -/
  isPublic : Bool
  /-- A secondary vocational school within 63/08 čl. 2 tač. b ('srednja tehnička i stručna škola, umjetnička škola,
  škole posebne namjene …'). -/
  vocational : Bool
  deriving Repr

/-- The organ that issues the act appointing the director. -/
inductive Appointer where
  | schoolBoard
  | government
  deriving Repr, DecidableEq

/-- 18/03 čl. 52 st. 1: 'Direktora javne škole imenuje školski odbor'.

Conditions encoded: a public school. Compliant: the school board appoints. -/
def framework : Norm School Appointer :=
  (fixes
    { jurisdiction := .state, rank := .law,
      act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
      gazette := "Službeni glasnik BiH 18/03",
      article := "čl. 52 st. 1" }
    (fun s => s.isPublic = true) Appointer.schoolBoard).toNorm

/-- 63/08 čl. 17 st. 1: 'Direktora javne škole imenuje školski odbor …', 'škole' as defined in čl. 2 tač. b.

Conditions encoded: a public school of secondary vocational education. Compliant: the school board appoints. -/
def frameworkVocational : Norm School Appointer :=
  (fixes
    { jurisdiction := .state, rank := .law,
      act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
      gazette := "Službeni glasnik BiH 63/08",
      article := "čl. 17 st. 1" }
    (fun s => s.isPublic = true ∧ s.vocational = true) Appointer.schoolBoard).toNorm

/-- RS čl. 130 st. 2: 'Na prijedlog ministra, Vlada imenuje za direktora jednog od kandidata sa spiska …'.

Conditions encoded: a school under the RS law (the article has no other condition). Exception: čl. 131 st. 1, the
board of a private school appoints its director. Compliant: the Government appoints. -/
def rsLaw : Norm School Appointer :=
  { (fixes
      { jurisdiction := .rs, rank := .law,
        act := "Zakon o srednjem obrazovanju i vaspitanju",
        gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26",
        article := "čl. 130 st. 2" }
      (fun _ => True) Appointer.government).toNorm with
    exceptions :=
      [{ source :=
          { jurisdiction := .rs, rank := .law,
            act := "Zakon o srednjem obrazovanju i vaspitanju",
            gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26",
            article := "čl. 131 st. 1" },
         holds := fun s => s.isPublic = false }] }

/-- Witness: a public secondary technical school in Republika Srpska (say in Doboj) whose director's term ends. The
board announces the competition and sends the minister the list of eligible candidates (čl. 128 st. 1 tač. 8–10). -/
def witness : School := { isPublic := true, vocational := true }

theorem rsLaw_applies : rsLaw.applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp [rsLaw] at he
  subst he
  simp [witness]

/-- In the witness both norms govern: the school is public (18/03 čl. 52 st. 1) and not private (RS čl. 131 st. 1
does not apply). The framework law makes the board the appointing organ; the RS law the Government. One appointment,
one appointing organ: no conduct honours both. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict framework rsLaw :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, rsLaw_applies,
    fun _ ⟨h1, h2⟩ => Appointer.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same collision with the 63/08 norm, the witness being a vocational (technical) school. -/
theorem conflict_vocational : GenuineConflict frameworkVocational rsLaw :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, rsLaw_applies,
    fun _ ⟨h1, h2⟩ => Appointer.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0293
