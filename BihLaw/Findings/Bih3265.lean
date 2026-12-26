import BihLaw.Findings.Bih2374

/-!
# BIH-3265: criminal investigation of a judge in Kanton 10 for an act in office: not prevented by immunity (Zakon o VSTV čl. 87 st. 2) vs no prosecution for any act in office (Ustav Hercegbosanske županije čl. 54 st. 2)

Formalized in MH-2264, the pair of BIH-2374 (Zapadnohercegovački kanton) in another canton. The state norm, the situation, the open term and the
two readings of 'krivično gonjenje' are those of `BihLaw.Findings.Bih2374`, whose header quotes the state law čl. 87 and the FBiH Zakon o
krivičnom postupku čl. 223 and 231.

Ustav Hercegbosanske županije čl. 54 st. 2 (3/96; touched by no amendment; 'odgovorni građanskom' as printed): 'Suci Županijskog i općinskih sudova neće biti
krivično gonjeni niti odgovorni građanskom postupku za bilo koju radnju učinjenu u vršenju svoje funkcije.'

Modelling choices.
* The paragraph has the conditions of Ustav Županije Zapadnohercegovačke čl. 55 st. 2: a judge of the cantonal or a municipal court, any act
  done in office ('u vršenju svoje funkcije', there 'u obavljanju svoje dužnosti').
* **The reading that decides** is the one of BIH-2374: the conflict holds if an investigation is already 'krivično gonjenje' (`conflict`), and
  nothing collides if prosecution begins with the indictment (`no_collision_if_from_indictment`) or if the immunity itself makes the
  investigation one not run 'u skladu sa zakonom' (`no_collision_if_immunity_makes_unlawful`). The text does not decide between them.
* **Čl. 52 st. 2** of the same Constitution leaves the 'uvjeti službe' to a law of the canton and does not name immunity: no clause by which čl. 54
  gives way to the state law.
-/

namespace BihLaw.Findings.Bih3265

open BihLaw.Findings.Bih2374 (Case Conduct Act Prosecution suspicion mayInvestigate mayInvestigateUnlessImmune suspected)

def constitution (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .constitution,
    act := "Ustav Hercegbosanske županije",
    gazette := "Narodne novine Hercegbosanske županije 3/96 (pročišćen tekst; first published in 1/96), 9/00, 9/04, 10/05; Službene novine Federacije BiH 24/98 (presuda Ustavnog suda FBiH U-11/97)",
    article }

/-- čl. 54 st. 2 (quoted above). Conditions encoded: a judge of the courts it names; any act in the performance of the office. Compliant: no
step that is prosecution on the reading `r`. -/
def noProsecution (r : Prosecution) : Norm Case Conduct :=
  { source := constitution "čl. 54 st. 2"
    scope := fun s => s.courtNamed = true ∧ s.act ≠ .outsideOffice
    deontic := .duty fun _ c => c ≠ .charge ∧ (r = .fromInvestigation → c ≠ .investigate) }

theorem collides (act : Act) (hact : act ≠ .outsideOffice) (h : Determined [suspicion] (suspected act)) :
    GenuineConflictAt mayInvestigate (noProsecution .fromInvestigation) (suspected act) :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (List.Mem.head _)⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, hact⟩,
    ⟨.investigate, rfl, fun hc => hc.2 rfl rfl⟩⟩,
   unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A judge of a municipal court in the canton is suspected of having falsified the record of a case assigned to them, an act in office that is neither
an opinion nor a decision. On well-founded suspicion the state law lets the investigation run; the Constitution excludes prosecution, of which the
investigation is a part on this reading. -/
theorem conflict (h : Determined [suspicion] (suspected .otherActInOffice)) :
    GenuineConflict mayInvestigate (noProsecution .fromInvestigation) :=
  ⟨_, collides _ (by decide) h⟩

/-- The same for a decision in office, where the judge has the immunity of čl. 87 st. 1 too. -/
theorem conflict_decision (h : Determined [suspicion] (suspected .opinionOrDecision)) :
    GenuineConflict mayInvestigate (noProsecution .fromInvestigation) :=
  ⟨_, collides _ (by decide) h⟩

/-! ## Controls -/

/-- If prosecution begins with the indictment, the investigation honours both. -/
theorem no_collision_if_from_indictment (s : Case) : ¬ Collide mayInvestigate (noProsecution .fromIndictment) s := by
  intro ⟨_, _, c, hc, hn⟩
  have hc' : c = .investigate := hc
  subst hc'
  exact hn ⟨by decide, fun h => Prosecution.noConfusion h⟩

/-- If the immunity makes the investigation unlawful (ZKP čl. 231 st. 3), the state law does not allow it and nothing collides. -/
theorem no_collision_if_immunity_makes_unlawful (s : Case) :
    ¬ Collide mayInvestigateUnlessImmune (noProsecution .fromInvestigation) s :=
  fun ⟨ha, hb, _⟩ => ha.2 _ (List.Mem.head _) hb.1

end BihLaw.Findings.Bih3265
