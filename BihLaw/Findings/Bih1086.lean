import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1086 (rejected): programmes of formal adult education in Srednjobosanski kanton: adopted by the Ministry (Zakon o obrazovanju odraslih osoba čl. 14 st. 6) vs 'programe iz stava (3)' adopted by the provider (čl. 14 st. 8)

Formalized in MH-924. Zakon o obrazovanju odraslih osoba (Službene novine Srednjobosanskog kantona 5/17, 10/21; 10/21 applied in
`corpus/`, no official consolidated text), čl. 14:

* st. 2: 'Programi formalnog obrazovanja obuhvaćaju: …'; st. 5: 'Programi neformalnog obrazovanja obuhvaćaju …'.
* st. 3 (inserted by 10/21): 'Programe formalnog obrazovanja odraslih osoba iz stava (2) ovoga člana može izvoditi samo onaj
  organizator obrazovanja … koji ima odobrenje za izvođenje određenoga programa.'
* st. 6: 'Programe iz stava (2) ovoga člana donosi Ministarstvo uz saglasnost Vlade Kantona.'
* st. 7: 'Programe iz stava (2) ovoga člana može predložiti i organizator obrazovanja odraslih osoba radi dobivanja odobrenja
  Ministarstva uz saglasnost Vlade Kantona.'
* st. 8: 'Programe iz stava (3) ovoga člana donosi organizator obrazovanja.'

In 5/17 the non-formal programmes stood in st. 3 and st. 8 was st. 6. 10/21 čl. 2 inserted two paragraphs after st. 2 and
renumbered the rest without touching the references inside them.

**Why the finding is rejected.** The reference in st. 8 is read as meaning the non-formal programmes, now st. 5
(`Reference.corrected`), because the article itself excludes the printed number:
* st. 3 names no programmes of its own. It speaks of those 'iz stava (2)', and the two neighbouring paragraphs cite st. 2
  for them; a third paragraph on the same programmes would do so too.
* st. 7 lets a provider only propose a formal programme, for the Ministry's approval. If st. 8 let the provider adopt it,
  st. 7 would have no use.
* On the printed number nobody adopts non-formal programmes, though st. 9 presupposes that they exist before the Ministry
  approves them as publicly valid.
* 10/21 only renumbered the paragraph; it shows no intention to move formal programmes to the providers.

So read, the two paragraphs share no programme (`no_collision`). On the printed number they would collide
(`literal_conflict`). BIH-0060, certified on a literal wrong reference, is different: there two paragraphs could have been
meant and the text did not say which. The leftover number is a drafting error to be corrected, not a conflict.
-/

namespace BihLaw.Findings.Bih1086

/-- The two kinds of programme of čl. 14 (st. 2 and st. 5). -/
inductive Programme where
  | formal | nonFormal
  deriving DecidableEq

/-- Who adopts a programme. -/
inductive Adopter where
  /-- The Ministry with the consent of the Government. -/
  | ministryWithConsent
  | provider
  deriving DecidableEq

/-- What 'iz stava (3)' in st. 8 names. -/
inductive Reference where
  /-- The number as printed: the programmes the present st. 3 speaks of, the formal ones of st. 2. -/
  | asPrinted
  /-- The paragraph the words were written for: the non-formal programmes, now st. 5. -/
  | corrected

def Reference.names : Reference → Programme
  | .asPrinted => .formal
  | .corrected => .nonFormal

def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o obrazovanju odraslih osoba",
    gazette := "Službene novine Srednjobosanskog kantona 5/17, 10/21", article }

/-- Čl. 14 st. 6 (quoted above). Condition: a programme of st. 2. 'donosi': the one who adopts it. -/
def ministryAdopts : Norm Programme Adopter :=
  { source := src "čl. 14 st. 6"
    scope := fun p => p = .formal
    deontic := .duty fun _ a => a = .ministryWithConsent }

/-- Čl. 14 st. 8 (quoted above). Condition: a programme the reference names. -/
def providerAdopts (r : Reference) : Norm Programme Adopter :=
  { source := src "čl. 14 st. 8"
    scope := fun p => p = r.names
    deontic := .duty fun _ a => a = .provider }

/-- With the reference read as st. 5, no programme falls under both paragraphs. -/
theorem no_collision (p : Programme) : ¬ Collide ministryAdopts (providerAdopts .corrected) p := by
  intro ⟨⟨h1, _⟩, ⟨h2, _⟩, _⟩
  have h1' : p = .formal := h1
  have h2' : p = .nonFormal := h2
  rw [h1'] at h2'
  exact Programme.noConfusion h2'

/-- The rejection of BIH-1086. -/
theorem not_genuine : ∀ p, ¬ GenuineConflictAt ministryAdopts (providerAdopts .corrected) p :=
  fun p h => no_collision p h.1

/-- So read, each kind of programme has its adopter (the theorem above is not vacuous). -/
theorem each_governed :
    ministryAdopts.applies .formal ∧ (providerAdopts .corrected).applies .nonFormal :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl⟩

/-- The candidate's reading, not taken: on the printed number both paragraphs govern a formal programme (the programme for a
first occupation, say) and name different adopters, with nothing to order them. -/
theorem literal_conflict : GenuineConflict ministryAdopts (providerAdopts .asPrinted) := by
  refine ⟨.formal, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  intro a ⟨h1, h2⟩
  have h1' : a = .ministryWithConsent := h1
  have h2' : a = .provider := h2
  rw [h1'] at h2'
  exact Adopter.noConfusion h2'

end BihLaw.Findings.Bih1086
