import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1210, cross-check (MH-1257)

Second formalization, written without reading `BihLaw.Findings.Bih1210` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-1257 and the text in
`corpus/canton-sarajevo/zakon-o-obrazovanju-odraslih/` (Službene novine Kantona Sarajevo 40/15 with 40/20 applied by the
project; no official consolidated text; 40/20 did not touch čl. 64).

**The texts** (Zakon o obrazovanju odraslih).

* čl. 13 st. 1: "Organizatori obrazovanja odraslih mogu biti ustanove, organizacije i drugi pravni subjekti, koji
  ispunjavaju uvjete za obavljanje ove djelatnosti." The addressee of both penal points.
* čl. 31 st. 1: "Program obrazovanja odraslih (u daljem tekstu: Program obrazovanja) je službeni dokument na koji
  Ministarstvo daje saglasnost, … ako je riječ o formalnom obrazovanju, dok programe neformalnog obrazovanja donosi
  Organizator obrazovanja odraslih, a kojim se utvrđuju nastavni sadržaji koji će se realizirati u tom procesu." The
  definition covers every programme, formal and non-formal.
* čl. 64 st. 1: "Novčanom kaznom od 1.000 do 5.000 KM kaznit će se za prekršaj Organizator obrazovanja odraslih, ako: …
  c) ne obavlja djelatnost u skladu sa programom obrazovanja odraslih iz čl. 31., 36., 39., 41.;".
* čl. 64 st. 2: "Novčanom kaznom u iznosu od 2.000 do 10.000 KM kaznit će se za prekršaj Organizator obrazovanja
  odraslih koji: … b) ne obavlja djelatnost u skladu sa Programom (član 31.);".
* čl. 64 st. 3 and 4 (the responsible person's fine, the ban on running the Programme for one to three years) apply to
  the offences of st. 1 and 2 alike, so they differ in nothing here and are not modelled.

**Reading.** Both points name the same offender and the same breach in the same words, "ne obavlja djelatnost u skladu
sa program[om]", and both cite čl. 31. St. 1 tač. c lists three more articles, but they define no other programme: čl. 36
says how formal programmes are carried out, čl. 39 where a "Program obrazovanja" with practical work may be, and čl. 41
regulates validation of prior learning and names no programme. The programme an organiser departs from is always the one
of čl. 31. So the two points have the same conditions.

**The collision.** st. 1 allows the court any fine from 1.000 to 5.000 KM; st. 2 requires one from 2.000 to 10.000 KM. A
fine of 1.000 KM is allowed by the first and too low for the second (the converse holds for 10.000 KM:
`st2_allows_what_st1_forbids`). The ranges overlap (2.000 to 5.000 KM), so this is a permission against a duty and not
two duties that cannot both be met (`common_fine`).

**Priority.** One act: no *posterior*. Same conditions: no *specialis*. čl. 64 has no clause that one point gives way
('ako nije propisana teža kazna'), and čl. 2 st. 2 ('ukoliko drugačije nije regulisano posebnim zakonima') yields only to
other laws.

**The other reading.** If the list in st. 1 tač. c were taken as reaching breaches of čl. 36, 39 or 41 that are no
departure from the programme of čl. 31, st. 2 tač. b would be strictly narrower and *lex specialis* would settle the
collision for it (`settled_on_wider_list_reading`). That reading is rejected: tač. c punishes working otherwise than the
*programme*, not a breach of those articles as such, and the reading would leave its citation of čl. 31, the first in
its list, without a single case.
-/

namespace BihLaw.Findings.Bih1210CrossCheck

open BihLaw

/-- The case a misdemeanour court decides. -/
structure Situation where
  /-- "Organizator obrazovanja odraslih" (čl. 13 st. 1) -/
  organiser : Bool
  /-- "ne obavlja djelatnost u skladu sa programom" of čl. 31 -/
  notPerProgramme : Bool
  /-- it breaches čl. 36, 39 or 41 (used only for the reading rejected above) -/
  breaches36_39_41 : Bool

/-- The fine imposed on the organiser, in KM. -/
structure Conduct where
  fineKM : Nat

def zoo (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o obrazovanju odraslih",
    gazette := "Službene novine Kantona Sarajevo 40/15, 40/20", article }

/-- The conditions of both points: an adult education organiser that does not work according to the programme of
čl. 31. -/
def Offence (s : Situation) : Prop := s.organiser = true ∧ s.notPerProgramme = true

/-- "Novčanom kaznom od 1.000 do 5.000 KM" -/
def band1 (c : Conduct) : Prop := 1000 ≤ c.fineKM ∧ c.fineKM ≤ 5000

/-- "Novčanom kaznom u iznosu od 2.000 do 10.000 KM" -/
def band2 (c : Conduct) : Prop := 2000 ≤ c.fineKM ∧ c.fineKM ≤ 10000

/-- čl. 64 st. 1 tač. c: for "Organizator obrazovanja odraslih, ako … ne obavlja djelatnost u skladu sa programom
obrazovanja odraslih iz čl. 31., 36., 39., 41." a fine in `band1` is allowed. -/
def permit1 : Norm Situation Conduct :=
  { source := zoo "čl. 64 st. 1 tač. c"
    scope := Offence
    deontic := .permission fun _ c => band1 c }

/-- čl. 64 st. 2 tač. b: for "Organizator obrazovanja odraslih koji … ne obavlja djelatnost u skladu sa Programom
(član 31.)" the fine must lie in `band2`. -/
def require2 : Norm Situation Conduct :=
  { source := zoo "čl. 64 st. 2 tač. b"
    scope := Offence
    deontic := .duty fun _ c => band2 c }

/-- An organiser that works otherwise than its programme of čl. 31 says. -/
def witness : Situation := { organiser := true, notPerProgramme := true, breaches36_39_41 := false }

theorem collide : Collide permit1 require2 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨1000⟩, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩

/-- An organiser that does not work according to its programme of čl. 31 falls under both points. St. 1 lets the court
fine it 1.000 KM; st. 2 requires at least 2.000 KM. One act, the same conditions, no clause on priority: the conflict is
genuine. -/
theorem conflict : GenuineConflict permit1 require2 :=
  ⟨witness, collide,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The other direction: st. 2 allows 10.000 KM, above the maximum of st. 1. -/
theorem st2_allows_what_st1_forbids : ∃ c, band2 c ∧ ¬ band1 c :=
  ⟨⟨10000⟩, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- Some fines meet both bands, so the pair is no duty conflict. -/
theorem common_fine : ∃ c, band1 c ∧ band2 c :=
  ⟨⟨3000⟩, ⟨by decide, by decide⟩, ⟨by decide, by decide⟩⟩

/-! ## The wider reading of the list (rejected above) -/

/-- čl. 64 st. 1 tač. c read as also punishing breaches of čl. 36, 39 or 41 that do not depart from the programme. -/
def permit1Wide : Norm Situation Conduct :=
  { permit1 with
    scope := fun s => s.organiser = true ∧ (s.notPerProgramme = true ∨ s.breaches36_39_41 = true) }

/-- On that reading st. 2 tač. b is the special rule and prevails: the finding rests on the reading taken. -/
theorem settled_on_wider_list_reading : Settled require2 permit1Wide := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ h => ⟨h.1, Or.inl h.2⟩, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  refine ⟨{ organiser := true, notPerProgramme := false, breaches36_39_41 := true }, ⟨rfl, Or.inr rfl⟩, ?_⟩
  intro ⟨_, h⟩
  cases h

end BihLaw.Findings.Bih1210CrossCheck
