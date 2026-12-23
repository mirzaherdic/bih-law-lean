import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0654 (rejected): appeal against a decision of the cantonal inspector (čl. 175 st. 2 and 4) and no appeal against the decision of 'županijski inspektor, odnosno Ministarstvo' (čl. 175 st. 5)

Zakon o prostornom uređenju i građenju Županije Posavske (Narodne novine Županije Posavske 6/16, 10/19, 9/24; 6/16 with
the amending laws applied by hand in MH-163), čl. 175:

* st. 1: "U postupku inspekcijskog nadzora primjenjuju se odredbe Zakona o upravnom postupku …, ako odredbama ovog
  Zakona nije drugačije utvrđeno. O poduzimanju mjera i aktivnosti u skladu sa ovim Zakonom, inspektor donosi rješenje."
* st. 2: "Na rješenje županijskog ili gradskog/općinskog inspektora može se izjaviti žalba u roku od 15 dana od prijema
  rješenja."
* st. 4: "Žalba se podnosi županijskom inspektoru, ako je rješenje donio općinski odnosno gradski inspektor a ako je
  rješenje donio županijski inspektor, žalba se podnosi nadležnom Ministarstvu."
* st. 5: "Na rješenje koje je donio županijski inspektor, odnosno Ministarstvo, ne može se uložiti žalba, ali se može
  pokrenuti upravni spor nadležnom Županijskim sudom u roku od 30 dana od dana prijema rješenja."

Formalized in MH-728.

**The reading decides.** Read word by word, st. 5 denies the appeal against every decision of the cantonal inspector,
also the first-instance one st. 2 and 4 make appealable (`Reading.literal`); then the two collide (`literal_genuine`).
The act's own reading is that st. 5 speaks of the decisions on the appeal of st. 4 (`Reading.onAppeal`):

1. St. 4 names two bodies that decide appeals, the cantonal inspector and the Ministry, and the next paragraph names
   the same two in the same order, joined by 'odnosno' (respectively).
2. The Ministry orders no inspection measures itself (st. 1: 'inspektor donosi rješenje'; čl. 158 st. 2: the supervision
   is the inspectorate's), so in čl. 175 'rješenje koje je donio … Ministarstvo' can only be its decision on an appeal.
   The inspector's decision stands beside it in one phrase with one predicate.
3. Read literally, st. 5 would undo st. 2 for the cantonal inspector and the whole second clause of st. 4
   (`literal_undoes_appeal`): two rules of the same article without any case.
4. The act closes its other procedures the same way: appeal to the second-instance body, then no appeal, only an
   administrative dispute (čl. 130 st. 1–2, čl. 150 st. 1–2, čl. 156 st. 1–2: 'Protiv rješenja donesenih u drugostupanjskom
   postupku od strane Ministarstva, ne može se izjaviti žalba, ali se može pokrenuti upravni spor').
5. The Zakon o upravnom postupku, which st. 1 applies, has the same two steps: an appeal against a first-instance
   decision (čl. 11 st. 1), none against a second-instance one (čl. 11 st. 4).

On that reading st. 2 and 4 govern the decisions ordering measures (st. 1, first instance) and st. 5 the decisions on
appeals against them: no decision is under both (`disjoint`), so there is no conflict (`not_genuine`).
-/

namespace BihLaw.Findings.Bih0654

open BihLaw

inductive Issuer where
  | municipalInspector
  | cantonalInspector
  | ministry
  deriving DecidableEq

/-- A decision in an inspection procedure under the act. -/
structure Decision where
  issuer : Issuer
  /-- It decides an appeal (čl. 175 st. 4), rather than ordering a measure in the first instance (st. 1). -/
  onAppeal : Bool

/-- The step the party takes against it. -/
inductive Step where
  | appeal
  | administrativeDispute
  | none
  deriving DecidableEq

/-- What 'rješenje koje je donio županijski inspektor, odnosno Ministarstvo' in st. 5 means. -/
inductive Reading where
  /-- every decision these bodies make -/
  | literal
  /-- their decisions on the appeals st. 4 sends them -/
  | onAppeal

def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju Županije Posavske",
    gazette := "Narodne novine Županije Posavske 6/16, 10/19, 9/24", article }

/-- Čl. 175 st. 2 with st. 4: an appeal lies against the decision of a cantonal or city/municipal inspector.

Conditions encoded: the inspector made the decision, and it is the one of st. 1, 'o poduzimanju mjera i aktivnosti' (first
instance). Allows: the appeal. The body it goes to (st. 4) and the 15 days do not matter to the collision. -/
def appealAllowed : Norm Decision Step :=
  { source := src "čl. 175 st. 4"
    scope := fun d => d.onAppeal = false ∧ (d.issuer = .municipalInspector ∨ d.issuer = .cantonalInspector)
    deontic := .permission fun _ c => c = .appeal }

/-- Čl. 175 st. 5, by reading: the decision was made by the cantonal inspector or the Ministry, on the second reading in
deciding an appeal. Compliant: every step but an appeal. -/
def noAppeal (r : Reading) : Norm Decision Step :=
  { source := src "čl. 175 st. 5"
    scope := fun d => (d.issuer = .cantonalInspector ∨ d.issuer = .ministry) ∧
      match r with
      | .literal => True
      | .onAppeal => d.onAppeal = true
    deontic := .duty fun _ c => c ≠ .appeal }

/-- On the act's reading no decision is under both paragraphs. -/
theorem disjoint (d : Decision) : ¬ (appealAllowed.applies d ∧ (noAppeal .onAppeal).applies d) := by
  rintro ⟨⟨⟨h, _⟩, _⟩, ⟨⟨_, h'⟩, _⟩⟩
  have h'' : d.onAppeal = true := h'
  rw [h] at h''
  cases h''

/-- The rejection: on the act's reading there is no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict appealAllowed (noAppeal .onAppeal) :=
  fun ⟨d, h, _⟩ => disjoint d ⟨h.1, h.2.1⟩

/-- On that reading st. 5 is not empty: it covers the decisions on appeal of both bodies st. 4 names. -/
theorem covers_both_appeal_bodies :
    (noAppeal .onAppeal).scope ⟨.cantonalInspector, true⟩ ∧ (noAppeal .onAppeal).scope ⟨.ministry, true⟩ :=
  ⟨⟨Or.inl rfl, rfl⟩, ⟨Or.inr rfl, rfl⟩⟩

/-- On the literal reading st. 5 forbids the appeal in every case in which st. 2 and 4 allow one against the cantonal
inspector's decision: the second clause of st. 4 would have no case. -/
theorem literal_undoes_appeal (d : Decision) (h : d.issuer = .cantonalInspector) :
    (noAppeal .literal).applies d :=
  Norm.applies_of_no_exceptions rfl ⟨Or.inl h, trivial⟩

/-- What the rejection depends on: on the literal reading the collision would be genuine. -/
theorem literal_genuine : GenuineConflict appealAllowed (noAppeal .literal) := by
  refine ⟨⟨.cantonalInspector, false⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl⟩, literal_undoes_appeal _ rfl, .appeal, rfl, fun h => h rfl⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.municipalInspector, false⟩) ⟨rfl, Or.inl rfl⟩ ?_)
      (not_moreSpecific_of (t := ⟨.ministry, true⟩) ⟨Or.inr rfl, trivial⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  rintro ⟨h | h, _⟩ <;> cases h

end BihLaw.Findings.Bih0654
