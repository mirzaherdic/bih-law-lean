import BihLaw.Defeasible

/-!
# BIH-3904 (rejected): an FBiH registration application that is not corrected: up to 30 days, then refused (Zakon o registraciji poslovnih subjekata čl. 54 st. 2, 3) vs three days, then dismissed (čl. 81 st. 2)

Formalized in MH-2599. Službene novine Federacije BiH 27/05, 68/05, 43/09, 63/14, 32/19 (presuda Ustavnog suda FBiH), 85/21.

* čl. 54 st. 2: 'Ako prijava za upis u registar sadrži zahtjev koji ne odgovara zakonom propisanim uvjetima, ili ako isprava koja se prilaže prijavi ne sadrži sve podatke koji se upisuju u registar, ili ako u pogledu sadržaja ne odgovara sadržaju propisanom zakonom, ili ako nije donesen u
  postupku propisanom zakonom, sud će pozvati podnosioca prijave i zaključkom naložiti da izvrši neophodne ispravke u roku koji ne može biti duži od 30 dana.' St. 3: otherwise 'sud će odbiti prijavu za upis u registar'.
* čl. 81 st. 2: 'Ukoliko nadležni registarski sud utvrdi da nisu ispunjeni svi formalni i materijalni uslovi za upis u sudski registar, pozvat će predlagača da u roku od tri dana otkloni uočene nedostatke, a ukoliko predlagač ne postupi u navedenom roku, donijet će rješenje o odbacivanju prijave.'
* čl. 60: the conclusion sets a time 'koji ne može biti kraći od tri niti duži od 15 dana'.
* čl. 53 st. 2: the formal conditions are also that an authorised person applied, on the prescribed form and signed, with all prescribed documents attached in the original or a certified copy. Čl. 59 st. 5 tells refusing a request from dismissing an application.
* Čl. 54 is of 27/05. Čl. 60 and čl. 81 st. 2 have their words from 85/21; before, both left the time to the court ('u određenom roku') and čl. 81 st. 2 named no consequence.

**The time does not collide.** Čl. 54 sets only a longest time and čl. 60 a range; three days honour all three (`time_shared`). What is left is the end: refusal or dismissal.

**Čl. 54 is the special rule.** It lists four defects, of the request and of what the documents say or how they were made. Each is a want of a formal or material condition (čl. 53 st. 2, 3), so a case of čl. 81 st. 2 too. Čl. 81 st. 2 also covers the application of a person without authority, on the wrong form,
unsigned or without a document. So within the act čl. 54 prevails for its defects (`settled`), and čl. 81 st. 2 keeps the others.

**Readings not taken.** Provisions of one act, amendments included, are not ordered by date (`docs/method/formalizing.md`, "Priority data"). If čl. 81 st. 2 were dated by 85/21 as another act, the later general rule would stand against the earlier special one and the conflict would be genuine
(`conflict_if_amendment_dated`). It would be too if 'zahtjev koji ne odgovara zakonom propisanim uvjetima' took in every condition, so that both rules had the same cases (`conflict_if_same_cases`). If 'odbiti' and 'odbacivanje' meant one thing here, nothing would collide
(`no_collision_if_one_outcome`).
-/

namespace BihLaw.Findings.Bih3904

open BihLaw

/-- What the court finds wanting. -/
inductive Want where
  /-- the request does not meet the legal conditions -/
  | request
  /-- a document lacks data to be entered -/
  | missingData
  /-- a document lacks the content the law prescribes -/
  | content
  /-- a document was not made in the prescribed procedure -/
  | procedure
  /-- the applicant has no authority -/
  | authority
  /-- wrong form, or unsigned -/
  | form
  /-- a prescribed document is not attached, or not in the original or a certified copy -/
  | attachment
  /-- another condition of this or another law -/
  | other
  deriving DecidableEq, Repr

/-- The four defects of čl. 54 st. 2. -/
def Want.Listed : Want → Prop
  | .request | .missingData | .content | .procedure => True
  | _ => False

inductive Outcome where
  /-- 'odbiti' -/
  | refused
  /-- 'odbacivanje' -/
  | dismissed
  deriving DecidableEq, Repr

/-- What the court does with an application whose defect is not removed: the time it set, in days, and how it ends the matter. -/
structure Handling where
  days : Nat
  outcome : Outcome
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o registraciji poslovnih subjekata u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 27/05, 68/05, 43/09, 63/14, 32/19 (presuda Ustavnog suda FBiH), 85/21", article }

/-- Čl. 54 st. 2, 3 (quoted above). Condition: one of the four listed defects, not removed. Compliant: at most 30 days, then refusal. -/
def correction : Norm Want Handling :=
  { source := src "čl. 54 st. 2, 3"
    enacted := 20050505
    scope := Want.Listed
    deontic := .duty fun _ c => c.days ≤ 30 ∧ c.outcome = .refused }

/-- Čl. 81 st. 2 (quoted above). Condition: any formal or material condition not met, and the defect not removed. Compliant: three days, then dismissal. -/
def threeDays : Norm Want Handling :=
  { source := src "čl. 81 st. 2"
    enacted := 20050505
    scope := fun _ => True
    deontic := .duty fun _ c => c.days = 3 ∧ c.outcome = .dismissed }

/-- Three days honour čl. 54 st. 2 (at most 30), čl. 60 (3 to 15) and čl. 81 st. 2. -/
theorem time_shared : 3 ≤ 30 ∧ (3 ≤ 3 ∧ 3 ≤ 15) ∧ (3 : Nat) = 3 := by decide

/-- Side by side the two texts collide in every case of čl. 54: refusal is not dismissal. -/
theorem literal_collision (s : Want) (h : s.Listed) : Collide correction threeDays s :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial, fun _ hc => Outcome.noConfusion (hc.1.2.symm.trans hc.2.2)⟩

theorem narrower : MoreSpecific correction threeDays :=
  ⟨fun _ _ => trivial, .authority, trivial, id⟩

/-- The rejection: čl. 54 prevails for the defects it lists, as the special rule of the same act. -/
theorem settled : Settled correction threeDays :=
  settled_specialis_within_act rfl rfl rfl narrower (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict correction threeDays :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-! ## Controls -/

/-- The reading not taken: čl. 81 st. 2 as a norm of the amending law 85/21 (applied from 1. 9. 2021). -/
def threeDaysAmendment : Norm Want Handling :=
  { threeDays with source := { src "čl. 81 st. 2" with act := "Zakon o izmjenama i dopunama (85/21)" }, enacted := 20210901 }

theorem conflict_if_amendment_dated : GenuineConflict correction threeDaysAmendment :=
  ⟨.content, literal_collision .content trivial,
    unsettled_specialis_posterior ⟨rfl, rfl, narrower⟩ ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- The reading not taken: the first defect of čl. 54 st. 2 takes in every condition for the entry. -/
def correctionAll : Norm Want Handling := { correction with scope := fun _ => True }

theorem conflict_if_same_cases : GenuineConflict correctionAll threeDays :=
  ⟨.content,
    ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, fun _ hc => Outcome.noConfusion (hc.1.2.symm.trans hc.2.2)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The reading not taken: both words only mean that the entry is not made. -/
def correctionLoose : Norm Want Handling := { correction with deontic := .duty fun _ c => c.days ≤ 30 }

theorem no_collision_if_one_outcome (s : Want) : ¬ Collide correctionLoose threeDays s :=
  fun h => h.2.2 { days := 3, outcome := .dismissed } ⟨by show 3 ≤ 30; decide, rfl, rfl⟩

end BihLaw.Findings.Bih3904
