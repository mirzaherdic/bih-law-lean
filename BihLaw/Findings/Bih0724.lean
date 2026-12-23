import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0724: the opinion needed to apply a narrower planning document that departs from a wider one (čl. 27 st. 3–4, čl. 38 st. 1–2): settled

Zeničko-dobojski kanton, Zakon o prostornom uređenju i građenju (Službene novine Zeničko-dobojskog kantona 17/23,
12/26; the articles below are text of 17/23):

* čl. 27 st. 3: "Planski dokumenti užeg područja moraju biti u skladu sa planskim dokumentima šireg područja, a ako to
  nije slučaj, primjenjuju se planski dokumenti šireg područja."
* čl. 27 st. 4: "Izuzetno od stava (3) ovog člana, planski dokumenti užeg područja primjenjivat će se ako se tim planom ne
  mijenja osnovna koncepcija prostornog uređenja šireg područja, te uz prethodno pribavljeno mišljenje Ministarstva o
  usklađenosti sa planskim dokumentom šireg područja."
* čl. 38 st. 1: "Planski dokument užeg područja usaglašava se sa planskim dokumentom šireg područja, a u slučaju njihove
  neusaglašenosti primjenjuje se planski dokument šireg područja."
* čl. 38 st. 2: "Izuzetno od stava (1) ovog člana, planski dokument užeg područja primjenjuje se ukoliko se njime ne
  mijenja osnovna koncepcija planskog uređenja prostora utvrđena planskim dokumentom šireg područja, uz prethodno
  pribavljeno mišljenje Ministarstva nadležnog za provođenje planskog dokumenta šireg područja."
* čl. 20 st. 2: "Ministarstvo za prostorno uređenje, promet i komunikacije i zaštitu okoline Zeničko-dobojskog kantona (u
  daljem tekstu: Ministarstvo)"; čl. 28 st. 5: "nadležnog Federalnog ministarstva prostornog uređenja (u daljem tekstu:
  Federalno ministarstvo)".

**Two readings of čl. 38 st. 2, no defect on either.**

1. *The same ministry.* The act writes "Ministarstvo" for the cantonal Ministry and "Federalno ministarstvo" for the
   federal one. Čl. 38 st. 2 writes "Ministarstva"; the opinion is then the one čl. 27 st. 4 asks for, and the
   articles say the same (`same_ministry_no_collision`).
2. *Another ministry*, where the wider plan is the Federation's. The rule (the wider plan applies) is the same in čl. 27
   st. 3 and čl. 38 st. 1, and each article then writes one exception to it. An exception that allows the narrower
   plan collides only with the *rule* of the other article, whose condition, a discrepancy between the plans, is
   strictly wider. *Lex specialis* within the act gives the case to the exception, in both directions (`settled`,
   `settled_converse`); the two exceptions themselves require the same thing.

**What this rests on.** On reading 2 each article's exception is kept apart from its rule, as `docs/method/formalizing.md`
requires. A reader who takes čl. 38 st. 1–2 as one norm ("the narrower plan only with that opinion") gets conditions
that cross; the words "izuzetno od stava (1) ovog člana" do not say that no other article may add an exception.
-/

namespace BihLaw.Findings.Bih0724

open BihLaw

/-- A narrower planning document measured against a wider one. -/
structure Plans where
  /-- "neusaglašenosti", "ako to nije slučaj" -/
  discrepancy : Bool
  /-- "ne mijenja osnovna koncepcija" of the wider plan -/
  basicConceptKept : Bool
  /-- the prior opinion of the cantonal Ministry (čl. 27 st. 4) -/
  cantonalOpinion : Bool
  /-- the prior opinion of the ministry competent for implementing the wider plan (čl. 38 st. 2) -/
  competentOpinion : Bool

/-- Which document the authority applies. -/
inductive Applied where
  | narrower
  | wider

def src (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službene novine Zeničko-dobojskog kantona 17/23, 12/26", article }

def Plans.under27 (p : Plans) : Prop := p.basicConceptKept = true ∧ p.cantonalOpinion = true
def Plans.under38 (p : Plans) : Prop := p.basicConceptKept = true ∧ p.competentOpinion = true

/-- čl. 27 st. 3: on a discrepancy the wider plan is applied; exception st. 4. -/
def rule27 : Norm Plans Applied :=
  { source := src "čl. 27 st. 3",
    scope := fun p => p.discrepancy = true,
    exceptions := [{ source := src "čl. 27 st. 4", holds := Plans.under27 }],
    deontic := .duty fun _ a => a = .wider }

/-- čl. 27 st. 4: the narrower plan is applied where the basic concept is kept and the Ministry gave its opinion. -/
def exception27 : Norm Plans Applied :=
  { source := src "čl. 27 st. 4",
    scope := fun p => p.discrepancy = true ∧ p.under27,
    deontic := .duty fun _ a => a = .narrower }

/-- čl. 38 st. 1: on a discrepancy the wider plan is applied; exception st. 2. -/
def rule38 : Norm Plans Applied :=
  { source := src "čl. 38 st. 1",
    scope := fun p => p.discrepancy = true,
    exceptions := [{ source := src "čl. 38 st. 2", holds := Plans.under38 }],
    deontic := .duty fun _ a => a = .wider }

/-- čl. 38 st. 2: the narrower plan is applied where the basic concept is kept and the ministry competent for
implementing the wider plan gave its opinion. -/
def exception38 : Norm Plans Applied :=
  { source := src "čl. 38 st. 2",
    scope := fun p => p.discrepancy = true ∧ p.under38,
    deontic := .duty fun _ a => a = .narrower }

/-- A cantonal plan that departs from the federal one, basic concept kept, with the cantonal opinion only. -/
def cantonalOnly : Plans :=
  { discrepancy := true, basicConceptKept := true, cantonalOpinion := true, competentOpinion := false }

/-- Read as naming two ministries, čl. 27 st. 4 and the rule of čl. 38 st. 1 collide. -/
theorem collide : Collide exception27 rule38 cantonalOnly := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨rfl, ?_⟩, ?_⟩
  · intro e he
    simp [rule38] at he
    subst he
    exact fun h => Bool.noConfusion h.2
  · intro a ⟨h1, h2⟩
    have h1' : a = .narrower := h1
    have h2' : a = .wider := h2
    rw [h1'] at h2'
    exact Applied.noConfusion h2'

/-- A discrepancy with the basic concept changed: under the rules, under neither exception. -/
def conceptChanged : Plans := { cantonalOnly with basicConceptKept := false }

/-- The exception of čl. 27 st. 4 prevails over the rule of čl. 38 st. 1. -/
theorem settled : Settled exception27 rule38 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, conceptChanged, rfl, fun h => Bool.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- And the exception of čl. 38 st. 2 over the rule of čl. 27 st. 3 (the competent ministry's opinion only). -/
theorem settled_converse : Settled exception38 rule27 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, conceptChanged, rfl, fun h => Bool.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict exception27 rule38 ∧ ¬ GenuineConflict exception38 rule27 :=
  ⟨fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h,
    fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_converse) h⟩

/-- Reading 1: where both opinions are one ministry's, the articles never collide. -/
theorem same_ministry_no_collision (p : Plans) (h : p.cantonalOpinion = p.competentOpinion) :
    ¬ Collide exception27 rule38 p ∧ ¬ Collide exception38 rule27 p := by
  constructor
  · intro ⟨ha, hb, _⟩
    have h1 : p.cantonalOpinion = true := ha.1.2.2
    exact hb.2 _ (List.mem_singleton_self _) ⟨ha.1.2.1, h ▸ h1⟩
  · intro ⟨ha, hb, _⟩
    have h1 : p.competentOpinion = true := ha.1.2.2
    exact hb.2 _ (List.mem_singleton_self _) ⟨ha.1.2.1, h.symm ▸ h1⟩

end BihLaw.Findings.Bih0724
