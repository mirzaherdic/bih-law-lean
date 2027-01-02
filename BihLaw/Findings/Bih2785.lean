import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2785: a legal person in Unsko-sanski kanton that does not ask in time for the replacement of a weapon document issued under earlier rules: fined 3.000–5.000 KM (čl. 77 st. 1 tač. bb) vs 1.000–3.000 KM (čl. 78 st. 1 tač. r)

Formalized in MH-1987, on the shape of BIH-0096. Zakon o oružju i municiji Unsko-sanskog kantona, Službeni glasnik Unsko-sanskog kantona 15/21, 16/22 (16/22 left both
points alone).

**The text.**
* čl. 77 st. 1: 'Novčanom kaznom od 3.000,00 KM do 5.000,00 KM kaznit će pravno lice i fizičko lice registrirano za obavljanje djelatnosti, ako: … bb) ne podnese
  zahtjev za zamjenu isprava o oružju do isteka roka naznačenog u ispravi (član 83.)'.
* čl. 78 st. 1: 'Novčanom kaznom od 1.000,00 KM do 3.000,00 KM kaznit će se pravno lice i fizičko lice registrirano za obavljanje djelatnosti, ako: … r) ne zamjeni u
  propisanom roku ispravu o oružju (član 83.)'.
* čl. 83 st. 1: 'Isprave o oružju izdate prema ranijim propisima važe do isteka roka naznačenog u ispravi.' St. 2: 'Na zahtjev vlasnika oružja nadležna policijska
  stanica će zamijeniti isprave o oružju'. St. 3: the procedure follows čl. 24.

**Modelling choices.**
* Situation: a legal person, or a natural person registered for an activity, that owns a weapon with a document of earlier rules. Conduct: the fine, in KM.
* **'Ne zamjeni' means not asking for the replacement.** The police replace the document, on request (čl. 83 st. 2), so what the owner can fail to do is to ask. The
  act uses the two expressions for one thing: čl. 24 st. 6 takes the weapon away from an owner who 'ne podnese zahtjev za zamjenu', and čl. 48 st. 4 says the same of the
  one who 'u roku iz člana 24. ovog zakona ne izvrši zamjenu isprave' (see also čl. 33 st. 1, 'ne želi da izvrši zamjenu'). The only time limit čl. 83 itself lays down is the day named in
  the document. So both points have the same cases. An inference.
* On the other reading tač. r also reaches an owner who asked in time and still has no new document (papers missing, a request in the wrong days of čl. 24 st. 3). Then
  tač. bb is the narrower rule and prevails (`settled_if_r_is_wider`): the main objection.
* **One misdemeanour described twice** (`docs/method/conflicts--fines-and-penalties.md`, "Two fine ranges for one act"): one omission, one duty, both points cite čl. 83.
  Were they two: `no_collision_if_two`.
* As in BIH-0096 one range is the permission to fine within it, the other the duty to stay within it. As two duties the ranges meet at exactly
  3.000 KM and nothing collides (`no_collision_as_duties`).
* Mitigation (FBiH Zakon o prekršajima čl. 19) lowers a floor and never lifts a ceiling; the witness fine is above a ceiling.
* Priority: one act, no clause, the same conditions: `unsettled_within_act`.
-/

namespace BihLaw.Findings.Bih2785

structure Case where
  /-- 'pravno lice i fizičko lice registrirano za obavljanje djelatnosti' (the same words in both articles). -/
  business : Bool
  /-- It owns a weapon whose document was issued under earlier rules and names its last day (čl. 83 st. 1). -/
  earlierDocument : Bool
  /-- That day has passed. -/
  expired : Bool
  /-- It asked for the replacement before that day. -/
  askedInTime : Bool
  /-- The police had replaced the document by that day. -/
  replaced : Bool
  deriving DecidableEq, Repr

abbrev FineKM := Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o oružju i municiji Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 15/21, 16/22", article }

/-- The owner's omission: no request by the last day of the earlier document. -/
def NotAsked (s : Case) : Prop :=
  s.business = true ∧ s.earlierDocument = true ∧ s.expired = true ∧ s.askedInTime = false

/-- čl. 77 st. 1 tač. bb (quoted above). Allowed: any fine from 3.000 to 5.000 KM. -/
def range77 : Norm Case FineKM :=
  { source := src "čl. 77 st. 1 tač. bb"
    scope := NotAsked
    deontic := .permission fun _ c => 3000 ≤ c ∧ c ≤ 5000 }

/-- čl. 78 st. 1 tač. r (quoted above), read as the owner's failure to ask. Compliant: a fine from 1.000 to 3.000 KM. -/
def range78 : Norm Case FineKM :=
  { source := src "čl. 78 st. 1 tač. r"
    scope := NotAsked
    deontic := .duty fun _ c => 1000 ≤ c ∧ c ≤ 3000 }

/-- A security company whose old approval to hold weapons expired without a request. -/
def witness : Case :=
  { business := true, earlierDocument := true, expired := true, askedInTime := false, replaced := false }

theorem collide : Collide range77 range78 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    ⟨4000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩⟩

/-- The witness in words: a security company lets its approval from the earlier law expire and has not asked for a new one. A fine of 4.000 KM, which čl. 77 st. 1 tač. bb
allows, is above the 3.000 KM at which čl. 78 st. 1 tač. r stops, for the same omission. One act, the same conditions, no clause on priority: the
conflict is genuine. -/
theorem conflict : GenuineConflict range77 range78 :=
  ⟨witness, collide,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- Tač. r read by its result: every owner without a new document in time, for whatever reason. -/
def range78Result : Norm Case FineKM :=
  { range78 with
    scope := fun s => s.business = true ∧ s.earlierDocument = true ∧ s.expired = true ∧ (s.askedInTime = false ∨ s.replaced = false) }

/-- On that reading tač. bb is the narrower rule and prevails. -/
theorem settled_if_r_is_wider : Settled range77 range78Result :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1, h.2.2.1, Or.inl h.2.2.2⟩, { witness with askedInTime := true }, ⟨rfl, rfl, rfl, Or.inr rfl⟩,
      fun h => Bool.noConfusion h.2.2.2⟩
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

end BihLaw.Findings.Bih2785
