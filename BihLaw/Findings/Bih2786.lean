import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2786: a legal person in Unsko-sanski kanton that entrusts a weapon without the certificate of čl. 41 st. 4: fined 3.000–5.000 KM (čl. 77 st. 1 tač. l) vs 1.000–3.000 KM (čl. 78 st. 1 tač. k)

Formalized in MH-1987, on the shape of BIH-0096. Zakon o oružju i municiji Unsko-sanskog kantona, Službeni glasnik Unsko-sanskog kantona 15/21, 16/22 (16/22 left both
points alone).

**The text.**
* čl. 77 st. 1: 'Novčanom kaznom od 3.000,00 KM do 5.000,00 KM kaznit će pravno lice i fizičko lice registrirano za obavljanje djelatnosti, ako: … l) ne izda potvrdu
  fizičkom licu kome povjerava oružje i o izdanoj potvrdi ne obavijesti nadležnu policijsku stanicu (član 41. stav (4))'.
* čl. 78 st. 1: 'Novčanom kaznom od 1.000,00 KM do 3.000,00 KM kaznit će se pravno lice i fizičko lice registrirano za obavljanje djelatnosti, ako: … k) ne izda potvrdu o
  nošenju, odnosno prenošenju oružja i municije fizičkom licu (član 41. stav (4))'.
* čl. 41 st. 4: the legal person 'izdaje potvrdu o nošenju oružja i municije fizičkom licu iz stava (2) ovog člana, odnosno potvrdu o prenošenju … i o tome je dužno obavijestiti
  nadležnu policijsku stanicu … u roku od 48 sati od dana izdavanja'.

**The 'i' of tač. l decides the finding.**
* *Taken here, the words as printed*: both halves must be met, no certificate and no notice 'o izdanoj potvrdi'. A notice of an issued certificate needs an issued certificate
  (čl. 41 st. 4 counts its 48 hours from the issue). So whoever issued none has given no such notice, the second half holds in every case of the first, and
  tač. l has exactly the cases of tač. k (`same_cases`). The conflict is genuine.
* *Two breaches listed* ('ne izda … ili ne obavijesti'): tač. l is the wider point, tač. k the special one for the missing certificate, and the pair is settled for the
  lower range (`settled_if_or`). Against this: where čl. 77 st. 1 lists alternatives it writes 'ili', also for the same pair of duties (tač. o: 'vlasniku ne izda potvrdu ili
  u propisanom roku ne obavijesti'; tač. m). For it: read as joined, the second half adds nothing, and čl. 77 and 78 then fine no one who issued the certificate and did not
  tell the police; the later law of Tuzlanski kanton writes 'ili' in its like point (čl. 78 st. 1 tač. i), another legal order.
* *Silence towards the police as an added fact*: if a message that a weapon was entrusted, without a certificate, took the company out of tač. l, tač. l would be the narrower
  point and prevail (`settled_if_any_message`). Against this: the words are 'o izdanoj potvrdi'.
The reading taken is an inference from the words. The other two are the main objections.

**Other choices.** Situation: a legal person of čl. 41 st. 1 that entrusts a weapon to a guard, hunter or shooter. Both points cite the same paragraph, so there is one
misdemeanour described twice (`no_collision_if_two` for the other view). One range is a permission, the other a limit, as in BIH-0096; as two limits they meet at 3.000 KM. The witness
fine is above a ceiling, which mitigation (FBiH Zakon o prekršajima čl. 19) never lifts. Čl. 41 st. 4 distinguishes the certificates for carrying and for
transporting; tač. k names both, tač. l says 'potvrdu' for either, so they are one field.
-/

namespace BihLaw.Findings.Bih2786

structure Case where
  /-- 'pravno lice i fizičko lice registrirano za obavljanje djelatnosti' that entrusts a weapon under čl. 41 st. 1 to 3. -/
  entrusts : Bool
  /-- It issued the certificate of čl. 41 st. 4 to that person. -/
  issued : Bool
  /-- It sent the police station some message that the weapon was entrusted. -/
  message : Bool
  deriving DecidableEq, Repr

/-- The police were notified 'o izdanoj potvrdi': a message about a certificate that was issued. -/
def NotifiedOfIssued (s : Case) : Prop := s.issued = true ∧ s.message = true

abbrev FineKM := Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o oružju i municiji Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 15/21, 16/22", article }

/-- čl. 77 st. 1 tač. l (quoted above), both halves joined by 'i'. Allowed: any fine from 3.000 to 5.000 KM. -/
def range77 : Norm Case FineKM :=
  { source := src "čl. 77 st. 1 tač. l"
    scope := fun s => s.entrusts = true ∧ s.issued = false ∧ ¬ NotifiedOfIssued s
    deontic := .permission fun _ c => 3000 ≤ c ∧ c ≤ 5000 }

/-- čl. 78 st. 1 tač. k (quoted above). Compliant: a fine from 1.000 to 3.000 KM. -/
def range78 : Norm Case FineKM :=
  { source := src "čl. 78 st. 1 tač. k"
    scope := fun s => s.entrusts = true ∧ s.issued = false
    deontic := .duty fun _ c => 1000 ≤ c ∧ c ≤ 3000 }

/-- Without an issued certificate there is no notice of one: the two points have the same cases. -/
theorem same_cases (s : Case) : range77.scope s ↔ range78.scope s :=
  ⟨fun h => ⟨h.1, h.2.1⟩, fun h => ⟨h.1, h.2, fun hn => Bool.noConfusion (h.2.symm.trans hn.1)⟩⟩

/-- A security company gives a guard a pistol, issues no certificate and tells the police nothing. -/
def witness : Case := { entrusts := true, issued := false, message := false }

theorem collide : Collide range77 range78 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ((same_cases witness).2 ⟨rfl, rfl⟩), Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨4000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩⟩

/-- The witness in words: a security company gives a guard a pistol without the certificate for carrying it. Čl. 77 st. 1 tač. l allows a fine of 4.000 KM, čl. 78 st. 1 tač. k none above
3.000 KM, for the same missing certificate of čl. 41 st. 4. One act, the same cases on the words as printed, no clause on priority: the conflict is genuine. -/
theorem conflict : GenuineConflict range77 range78 :=
  ⟨witness, collide,
    unsettled_within_act rfl rfl same_cases (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- Tač. l with its halves as two breaches, either of which is enough. -/
def range77Or : Norm Case FineKM :=
  { range77 with scope := fun s => s.entrusts = true ∧ (s.issued = false ∨ ¬ NotifiedOfIssued s) }

/-- Then tač. k, for the missing certificate alone, is the narrower point and prevails. -/
theorem settled_if_or : Settled range78 range77Or :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, Or.inl h.2⟩, { entrusts := true, issued := true, message := false },
      ⟨rfl, Or.inr fun h => Bool.noConfusion h.2⟩, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Tač. l if any message to the police took the company out of it. -/
def range77Silent : Norm Case FineKM :=
  { range77 with scope := fun s => s.entrusts = true ∧ s.issued = false ∧ s.message = false }

/-- Then tač. l is the narrower point and prevails. -/
theorem settled_if_any_message : Settled range77Silent range78 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1⟩, { witness with message := true }, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 77 as a limit only. -/
def limit77 : Norm Case FineKM := { range77 with deontic := .duty fun _ c => 3000 ≤ c ∧ c ≤ 5000 }

/-- As two limits the ranges meet at 3.000 KM. -/
theorem no_collision_as_duties (s : Case) : ¬ Collide limit77 range78 s :=
  fun ⟨_, _, h⟩ => h 3000 ⟨⟨by decide, by decide⟩, ⟨by decide, by decide⟩⟩

/-- Which point a fine is fixed under, were they two misdemeanours. -/
inductive Offence where
  | under77
  | under78
  deriving DecidableEq, Repr

/-- A fine fixed for one of two misdemeanours (FBiH Zakon o prekršajima čl. 24 st. 1). -/
structure Fixing where
  offence : Offence
  amount : FineKM
  deriving DecidableEq, Repr

def range77IfTwo : Norm Case Fixing :=
  { source := range77.source, scope := range77.scope
    deontic := .permission fun _ f => f.offence = .under77 ∧ 3000 ≤ f.amount ∧ f.amount ≤ 5000 }

def range78IfTwo : Norm Case Fixing :=
  { source := range78.source, scope := range78.scope
    deontic := .duty fun _ f => f.offence = .under78 → 1000 ≤ f.amount ∧ f.amount ≤ 3000 }

/-- On the reading not taken (two misdemeanours) nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide range77IfTwo range78IfTwo s := by
  intro ⟨_, _, f, ⟨h, _⟩, hn⟩
  exact hn fun h' => Offence.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2786
