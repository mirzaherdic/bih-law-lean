import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0585, cross-check (MH-654)

Second formalization, written without reading `BihLaw.Findings.Bih0585` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-654 and the text in
`corpus/fbih/pravilnik-o-polaganju-strucnih-ispita-iz-oblasti-arhitekture-gradjevinarstva-elektrotehnike-masinstva-i-saobracaja/`
(the original 41/18 with 77/19, 1/22 and 76/22 applied by the project; 76/22 replaced čl. 29 st. 3; see its
`meta.json`).

**The texts** (Pravilnik o polaganju stručnih ispita iz oblasti arhitekture, građevinarstva, elektrotehnike,
mašinstva i saobraćaja, Službene novine Federacije BiH 41/18, 77/19, 1/22, 76/22):

* čl. 4 st. 1: "Ispit se sastoji od pismenog i usmenog dijela."; čl. 5 st. 1: "Usmeni dio ispita sastoji se od
  posebnog i općeg dijela."; st. 2: the special part is the defence of the written work; st. 3: "Opći dio ispita
  obuhvata poznavanje propisa iz člana 26. ovog pravilnika."
* čl. 26 (programme), sub-section "3. Usmeni dio ispita", "B. Opći dio ispita": "(1) Opći dio ispita je
  jedinstven za sve kandidate koji polažu ispit po ovom pravilniku. (2) Program općeg dijela ispita obuhvata:
  a) Osnove ustavnog uređenja BiH; b) Osnove ustavnog uređenja Federacije BiH; c) Zakon o prostornom planiranju i
  korištenju zemljišta na nivou Federacije Bosne i Hercegovine; d) Radne odnose; e) Osnove upravnog postupka i
  upravnog spora i f) Osnove kancelarijskog poslovanja."
* čl. 29 st. 1: "Kandidat koji je poslije položenog stručnog ispita stekao viši stepen stručne spreme … polaže
  samo posebni dio ispita." (not part of the conflict; it shows how the article words a partial exam).
* čl. 29 st. 2: "Kandidat koji je položio stručni ispit iz određene oblasti i koji podnese zahtjev za polaganje
  stručnog ispita iz druge oblasti ili drugog odsjeka iste oblasti, polaže samo posebni dio stručnog ispita."
* čl. 29 st. 3 (76/22): "Kandidat koji je položio stručni upravni ispit, ispit općeg znanja ili stručni ispit
  pred drugim organima u Bosni i Hercegovini i koji podnese zahtjev ovom federalnom ministarstvu za polaganje
  stručnog ispita ili stručnog ispita drugog odsjeka iste oblasti polaže opći dio ispita samo u dijelu koji se
  odnosi na odredbe zakona iz nadležnosti ministarstva koji se odnose na oblast prostornog uređenja i građenja."
* Exceptions read: čl. 27 st. 1 (doctors and masters of science in planning and building "oslobađaju se" of
  the exam, on a request decided by the Ministry's rješenje, čl. 27 st. 2, čl. 28 st. 2), an exception to both;
  čl. 17 st. 4 ("Kandidat koji nije sa uspjehom odbranio pismeni rad-projektni zadatak nije položio ispit i ne
  pristupa polaganju općeg dijela ispita."), an exception to the general-part duty of st. 3.

**The norms.** Both are duties on what the candidate's exam consists of (the conduct: which parts are sat).

* st. 2: conditions, joined by 'i': the candidate passed the professional exam in a field (`passedField`), and
  requests the exam in another field or another department of the same field (`Request.otherField`,
  `Request.otherDept`). Content: the special part and nothing else ("samo posebni dio"): no general part at all.
* st. 3: conditions, joined by 'i': the candidate passed the stručni upravni ispit, the ispit općeg znanja or a
  professional exam before other bodies in BiH (`passedOther`; the three are alternatives, 'ili'), and requests
  from this Federal Ministry the professional exam, or that of another department of the same field (any
  request to the Ministry: `Request.first`, `otherField`, `otherDept`; čl. 6 st. 1 sends every request to the
  Ministry). Content: the general part, limited to the provisions of the planning and building laws within
  the Ministry's competence (item c of čl. 26 B (2)); the other items of the general part are not sat.

**Reading.** "polaže opći dio ispita samo u dijelu koji se odnosi na …" is read, like "polaže samo posebni dio"
in st. 1 and 2, as stating what the candidate sits: the general part, in that portion. The other reading, a
relief only ("sits at most that portion of the general part", without saying the portion is sat), would make
st. 3 compatible with st. 2; it is not taken because st. 3 uses the same operative verb "polaže" with which
st. 1 and st. 2 fix the exam's content, and a candidate under st. 3 alone (a first request) plainly has to sit
the planning-law portion (čl. 5 st. 1 and 3, čl. 26 B (1): the general part is "jedinstven za sve kandidate").

**The witness.** An engineer who passed the Ministry's professional exam in the constructive department of
building (passedField) and, separately, the stručni upravni ispit (passedOther), not exempted under čl. 27,
applies to the Ministry for the exam in the geotechnical department of building (another department of the
same field), and defends the written work successfully. st. 2: only the special part, so no part of the
general part. st. 3: the general part in its planning-law portion. No exam meets both (`collide`).

**Priority.** Both paragraphs are of one act and rank (st. 3 in the wording of 76/22: amendments, once
consolidated, are not ordered by *posterior*); neither scope is narrower: st. 2 needs no passedOther, st. 3 no
passedField and covers a first request (`not_st2_more_specific`, `not_st3_more_specific`). Neither yields or
overrides ("bez obzira", "ako … nije drugačije" are absent). So the collision is unsettled.
-/

namespace BihLaw.Findings.Bih0585CrossCheck

open BihLaw

/-- What the candidate requests from the Ministry (čl. 6 st. 1 and 2: "oblast, odsjek ili smjer"). -/
inductive Request where
  /-- the professional exam, in a field and department in which the candidate has not passed it before -/
  | first
  /-- čl. 29 st. 2, 3: the exam "iz druge oblasti" -/
  | otherField
  /-- čl. 29 st. 2, 3: the exam "drugog odsjeka iste oblasti" -/
  | otherDept
  deriving DecidableEq, Repr

structure Situation where
  /-- čl. 29 st. 2: "položio stručni ispit iz određene oblasti" (the professional exam of this rulebook's
  fields) -/
  passedField : Bool
  /-- čl. 29 st. 3: "položio stručni upravni ispit, ispit općeg znanja ili stručni ispit pred drugim organima u
  Bosni i Hercegovini" -/
  passedOther : Bool
  /-- the request filed with the Ministry ("podnese zahtjev ovom federalnom ministarstvu") -/
  request : Request
  /-- čl. 27 st. 1, čl. 28 st. 2: exempted from the exam by the Ministry's rješenje -/
  exempted : Bool
  /-- čl. 17 st. 4: "nije sa uspjehom odbranio pismeni rad-projektni zadatak" -/
  failedDefence : Bool
  deriving DecidableEq, Repr

/-- The parts of the oral exam the candidate sits (čl. 5, čl. 26 sub-section 3). -/
structure Exam where
  /-- "posebni dio ispita": the defence of the written work -/
  special : Bool
  /-- the general part's item c of čl. 26 B (2): "Zakon o prostornom planiranju i korištenju zemljišta na nivou
  Federacije Bosne i Hercegovine", the planning and building laws within the Ministry's competence -/
  generalPlanning : Bool
  /-- the general part's other items, a, b, d, e, f -/
  generalOther : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o polaganju stručnih ispita iz oblasti arhitekture, građevinarstva, elektrotehnike, mašinstva i saobraćaja",
    gazette := "Službene novine Federacije BiH 41/18, 77/19, 1/22, 76/22", article }

/-- čl. 27 st. 1: "Od polaganja stručnog ispita oslobađaju se doktori nauka i magistri nauka u oblasti
planiranja prostora i građenja …", by the Ministry's rješenje (čl. 28 st. 2). -/
def exemption : Exception Situation :=
  { source := src "čl. 27 st. 1", holds := fun s => s.exempted = true }

/-- čl. 17 st. 4: "Kandidat koji nije sa uspjehom odbranio pismeni rad-projektni zadatak nije položio ispit i
ne pristupa polaganju općeg dijela ispita." -/
def failedDefenceEx : Exception Situation :=
  { source := src "čl. 17 st. 4", holds := fun s => s.failedDefence = true }

/-- čl. 29 st. 2: "Kandidat koji je položio stručni ispit iz određene oblasti i koji podnese zahtjev za
polaganje stručnog ispita iz druge oblasti ili drugog odsjeka iste oblasti, polaže samo posebni dio stručnog
ispita." -/
def specialOnly : Norm Situation Exam :=
  { source := src "čl. 29 st. 2"
    scope := fun s => s.passedField = true ∧ (s.request = .otherField ∨ s.request = .otherDept)
    exceptions := [exemption]
    deontic := .duty fun _ e => e.special = true ∧ e.generalPlanning = false ∧ e.generalOther = false }

/-- čl. 29 st. 3 (76/22): "Kandidat koji je položio stručni upravni ispit, ispit općeg znanja ili stručni ispit
pred drugim organima u Bosni i Hercegovini i koji podnese zahtjev ovom federalnom ministarstvu za polaganje
stručnog ispita ili stručnog ispita drugog odsjeka iste oblasti polaže opći dio ispita samo u dijelu koji se
odnosi na odredbe zakona iz nadležnosti ministarstva koji se odnose na oblast prostornog uređenja i građenja."
Every request to the Ministry falls under "za polaganje stručnog ispita ili stručnog ispita drugog odsjeka". -/
def generalPlanningOnly : Norm Situation Exam :=
  { source := src "čl. 29 st. 3"
    scope := fun s => s.passedOther = true
    exceptions := [exemption, failedDefenceEx]
    deontic := .duty fun _ e => e.generalPlanning = true ∧ e.generalOther = false }

/-- The witness: passed the Ministry's exam in one department of building and the stručni upravni ispit, not
exempted, requests the exam of another department of building, defends the written work. -/
def witness : Situation :=
  { passedField := true, passedOther := true, request := .otherDept, exempted := false,
    failedDefence := false }

theorem specialOnly_applies : specialOnly.applies witness := by
  refine ⟨⟨rfl, Or.inr rfl⟩, ?_⟩
  intro e he
  simp [specialOnly] at he
  subst he
  simp [exemption, witness]

theorem generalPlanningOnly_applies : generalPlanningOnly.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp [generalPlanningOnly] at he
  rcases he with rfl | rfl <;> simp [exemption, failedDefenceEx, witness]

theorem collide : Collide specialOnly generalPlanningOnly witness := by
  refine ⟨specialOnly_applies, generalPlanningOnly_applies, ?_⟩
  intro e ⟨⟨_, h1, _⟩, h2, _⟩
  rw [h1] at h2
  cases h2

/-- A candidate who passed only the stručni upravni ispit and requests the exam for the first time: st. 3, not
st. 2, so st. 3's scope is not within st. 2's. -/
theorem not_st3_more_specific : ¬ MoreSpecific generalPlanningOnly specialOnly := by
  intro ⟨h, _⟩
  have := (h ⟨false, true, .first, false, false⟩ rfl).1
  cases this

/-- A candidate who passed only the professional exam (no other exam) and requests another field: st. 2, not
st. 3, so st. 2's scope is not within st. 3's. -/
theorem not_st2_more_specific : ¬ MoreSpecific specialOnly generalPlanningOnly := by
  intro ⟨h, _⟩
  have := h ⟨true, false, .otherField, false, false⟩ ⟨rfl, Or.inl rfl⟩
  cases this

theorem unsettled : ¬ Settled specialOnly generalPlanningOnly ∧ ¬ Settled generalPlanningOnly specialOnly :=
  unsettled_within_act_of_incomparable rfl not_st2_more_specific not_st3_more_specific
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- An engineer who passed the Ministry's professional exam in the constructive department of building and the
stručni upravni ispit, and requests the exam of the geotechnical department: by čl. 29 st. 2 the exam is the
special part only, by čl. 29 st. 3 it includes the general part's planning-law portion. One rulebook, crossing
conditions, no clause giving either priority. -/
theorem conflict : GenuineConflict specialOnly generalPlanningOnly :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0585CrossCheck
