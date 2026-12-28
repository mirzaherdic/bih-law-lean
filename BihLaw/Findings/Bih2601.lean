import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2601 (rejected): aggressive juvenile sent by a court: admission must be refused (FBiH 64/22 čl. 37 st. 1 tač. c) vs admitted on the court's order (juvenile law čl. 151 st. 1)

Decided in MH-2667. Two laws of the Federation.

Zakon o ustanovama socijalne zaštite Federacije Bosne i Hercegovine (Službene novine Federacije BiH 64/22, in force 20 August 2022):
* čl. 37 st. 1: 'Federalne ustanove socijalne zaštite dužne su uskratiti prijem na smještaj, i to: … c) ukoliko lice za koje se traži smještaj svojim
  agresivnim ponašanjem ili bolešću od koje boluje može ugroziti zdravstveno stanje i bezbjednost drugih korisnika.'
* čl. 86 st. 2: 'Na sva pitanja koja se odnose na primjenu odredbi iz čl. 10. i 26. ovoga zakona, kao i druga pitanja iz predmetne oblasti koja nisu uređena
  ovim zakonom, primjenjuju se odredbe Zakona o zaštiti i postupanju s djecom i maloljetnicima u krivičnom postupku'. Čl. 10 is the measure 'upućivanja u
  odgojnu ustanovu'.

Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku (Službene novine Federacije BiH 7/14, 74/20), čl. 151 st. 1: 'Prijem maloljetnika u
ustanovu vrši se na osnovu naloga o izvršenju sankcije koji izdaje sud.'

**Čl. 86 st. 2 sends the measure of čl. 10 to the juvenile law.** The condition 'koja nisu uređena ovim zakonom' stands with 'druga pitanja', not with 'sva
pitanja koja se odnose na primjenu odredbi iz čl. 10.'. Where the law wants the condition on all questions it writes it there (st. 3: 'Na sva pitanja u pogledu
procedure …, koja nisu regulisana odredbama ovoga zakona'). Admission of the juvenile is a question of applying the measure. So čl. 86 st. 2 is an exception of
čl. 37 for him. This is an inference from the wording.

**The other reading changes nothing in the result.** If the condition covered both halves, čl. 37 would regulate the refusal and stand. Its conditions and those of
čl. 151 cross (it covers adults and residents no court sent; čl. 151 covers juveniles who endanger nobody, and other institutions), so the later law, 64/22,
prevails (`settled_if_no_exception`). On neither reading is the collision left undecided.
-/

namespace BihLaw.Findings.Bih2601

open BihLaw

structure Placement where
  /-- the institution is one of the five of 64/22 čl. 4; false: another one that carries out sanctions against juveniles -/
  federalInstitution : Bool
  juvenile : Bool
  /-- a court's order to carry out an institutional measure or other sanction (juvenile law čl. 150, 151) -/
  courtOrder : Bool
  /-- the sanction is the measure of 64/22 čl. 10 (sending to an educational institution) -/
  measureOfArt10 : Bool
  /-- established: by aggressive behaviour or illness the person may endanger the health and safety of other residents -/
  endangersOthers : Bool
  deriving DecidableEq, Repr

inductive Answer where
  | takeIn
  | refuse
  deriving DecidableEq, Repr

inductive Reading where
  /-- čl. 86 st. 2: all questions of the measure of čl. 10 fall under the juvenile law -/
  | measureUnderJuvenileLaw
  /-- čl. 86 st. 2: only those 64/22 does not regulate -/
  | onlyUnregulated
  deriving DecidableEq, Repr

def institutionsLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o ustanovama socijalne zaštite Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 64/22", article }

/-- Čl. 37 st. 1 tač. c (quoted above). Conditions encoded: a federal institution of social protection; a person who may endanger others. Its exception is
čl. 86 st. 2, on the reading that has one. -/
def refusal (r : Reading) : Norm Placement Answer :=
  { source := institutionsLaw "čl. 37 st. 1 tač. c"
    enacted := 20220820
    scope := fun s => s.federalInstitution = true ∧ s.endangersOthers = true
    exceptions := match r with
      | .measureUnderJuvenileLaw =>
        [{ source := institutionsLaw "čl. 86 st. 2"
           holds := fun s => s.juvenile = true ∧ s.courtOrder = true ∧ s.measureOfArt10 = true }]
      | .onlyUnregulated => []
    deontic := .duty fun _ c => c = .refuse }

/-- Juvenile law čl. 151 st. 1 (quoted above), read as a duty to admit. Conditions encoded: a juvenile; a court's order to carry out the sanction. In a
federal institution the sanction carried out is the measure of čl. 10 (64/22 čl. 17 st. 1). -/
def admission : Norm Placement Answer :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
                gazette := "Službene novine Federacije BiH 7/14, 74/20", article := "čl. 151 st. 1" }
    enacted := 20140206
    scope := fun s => s.juvenile = true ∧ s.courtOrder = true ∧ (s.federalInstitution = true → s.measureOfArt10 = true)
    deontic := .duty fun _ c => c = .takeIn }

/-- On the reading taken, čl. 86 st. 2 removes every juvenile čl. 151 sends to a federal institution from čl. 37. -/
theorem no_collision (s : Placement) : ¬ Collide (refusal .measureUnderJuvenileLaw) admission s := by
  rintro ⟨⟨⟨hf, _⟩, he⟩, ⟨⟨hj, ho, hm⟩, _⟩, _⟩
  exact he _ (List.Mem.head _) ⟨hj, ho, hm hf⟩

/-- On the other reading the later law prevails: the scopes cross, so nothing points back. -/
theorem settled_if_no_exception : Settled (refusal .onlyUnregulated) admission := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    exact Bool.noConfusion (hp.2.2.1 ⟨false, true, true, true, false⟩ ⟨rfl, rfl, fun h => Bool.noConfusion h⟩).1
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

/-- No genuine conflict on either reading of čl. 86 st. 2. -/
theorem not_genuine (r : Reading) : ¬ GenuineConflict (refusal r) admission := by
  rintro ⟨s, hg⟩
  cases r with
  | measureUnderJuvenileLaw => exact no_collision s hg.1
  | onlyUnregulated => exact not_genuine_of_settled (Or.inl settled_if_no_exception) hg

/-! ## Control -/

/-- The literal collision the candidate saw: a boy who attacks others, sent by a court, if čl. 86 st. 2 made no exception. -/
theorem collide_if_no_exception : Collide (refusal .onlyUnregulated) admission ⟨true, true, true, true, true⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, fun _ => rfl⟩,
    fun _ h => Answer.noConfusion (h.1.symm.trans h.2)⟩

end BihLaw.Findings.Bih2601
