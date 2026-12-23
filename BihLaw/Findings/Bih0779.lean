import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0779 (rejected): appeal to the minister against the decision of 'županijski inspektor' (HNK Zakon o gradnji čl. 77 st. 4–5) and no appeal against a second-instance decision (FBiH Zakon o upravnom postupku čl. 11 st. 4)

Zakon o gradnji (Narodne novine Hercegovačko-neretvanske županije 4/13, 16/25; the Croatian edition, 16/25 applied in
MH-208), čl. 77 'Inspekcijsko rješenje':

* st. 4: "Na rješenje županijskog inspektora može se izjaviti žalba."
* st. 5: "Žalba iz stavka 4.ovoga članka izjavljuje se ministru u roku od 15 dana od dana dostavljanja rješenja."
* st. 6: "U odlučivanju po žalbi iz stavka 4. ovog članka ministar donosi rješenje protiv koga se ne može izjaviti žalba,
  ali se može pokrenuti upravni spor kod Županijskog suda."
* st. 7: "Protiv rješenja građevinskog inspektora jedinice lokalne samouprave može se izjaviti žalba županijskom
  inspektoru."

Zakon o upravnom postupku (Službene novine Federacije BiH 2/98, 48/99, 61/22), čl. 11 st. 4: "Protiv rješenja donesenog u
drugom stupnju žalba nije dopuštena."

Formalized in MH-790.

**The reading decides**, as in BIH-0654. Read word by word, st. 4 opens an appeal against every decision of the cantonal
inspector, also the one he makes on the appeal of st. 7 (`Reading.literal`); that would be a third instance the ZUP does
not allow, and a genuine conflict (`literal_genuine`). The act's own reading is that st. 4 speaks of the decisions the
cantonal inspector makes as an inspector, in the first instance (`Reading.firstInstance`):

1. The article is about the 'inspekcijsko rješenje', the decision ordering measures (its title and st. 1–3, 'rješenje o
   naređenim mjerama'). St. 4 and st. 7 divide those decisions by the inspector who made them, as čl. 69 st. 1–2 divides
   the supervision: cantonal inspector, appeal to the minister; municipal inspector, appeal to the cantonal inspector.
2. Čl. 70 st. 1 makes the same division, and there says of the cantonal inspector whose silence is taken to the minister
   that he acts 'kao nadležni prvostupanjski organ'.
3. The act knows two instances elsewhere: čl. 37 st. 7–10, an appeal against the decision 'donesenog u prvom stupnju', the
   decision on it 'je konačno', and 'Protiv konačnog rješenja ne može se izjaviti žalba'.
4. St. 7 is silent on the finality of the decision on the appeal, and čl. 79 st. 2 fills such a silence with the
   'propisi o upravnom postupku', so with ZUP čl. 11 st. 4 itself.
5. ZUP čl. 1 st. 2 lets a canton only add rules 'sukladna ovom zakonu': of two possible readings the one that agrees with
   the ZUP is to be taken.

On that reading no decision is under both norms (`disjoint`), so there is no conflict (`not_genuine`). BIH-0651 and
BIH-0652 differ: there the cantonal act opens the appeal against decisions made on an appeal (BIH-0651 in so many words,
'u drugostupanjskom postupku'; in BIH-0652 the Ministry decides only on appeal), and no reading removes the collision.
-/

namespace BihLaw.Findings.Bih0779

open BihLaw

inductive Issuer where
  /-- 'građevinski inspektor jedinice lokalne samouprave' -/
  | municipalInspector
  /-- 'županijski inspektor' -/
  | cantonalInspector
  /-- 'ministar' -/
  | minister
  deriving DecidableEq

/-- A decision in an inspection procedure. -/
structure Decision where
  issuer : Issuer
  /-- It was made on an appeal ('u drugom stupnju'), rather than ordering a measure in the first instance. -/
  onAppeal : Bool
  /-- The body is one of ZUP čl. 1 st. 1 and decides an 'upravna stvar'. -/
  underZup : Bool
  /-- A special federal law regulates the appeal in the field differently (ZUP čl. 2). -/
  federalLawDiffers : Bool

/-- The step the party takes against it. -/
inductive Step where
  | appeal
  | administrativeDispute
  | none
  deriving DecidableEq

/-- What 'rješenje županijskog inspektora' in čl. 77 st. 4 means. -/
inductive Reading where
  /-- every decision he makes -/
  | literal
  /-- the inspection decisions he makes in the first instance -/
  | firstInstance

def zg (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o gradnji",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 4/13, 16/25", article }

def zup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- Čl. 77 st. 4 (with st. 5), by reading. Conditions encoded: the cantonal inspector made the decision, on the second
reading in the first instance. Allows: the appeal (to the minister, within 15 days, which do not matter here). -/
def appealToMinister (r : Reading) : Norm Decision Step :=
  { source := zg "čl. 77 st. 4"
    scope := fun d => d.issuer = .cantonalInspector ∧
      match r with
      | .literal => True
      | .firstInstance => d.onAppeal = false
    deontic := .permission fun _ c => c = .appeal }

/-- ZUP čl. 11 st. 4. Conditions encoded: a body and matter under the act (čl. 1 st. 1), a decision made in the second
instance. Exception, čl. 2: 'Pojedina pitanja postupka za određenu upravnu oblast mogu se samo izuzetno, posebnim
federalnim zakonom, urediti drukčije'. Compliant: every step but an appeal. -/
def noFurtherAppeal : Norm Decision Step :=
  { source := zup "čl. 11 st. 4"
    scope := fun d => d.underZup = true ∧ d.onAppeal = true
    exceptions := [{ source := zup "čl. 2", holds := fun d => d.federalLawDiffers = true }]
    deontic := .duty fun _ c => c ≠ .appeal }

/-- On the act's reading no decision is under both norms. -/
theorem disjoint (d : Decision) :
    ¬ ((appealToMinister .firstInstance).applies d ∧ noFurtherAppeal.applies d) := by
  rintro ⟨⟨⟨_, h⟩, _⟩, ⟨⟨_, h'⟩, _⟩⟩
  have h'' : d.onAppeal = false := h
  rw [h'] at h''
  cases h''

/-- The rejection: on the act's reading there is no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict (appealToMinister .firstInstance) noFurtherAppeal :=
  fun ⟨d, h, _⟩ => disjoint d ⟨h.1, h.2.1⟩

/-- On that reading st. 4 is not empty: it covers every measure the cantonal inspector orders himself. -/
theorem covers_first_instance (d : Decision) (hi : d.issuer = .cantonalInspector) (ha : d.onAppeal = false) :
    (appealToMinister .firstInstance).applies d :=
  Norm.applies_of_no_exceptions rfl ⟨hi, ha⟩

/-- The cantonal inspector dismisses an investor's appeal against a municipal inspector's order (st. 7). -/
def onMunicipalAppeal : Decision :=
  { issuer := .cantonalInspector, onAppeal := true, underZup := true, federalLawDiffers := false }

/-- What the rejection depends on: on the literal reading the minister would be a third instance, and the collision with
the ZUP would be genuine (two legal orders, neither norm yielding). -/
theorem literal_genuine : GenuineConflict (appealToMinister .literal) noFurtherAppeal := by
  refine ⟨onMunicipalAppeal,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, trivial⟩, ⟨⟨rfl, rfl⟩, ?_⟩, .appeal, rfl, fun h => h rfl⟩,
    unsettled_of_order_ne (by simp [appealToMinister, noFurtherAppeal, zg, zup]) (fun h => h) (fun h => h)⟩
  intro e he
  cases he with
  | head => exact Bool.noConfusion
  | tail _ h => cases h

end BihLaw.Findings.Bih0779
