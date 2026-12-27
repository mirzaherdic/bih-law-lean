import BihLaw.Defeasible

/-!
# BIH-3367, second formalization (MH-2489)

Written from the claim and the articles alone. Under čl. 78 of the FBiH Zakon o prekršajima the court declares an accused who
misses the hearing liable "zbog propuštanja"; the evidence serves only to set the sanction. Čl. 66 gives the reason: the accused
is deemed to have accepted liability. The European Convention čl. 6 st. 2 presumes the accused innocent until guilt is proved
according to law.

Two questions are left to a court and are hypotheses of the theorem: whether the misdemeanour is a 'krivično djelo' in the
Convention's sense, and whether an acceptance deemed from absence is itself proof 'po zakonu'.
-/

namespace BihLaw.Findings.Bih3367CrossCheck

/-- How the proceedings were started (čl. 53 st. 1). -/
inductive Start where
  | order
  | request
  deriving Repr, DecidableEq

inductive Charge where
  | misdemeanour
  | crime
  deriving Repr, DecidableEq

/-- The day of the oral hearing; the court is about to decide. -/
structure Situation where
  charge : Charge
  start : Start
  /-- The hearing was set and the accused summoned under čl. 65 st. 3. -/
  summoned : Bool
  accusedAppears : Bool
  /-- The representative of the authorised body appears. -/
  authorityAppears : Bool
  /-- A ground of čl. 76 for discontinuing other than tač. 11 (limitation, immunity, not a misdemeanour, …). -/
  otherGroundToDiscontinue : Bool
  /-- The evidence proves that the accused did it. -/
  proved : Bool
  deriving Repr, DecidableEq

structure Decision where
  /-- The court declares the accused liable. -/
  liable : Bool
  deriving Repr, DecidableEq

def lawSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima"
    gazette := "Službene novine Federacije BiH 63/14, 19/25"
    article := article }

def conventionSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda"
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe / European Court of Human Rights, Bosnian translation)"
    article := "čl. 6 st. 2" }

/-- Is the misdemeanour a criminal offence for the Convention? -/
def criminalOffence : OpenTerm Situation :=
  { term := "optužen za krivično djelo"
    source := conventionSource
    decidedBy := "the court deciding on the misdemeanour, the Constitutional Court of BiH, the European Court of Human Rights"
    why := "the Convention does not define the term, and domestic law calls the act a misdemeanour" }

/-- Is an acceptance of liability that the law deems from absence a way of proving guilt 'according to law'? -/
def absenceIsProof : OpenTerm Situation :=
  { term := "dok se njegova krivica po zakonu ne dokaže"
    source := conventionSource
    decidedBy := "the court deciding on the misdemeanour, the Constitutional Court of BiH, the European Court of Human Rights"
    why := "the text does not say how far a law may presume guilt from the conduct of the accused in the proceedings" }

/-- Čl. 78: "Ako okrivljeni ne pristupi na usmeni pretres zakazan na osnovu zahtjeva za pokretanje prekršajnog postupka, sud će
donijeti rješenje kojim će okrivljenog oglasiti odgovornim zbog propuštanja. Sud će utvrditi odgovarajuću sankciju na osnovu
dokaza podnesenih od ovlaštenog organa." Čl. 66 tač. 2: the hearing is one set under čl. 65 st. 3, and the accused "smatrat će
se da je prihvatio odgovornost propuštanjem da se pojavi".

Exceptions: čl. 67 st. 2 and 3 (the authorised body does not appear: "sud će donijeti odluku o obustavljanju postupka"), and
the grounds of čl. 76 for discontinuing. Its tač. 11 ("nije dokazano da je okrivljeni počinio prekršaj") is not among them: čl. 78
founds liability on the absence and leaves the evidence only the sanction, as čl. 69 st. 1 does for an accused who accepts
liability. `no_conflict_if_proof_is_needed` shows what the other reading would give. In force 14. 8. 2014 (63/14, čl. 114). -/
def liableForAbsence : Norm Situation Decision :=
  { source := lawSource "čl. 78, čl. 66 tač. 2"
    enacted := 20140814
    scope := fun s => s.charge = .misdemeanour ∧ s.start = .request ∧ s.summoned = true ∧ s.accusedAppears = false
    exceptions :=
      [⟨lawSource "čl. 67 st. 2, 3", fun s => s.authorityAppears = false⟩,
       ⟨lawSource "čl. 76", fun s => s.otherGroundToDiscontinue = true⟩]
    deontic := .duty fun _ d => d.liable = true }

/-- Convention čl. 6 st. 2: "Svako ko je optužen za krivično djelo smatra se nevinim dok se njegova krivica po zakonu ne
dokaže." In force for BiH 12. 7. 2002 (general knowledge, not read in corpus/; the proof does not use the date). BiH Constitution
čl. II st. 2: "Ovi akti imaju prioritet nad svim ostalim zakonima" (`outranks`). -/
def presumption : Norm Situation Decision :=
  { source := conventionSource
    enacted := 20020712
    scope := fun s => s.charge = .crime ∨ criminalOffence.Holds s
    outranks := fun src => src.rank ≠ .constitution
    deontic := .duty fun s d => s.proved = false → ¬ absenceIsProof.Holds s → d.liable = false }

/-- The police request proceedings for a breach of public order. The accused is duly summoned and does not come; the officer
does. What the officer submits does not prove that the accused did it. -/
def witness : Situation :=
  { charge := .misdemeanour, start := .request, summoned := true, accusedAppears := false
    authorityAppears := true, otherGroundToDiscontinue := false, proved := false }

theorem law_applies : liableForAbsence.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [liableForAbsence, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [witness]

/-- **BIH-3367.** If the misdemeanour is a criminal offence for the Convention, and absence is not proof of guilt according to
law, the court must declare the absent accused liable (čl. 78) and must not (čl. 6 st. 2). -/
theorem conflict (hc : criminalOffence.Holds witness) (hp : ¬ absenceIsProof.Holds witness) :
    GenuineConflict liableForAbsence presumption := by
  refine ⟨witness, ⟨law_applies, Norm.applies_of_no_exceptions rfl (Or.inr hc), ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro d h
  have h1 : d.liable = true := h.1
  have h2 : d.liable = false := h.2 rfl hp
  rw [h1] at h2; cases h2

/-- The Convention is the norm to apply. -/
theorem convention_first : PrevailsBy .superior presumption liableForAbsence :=
  ⟨Or.inr (Or.inr (show Rank.law ≠ .constitution by decide)), fun h => h⟩

/-- Control: were čl. 76 tač. 11 also an exception to čl. 78, nothing would collide where guilt is not proved. -/
theorem no_conflict_if_proof_is_needed (s : Situation) (h : s.proved = false) :
    ¬ GenuineConflictAt
      { liableForAbsence with exceptions := [⟨lawSource "čl. 76 tač. 11", fun s => s.proved = false⟩] } presumption s :=
  not_genuine_of_defeated (Or.inl ⟨_, List.Mem.head _, h⟩)

/-- Control: where the evidence proves guilt, one decision honours both. -/
theorem no_conflict_if_proved (s : Situation) (h : s.proved = true) :
    ¬ GenuineConflictAt liableForAbsence presumption s :=
  fun hg => hg.1.2.2 ⟨true⟩ ⟨rfl, fun h' => by rw [h] at h'; cases h'⟩

/-- Control: when the authorised body does not come either, the proceedings are discontinued. -/
theorem no_conflict_if_authority_absent (s : Situation) (h : s.authorityAppears = false) :
    ¬ GenuineConflictAt liableForAbsence presumption s :=
  not_genuine_of_defeated (Or.inl ⟨_, List.Mem.head _, h⟩)

end BihLaw.Findings.Bih3367CrossCheck
