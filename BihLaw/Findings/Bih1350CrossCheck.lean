import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1350, cross-check (MH-1328)

Second formalization, written without reading `BihLaw.Findings.Bih1350` or the finding's explanation
(`docs/method/cross-check.md`).

* Kanton 10 čl. 93 st. 2: fixed-term admission follows the law's admission procedures; st. 3: "Iznimno, prijem
  namještenika u radni odnos na određeno vrijeme do tri mjeseca može se izvršiti bez javnog oglasa u slučaju kada se
  zbog žurnog i neodložnog vršenja određenih poslova nije mogao pravodobno provesti javni oglas i taj radni odnos se
  ne može produžiti bez provođenja javnog natječaja."; st. 4: such employment may not be repeated.
* FBiH čl. 30 st. 7: "Postupak prijema namještenika u radni odnos na određeno vrijeme provodi se prema odredbama čl.
  od 23. do 26. ovog Zakona."; čl. 23 st. 2: the public advertisement is published in at least three daily papers;
  čl. 25 st. 1: the employee is chosen from the list of candidates who meet its conditions. čl. 74 st. 1 tač. 8 fines
  the head who employs for a fixed term contrary to čl. 30.

**Reading.** FBiH čl. 30 has no exception for urgent work. čl. 30 st. 1 and 6 name the grounds (temporary work, or
replacing an absent employee), st. 4 excludes temporary work a vacant post covers; st. 7 is applied here only to
lawful grounds, so the conflict does not rest on an employment the FBiH law forbids anyway. The one appointment
"bez javnog oglasa" the FBiH law knows, of a trainee who passed the exam (čl. 38), is an exception below. Whether the
work is urgent and the advertisement could not be held in time is for the head of the body: an open term.

**Priority.** Two legal orders (canton and Federation), one rank; *specialis* and *posterior* do not reach across
them. FBiH čl. 79 told the cantons to repeal their own laws on employees; Kanton 10 čl. 118 ends the application in
the canton of "drugi propisi koji su u suprotnosti s odredbama ovog Zakona" (encoded as `overrides`, which has no
effect across legal orders). Neither law yields to the other.
-/

namespace BihLaw.Findings.Bih1350CrossCheck

open BihLaw

def cantonSrc (art : String) : Source :=
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Hercegbosanskoj županiji",
    gazette := "Narodne novine Hercegbosanske županije 1/14, 5/16, 1/22, 10/22", article := art }

def fbihSrc (art : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article := art }

/-- Where a body of the state service belongs. Kanton 10 čl. 1 st. 1 and 2: the bodies of the canton and of the
local self-government units in it ("ako posebnim zakonom nije drugačije određeno"). FBiH čl. 1: "u organima državne
uprave Federacije Bosne i Hercegovine …, kantona, grada i općina". -/
inductive Body where
  | canton10 | localInCanton10 | federation | elsewhereInFederation | outsideFederation
  deriving Repr, DecidableEq

/-- The work of a post. `supplementary`: "dopunski poslovi temeljne djelatnosti" for which the professional exam is
prescribed (Kanton 10 čl. 1 st. 4, čl. 79 st. 1); `auxiliary`: "poslovi pomoćne djelatnosti". An employee
(namještenik) of the FBiH law does either (čl. 3, čl. 6 st. 1 and 2); of the Kanton 10 law only the first
(čl. 81 st. 1 leaves the second to the general labour rules). -/
inductive Work where
  | supplementary | auxiliary | civilServant
  deriving Repr, DecidableEq

/-- The Kanton 10 law governs the post: čl. 1 st. 1, 2 and 4. `specialLocalLaw`: a special law provides otherwise
for the local self-government units (čl. 1 st. 2). -/
def cantonLaw (b : Body) (w : Work) (specialLocalLaw : Bool) : Prop :=
  (b = .canton10 ∨ (b = .localInCanton10 ∧ specialLocalLaw = false)) ∧ w = .supplementary

/-- The FBiH law governs the post: čl. 1 and čl. 3 with čl. 6. -/
def fbihLaw (b : Body) (w : Work) : Prop :=
  b ≠ .outsideFederation ∧ (w = .supplementary ∨ w = .auxiliary)

/-- The ground for a fixed term. `replacement`: FBiH čl. 30 st. 6, Kanton 10 čl. 93 st. 1; `temporaryWork`: FBiH
čl. 30 st. 1 and 2, no vacant post covering the work (st. 4), the union's opinion obtained (st. 3); `other`: none. -/
inductive Ground where
  | replacement | temporaryWork | other
  deriving Repr, DecidableEq

/-- Taking a person into fixed-term employment on a post of an employee. `repeated`: it extends or repeats an
employment without advertisement under Kanton 10 čl. 93 st. 3; `examinedTrainee`: the person is the body's trainee
who passed the professional exam (FBiH čl. 38). -/
structure Hiring where
  body : Body
  work : Work
  specialLocalLaw : Bool
  ground : Ground
  repeated : Bool
  examinedTrainee : Bool
  deriving Repr, DecidableEq

/-- How the body does it: whether a public advertisement is held, and for how many months it employs. -/
structure Engagement where
  publicAd : Bool
  months : Nat
  deriving Repr, DecidableEq

/-- "u slučaju kada se zbog žurnog i neodložnog vršenja određenih poslova nije mogao pravodobno provesti javni
oglas". -/
def urgent : OpenTerm Hiring :=
  { term := "zbog žurnog i neodložnog vršenja određenih poslova nije mogao pravodobno provesti javni oglas",
    source := cantonSrc "čl. 93 st. 3",
    decidedBy := "the head of the body (rukovoditelj tijela državne službe), and the body or court reviewing it",
    why := "the law does not say which work is urgent or when an advertisement could not be held in time" }

/-- Kanton 10 čl. 93 st. 3 with st. 4: a fixed-term employment under the canton's law (čl. 1), urgent work for which
the advertisement could not be held in time, not an extension or repetition of such an employment. Allowed: without
a public advertisement, for up to three months. -/
def canton : Norm Hiring Engagement :=
  { source := cantonSrc "čl. 93 st. 3", enacted := 20140121,
    scope := fun s => cantonLaw s.body s.work s.specialLocalLaw ∧ urgent.Holds s ∧ s.repeated = false,
    overrides := fun _ => True,
    deontic := .permission fun _ c => c.publicAd = false ∧ 0 < c.months ∧ c.months ≤ 3 }

/-- FBiH čl. 30 st. 7 with čl. 1, 3, 6: a fixed-term employment of an employee in a body of the state service, on a
ground of čl. 30 st. 1 or 6. Required: the procedure of čl. 23 to 26, so a public advertisement. Exception: the
examined trainee of čl. 38 ("postavlja se bez javnog oglasa"). -/
def federal : Norm Hiring Engagement :=
  { source := fbihSrc "čl. 30 st. 7, čl. 1", enacted := 20050816,
    scope := fun s => fbihLaw s.body s.work ∧ s.ground ≠ .other,
    exceptions := [{ source := fbihSrc "čl. 38", holds := fun s => s.examinedTrainee = true }],
    deontic := .duty fun _ c => c.publicAd = true }

/-- A Kanton 10 ministry must at once replace an employee on supplementary work who is on sick leave; nobody was
employed for it without an advertisement before, and the person is not an examined trainee. -/
def witness : Hiring :=
  { body := .canton10, work := .supplementary, specialLocalLaw := false, ground := .replacement,
    repeated := false, examinedTrainee := false }

/-- If the work is determined to be urgent, the canton's law lets the ministry employ the replacement for two months
without a public advertisement; the FBiH law requires one for every fixed term, this ground included (st. 6, 7). -/
theorem conflict (h : Determined [urgent] witness) : GenuineConflict canton federal := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, ⟨?_, ?_⟩, ⟨false, 2⟩, ?_, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact ⟨by simp [cantonLaw, witness], h urgent (by simp), rfl⟩
  · simp [federal, fbihLaw, witness]
  · intro e he
    simp [federal] at he
    subst he
    simp [witness]
  · simp
  · simp

end BihLaw.Findings.Bih1350CrossCheck
