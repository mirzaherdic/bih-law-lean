import BihLaw.Defeasible

/-!
# BIH-1704: vessel landed outside a crossing by force majeure, reported to the local police (čl. 24 st. 3) vs the fine for not reporting to the Border Police (čl. 80 st. 2 tač. p, čl. 81 st. 1 tač. l)

State Zakon o graničnoj kontroli (Službeni glasnik BiH 7/25). Formalized in MH-1262.

* čl. 24 st. 3: "Kapetan ili vođa plovila iz stava (1) ovog člana u međunarodnom saobraćaju, koje je zbog više sile pristalo izvan određenog
  pomorskog ili riječnog graničnog prijelaza, dužan je bez odgađanja prijaviti pristajanje najbližoj jedinici Granične policije ili lokalnoj policiji."
* čl. 80 st. 2 tač. p: "kao kapetan ili vođa plovila u međunarodnom saobraćaju, u slučaju više sile, pristane plovilom izvan pomorskog ili riječnog
  graničnog prijelaza, a da se nakon pristajanja bez odgađanja nije prijavio najbližoj jedinici Granične policije (član 24. stav (3))"
* čl. 81 st. 1 tač. l: the same words for the legal person "čiji kapetan ili vođa plovila …".

**Readings.**
* St. 3 gives the captain the choice of the body ('ili'): reporting to either is enough.
* The offence is read by its own words, as a penal provision is read (BIH-0124, BIH-0627): its element is that no report reached the Border
  Police. Read by its reference alone (any breach of čl. 24 st. 3) it never collides (`no_collision_by_reference`).
* The reference does fix *whom* the offence binds: the captain or leader of a vessel of čl. 24 st. 1, the only one st. 3 obliges. The two scopes are
  therefore equal.
* čl. 9 st. 5 sends whoever crossed the border by force majeure to the Border Police only. čl. 24 st. 3 is the rule for a vessel that landed, and its
  'ili lokalnoj policiji' would say nothing if čl. 9 st. 5 still applied to that landing.
* 'Viša sila' is an open term: the act does not define it. The cross-check (MH-1522) found it encoded here as a plain `Bool`; it is an `OpenTerm`
  since, the same one in every norm.
-/

namespace BihLaw.Findings.Bih1704

open BihLaw

/-- A landing. -/
structure Landing where
  /-- a cargo or passenger ship, or a yacht or boat for leisure or sport (čl. 24 st. 1) -/
  vesselOfSt1 : Bool
  internationalTraffic : Bool
  outsideCrossing : Bool
  /-- the captain is a legal person's (čl. 81 st. 1 tač. l) -/
  ofLegalPerson : Bool
  deriving DecidableEq, Repr

/-- To whom the captain reported the landing without delay. -/
structure Report where
  borderPolice : Bool
  localPolice : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o graničnoj kontroli", gazette := "Službeni glasnik BiH 7/25", article }

/-- 'zbog više sile' (čl. 24 st. 3), 'u slučaju više sile' (čl. 80 st. 2 tač. p, čl. 81 st. 1 tač. l). -/
def forceMajeure : OpenTerm Landing :=
  { term := "zbog više sile"
    source := src "čl. 24 st. 3"
    decidedBy := "the Border Police, and the court in misdemeanour proceedings"
    why := "the act does not define 'viša sila'; whether an event was one and made the vessel land is a judgement on the facts" }

/-- The case of čl. 24 st. 3: a vessel of st. 1, in international traffic, landed outside a crossing because of force majeure. -/
def Case (s : Landing) : Prop :=
  s.vesselOfSt1 = true ∧ s.internationalTraffic = true ∧ s.outsideCrossing = true ∧ forceMajeure.Holds s

/-- Čl. 24 st. 3 (quoted above): a report without delay to the nearest Border Police unit **or** to the local police is lawful. -/
def eitherBody : Norm Landing Report :=
  { source := src "čl. 24 st. 3"
    enacted := 20250222
    scope := Case
    deontic := .permission fun _ r => r.borderPolice = true ∨ r.localPolice = true }

/-- Čl. 80 st. 2 tač. p (quoted above), as the prohibition it punishes. Conditions: those of čl. 24 st. 3, which it cites. Compliant: the
report reached the Border Police. -/
def fineCaptain : Norm Landing Report :=
  { source := src "čl. 80 st. 2 tač. p"
    enacted := 20250222
    scope := Case
    deontic := .duty fun _ r => r.borderPolice = true }

def yacht : Landing :=
  { vesselOfSt1 := true, internationalTraffic := true, outsideCrossing := true, ofLegalPerson := true }

def localOnly : Report := { borderPolice := false, localPolice := true }

/-- The witness in words: a storm drives a yacht in international traffic ashore outside a crossing; the captain at once reports the landing to
the local police, and to nobody else. Čl. 24 st. 3 is met; by the words of čl. 80 st. 2 tač. p the captain has not reported to the Border Police and is
fined. One act, the same conditions, no clause on priority. It rests on the storm being 'viša sila'. -/
theorem conflict (h : Determined [forceMajeure] yacht) : GenuineConflict eitherBody fineCaptain :=
  ⟨yacht,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, h _ (List.mem_singleton.2 rfl)⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, h _ (List.mem_singleton.2 rfl)⟩,
      localOnly, Or.inr rfl, fun h => Bool.noConfusion h⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 24 st. 3 for the vessels of legal persons, the only ones čl. 81 concerns. -/
def eitherBodyLegal : Norm Landing Report :=
  { eitherBody with scope := fun s => Case s ∧ s.ofLegalPerson = true }

/-- Čl. 81 st. 1 tač. l: the legal person answers when its captain did not report to the Border Police. -/
def fineLegalPerson : Norm Landing Report :=
  { fineCaptain with source := src "čl. 81 st. 1 tač. l", scope := fun s => Case s ∧ s.ofLegalPerson = true }

/-- The same collision for the legal person's fine. The owner is a condition of both norms here: it says who is fined, not which body may
receive the report. -/
theorem conflict_legal_person (h : Determined [forceMajeure] yacht) : GenuineConflict eitherBodyLegal fineLegalPerson :=
  ⟨yacht,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, h _ (List.mem_singleton.2 rfl)⟩, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, h _ (List.mem_singleton.2 rfl)⟩, rfl⟩,
      localOnly, Or.inr rfl, fun h => Bool.noConfusion h⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The reading not taken: the offence is whatever breaches čl. 24 st. 3. -/
def fineByReference : Norm Landing Report :=
  { fineCaptain with deontic := .duty fun _ r => r.borderPolice = true ∨ r.localPolice = true }

/-- Then nothing collides. -/
theorem no_collision_by_reference (s : Landing) : ¬ Collide eitherBody fineByReference s :=
  fun ⟨_, _, _, h, hn⟩ => hn h

end BihLaw.Findings.Bih1704
