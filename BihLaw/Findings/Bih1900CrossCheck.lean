import BihLaw.Defeasible

/-!
# BIH-1900, second formalization (MH-1730): a refugee's travel document collected by post

Written without sight of the first module. Texts read in `corpus/`: Zakon o putnim ispravama BiH čl. 1–5, 7a, 13, 16, 18, 19;
Pravilnik o putnoj ispravi za izbjeglice (65/16, whole); Zakon o azilu čl. 75, 78, 81; Uputstvo o preuzimanju putne isprave putem
punomoćnika i putem pošte (79/13, whole).

* **Law**, čl. 18 st. 7: "Putna isprava može se preuzeti lično, posredstvom opunomoćenika i poštom, na način koji će biti propisan
  uputstvom koje donosi Ministarstvo civilnih poslova Bosne i Hercegovine." The refugee's document is a 'putna isprava' of this law
  (čl. 4 st. 3).
* **Rulebook**, čl. 10 st. 1: "Putnu ispravu podnosilac zahtjeva preuzima lično ili putem punomoćnika u Ministarstvu."

**The rulebook's list is closed.** It says where ('u Ministarstvu') and how the applicant collects, and čl. 10 st. 5 and 6 (power of
attorney handed to the Ministry, signature on collection) know nothing else. The other reading, that it is silent on the post, is
`no_collision_if_list_open`.

**Zakon o azilu** čl. 75 sends to the travel documents law for the document; čl. 81 st. 2, the rulebook's basis, gives the
Ministry 'postupanje kod izdavanja i druga tehnička pitanja' and does not set čl. 18 st. 7 aside.
-/

namespace BihLaw.Findings.Bih1900CrossCheck

/-- A refugee's travel document ready for collection. -/
structure Collection where
  /-- age of the holder -/
  age : Nat
  /-- the applicant chose the post in the application and paid for it in advance (instruction 79/13 čl. 2, 5) -/
  postChosenAndPaid : Bool
  /-- a proxy was duly appointed (instruction čl. 3; rulebook čl. 10 st. 4, 5) -/
  proxyDulyAppointed : Bool

/-- How the applicant collects. -/
inductive Means where
  | inPersonAtMinistry
  | byProxyAtMinistry
  | byPost
  deriving DecidableEq

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o putnim ispravama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13"
    article := article }

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Pravilnik o putnoj ispravi za izbjeglice"
    gazette := "Službeni glasnik BiH 65/16"
    article := article }

/-- Čl. 18 st. 7. No condition on the holder. Proxy and post are allowed in the manner the instruction prescribes. -/
def anyMeans : Norm Collection Means :=
  { source := law "čl. 18 st. 7"
    scope := fun _ => True
    deontic := .permission fun s c =>
      (c = .byProxyAtMinistry → s.proxyDulyAppointed = true) ∧ (c = .byPost → s.postChosenAndPaid = true) }

/-- Čl. 10 st. 1. Exception: st. 2 (under 14 a parent or guardian collects). St. 3 (14 to 18: accompanied) adds to st. 1. -/
def atTheMinistry : Norm Collection Means :=
  { source := rulebook "čl. 10 st. 1"
    scope := fun _ => True
    exceptions := [{ source := rulebook "čl. 10 st. 2", holds := fun s => s.age < 14 }]
    deontic := .duty fun _ c => c = .inPersonAtMinistry ∨ c = .byProxyAtMinistry }

/-- A bylaw against a law, and neither text gives way. -/
theorem unsettled : ¬ Settled anyMeans atTheMinistry ∧ ¬ Settled atTheMinistry anyMeans :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- They collide for every holder of 14 or more whose applicant chose the post. -/
theorem conflict_everywhere (s : Collection) (hp : s.postChosenAndPaid = true) (hage : 14 ≤ s.age) :
    GenuineConflictAt anyMeans atTheMinistry s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl trivial, ⟨trivial, ?_⟩, .byPost, ⟨by simp, fun _ => hp⟩, by simp⟩, unsettled⟩
  simp [atTheMinistry, hage]

/-- An adult refugee who chose the post in the application and paid for it. -/
def witness : Collection := { age := 40, postChosenAndPaid := true, proxyDulyAppointed := false }

/-- **Čl. 10 st. 1 of the rulebook against čl. 18 st. 7 of the law.** The witness is an adult refugee who chose delivery by post. The
law allows it; the rulebook has the document collected at the Ministry, in person or by a proxy. -/
theorem conflict : GenuineConflict anyMeans atTheMinistry :=
  ⟨witness, conflict_everywhere witness rfl (by decide)⟩

/-! ## Control -/

/-- The reading not adopted: čl. 10 st. 1 only names two ways and does not exclude the post. -/
theorem no_collision_if_list_open (s : Collection) :
    ¬ Collide anyMeans { atTheMinistry with deontic := .duty fun _ _ => True } s :=
  fun ⟨_, _, _, _, hn⟩ => hn trivial

end BihLaw.Findings.Bih1900CrossCheck
