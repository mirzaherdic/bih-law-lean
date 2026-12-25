import BihLaw.Defeasible

/-!
# BIH-1884: biometric data with an application for a travel document: to be given (state Zakon o putnim ispravama čl. 19c st. 1) vs not taken again within 36 months (Agency instruction 83/13 čl. 2 st. 2)

Formalized in MH-1383. Law ("ZPI"): Službeni glasnik BiH 4/97 to 60/13; čl. 19c was written by 60/13, in force 7. 8. 2013.

* ZPI čl. 19c st. 1: 'Uz zahtjev za izdavanje elektronske putne isprave podnosilac zahtjeva, odnosno lice za koje se po zahtjevu nadležnog organa izdaje putna
  isprava dužno je dati lične biometrijske podatke (slika, otisak dva prsta i potpis) …'. Exceptions: st. 2, last sentence (medical reasons), st. 3 (signature of
  a person who cannot write), st. 4 (child under twelve). None is for data given earlier.
* Instruction čl. 2 st. 2: 'Ukoliko je podnosilac zahtjeva za putnu ispravu u proteklih 36 mjeseci od dana podnošenja istog podnio zahtjev za putnu ispravu ili
  ličnu kartu Bosne i Hercegovine ne treba ponovo akvizirati biometrijske podatke, već se koriste postojeći.' St. 3: the official may still send the applicant to
  have them taken, if the applicant has changed considerably or for good.

**'Uz zahtjev … dati'.** The data go with this application, as its other enclosures do (čl. 19). The instruction reads the duty so itself: 'Prilikom podnošenja
zahtjeva … uzimaju se' (čl. 2 st. 1), and st. 2 is its exception. If data given with an earlier application counted, nothing would collide
(`no_collision_if_earlier_counts`).

**Čl. 19c st. 5** lets the Agency prescribe 'detaljnije načine uzimanja' of the data. To take none is not a way of taking them. No `yields`.

**Priority.** A bylaw against its law: *lex superior* names the law and does not settle.
-/

namespace BihLaw.Findings.Bih1884

open BihLaw

/-- An application for an electronic travel document. -/
structure Application where
  /-- age in completed years -/
  age : Nat
  /-- the applicant can write and nothing prevents taking the prints and the signature -/
  dataCanBeTaken : Bool
  /-- months since the applicant's last application for a travel document or identity card; `none`: there was none -/
  monthsSinceLast : Option Nat
  /-- the official finds a considerable or lasting change in the applicant and sends them to have the data taken -/
  sentForChange : Bool
  deriving Repr

/-- What the applicant does. -/
structure Filing where
  /-- photograph, two prints and signature are given with this application -/
  givesData : Bool
  deriving Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13", article }

def instructionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Uputstvo o načinu uzimanja biometrijskih podataka u postupku izdavanja putnih isprava",
    gazette := "Službeni glasnik BiH 83/13", article }

/-- ZPI čl. 19c st. 1 (quoted above): every applicant for an electronic travel document. Exceptions: st. 2 and 3 (data that cannot be taken), st. 4. -/
def giveData : Norm Application Filing :=
  { source := lawSource "čl. 19c st. 1"
    enacted := 20130807
    scope := fun _ => True
    exceptions :=
      [{ source := lawSource "čl. 19c st. 2, 3", holds := fun a => a.dataCanBeTaken = false },
       { source := lawSource "čl. 19c st. 4", holds := fun a => a.age < 12 }]
    deontic := .duty fun _ f => f.givesData = true }

/-- Instruction čl. 2 st. 2 (quoted above): an earlier application in the last 36 months. Exception: st. 3. Allowed: to apply without giving the data again. -/
def notAgain : Norm Application Filing :=
  { source := instructionSource "čl. 2 st. 2"
    enacted := 20131105
    scope := fun a => ∃ m, a.monthsSinceLast = some m ∧ m ≤ 36
    exceptions := [{ source := instructionSource "čl. 2 st. 3", holds := fun a => a.sentForChange = true }]
    deontic := .permission fun _ f => f.givesData = false }

/-- A man of 30 whose passport was stolen; he applied for it two years ago and looks the same. -/
def witness : Application := { age := 30, dataCanBeTaken := true, monthsSinceLast := some 24, sentForChange := false }

theorem collide : Collide notAgain giveData witness := by
  refine ⟨⟨⟨24, rfl, by decide⟩, ?_⟩, ⟨trivial, ?_⟩, ⟨false⟩, rfl, fun h => Bool.noConfusion h⟩ <;>
  · intro e he
    simp only [notAgain, giveData, List.mem_cons, List.not_mem_nil, or_false] at he
    first
      | (rcases he with rfl | rfl <;> simp [witness])
      | (subst he; simp [witness])

/-- The witness in words: a man of 30 applies for a passport in place of a stolen one, for which he applied two years ago. The law obliges him to give a
photograph, two prints and a signature with the application. The instruction lets him apply without, and uses the stored data. -/
theorem conflict : GenuineConflict notAgain giveData :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- After 36 months the instruction frees nobody. -/
theorem no_collision_after_36 (a : Application) (m : Nat) (h : a.monthsSinceLast = some m) (hm : 36 < m) : ¬ Collide notAgain giveData a := by
  intro ⟨⟨⟨k, hk, hle⟩, _⟩, _⟩
  have : k = m := Option.some.inj (hk.symm.trans h)
  omega

/-- The reading not taken: data given with an application of the last 36 months meet the duty. -/
def giveOnce : Norm Application Filing :=
  { giveData with deontic := .duty fun a f => f.givesData = true ∨ ∃ m, a.monthsSinceLast = some m ∧ m ≤ 36 }

theorem no_collision_if_earlier_counts (a : Application) : ¬ Collide notAgain giveOnce a :=
  fun ⟨hp, _, _, _, hn⟩ => hn (Or.inr hp.1)

end BihLaw.Findings.Bih1884
