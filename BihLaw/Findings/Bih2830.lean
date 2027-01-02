import BihLaw.Defeasible

/-!
# BIH-2830 (rejected): a cave found during works and no ruling within 90 days (FBiH Zakon o zaštiti prirode čl. 44 st. 8, čl. 44a)

Formalized in MH-2006 from Službene novine Federacije BiH 66/13, 10/25 (amendments applied in corpus/). Candidate `permission_conflict`: čl. 44 st. 8 lets the works go on, čl. 44a keeps them stopped until a ruling allows them.

**The pair is settled.** Čl. 44 st. 8 itself says what follows when the ministries stay silent: the person 'može nastaviti s izvođenjem radova'. One can only go on with works that were under way and were broken off, and the one
article on caves that has works broken off is čl. 44a st. 1. So every case of the permission (a find during works, reported, 90 days gone, no ruling) is a case of the duty to stop, which keeps the whole time before.
The permission is the narrower rule (`settled`); read the other way it would never apply to the works it names. Two more signs:
* The time limits fit. The steps of čl. 44a take 20 + 10 + 30 + 15 = 75 days from the notice (`procedure_fits`), so the 90 days of čl. 44 st. 7 run out only when the ministry has missed them.
* Čl. 44a st. 2 treats the notices of čl. 44 st. 6 and of čl. 44a st. 1 alike, and one amending law (10/25 čl. 13, 14) wrote čl. 44a and corrected the reference in st. 8 (st. 7 instead of st. 6). It kept the rule on silence while adding the stop.

This is an inference from the words, no clause. The reading not taken (`genuine_if_any_find`): st. 8 as a rule on every find, also one not made during works. Then the conditions cross and the conflict would be genuine.

A temporary ruling that stops the works (čl. 44a st. 4) is a ruling: with it there is no silence, and the works stay stopped.
-/

namespace BihLaw.Findings.Bih2830

open BihLaw

/-- What the ministry has ruled so far. -/
inductive Ruling where
  | none
  /-- 'rješenjem dozvoljava … nastavak radova' (čl. 44a st. 4, 6) -/
  | allows
  /-- a temporary or lasting stop (čl. 44a st. 4, 6) -/
  | stops
  deriving DecidableEq, Repr

/-- A cave was found; a person wants to carry out works at the site. -/
structure Find where
  /-- čl. 44a st. 1: 'tokom izvođenja građevinskih ili drugih radova' -/
  duringWorks : Bool
  /-- the find was reported (čl. 44 st. 6, čl. 44a st. 1) -/
  reported : Bool
  daysSinceReport : Nat
  ruling : Ruling
  /-- čl. 7: averting an immediate danger to life, health or property, or a rescue -/
  danger : Bool
  deriving Repr

inductive Conduct where
  | goOn
  | stayStopped
  deriving DecidableEq, Repr

def zzp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti prirode"
    gazette := "Službene novine Federacije BiH 66/13, 10/25", article }

/-- Čl. 7 st. 1: 'Odredbe ovoga Zakona ne primjenjuju se u slučaju odvračanja neposredne opasnosti za život ili zdravlje ljudi ili imovinu, spašavanja ljudi i imovine.' -/
def danger7 : Exception Find := { source := zzp "čl. 7 st. 1", holds := fun s => s.danger = true }

/-- Čl. 44 st. 7, 8: 'Federalno ministarstvo donosi rješenje po službenoj dužnosti u roku od 90 dana od dana prijave otkrića'; 'Ako nadležna ministarstva ne izdaju rješenje u roku iz stava 7. ovog člana smatra se da istraživanje i
zaštita otkrivenog objekta nije potrebna, a pravna ili fizička osoba može nastaviti s izvođenjem radova ili zahvata u skladu sa posebnim propisom.'

Conditions encoded: reported, more than 90 days gone, no ruling of any kind, and ('nastaviti') works broken off because of the find. -/
def silence : Norm Find Conduct :=
  { source := zzp "čl. 44 st. 7, 8"
    scope := fun s => s.duringWorks = true ∧ s.reported = true ∧ 90 < s.daysSinceReport ∧ s.ruling = .none
    exceptions := [danger7]
    deontic := .permission fun _ c => c = .goOn }

/-- Čl. 44a st. 1, 4, 6: 'Ako se otkriće speleološkog objekta dogodi tokom izvođenja građevinskih ili drugih radova …, osoba koja izvodi radove dužna je prekinuti radove na lokaciji otkrića'; 'Nadležno ministarstvo po službenoj
dužnosti rješenjem dozvoljava … nastavak radova'.

Condition encoded: a find during works. The works stay stopped unless a ruling allows them. -/
def stop : Norm Find Conduct :=
  { source := zzp "čl. 44a st. 1, 4, 6"
    scope := fun s => s.duringWorks = true
    exceptions := [danger7]
    deontic := .duty fun s c => c = .stayStopped ∨ s.ruling = .allows }

/-- A contractor finds a cave while digging a tunnel, stops and reports it. The ministry has done nothing for 91 days. -/
def tunnel : Find := { duringWorks := true, reported := true, daysSinceReport := 91, ruling := .none, danger := false }

theorem no_danger : ∀ e ∈ [danger7], ¬ e.holds tunnel := by
  intro e he
  simp only [List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact Bool.noConfusion

/-- Word against word the two collide in the tunnel. -/
theorem collide : Collide silence stop tunnel :=
  ⟨⟨⟨rfl, rfl, by decide, rfl⟩, no_danger⟩, ⟨rfl, no_danger⟩, .goOn, rfl, by decide⟩

theorem narrower : MoreSpecific silence stop :=
  ⟨fun _ h => h.1, { tunnel with daysSinceReport := 10 }, rfl, fun h => absurd h.2.2.1 (by decide)⟩

/-- **Why it is rejected**: the rule on the ministry's silence is the narrower one and prevails. -/
theorem settled : Settled silence stop :=
  settled_specialis_within_act rfl rfl rfl narrower (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict silence stop :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- The steps of čl. 44a st. 3 to 6 (20, 10, 30 and 15 days) end before the 90 days of čl. 44 st. 7. -/
theorem procedure_fits : 20 + 10 + 30 + 15 < 90 := by decide

/-! ## Control: the reading not taken -/

/-- Čl. 44 st. 8 as a rule on every reported find, whether or not works were broken off. -/
def silenceAnyFind : Norm Find Conduct :=
  { silence with scope := fun s => s.reported = true ∧ 90 < s.daysSinceReport ∧ s.ruling = .none }

theorem genuine_if_any_find : GenuineConflict silenceAnyFind stop := by
  refine ⟨tunnel, ⟨⟨⟨rfl, by decide, rfl⟩, no_danger⟩, ⟨rfl, no_danger⟩, .goOn, rfl, by decide⟩, ?_⟩
  refine unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · exact not_moreSpecific_of (t := { tunnel with duringWorks := false }) ⟨rfl, by decide, rfl⟩ Bool.noConfusion
  · exact not_moreSpecific_of (t := { tunnel with daysSinceReport := 10 }) rfl fun h => absurd h.2.1 (by decide)

end BihLaw.Findings.Bih2830
