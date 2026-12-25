import BihLaw.Defeasible

/-!
# BIH-1899, second formalization (MH-1730): a stateless person's travel document collected by proxy

Written without sight of the first module. Texts read in `corpus/`: Zakon o putnim ispravama BiH čl. 1–5, 7b, 13, 16, 18, 19;
Pravilnik o putnoj ispravi za lice bez državljanstva (65/16, whole); Zakon o strancima čl. 41–46; Uputstvo o preuzimanju putne
isprave putem punomoćnika i putem pošte (79/13, whole).

* **Law**, čl. 18 st. 7: "Putna isprava može se preuzeti lično, posredstvom opunomoćenika i poštom, na način koji će biti propisan
  uputstvom koje donosi Ministarstvo civilnih poslova Bosne i Hercegovine." The stateless person's document is a 'putna isprava' of
  this law (čl. 4 st. 3), and the paragraph excepts no kind of document.
* **Rulebook**, čl. 10 st. 1: "Putnu ispravu podnosilac zahtjeva preuzima lično u Službi." St. 4: "Izuzetno, putna isprava može biti
  preuzeta putem punomoćnika, u slučaju kada je zahtjev za izdavanje putne isprave Služba zaprimila putem mobilne radne stanice."

**The manner is for the instruction, the choice is the law's.** The instruction was issued (79/13): its čl. 2 lets the applicant
choose the proxy in the application, its čl. 3 says how the proxy is appointed. The rulebook rests on čl. 46 st. 2 of the Zakon o
strancima ('postupanje prilikom izdavanja i druga tehnička pitanja'), which does not displace čl. 18 st. 7.
-/

namespace BihLaw.Findings.Bih1899CrossCheck

/-- A stateless person's travel document ready for collection. -/
structure Collection where
  /-- age of the holder -/
  age : Nat
  /-- the Service took the application by the mobile station (rulebook čl. 5 st. 2, 10 st. 4) -/
  byMobileStation : Bool
  /-- the applicant appointed an adult proxy as the instruction 79/13 čl. 3 asks: before the clerk with the application, or later by
  a certified power of attorney when prevented -/
  proxyDulyAppointed : Bool

/-- How the applicant collects. -/
inductive Means where
  | inPerson
  | byProxy
  | byPost
  deriving DecidableEq

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o putnim ispravama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13"
    article := article }

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Pravilnik o putnoj ispravi za lice bez državljanstva"
    gazette := "Službeni glasnik BiH 65/16"
    article := article }

/-- Čl. 18 st. 7. No condition on the holder or on how the application was made. A proxy is allowed in the prescribed manner. -/
def anyMeans : Norm Collection Means :=
  { source := law "čl. 18 st. 7"
    scope := fun _ => True
    deontic := .permission fun s c => c = .byProxy → s.proxyDulyAppointed = true }

/-- Čl. 10 st. 1. Exceptions: st. 2 (under 14 a parent or guardian collects) and st. 4 (the application was taken by the mobile
station). St. 3 (14 to 18: accompanied) adds to st. 1 and leaves it standing. -/
def inPersonOnly : Norm Collection Means :=
  { source := rulebook "čl. 10 st. 1"
    scope := fun _ => True
    exceptions :=
      [{ source := rulebook "čl. 10 st. 2", holds := fun s => s.age < 14 },
       { source := rulebook "čl. 10 st. 4", holds := fun s => s.byMobileStation = true }]
    deontic := .duty fun _ c => c = .inPerson }

/-- A bylaw against a law, and neither text gives way: 'na način' leaves the instruction the manner only. -/
theorem unsettled : ¬ Settled anyMeans inPersonOnly ∧ ¬ Settled inPersonOnly anyMeans :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- They collide over the proxy for every holder of 14 or more whose application was not taken by the mobile station. -/
theorem conflict_everywhere (s : Collection) (hp : s.proxyDulyAppointed = true) (hage : 14 ≤ s.age)
    (hm : s.byMobileStation = false) : GenuineConflictAt anyMeans inPersonOnly s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl trivial, ⟨trivial, ?_⟩, .byProxy, fun _ => hp, by simp⟩, unsettled⟩
  simp [inPersonOnly, hm, hage]

/-- An adult who applied at the counter of the Service and named a proxy there. -/
def witness : Collection := { age := 40, byMobileStation := false, proxyDulyAppointed := true }

/-- **Čl. 10 st. 1 and 4 of the rulebook against čl. 18 st. 7 of the law.** The witness is an adult stateless person who applied in
person at the Service and duly appointed a proxy. The law lets the proxy collect; the rulebook has the applicant come, because
the mobile station did not take the application. -/
theorem conflict : GenuineConflict anyMeans inPersonOnly :=
  ⟨witness, conflict_everywhere witness rfl (by decide) rfl⟩

/-! ## Control -/

/-- Where the mobile station took the application st. 1 gives way. -/
theorem no_collision_by_mobile_station (s : Collection) (h : s.byMobileStation = true) : ¬ Collide anyMeans inPersonOnly s :=
  not_collide_of_defeated_right ⟨_, .tail _ (.head _), h⟩

end BihLaw.Findings.Bih1899CrossCheck
