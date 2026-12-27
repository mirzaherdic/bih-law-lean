import BihLaw.Findings.Bih2374

/-!
# BIH-3512: criminal investigation of a judge in Bosansko-podrinjski kanton for an act in office: not prevented by immunity (Zakon o VSTV čl. 87 st. 2, with st. 1) vs no prosecution for any act in office (Constitution of the canton čl. 48)

Formalized in MH-2427, the pair of BIH-2374 (Zapadnohercegovački kanton) and BIH-3275 (Posavina) in another canton. The state norm, the situation, the open
term and the two readings of 'krivično gonjenje' are those of `BihLaw.Findings.Bih2374`, whose header quotes the state law čl. 87 and the FBiH Zakon o
krivičnom postupku čl. 223 and 231.

Ustav Bosansko-podrinjskog kantona Goražde:
* čl. 48 (text of 8/98): 'Sudije kantonalnih i opštinskih sudova neće biti krivično gonjeni niti odgovorni u građanskom postupku za bilo koju radnju učinjenu u
  vršenju svoje funkcije.'
* čl. 45 st. 2 (5/03): 'Uslovi obavljanja funkcije, uključujući i imunitet za sudije Kantonalnog suda utvrđuju se Zakonom Federacije.' Čl. 57 st. 7 (5/03)
  says the same for the judges of the municipal courts. 'Federacija' is the Federation of Bosnia and Herzegovina (čl. 2).

**Did čl. 45 st. 2 and 57 st. 7 displace čl. 48?** Read here as no:
* the amendments of 5/03 deleted the neighbours čl. 46 and 47 ('Članovi 46. i 47. se brišu', Amendment XXXVII) and left čl. 48 standing;
* the two paragraphs say which law regulates the immunity; they do not say that čl. 48 ends or that the law may narrow it;
* the federal Constitution has the same two rules side by side for the judges of the Federation's courts (čl. IV.C.5 and IV.C.7 tač. 2, BIH-2373).
This is an inference, not a clause. Read the other way, čl. 48 has nothing left to govern and nothing collides (`no_collision_if_displaced`).
Read as a clause by which čl. 48 only gives way to that law, it gives way to a law of the Federation, not to this state law, and the pair stays unsettled
(`conflict_if_yields_to_federal_law`). This differs from BIH-3275, where the text says only 'zakonom'.

Other modelling choices are those of BIH-2374: the conflict holds if an investigation is already 'krivično gonjenje' (`conflict`); nothing collides if
prosecution begins with the indictment (`no_collision_if_from_indictment`) or if the immunity itself makes the investigation one not run 'u skladu sa
zakonom' (`no_collision_if_immunity_makes_unlawful`). The text does not decide between them.
-/

namespace BihLaw.Findings.Bih3512

open BihLaw.Findings.Bih2374 (Case Conduct Act Prosecution suspicion mayInvestigate mayInvestigateUnlessImmune suspected)

def constitution (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .constitution,
    act := "Ustav Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 8/98 (prečišćeni tekst), 10/00, 5/03, 8/04",
    article }

/-- Čl. 48 (quoted above). Conditions encoded: a judge of the courts it names; any act in the performance of the office. Compliant: no step that is
prosecution on the reading `r`. -/
def noProsecution (r : Prosecution) : Norm Case Conduct :=
  { source := constitution "čl. 48"
    scope := fun s => s.courtNamed = true ∧ s.act ≠ .outsideOffice
    deontic := .duty fun _ c => c ≠ .charge ∧ (r = .fromInvestigation → c ≠ .investigate) }

theorem collides (act : Act) (hact : act ≠ .outsideOffice) (h : Determined [suspicion] (suspected act)) :
    GenuineConflictAt mayInvestigate (noProsecution .fromInvestigation) (suspected act) :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (List.Mem.head _)⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, hact⟩,
    ⟨.investigate, rfl, fun hc => hc.2 rfl rfl⟩⟩,
   unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A judge in Goražde is suspected of having falsified the record of a case assigned to them, an act in office that is neither an opinion nor a decision. On
well-founded suspicion the state law lets the investigation run; the Constitution excludes prosecution, of which the investigation is a part on this
reading. -/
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

/-- Čl. 48 read as displaced by čl. 45 st. 2 (cantonal court) and čl. 57 st. 7 (municipal courts), which together cover every judge it names. -/
def noProsecutionDisplaced : Norm Case Conduct :=
  { noProsecution .fromInvestigation with
    exceptions := [{ source := constitution "čl. 45 st. 2, čl. 57 st. 7", holds := fun s => s.courtNamed = true }] }

/-- On that reading nothing collides. -/
theorem no_collision_if_displaced (s : Case) : ¬ Collide mayInvestigate noProsecutionDisplaced s :=
  fun ⟨_, hb, _⟩ => hb.2 _ (List.Mem.head _) hb.1.1

/-- Čl. 48 read as giving way to the law that čl. 45 st. 2 and 57 st. 7 name, a law of the Federation. -/
def noProsecutionUnlessFederalLaw : Norm Case Conduct :=
  { noProsecution .fromInvestigation with yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law }

/-- The state law is no law of the Federation, so on that reading the conflict with it stays. -/
theorem conflict_if_yields_to_federal_law (h : Determined [suspicion] (suspected .otherActInOffice)) :
    GenuineConflict mayInvestigate noProsecutionUnlessFederalLaw :=
  ⟨_, (collides .otherActInOffice (by decide) h).1,
   unsettled_of_order_ne (by decide) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

end BihLaw.Findings.Bih3512
