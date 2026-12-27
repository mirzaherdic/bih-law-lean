import BihLaw.Findings.Bih2374

/-!
# BIH-3462: criminal investigation of a judge in Unsko-sanski kanton for an act in office: not prevented by immunity (Zakon o VSTV čl. 87 st. 2, with st. 1) vs no prosecution for any act in office (Constitution of the canton čl. V.C.8 st. 1)

Formalized in MH-2422, the pair of BIH-2374 (Zapadnohercegovački kanton) and BIH-3275 (Posavina) in another canton. The state norm, the situation, the open term
and the two readings of 'krivično gonjenje' are those of `BihLaw.Findings.Bih2374`, whose header quotes the state law čl. 87 and the FBiH Zakon o krivičnom
postupku čl. 223 and 231.

Ustav Unsko-sanskog kantona (official consolidated text 1/04, with 11/04, which left these articles alone):
* čl. V.C.8 st. 1: 'Sudac suda u Kantonu ne može biti krivično gonjen ni odgovoran u građanskom postupku za bilo koju radnju učinjenu u obavljanju sudačke
  funkcije.'
* čl. V.C.14 st. 3: 'Uslovi obavljanja funkcije, uključujući i imunitet za suce kantonalnog suda utvrđuju se zakonom Federacije.' Čl. VI.17 st. 3 says the same
  for the judges of the municipal courts.

Modelling choices.
* **Courts.** 'Sudac suda u Kantonu' is a judge of the cantonal court or of a municipal court in the canton (`courtNamed`).
* **The reading that decides** is the one of BIH-2374: the conflict holds if an investigation is already 'krivično gonjenje' (`conflict`), and nothing collides if
  prosecution begins with the indictment (`no_collision_if_from_indictment`) or if the immunity itself makes the investigation one not run 'u skladu sa
  zakonom' (`no_collision_if_immunity_makes_unlawful`). The text does not decide between them.
* **Čl. V.C.14 st. 3 and VI.17 st. 3** are not taken as a clause by which čl. V.C.8 gives way: they do not say so, and čl. V.C.8 stands beside them. Unlike the
  Posavina text ('zakonom'), they name a law *of the Federation*. So even read as such a clause they do not make room for the state law (`conflict_if_left_to_federation_law`).
  Only if 'zakon Federacije' is stretched to the state law that now regulates the judges is the pair settled (`settled_if_left_to_any_law`).
* **Čl. 93** of the state law ends contrary provisions of laws, not of constitutions. Two legal orders: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih3462

open BihLaw.Findings.Bih2374 (Case Conduct Act Prosecution suspicion mayInvestigate mayInvestigateUnlessImmune suspected)

def constitution (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .constitution,
    act := "Ustav Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 1/04 (prečišćeni tekst; Sl. list 1/95, 2/97, Sl. glasnik 9/99, 5/00, 3/03, 11/03), 11/04",
    article }

/-- Čl. V.C.8 st. 1 (quoted above). Conditions encoded: a judge of a court in the canton; any act in the performance of the judicial office. Compliant: no
step that is prosecution on the reading `r`. -/
def noProsecution (r : Prosecution) : Norm Case Conduct :=
  { source := constitution "čl. V.C.8 st. 1"
    scope := fun s => s.courtNamed = true ∧ s.act ≠ .outsideOffice
    deontic := .duty fun _ c => c ≠ .charge ∧ (r = .fromInvestigation → c ≠ .investigate) }

theorem collides (act : Act) (hact : act ≠ .outsideOffice) (h : Determined [suspicion] (suspected act)) :
    Collide mayInvestigate (noProsecution .fromInvestigation) (suspected act) :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (List.Mem.head _)⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, hact⟩,
    ⟨.investigate, rfl, fun hc => hc.2 rfl rfl⟩⟩

/-- A judge of a municipal court in the canton is suspected of having falsified the record of a case assigned to them, an act in office that is neither an
opinion nor a decision. On well-founded suspicion the state law lets the investigation run; the Constitution excludes prosecution, of which the investigation is
a part on this reading. -/
theorem conflict (h : Determined [suspicion] (suspected .otherActInOffice)) :
    GenuineConflict mayInvestigate (noProsecution .fromInvestigation) :=
  ⟨_, collides _ (by decide) h, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for a decision in office, where the judge has the immunity of čl. 87 st. 1 too. -/
theorem conflict_decision (h : Determined [suspicion] (suspected .opinionOrDecision)) :
    GenuineConflict mayInvestigate (noProsecution .fromInvestigation) :=
  ⟨_, collides _ (by decide) h, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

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

/-- Čl. V.C.8 st. 1 read as giving way to the 'zakon Federacije' of čl. V.C.14 st. 3 and VI.17 st. 3. -/
def noProsecutionUnlessFederationLaw : Norm Case Conduct :=
  { noProsecution .fromInvestigation with yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law }

/-- On that reading too the state law, which is no law of the Federation, collides unsettled. -/
theorem conflict_if_left_to_federation_law (h : Determined [suspicion] (suspected .otherActInOffice)) :
    GenuineConflict mayInvestigate noProsecutionUnlessFederationLaw :=
  ⟨_, collides _ (by decide) h, unsettled_of_order_ne (by decide) (fun h => h)
    (fun h => absurd (show Jurisdiction.state = .fbih from h.1) (by decide))⟩

/-- Čl. V.C.8 st. 1 read as giving way to whatever law regulates the immunity of the judges. -/
def noProsecutionUnlessLaw : Norm Case Conduct :=
  { noProsecution .fromInvestigation with yields := fun src => src.rank = .law }

/-- On that wider reading the pair is settled for the state law. -/
theorem settled_if_left_to_any_law : Settled mayInvestigate noProsecutionUnlessLaw := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  have order : Jurisdiction.canton "Unsko-sanski" ≠ .state := by decide
  intro β hp
  cases β with
  | specialis => exact order hp.1
  | posterior => exact order hp.1
  | express => exact hp.elim (fun h => h) (fun h => h.1)
  | superior =>
    rcases hp.1 with h | h | h
    · exact order h.1
    · exact order h.1
    · exact h

end BihLaw.Findings.Bih3462
